import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/network/connectivity.dart';
import '../../../core/result.dart';
import '../../cart/presentation/cart_controller.dart';
import '../data/order_outbox.dart';
import '../../payments/biometric_gate.dart';
import '../../payments/data/payment_repository.dart';
import '../../sms/data/sms_api.dart';
import 'checkout_controller.dart';

class CheckoutScreen extends ConsumerStatefulWidget {
  const CheckoutScreen({super.key});

  @override
  ConsumerState<CheckoutScreen> createState() => _CheckoutScreenState();
}

class _CheckoutScreenState extends ConsumerState<CheckoutScreen> {
  final _place = TextEditingController(text: 'Hostel B, Room 12');
  final _phone = TextEditingController();

  @override
  void dispose() {
    _place.dispose();
    _phone.dispose();
    super.dispose();
  }

  bool _paying = false;
  bool _paid = false;
  String? _payMessage;
  String? _queuedMessage;

  Future<void> _placeOrQueue() async {
    final online = ref.read(onlineProvider).value ?? true;
    if (online) {
      await ref.read(checkoutProvider.notifier).placeOrder(_place.text);
      return;
    }
    final items = ref.read(cartProvider);
    await ref.read(orderOutboxProvider).queue(items, _place.text);
    ref.read(cartProvider.notifier).clear();
    setState(() {
      _queuedMessage = 'You are offline. Your order is saved and will be '
          'sent when you are back online. Pay for it from My orders.';
    });
  }

  Future<void> _pay(String orderId) async {
    final payments = ref.read(paymentRepositoryProvider);
    final allowed = await BiometricGate().confirm(
      'Confirm payment for your TroTro Eats order',
    );
    if (!allowed) {
      setState(() => _payMessage = 'Fingerprint not confirmed.');
      return;
    }
    setState(() {
      _paying = true;
      _payMessage = null;
    });
    try {
      final start = await payments.start(orderId);
      if (!mounted) return;
      final reached = await context.push<bool>(
        '/pay',
        extra: (start.authorizationUrl, start.callbackUrl),
      );
      if (reached != true) {
        setState(() => _payMessage = 'Payment cancelled.');
        return;
      }
      final ok = await payments.verify(orderId);
      if (ok && _phone.text.isNotEmpty) {
        try {
          await ref.read(smsApiProvider).send(
                _phone.text,
                'TroTro Eats: order $orderId is paid. '
                'We will text you when it is on the way.',
              );
        } on SmsException catch (e) {
          // The order is paid; a failed SMS must not undo that.
          debugPrint('SMS failed: $e');
        }
      }
      setState(() {
        _paid = ok;
        _payMessage = ok
            ? 'Payment confirmed. Thank you!'
            : 'Payment failed. You can try again.';
      });
    } on AppException catch (e) {
      setState(() => _payMessage = e.message);
    } finally {
      if (mounted) setState(() => _paying = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final checkout = ref.watch(checkoutProvider);
    final total = ref.watch(cartTotalProvider);
    final busy = checkout.isLoading;

    return Scaffold(
      appBar: AppBar(title: const Text('Checkout')),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            TextField(
              controller: _place,
              decoration: const InputDecoration(
                labelText: 'Deliver to',
                border: OutlineInputBorder(),
              ),
            ),
            TextField(
              controller: _phone,
              keyboardType: TextInputType.phone,
              decoration: const InputDecoration(
                labelText: 'Phone for SMS updates',
              ),
            ),
            const Text('A delivery fee is added when your order is placed.'),
            const SizedBox(height: 16),
            if (checkout.hasError)
              Text(
                '${checkout.error}',
                style: TextStyle(color: Theme.of(context).colorScheme.error),
              ),
            if (_queuedMessage != null) Text(_queuedMessage!),
            if (checkout.value != null && !checkout.hasError && !_paid)
              FilledButton.icon(
                icon: const Icon(Icons.payments),
                onPressed: _paying ? null : () => _pay(checkout.value!),
                label: Text(_paying ? 'Please wait...' : 'Pay now'),
              ),
            if (_payMessage != null) Text(_payMessage!),
            if (_paid)
              OutlinedButton(
                onPressed: () => context.go('/orders/${checkout.value}'),
                child: const Text('Track order'),
              ),
            const Spacer(),
            FilledButton(
              onPressed: busy || total == 0 ? null : _placeOrQueue,
              child: busy
                  ? const SizedBox(
                      height: 20,
                      width: 20,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    )
                  : Text('Place order GHS ${total.toStringAsFixed(2)}'),
            ),
          ],
        ),
      ),
    );
  }
}
