import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../data/food_catalog.dart';
import '../data/food_repository.dart';
import '../domain/food_item.dart';

final customFoodsProvider = StreamProvider<List<FoodItem>>(
  (ref) => ref.watch(foodRepositoryProvider).watchCustomFoods(),
);

/// Everything the user can pick: their own foods first, then the catalog.
final allFoodsProvider = Provider<AsyncValue<List<FoodItem>>>(
  (ref) => ref
      .watch(customFoodsProvider)
      .whenData((custom) => [...custom, ...foodCatalog]),
);

/// Diary of one local day. The key is the day at midnight (`dateOnly`).
final diaryProvider = StreamProvider.family<List<DiaryEntry>, DateTime>(
  (ref, day) => ref.watch(foodRepositoryProvider).watchDay(day),
);
