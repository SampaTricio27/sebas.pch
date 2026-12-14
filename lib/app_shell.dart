import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import 'features/history/presentation/history_providers.dart';
import 'features/history/presentation/history_screen.dart';
import 'features/home/presentation/home_screen.dart';
import 'features/nutrition/presentation/nutrition_providers.dart';
import 'features/nutrition/presentation/nutrition_screen.dart';
import 'features/nutrition/presentation/profile_questionnaire_screen.dart';
import 'features/routines/presentation/routine_screen.dart';
import 'features/workouts/presentation/workout_providers.dart';
import 'l10n/app_localizations.dart';

/// The main screen with the bottom navigation bar.
///
/// A brand-new user (no profile, no workouts at all) first sees the welcome
/// questionnaire. "Ahora no" hides it for this session.
class AppShell extends ConsumerStatefulWidget {
  const AppShell({super.key});

  @override
  ConsumerState<AppShell> createState() => _AppShellState();
}

class _AppShellState extends ConsumerState<AppShell> {
  var _index = 0;
  var _skippedWelcome = false;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final profile = ref.watch(profileProvider);
    final history = ref.watch(historyProvider);
    final active = ref.watch(activeWorkoutProvider);

    // Only decide once both are loaded, so the welcome never "flashes".
    final isNewUser =
        profile.hasValue &&
        profile.value == null &&
        history.hasValue &&
        history.value!.isEmpty &&
        active.hasValue &&
        active.value == null;
    if (isNewUser && !_skippedWelcome) {
      return ProfileQuestionnaireScreen(
        onSkip: () => setState(() => _skippedWelcome = true),
      );
    }

    return Scaffold(
      // IndexedStack keeps every tab alive, so switching tabs is instant
      // and each tab remembers its scroll position.
      body: IndexedStack(
        index: _index,
        children: const [
          HomeScreen(),
          RoutineScreen(),
          HistoryScreen(),
          NutritionScreen(),
        ],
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
            icon: const Icon(Icons.fitness_center_outlined),
            selectedIcon: const Icon(Icons.fitness_center),
            label: l10n.navRoutine,
          ),
          NavigationDestination(
            icon: const Icon(Icons.calendar_month_outlined),
            selectedIcon: const Icon(Icons.calendar_month),
            label: l10n.navHistory,
          ),
          NavigationDestination(
            icon: const Icon(Icons.restaurant_outlined),
            selectedIcon: const Icon(Icons.restaurant),
            label: l10n.navNutrition,
          ),
        ],
      ),
    );
  }
}
