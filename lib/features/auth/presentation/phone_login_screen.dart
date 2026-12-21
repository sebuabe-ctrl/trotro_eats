import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../data/auth_error_text.dart';
import 'auth_controller.dart';

class PhoneLoginScreen extends ConsumerStatefulWidget {
  const PhoneLoginScreen({super.key});

  @override
  ConsumerState<PhoneLoginScreen> createState() => _PhoneState();
}

class _PhoneState extends ConsumerState<PhoneLoginScreen> {
  final _phone = TextEditingController(text: '+233');
  final _code = TextEditingController();
  String? _verificationId;
  String? _error;
  bool _busy = false;

  @override
  void dispose() {
    _phone.dispose();
    _code.dispose();
    super.dispose();
  }

  Future<void> _go(Future<void> Function() work) async {
    setState(() {
      _busy = true;
      _error = null;
    });
    try {
      await work();
    } catch (e) {
      setState(() => _error = authErrorText(e));
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final repo = ref.read(authRepositoryProvider);
    final codeSent = _verificationId != null;
    return Scaffold(
      appBar: AppBar(
        title: const Text('Phone sign-in'),
        leading: BackButton(onPressed: () => context.go('/login')),
      ),
      body: ListView(
        padding: const EdgeInsets.all(24),
        children: [
          TextField(
            controller: _phone,
            enabled: !codeSent,
            keyboardType: TextInputType.phone,
            decoration: const InputDecoration(labelText: 'Phone number'),
          ),
          if (codeSent)
            TextField(
              controller: _code,
              keyboardType: TextInputType.number,
              decoration: const InputDecoration(labelText: '6-digit code'),
            ),
          const SizedBox(height: 12),
          if (_error != null)
            Text(
              _error!,
              style: TextStyle(color: Theme.of(context).colorScheme.error),
            ),
          const SizedBox(height: 12),
          FilledButton(
            onPressed: _busy
                ? null
                : () => _go(() async {
                      if (!codeSent) {
                        final id = await repo.sendPhoneCode(_phone.text);
                        setState(() => _verificationId = id);
                      } else {
                        await repo.confirmPhoneCode(
                          _verificationId!,
                          _code.text.trim(),
                        );
                      }
                    }),
            child: Text(codeSent ? 'Confirm code' : 'Send code'),
          ),
        ],
      ),
    );
  }
}
