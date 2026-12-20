import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/database/enums.dart';
import '../data/settings_repository.dart';

final _weightUnitStreamProvider = StreamProvider<WeightUnit>(
  (ref) => ref.watch(settingsRepositoryProvider).watchWeightUnit(),
);

/// Unit for gym weights. kg while it loads, so screens never wait for it.
final weightUnitProvider = Provider<WeightUnit>(
  (ref) => ref.watch(_weightUnitStreamProvider).value ?? WeightUnit.kg,
);
