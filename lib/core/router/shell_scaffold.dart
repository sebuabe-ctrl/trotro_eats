import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../l10n/app_localizations.dart';

class ShellScaffold extends StatelessWidget {
  const ShellScaffold({super.key, required this.shell});

  final StatefulNavigationShell shell;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final t = AppLocalizations.of(context);
        final wide = constraints.maxWidth >= 600;
        void go(int i) =>
            shell.goBranch(i, initialLocation: i == shell.currentIndex);
        if (!wide) {
          return Scaffold(
            body: shell,
            bottomNavigationBar: NavigationBar(
              selectedIndex: shell.currentIndex,
              onDestinationSelected: go,
              destinations: [
                NavigationDestination(
                  icon: const Icon(Icons.restaurant_menu),
                  label: t.menuTitle,
                ),
                NavigationDestination(
                  icon: const Icon(Icons.receipt_long),
                  label: t.ordersTitle,
                ),
                NavigationDestination(
                  icon: const Icon(Icons.person),
                  label: t.profileTitle,
                ),
              ],
            ),
          );
        }
        return Scaffold(
          body: Row(
            children: [
              NavigationRail(
                selectedIndex: shell.currentIndex,
                onDestinationSelected: go,
                labelType: NavigationRailLabelType.all,
                destinations: [
                  NavigationRailDestination(
                    icon: const Icon(Icons.restaurant_menu),
                    label: Text(t.menuTitle),
                  ),
                  NavigationRailDestination(
                    icon: const Icon(Icons.receipt_long),
                    label: Text(t.ordersTitle),
                  ),
                  NavigationRailDestination(
                    icon: const Icon(Icons.person),
                    label: Text(t.profileTitle),
                  ),
                ],
              ),
              const VerticalDivider(width: 1),
              Expanded(child: shell),
            ],
          ),
        );
      },
    );
  }
}
