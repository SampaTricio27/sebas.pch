import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import 'app.dart';

void main() {
  // ProviderScope stores the state of every Riverpod provider.
  runApp(const ProviderScope(child: GymApp()));
}
