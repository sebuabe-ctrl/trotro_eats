const { onCall, onRequest, HttpsError } =
  require('firebase-functions/v2/https');
const { onDocumentUpdated } = require('firebase-functions/v2/firestore');
const { onSchedule } = require('firebase-functions/v2/scheduler');
const logger = require('firebase-functions/logger');
const { initializeApp } = require('firebase-admin/app');
const { getFirestore, FieldValue, Timestamp } =
  require('firebase-admin/firestore');

initializeApp();
const db = getFirestore();

// A sample delivery fee in Ghana cedis. Set your own.
const DELIVERY_FEE = 5;

exports.placeOrder = onCall(async (request) => {
  if (!request.auth) {
    throw new HttpsError('unauthenticated', 'Please sign in first.');
  }
  const role = request.auth.token.role || 'customer';
  if (role !== 'customer') {
    throw new HttpsError('permission-denied', 'Only customers can order.');
  }

  const { vendorId, deliverTo, items } = request.data || {};
  if (typeof vendorId !== 'string' || !Array.isArray(items)
      || items.length === 0) {
    throw new HttpsError('invalid-argument', 'The order is empty.');
  }

  const orderRef = db.collection('orders').doc();

  const total = await db.runTransaction(async (tx) => {
    const refs = items.map(
      (i) => db.doc(`vendors/${vendorId}/meals/${i.mealId}`));
    const snaps = await tx.getAll(...refs);

    let subtotal = 0;
    const lines = [];
    snaps.forEach((snap, k) => {
      const qty = Number(items[k].quantity);
      if (!snap.exists) {
        throw new HttpsError('not-found', 'A meal is no longer sold.');
      }
      if (!Number.isInteger(qty) || qty < 1 || qty > 10) {
        throw new HttpsError('invalid-argument', 'Wrong quantity.');
      }
      const meal = snap.data();
      if (meal.portionsLeft < qty) {
        throw new HttpsError('failed-precondition',
          `Sorry, ${meal.name} has only ${meal.portionsLeft} left.`);
      }
      // The price comes from the database, never from the phone.
      subtotal += meal.price * qty;
      lines.push({ mealId: snap.id, name: meal.name,
        price: meal.price, quantity: qty });
    });

    refs.forEach((ref, k) => tx.update(ref, {
      portionsLeft: FieldValue.increment(-Number(items[k].quantity)),
    }));

    const orderTotal = subtotal + DELIVERY_FEE;
    tx.set(orderRef, {
      customerId: request.auth.uid,
      vendorId,
      deliverTo: String(deliverTo || ''),
      items: lines,
      subtotal,
      deliveryFee: DELIVERY_FEE,
      total: orderTotal,
      status: 'placed',
      paymentStatus: 'unpaid',
      createdAt: FieldValue.serverTimestamp(),
    });
    return orderTotal;
  });

  logger.info(`Order ${orderRef.id} placed, total ${total}`);
  return { orderId: orderRef.id, total };
});

const MESSAGES = {
  preparing: 'The vendor is preparing your food.',
  ready: 'Your food is ready. A rider is being assigned.',
  onTheWay: 'Your rider is on the way.',
  delivered: 'Delivered. Enjoy your meal!',
  cancelled: 'Your order was cancelled because it was not accepted.',
};

async function assignRider(orderId) {
  await db.runTransaction(async (tx) => {
    const free = await tx.get(
      db.collection('riders').where('available', '==', true).limit(1));
    if (free.empty) {
      logger.warn(`No rider free for order ${orderId}`);
      return;
    }
    const rider = free.docs[0];
    tx.update(rider.ref, { available: false });
    tx.update(db.doc(`orders/${orderId}`), { riderId: rider.id });
  });
}

exports.onOrderStatusChanged = onDocumentUpdated('orders/{orderId}',
  async (event) => {
    const before = event.data.before.data();
    const after = event.data.after.data();
    if (before.status === after.status) return; // Not a status change.

    const orderId = event.params.orderId;
    const body = MESSAGES[after.status];
    if (body) {
      await db.collection(`users/${after.customerId}/notifications`).add({
        title: 'TroTro Eats',
        body,
        orderId,
        read: false,
        createdAt: FieldValue.serverTimestamp(),
      });
    }
    if (after.status === 'ready' && !after.riderId) {
      await assignRider(orderId);
    }
    if (after.status === 'delivered' && after.riderId) {
      await db.doc(`riders/${after.riderId}`).update({ available: true });
    }
  });

async function cancelStaleOrders() {
  const cutoff = Timestamp.fromMillis(Date.now() - 2 * 60 * 60 * 1000);
  const stale = await db.collection('orders')
    .where('status', '==', 'placed')
    .where('createdAt', '<', cutoff)
    .get();
  const batch = db.batch();
  stale.docs.forEach((d) => batch.update(d.ref, { status: 'cancelled' }));
  await batch.commit();
  logger.info(`Cancelled ${stale.size} stale orders`);
  return stale.size;
}

exports.cleanupStaleOrders = onSchedule('every 30 minutes',
  async () => {
    await cancelStaleOrders();
  });

// The emulator does not run scheduled functions on their timetable,
// so this test-only endpoint runs the same code on request.
if (process.env.FUNCTIONS_EMULATOR === 'true') {
  exports.runCleanupNow = onRequest(async (req, res) => {
    const count = await cancelStaleOrders();
    res.json({ cancelled: count });
  });
}

// ----- Payments -----
const CALLBACK_URL = 'https://trotro.test/payment/callback';

async function paystack(path, options = {}) {
  const res = await fetch(`${process.env.PAYSTACK_BASE}${path}`, {
    ...options,
    headers: {
      Authorization: `Bearer ${process.env.PAYSTACK_SECRET}`,
      'Content-Type': 'application/json',
    },
  });
  const json = await res.json();
  if (!json.status) {
    throw new HttpsError('failed-precondition', json.message);
  }
  return json.data;
}

async function loadOwnOrder(request, orderId) {
  if (!request.auth) {
    throw new HttpsError('unauthenticated', 'Please sign in first.');
  }
  const snap = await db.doc(`orders/${orderId}`).get();
  if (!snap.exists || snap.data().customerId !== request.auth.uid) {
    throw new HttpsError('not-found', 'Order not found.');
  }
  return snap;
}

exports.startPayment = onCall(async (request) => {
  const snap = await loadOwnOrder(request, request.data?.orderId);
  const order = snap.data();
  if (order.paymentStatus === 'paid') {
    throw new HttpsError('failed-precondition', 'Already paid.');
  }
  const reference = `${snap.id}-${Date.now()}`;
  const data = await paystack('/transaction/initialize', {
    method: 'POST',
    body: JSON.stringify({
      email: request.auth.token.email || `${request.auth.uid}@trotro.test`,
      amount: Math.round(order.total * 100),
      reference,
      callback_url: CALLBACK_URL,
    }),
  });
  await snap.ref.update({ paymentRef: reference });
  return {
    authorizationUrl: data.authorization_url,
    reference,
    callbackUrl: CALLBACK_URL,
  };
});

exports.verifyPayment = onCall(async (request) => {
  const snap = await loadOwnOrder(request, request.data?.orderId);
  const order = snap.data();
  if (!order.paymentRef) {
    throw new HttpsError('failed-precondition', 'No payment started.');
  }
  // Ask the gateway, server to server. Never trust the redirect alone.
  const tx = await paystack(`/transaction/verify/${order.paymentRef}`);
  const expected = Math.round(order.total * 100);
  const paid = tx.status === 'success' && tx.amount === expected
    && tx.currency === 'GHS';
  await snap.ref.update({
    paymentStatus: paid ? 'paid' : 'failed',
    paidAt: paid ? FieldValue.serverTimestamp() : null,
  });
  return { status: paid ? 'paid' : 'failed', gateway: tx.status };
});

exports.refundOrder = onCall(async (request) => {
  const token = request.auth?.token || {};
  const snap = await db.doc(`orders/${request.data?.orderId}`).get();
  if (!snap.exists || token.role !== 'vendor'
      || token.vendorId !== snap.data().vendorId) {
    throw new HttpsError('permission-denied', 'Not your order.');
  }
  const order = snap.data();
  if (order.paymentStatus !== 'paid') {
    throw new HttpsError('failed-precondition', 'Order is not paid.');
  }
  const data = await paystack('/refund', {
    method: 'POST',
    body: JSON.stringify({ transaction: order.paymentRef }),
  });
  await snap.ref.update({
    paymentStatus: 'refund_pending',
    status: 'cancelled',
  });
  return { refundStatus: data.status };
});
