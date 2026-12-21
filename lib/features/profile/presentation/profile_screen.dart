import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../app/flavor.dart';
import '../../../app/locale.dart';
import '../../../app/theme.dart';
import '../../auth/presentation/auth_controller.dart';
import '../../notifications/notification_service.dart';
import '../../../l10n/app_localizations.dart';

class ProfileScreen extends ConsumerWidget {
  const ProfileScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final user = ref.watch(authStateProvider).value;
    final repo = ref.read(authRepositoryProvider);
    return Scaffold(
      appBar: AppBar(title: Text(AppLocalizations.of(context).profileTitle)),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          ListTile(
            leading: const Icon(Icons.person),
            title: Text(user?.email ?? user?.phone ?? 'Unknown'),
            subtitle: Text('Role: ${user?.role}'),
          ),
          if (user?.role == 'vendor')
            FilledButton(
              onPressed: () => context.push('/vendor'),
              child: const Text('Vendor dashboard'),
            ),
          if (user?.role == 'rider')
            FilledButton(
              onPressed: () => context.push('/rider'),
              child: const Text('Rider screen'),
            ),
          if (isDevBuild)
            OutlinedButton(
              onPressed: () => context.push('/sms-test'),
              child: const Text('SMS test (dev)'),
            ),
          if (isDevBuild)
            OutlinedButton(
              onPressed: () => ref
                  .read(notificationServiceProvider)
                  .showPromo('Free kelewele with every jollof today!'),
              child: const Text('Send test promotion (dev)'),
            ),
          TextButton(
            onPressed: repo.reloadUser,
            child: const Text('Refresh my role'),
          ),
          FilledButton.tonal(
            onPressed: repo.signOut,
            child: Text(AppLocalizations.of(context).signOut),
          ),
          const SizedBox(height: 16),
          SegmentedButton<ThemeMode>(
            segments: const [
              ButtonSegment(value: ThemeMode.system, label: Text('System')),
              ButtonSegment(value: ThemeMode.light, label: Text('Light')),
              ButtonSegment(value: ThemeMode.dark, label: Text('Dark')),
            ],
            selected: {ref.watch(themeModeProvider)},
            onSelectionChanged: (s) =>
                ref.read(themeModeProvider.notifier).set(s.first),
          ),
          ListTile(
            leading: const Icon(Icons.language),
            title: Text(AppLocalizations.of(context).language),
            trailing: DropdownButton<String>(
              value: ref.watch(localeProvider)?.languageCode ?? 'system',
              items: const [
                DropdownMenuItem(value: 'system', child: Text('Phone')),
                DropdownMenuItem(value: 'en', child: Text('English')),
                DropdownMenuItem(value: 'tw', child: Text('Twi')),
              ],
              onChanged: (v) => ref
                  .read(localeProvider.notifier)
                  .set(v == null || v == 'system' ? null : Locale(v)),
            ),
          ),
        ],
      ),
    );
  }
}
