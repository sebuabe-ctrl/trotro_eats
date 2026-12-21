import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../data/sms_api.dart';

class SmsTestScreen extends ConsumerStatefulWidget {
  const SmsTestScreen({super.key});

  @override
  ConsumerState<SmsTestScreen> createState() => _SmsTestScreenState();
}

class _SmsTestScreenState extends ConsumerState<SmsTestScreen> {
  final _phone = TextEditingController(text: '0241234567');
  final _text = TextEditingController(text: 'Your order is on the way.');
  bool _busy = false;
  String _result = '';

  @override
  void dispose() {
    _phone.dispose();
    _text.dispose();
    super.dispose();
  }

  Future<void> _send() async {
    setState(() {
      _busy = true;
      _result = 'Sending...';
    });
    try {
      final id = await ref.read(smsApiProvider).send(_phone.text, _text.text);
      setState(() => _result = 'Sent. Message ID: $id');
    } on SmsException catch (e) {
      setState(() => _result = e.message);
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('SMS test')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          TextField(
            controller: _phone,
            decoration: const InputDecoration(labelText: 'Phone'),
          ),
          TextField(
            controller: _text,
            maxLength: 160,
            decoration: const InputDecoration(labelText: 'Message'),
          ),
          FilledButton(
            onPressed: _busy ? null : _send,
            child: const Text('Send SMS'),
          ),
          const SizedBox(height: 16),
          Text(_result),
        ],
      ),
    );
  }
}
