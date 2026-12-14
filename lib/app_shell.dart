import 'package:material_ui/material_ui.dart';

import 'features/history/presentation/history_screen.dart';
import 'features/home/presentation/home_screen.dart';
import 'l10n/app_localizations.dart';

/// The main screen with the bottom navigation bar.
class AppShell extends StatefulWidget {
  const AppShell({super.key});

  @override
  State<AppShell> createState() => _AppShellState();
}

class _AppShellState extends State<AppShell> {
  var _index = 0;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Scaffold(
      // IndexedStack keeps every tab alive, so switching tabs is instant
      // and each tab remembers its scroll position.
      body: IndexedStack(
        index: _index,
        children: const [HomeScreen(), HistoryScreen()],
      ),
      bottomNavigationBar: NavigationBar(
        selectedIndex: _index,
        onDestinationSelected: (index) => setState(() => _index = index),
        destinations: [
          NavigationDestination(
            icon: const Icon(Icons.home_outlined),
            selectedIcon: const Icon(Icons.home),
            label: l10n.navHome,
          ),
          NavigationDestination(
            icon: const Icon(Icons.calendar_month_outlined),
            selectedIcon: const Icon(Icons.calendar_month),
            label: l10n.navHistory,
          ),
        ],
      ),
    );
  }
}
