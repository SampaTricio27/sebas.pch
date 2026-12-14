import 'package:flutter_test/flutter_test.dart';
import 'package:gym_app/core/database/enums.dart';
import 'package:gym_app/features/food/data/food_catalog.dart';
import 'package:gym_app/features/food/data/food_repository.dart';
import 'package:gym_app/features/nutrition/presentation/nutrition_screen.dart';
import 'package:material_ui/material_ui.dart';

import '../../../helpers/fake_food_repository.dart';
import '../../../helpers/fake_profile_repository.dart';
import '../../../helpers/fake_workout_repository.dart';
import '../../../helpers/pump_app.dart';

void main() {
  final pabellon = foodCatalog.firstWhere((f) => f.name == 'Pabellón criollo');

  DiaryEntry entryOf(double servings, Meal meal) => DiaryEntry(
    id: 'e1',
    foodId: pabellon.id,
    foodName: pabellon.name,
    servingName: pabellon.servingName,
    servings: servings,
    meal: meal,
    eatenAt: DateTime.now().toUtc(),
    nutrients: pabellon.nutrientsFor(servings),
  );

  Future<FakeFoodRepository> pumpDiary(
    WidgetTester tester, {
    FakeFoodRepository? food,
    FakeProfileRepository? profile,
  }) async {
    tester.view.physicalSize = const Size(1080, 2400);
    tester.view.devicePixelRatio = 2.5;
    addTearDown(tester.view.reset);
    final repo = food ?? FakeFoodRepository();
    await pumpScreen(
      tester,
      const NutritionScreen(),
      workouts: FakeWorkoutRepository(),
      profile: profile,
      food: repo,
    );
    return repo;
  }

  testWidgets('empty day shows the target and an invitation', (tester) async {
    await pumpDiary(tester);
    expect(find.text('Hoy'), findsWidgets);
    expect(find.textContaining('de '), findsWidgets); // «0 de 2.xxx kcal»
    expect(find.textContaining('Te quedan'), findsOneWidget);
    expect(
      find.text('Todavía no has anotado comida este día.'),
      findsOneWidget,
    );
  });

  testWidgets('search without accents and log 1,5 servings', (tester) async {
    final repo = await pumpDiary(tester);

    await tester.tap(find.text('Agregar comida'));
    await settle(tester);
    await tester.enterText(find.byType(TextField), 'pabellon');
    await settle(tester);
    await tester.tap(find.text('Pabellón criollo'));
    await settle(tester);

    await tester.tap(find.byIcon(Icons.add).last);
    await settle(tester);
    expect(find.byKey(const Key('servings')), findsOneWidget);
    expect(find.text('1,5'), findsOneWidget);
    await tester.tap(find.text('Cena'));
    await settle(tester);
    await tester.tap(find.text('Guardar'));
    await settle(tester);

    final entry = repo.entries.single;
    expect(entry.servings, 1.5);
    expect(entry.meal, Meal.dinner);
    expect(find.text('Anotado: Pabellón criollo'), findsOneWidget);
    expect(find.text('1,5 × 1 plato'), findsOneWidget);
    expect(find.text('Cena · 1.275 kcal'), findsOneWidget);
  });

  testWidgets('tapping an entry lets you change it or delete it', (
    tester,
  ) async {
    final repo = await pumpDiary(
      tester,
      food: FakeFoodRepository(entries: [entryOf(1, Meal.lunch)]),
    );
    expect(find.text('Almuerzo · 850 kcal'), findsOneWidget);

    await tester.tap(find.text('Pabellón criollo'));
    await settle(tester);
    await tester.tap(find.byIcon(Icons.remove));
    await settle(tester);
    await tester.tap(find.text('Guardar'));
    await settle(tester);
    expect(repo.entries.single.servings, 0.5);
    expect(find.text('Almuerzo · 425 kcal'), findsOneWidget);

    await tester.tap(find.text('Pabellón criollo'));
    await settle(tester);
    await tester.tap(find.text('Borrar'));
    await settle(tester);
    expect(repo.entries, isEmpty);
    expect(find.text('Comida borrada'), findsOneWidget);
  });

  testWidgets('create a custom food and log it', (tester) async {
    final repo = await pumpDiary(tester);

    await tester.tap(find.text('Agregar comida'));
    await settle(tester);
    await tester.enterText(find.byType(TextField), 'Empanada de la señora');
    await settle(tester);
    await tester.tap(find.text('Crear «Empanada de la señora»'));
    await settle(tester);

    final fields = find.byType(TextFormField);
    await tester.enterText(fields.at(1), '1 empanada');
    await tester.enterText(fields.at(3), '300');
    await tester.tap(find.text('Guardar'));
    await settle(tester);
    // The amount sheet opens right away.
    await tester.tap(find.text('Guardar').last);
    await settle(tester);

    expect(repo.customFoods.single.name, 'Empanada de la señora');
    expect(repo.entries.single.nutrients.kcal, 300);
    expect(find.text('1 × 1 empanada'), findsOneWidget);
  });

  testWidgets('custom food needs calories', (tester) async {
    await pumpDiary(tester);
    await tester.tap(find.text('Agregar comida'));
    await settle(tester);
    await tester.tap(find.text('Crear comida'));
    await settle(tester);
    await tester.tap(find.text('Guardar'));
    await settle(tester);
    expect(find.text('Este campo es obligatorio'), findsNWidgets(3));
  });

  testWidgets('moves to yesterday and back', (tester) async {
    await pumpDiary(
      tester,
      food: FakeFoodRepository(entries: [entryOf(1, Meal.lunch)]),
    );
    IconButton next() => tester.widget<IconButton>(
      find.ancestor(
        of: find.byTooltip('Día siguiente'),
        matching: find.byType(IconButton),
      ),
    );
    expect(next().onPressed, isNull);

    await tester.tap(find.byTooltip('Día anterior'));
    await settle(tester);
    expect(find.text('Ayer'), findsOneWidget);
    expect(find.text('Pabellón criollo'), findsNothing);

    await tester.tap(find.byTooltip('Día siguiente'));
    await settle(tester);
    expect(find.text('Pabellón criollo'), findsOneWidget);
  });

  testWidgets('without a plan it shows only what was eaten', (tester) async {
    await pumpDiary(
      tester,
      profile: FakeProfileRepository(),
      food: FakeFoodRepository(entries: [entryOf(1, Meal.lunch)]),
    );
    expect(find.text('Comido: 850 kcal'), findsOneWidget);
    expect(find.textContaining('Crea tu plan en «Mi plan»'), findsOneWidget);
  });
}
