// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Spanish Castilian (`es`).
class AppLocalizationsEs extends AppLocalizations {
  AppLocalizationsEs([String locale = 'es']) : super(locale);

  @override
  String get appTitle => 'Gym App';

  @override
  String get cancel => 'Cancelar';

  @override
  String get genericError => 'Algo salió mal. Intenta de nuevo.';

  @override
  String get startWorkout => 'Empezar entrenamiento';

  @override
  String get continueWorkout => 'Continuar entrenamiento';

  @override
  String workoutInProgressSince(String time) {
    return 'En curso desde las $time';
  }

  @override
  String get homeNoWorkoutHint =>
      '¿Listo para entrenar? Todo se guarda en tu teléfono, aunque no tengas internet.';

  @override
  String get activeWorkoutTitle => 'Entrenamiento';

  @override
  String get finishWorkout => 'Terminar';

  @override
  String get finishWorkoutConfirmTitle => '¿Terminar entrenamiento?';

  @override
  String get finishWorkoutConfirmBody => 'Se guardará en tu historial.';

  @override
  String get workoutSaved => '¡Entrenamiento guardado!';

  @override
  String get discardWorkout => 'Descartar entrenamiento';

  @override
  String get discardWorkoutConfirmTitle => '¿Descartar entrenamiento?';

  @override
  String get discardWorkoutConfirmBody =>
      'Se borrarán todos los ejercicios y series de este entrenamiento.';

  @override
  String get discard => 'Descartar';

  @override
  String get workoutDiscarded => 'Entrenamiento descartado';

  @override
  String get noExercisesYet => 'Todavía no has agregado ejercicios.';

  @override
  String setsCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count series',
      one: '1 serie',
      zero: 'Sin series',
    );
    return '$_temp0';
  }
}
