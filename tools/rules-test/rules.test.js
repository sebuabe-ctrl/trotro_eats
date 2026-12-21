const path = require('node:path');
const fs = require('node:fs');
const { test, before, after, beforeEach } = require('node:test');
const {
  initializeTestEnvironment,
  assertSucceeds,
  assertFails,
} = require('@firebase/rules-unit-testing');

let env;

before(async () => {
  const rulesPath = path.join(__dirname, '..', '..', 'firestore.rules');
  env = await initializeTestEnvironment({
    projectId: 'demo-trotro-eats',
    firestore: {
      rules: fs.readFileSync(rulesPath, 'utf8'),
      host: '127.0.0.1',
      port: 8080,
    },
  });
});

beforeEach(() => env.clearFirestore());
after(() => env.cleanup());

const kofi = () =>
  env.authenticatedContext('kofi', { role: 'customer' }).firestore();
const ama = () =>
  env.authenticatedContext('ama', { role: 'vendor', vendorId: 'v1' })
    .firestore();
const stranger = () => env.unauthenticatedContext().firestore();

const order = {
  customerId: 'kofi',
  vendorId: 'v1',
  total: 35,
  status: 'placed',
};

test('customers cannot create orders directly', async () => {
  await assertFails(kofi().collection('orders').add(order));
});

test('customer cannot place an order for someone else', async () => {
  const fake = { ...order, customerId: 'esi' };
  await assertFails(kofi().collection('orders').add(fake));
});

test('order must start as placed', async () => {
  const early = { ...order, status: 'delivered' };
  await assertFails(kofi().collection('orders').add(early));
});

test('signed-out user cannot read vendors', async () => {
  await assertFails(stranger().collection('vendors').doc('v1').get());
});

test('vendor can edit own meals but not another vendor', async () => {
  const mine = ama().doc('vendors/v1/meals/m1');
  const theirs = ama().doc('vendors/v2/meals/m3');
  await assertSucceeds(mine.set({ name: 'Waakye', price: 30 }));
  await assertFails(theirs.set({ name: 'Banku', price: 55 }));
});

test('vendor can update an order for their shop', async () => {
  await env.withSecurityRulesDisabled(async (ctx) => {
    await ctx.firestore().doc('orders/o1').set(order);
  });
  const ref = ama().doc('orders/o1');
  await assertSucceeds(ref.update({ status: 'preparing' }));
});

test('nobody can delete an order', async () => {
  await env.withSecurityRulesDisabled(async (ctx) => {
    await ctx.firestore().doc('orders/o1').set(order);
  });
  await assertFails(kofi().doc('orders/o1').delete());
});
