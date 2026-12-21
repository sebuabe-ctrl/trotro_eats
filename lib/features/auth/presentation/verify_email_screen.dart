import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'auth_controller.dart';

class VerifyEmailScreen extends ConsumerWidget {
  const VerifyEmailScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final repo = ref.read(authRepositoryProvider);
    final email = ref.watch(authStateProvider).value?.email ?? '';
    return Scaffold(
      appBar: AppBar(title: const Text('Verify your email')),
      body: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text('We sent a link to $email. Open it, then tap the '
                'button below.'),
            const SizedBox(height: 16),
            FilledButton(
              onPressed: repo.reloadUser,
              child: const Text('I have verified my email'),
            ),
            TextButton(
              onPressed: repo.sendEmailVerification,
              child: const Text('Send the link again'),
            ),
            TextButton(
              onPressed: repo.signOut,
              child: const Text('Use a different account'),
            ),
          ],
        ),
      ),
    );
  }
}
