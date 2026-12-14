import 'package:flutter_test/flutter_test.dart';
import 'package:gym_app/core/database/app_database.dart';
import 'package:gym_app/features/history/presentation/history_screen.dart';
import 'package:gym_app/features/history/presentation/widgets/stat_tile.dart';
import 'package:gym_app/features/workouts/data/workout_models.dart';
import 'package:material_ui/material_ui.dart';

import '../../../helpers/fake_workout_repository.dart';
import '../../../helpers/pump_app.dart';

// "Today" is Monday 14 December 2026.
DateTime today() => DateTime(2026, 12, 14, 18);

WorkoutSummary summary(String id, DateTime day, {String? name}) {
  final start = DateTime.utc(day.year, day.month, day.day, 15);
  return WorkoutSummary(
    id: id,
    name: name,
    startedAt: start,
    endedAt: start.add(const Duration(minutes: 52)),
    exerciseCount: 2,
    setCount: 6,
    volumeKg: 2400,
  );
}

void main() {
  // Weeks trained: Nov 16, Nov 30 (Dec 1), Dec 7 (Dec 10), Dec 14.
  final history = [
    summary('dec14', DateTime(2026, 12, 14), name: 'Pierna'),
    summary('dec10', DateTime(2026, 12, 10), name: 'Pecho'),
    summary('dec1', DateTime(2026, 12, 1)),
    summary('nov20', DateTime(2026, 11, 20)),
  ];

  Future<FakeWorkoutRepository> pumpHistory(WidgetTester tester) async {
    tester.view.physicalSize = const Size(1080, 2400);
    tester.view.devicePixelRatio = 2.5;
    addTearDown(tester.view.reset);

    final pecho = history[1];
    final repo = FakeWorkoutRepository(
      history: history,
      details: {
        'dec10': WorkoutDetail(
          workout: Workout(
            id: 'dec10',
            createdAt: pecho.startedAt,
            updatedAt: pecho.startedAt,
            name: 'Pecho',
            startedAt: pecho.startedAt,
            endedAt: pecho.endedAt,
          ),
          exercises: const [],
        ),
      },
    );
    await pumpScreen(tester, HistoryScreen(clock: today), workouts: repo);
    return repo;
  }

  testWidgets('shows month count and weekly streak', (tester) async {
    await pumpHistory(tester);

    expect(find.text('Diciembre de 2026'), findsOneWidget);
    // (Look inside the stat tiles: "3" is also a day of the calendar.)
    expect(
      find.descendant(of: find.byType(StatTile), matching: find.text('3')),
      findsOneWidget,
    ); // workouts this month
    expect(find.text('3 semanas'), findsNWidgets(2)); // streak and best
  });

  testWidgets('lists the month and filters by tapped day', (tester) async {
    await pumpHistory(tester);
    expect(find.text('Pierna'), findsOneWidget);
    expect(find.text('Pecho'), findsOneWidget);
    expect(find.text('Entrenamiento'), findsOneWidget); // no name -> default

    await tester.tap(find.text('10'));
    await settle(tester);
    expect(find.text('Pecho'), findsOneWidget);
    expect(find.text('Pierna'), findsNothing);

    // Tapping again shows the whole month.
    await tester.tap(find.text('10'));
    await settle(tester);
    expect(find.text('Pierna'), findsOneWidget);
  });

  testWidgets('previous month shows its workouts; no future months', (
    tester,
  ) async {
    await pumpHistory(tester);
    final next = find.ancestor(
      of: find.byTooltip('Mes siguiente'),
      matching: find.byType(IconButton),
    );
    expect(tester.widget<IconButton>(next).onPressed, isNull);

    await tester.tap(find.byTooltip('Mes anterior'));
    await settle(tester);
    expect(find.text('Noviembre de 2026'), findsOneWidget);
    expect(find.text('Pierna'), findsNothing);
    expect(find.text('Entrenamiento'), findsOneWidget); // Nov 20
  });

  testWidgets('open a workout and delete it', (tester) async {
    final repo = await pumpHistory(tester);

    await tester.tap(find.text('Pecho'));
    await settle(tester);
    expect(find.textContaining('10 de diciembre'), findsOneWidget);

    await tester.tap(find.byIcon(Icons.more_vert));
    await settle(tester);
    await tester.tap(find.text('Borrar entrenamiento'));
    await settle(tester);
    await tester.tap(find.text('Borrar'));
    await settle(tester);

    expect(repo.discardedIds, ['dec10']);
    expect(find.text('Entrenamiento borrado'), findsOneWidget);
    expect(find.text('Pecho'), findsNothing); // gone from the list
  });

  testWidgets('empty history shows encouragement', (tester) async {
    tester.view.physicalSize = const Size(1080, 2400);
    tester.view.devicePixelRatio = 2.5;
    addTearDown(tester.view.reset);
    await pumpScreen(
      tester,
      HistoryScreen(clock: today),
      workouts: FakeWorkoutRepository(),
    );
    expect(
      find.textContaining('El primero es el más importante'),
      findsOneWidget,
    );
  });
}
