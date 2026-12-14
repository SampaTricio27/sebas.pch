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

  @override
  String get save => 'Guardar';

  @override
  String get delete => 'Borrar';

  @override
  String get addExercise => 'Agregar ejercicio';

  @override
  String get searchExercises => 'Buscar ejercicio';

  @override
  String get noExercisesFound => 'No hay ejercicios con ese nombre.';

  @override
  String createExerciseNamed(String name) {
    return 'Crear «$name»';
  }

  @override
  String get newExerciseTitle => 'Nuevo ejercicio';

  @override
  String get exerciseNameLabel => 'Nombre';

  @override
  String get exerciseNameRequired => 'Escribe un nombre';

  @override
  String get muscleGroupLabel => 'Músculo';

  @override
  String get equipmentLabel => 'Equipo';

  @override
  String get removeExercise => 'Quitar ejercicio';

  @override
  String get addSet => 'Agregar serie';

  @override
  String get setColumn => 'Serie';

  @override
  String get kgColumn => 'Kg';

  @override
  String get repsColumn => 'Reps';

  @override
  String get newSetTitle => 'Nueva serie';

  @override
  String editSetTitle(int number) {
    return 'Serie $number';
  }

  @override
  String get weightKgLabel => 'Peso (kg)';

  @override
  String get repsLabel => 'Repeticiones';

  @override
  String get bodyweightHint => '0 kg = peso corporal';

  @override
  String get warmupLabel => 'Serie de calentamiento';

  @override
  String get warmupShort => 'C';

  @override
  String get setDeleted => 'Serie borrada';

  @override
  String get invalidNumber => 'Número no válido';

  @override
  String get muscleChest => 'Pecho';

  @override
  String get muscleBack => 'Espalda';

  @override
  String get muscleShoulders => 'Hombros';

  @override
  String get muscleBiceps => 'Bíceps';

  @override
  String get muscleTriceps => 'Tríceps';

  @override
  String get muscleForearms => 'Antebrazos';

  @override
  String get muscleQuadriceps => 'Cuádriceps';

  @override
  String get muscleHamstrings => 'Isquiotibiales';

  @override
  String get muscleGlutes => 'Glúteos';

  @override
  String get muscleCalves => 'Pantorrillas';

  @override
  String get muscleAbs => 'Abdomen';

  @override
  String get muscleFullBody => 'Cuerpo completo';

  @override
  String get muscleCardio => 'Cardio';

  @override
  String get equipmentBarbell => 'Barra';

  @override
  String get equipmentDumbbell => 'Mancuernas';

  @override
  String get equipmentMachine => 'Máquina';

  @override
  String get equipmentCable => 'Polea';

  @override
  String get equipmentKettlebell => 'Kettlebell';

  @override
  String get equipmentBand => 'Banda elástica';

  @override
  String get equipmentBodyweight => 'Peso corporal';

  @override
  String get equipmentOther => 'Otro';

  @override
  String get navHome => 'Inicio';

  @override
  String get navHistory => 'Historial';

  @override
  String get statThisMonth => 'Este mes';

  @override
  String get statStreak => 'Racha';

  @override
  String get statBestStreak => 'Mejor racha';

  @override
  String get streakHint => 'Semanas seguidas con al menos un entrenamiento.';

  @override
  String weeksCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count semanas',
      one: '1 semana',
    );
    return '$_temp0';
  }

  @override
  String workoutsCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count entrenamientos',
      one: '1 entrenamiento',
      zero: '0 entrenamientos',
    );
    return '$_temp0';
  }

  @override
  String exercisesCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count ejercicios',
      one: '1 ejercicio',
    );
    return '$_temp0';
  }

  @override
  String get historyEmpty =>
      'Aún no has terminado ningún entrenamiento. ¡El primero es el más importante!';

  @override
  String get noWorkoutsThisMonth => 'No hay entrenamientos este mes.';

  @override
  String get noWorkoutsThisDay => 'No entrenaste este día.';

  @override
  String get workoutDefaultName => 'Entrenamiento';

  @override
  String volumeKg(String volume) {
    return '$volume kg';
  }

  @override
  String get previousMonth => 'Mes anterior';

  @override
  String get nextMonth => 'Mes siguiente';

  @override
  String get deleteWorkout => 'Borrar entrenamiento';

  @override
  String get deleteWorkoutConfirmTitle => '¿Borrar entrenamiento?';

  @override
  String get deleteWorkoutConfirmBody => 'Se borrará de tu historial.';

  @override
  String get workoutDeleted => 'Entrenamiento borrado';

  @override
  String get durationLabel => 'Duración';

  @override
  String get volumeLabel => 'Volumen';

  @override
  String get setsLabel => 'Series';
}
