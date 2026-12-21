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
  String get genericError => 'Algo salió mal. Respira e intenta de nuevo.';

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
  String get repsColumn => 'Reps';

  @override
  String get newSetTitle => 'Nueva serie';

  @override
  String editSetTitle(int number) {
    return 'Serie $number';
  }

  @override
  String get repsLabel => 'Repeticiones';

  @override
  String get bodyweightHint => '0 = peso corporal';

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

  @override
  String get navNutrition => 'Nutrición';

  @override
  String get next => 'Siguiente';

  @override
  String get back => 'Atrás';

  @override
  String get notNow => 'Ahora no';

  @override
  String get edit => 'Editar';

  @override
  String get goalCut => 'Definición';

  @override
  String get goalCutDescription => 'Perder grasa sin perder músculo.';

  @override
  String get goalBulk => 'Volumen';

  @override
  String get goalBulkDescription => 'Ganar músculo y fuerza.';

  @override
  String get goalRecomp => 'Recomposición';

  @override
  String get goalRecompDescription =>
      '¿Eres «gordiflaco»? Perder grasa y ganar músculo a la vez. Ideal si estás empezando.';

  @override
  String get goalMaintain => 'Mantenimiento';

  @override
  String get goalMaintainDescription =>
      'Mantener tu peso y mejorar tu forma física.';

  @override
  String get sexMale => 'Hombre';

  @override
  String get sexFemale => 'Mujer';

  @override
  String get experienceBeginner => 'Principiante';

  @override
  String get experienceIntermediate => 'Intermedio';

  @override
  String get experienceAdvanced => 'Avanzado';

  @override
  String get dailySitting => 'Paso el día sentado';

  @override
  String get dailySittingDescription => 'Oficina, estudio, manejar.';

  @override
  String get dailyOnFeet => 'Paso el día de pie o caminando';

  @override
  String get dailyOnFeetDescription => 'Comercio, docencia, caminar mucho.';

  @override
  String get dailyPhysicalJob => 'Tengo un trabajo físico';

  @override
  String get dailyPhysicalJobDescription => 'Construcción, carga, campo.';

  @override
  String get locationGym => 'Gimnasio';

  @override
  String get locationHome => 'Casa';

  @override
  String get onboardingWelcome =>
      '¡Bienvenido! Responde 3 preguntas y te armamos tu plan. Todo se queda en tu teléfono.';

  @override
  String get questionGoal => '¿Cuál es tu objetivo?';

  @override
  String get questionAboutYou => 'Sobre ti';

  @override
  String get questionActivity => 'Tu actividad';

  @override
  String get sexLabel => 'Sexo';

  @override
  String get ageLabel => 'Edad';

  @override
  String get heightCmLabel => 'Estatura (cm)';

  @override
  String get weightLabel => 'Peso (kg)';

  @override
  String get trainingDaysLabel => '¿Cuántos días a la semana vas a entrenar?';

  @override
  String get trainingLocationLabel => '¿Dónde entrenas?';

  @override
  String get experienceLabel => 'Tu experiencia';

  @override
  String get seeMyPlan => 'Ver mi plan';

  @override
  String numberBetween(int min, int max) {
    return 'Debe estar entre $min y $max';
  }

  @override
  String get createPlanTitle => 'Crea tu plan';

  @override
  String get createPlanBody =>
      'Calcula cuántas calorías y cuánta proteína necesitas según tu objetivo.';

  @override
  String caloriesPerDay(String calories) {
    return '$calories kcal al día';
  }

  @override
  String maintenanceCalories(String calories) {
    return 'Tu mantenimiento: $calories kcal';
  }

  @override
  String weeklyChange(String change) {
    return 'Cambio esperado: $change kg por semana';
  }

  @override
  String get protein => 'Proteína';

  @override
  String get carbs => 'Carbohidratos';

  @override
  String get fat => 'Grasa';

  @override
  String gramsValue(int grams) {
    return '$grams g';
  }

  @override
  String get minorNote =>
      'Eres menor de edad: no te recomendamos comer por debajo de tu mantenimiento. Enfócate en entrenar bien y comer variado, y consulta a un médico o nutricionista.';

  @override
  String get minimumNote =>
      'Tu meta se subió al mínimo recomendado. No comas menos sin supervisión de un profesional.';

  @override
  String get missingWeight => 'Registra tu peso para calcular tu plan.';

  @override
  String get yourWeight => 'Tu peso';

  @override
  String get logWeight => 'Registrar peso';

  @override
  String get weightLogged => 'Peso guardado';

  @override
  String get tipsTitle => 'Consejos';

  @override
  String get tipCut1 =>
      'Come proteína en cada comida: pollo, huevos, atún, queso blanco o caraotas.';

  @override
  String get tipCut2 =>
      'Llena medio plato con vegetales: quitan el hambre con pocas calorías.';

  @override
  String get tipCut3 =>
      'Cuidado con lo frito: una empanada frita tiene mucho más aceite que una arepa asada.';

  @override
  String get tipCut4 =>
      'Baja entre 0,5 y 1 % de tu peso por semana. Más rápido suele costarte músculo.';

  @override
  String get tipBulk1 =>
      'Come un poco más de lo que gastas, no «todo lo que puedas»: así ganas músculo y no tanta grasa.';

  @override
  String get tipBulk2 =>
      'Suma calorías fáciles: arepa con queso y aguacate, plátano, avena, mantequilla de maní.';

  @override
  String get tipBulk3 => 'Reparte la proteína en 3 o 4 comidas al día.';

  @override
  String get tipBulk4 =>
      'Si no subes de peso en 2 semanas, agrega unas 200 kcal al día.';

  @override
  String get tipRecomp1 =>
      'Si estás empezando, puedes perder grasa y ganar músculo a la vez. ¡Aprovéchalo!';

  @override
  String get tipRecomp2 =>
      'La prioridad es entrenar fuerte y llegar a tu proteína todos los días.';

  @override
  String get tipRecomp3 =>
      'No te guíes solo por la balanza: mide tu cintura y tómate fotos cada mes.';

  @override
  String get tipRecomp4 =>
      'Duerme de 7 a 9 horas: ahí es donde se construye el músculo.';

  @override
  String get tipMaintain1 =>
      'Come parecido a lo que gastas y pésate una vez por semana.';

  @override
  String get tipMaintain2 =>
      'Si tu peso sube o baja más de 1 kg en un mes, ajusta un poco tus porciones.';

  @override
  String get tipGeneral1 =>
      'Toma agua durante el día, sobre todo si entrenas con calor.';

  @override
  String get tipGeneral2 =>
      'Esto es una guía, no un consejo médico. Si tienes una condición de salud, consulta a un profesional.';

  @override
  String get navRoutine => 'Rutina';

  @override
  String get dayKindFullBody => 'Cuerpo completo';

  @override
  String get dayKindUpper => 'Tren superior';

  @override
  String get dayKindLower => 'Tren inferior';

  @override
  String get dayKindPush => 'Empuje';

  @override
  String get dayKindPull => 'Tirón';

  @override
  String get dayKindLegs => 'Piernas';

  @override
  String daysCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count días',
      one: '1 día',
    );
    return '$_temp0';
  }

  @override
  String get routineEmptyBody =>
      'Te armamos una rutina según tu objetivo, tu nivel y los días que tienes. Gratis y sin internet. También puedes guardar como rutina un entrenamiento que ya hiciste (desde el Historial).';

  @override
  String get createMyRoutine => 'Crear mi rutina';

  @override
  String get createRoutineNeedsProfile => 'Primero cuéntanos tu objetivo';

  @override
  String get presetsTitle => 'Rutinas prediseñadas';

  @override
  String get presetBeginner => 'Principiante';

  @override
  String get presetBeginnerDescription => '3 días · cuerpo completo · gimnasio';

  @override
  String get presetHypertrophy => 'Hipertrofia';

  @override
  String get presetHypertrophyDescription =>
      '4 días · tren superior e inferior · gimnasio';

  @override
  String get presetHome => 'En casa sin equipos';

  @override
  String get presetHomeDescription => '3 días · cuerpo completo · sin pesas';

  @override
  String get routineSaved => '¡Rutina lista!';

  @override
  String get nextDayTitle => 'Hoy te toca';

  @override
  String get startDay => 'Empezar';

  @override
  String get startThisDay => 'Empezar este día';

  @override
  String get changeRoutine => 'Cambiar rutina';

  @override
  String get daysCappedNote =>
      'Como estás empezando, te recomendamos máximo 4 días a la semana: el músculo crece cuando descansas.';

  @override
  String setsTimesReps(int sets, int min, int max) {
    return '$sets × $min–$max';
  }

  @override
  String restTime(String time) {
    return 'descanso $time';
  }

  @override
  String targetSetsReps(int sets, int min, int max) {
    return 'Objetivo: $sets × $min–$max';
  }

  @override
  String get workoutAlreadyInProgress => 'Ya tienes un entrenamiento en curso';

  @override
  String get freeWorkout => 'Entrenamiento libre';

  @override
  String get nutritionTabToday => 'Hoy';

  @override
  String get nutritionTabPlan => 'Mi plan';

  @override
  String get today => 'Hoy';

  @override
  String get yesterday => 'Ayer';

  @override
  String get previousDay => 'Día anterior';

  @override
  String get nextDay => 'Día siguiente';

  @override
  String get mealBreakfast => 'Desayuno';

  @override
  String get mealLunch => 'Almuerzo';

  @override
  String get mealDinner => 'Cena';

  @override
  String get mealSnack => 'Merienda';

  @override
  String get foodCategoryArepas => 'Arepas, cachapas y frituras';

  @override
  String get foodCategoryDishes => 'Platos';

  @override
  String get foodCategoryProteins => 'Carnes y proteínas';

  @override
  String get foodCategorySides => 'Contornos';

  @override
  String get foodCategoryDairyEggs => 'Huevos y lácteos';

  @override
  String get foodCategoryBreads => 'Panes y desayunos';

  @override
  String get foodCategoryFruits => 'Frutas';

  @override
  String get foodCategorySweets => 'Dulces';

  @override
  String get foodCategoryDrinks => 'Bebidas';

  @override
  String get foodCategoryOther => 'Mis comidas';

  @override
  String get addFood => 'Agregar comida';

  @override
  String get searchFood => 'Buscar comida (arepa, pabellón…)';

  @override
  String get noFoodFound => 'No encontramos esa comida.';

  @override
  String createFoodNamed(Object name) {
    return 'Crear «$name»';
  }

  @override
  String get createFood => 'Crear comida';

  @override
  String get approxValuesNote =>
      'Valores aproximados por porción típica: cada receta casera es distinta.';

  @override
  String kcalValue(String kcal) {
    return '$kcal kcal';
  }

  @override
  String kcalOfTarget(String eaten, String target) {
    return '$eaten de $target kcal';
  }

  @override
  String kcalLeft(String kcal) {
    return 'Te quedan $kcal kcal';
  }

  @override
  String kcalOver(String kcal) {
    return 'Te pasaste por $kcal kcal';
  }

  @override
  String eatenToday(String kcal) {
    return 'Comido: $kcal kcal';
  }

  @override
  String get noPlanForTargets =>
      'Crea tu plan en «Mi plan» para ver cuánto te toca comer.';

  @override
  String gramsOfTarget(int eaten, int target) {
    return '$eaten / $target g';
  }

  @override
  String get diaryEmpty => 'Todavía no has anotado comida este día.';

  @override
  String servingsOf(String servings, String serving) {
    return '$servings × $serving';
  }

  @override
  String get servingsLabel => 'Porciones';

  @override
  String approxGrams(String grams) {
    return '≈ $grams g';
  }

  @override
  String get mealLabel => 'Comida';

  @override
  String macrosShort(int protein, int carbs, int fat) {
    return 'P $protein g · C $carbs g · G $fat g';
  }

  @override
  String foodAdded(Object name) {
    return 'Anotado: $name';
  }

  @override
  String get foodDeleted => 'Comida borrada';

  @override
  String get newFoodTitle => 'Nueva comida';

  @override
  String get foodNameLabel => 'Nombre';

  @override
  String get servingNameLabel => 'Porción';

  @override
  String get servingNameHint => 'Ej.: 1 empanada, 1 plato, 1 vaso';

  @override
  String get servingGramsLabel => 'Gramos por porción (opcional)';

  @override
  String get kcalPerServingLabel => 'Calorías por porción';

  @override
  String get proteinGLabel => 'Proteína (g)';

  @override
  String get carbsGLabel => 'Carbohidratos (g)';

  @override
  String get fatGLabel => 'Grasa (g)';

  @override
  String get fieldRequired => 'Este campo es obligatorio';

  @override
  String get historyTabCalendar => 'Calendario';

  @override
  String get historyTabProgress => 'Progreso';

  @override
  String get bodyWeightTitle => 'Peso corporal';

  @override
  String get bodyWeightEmpty =>
      'Registra tu peso en Nutrición › Mi plan para ver cómo cambia.';

  @override
  String get bodyWeightOnePoint =>
      'Registra tu peso otra vez en unos días para ver la gráfica.';

  @override
  String changeSince(String change, String date) {
    return '$change desde el $date';
  }

  @override
  String get exerciseProgressTitle => 'Ejercicios';

  @override
  String get exerciseProgressEmpty =>
      'Termina un entrenamiento para ver tu progreso en cada ejercicio.';

  @override
  String get exerciseLabel => 'Ejercicio';

  @override
  String sessionsCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count sesiones',
      one: '1 sesión',
    );
    return '$_temp0';
  }

  @override
  String personalRecord(String weight, String unit, int reps) {
    return 'Mejor serie: $weight $unit × $reps';
  }

  @override
  String bestReps(int reps) {
    return 'Mejor serie: $reps repeticiones';
  }

  @override
  String get chartHeaviestSet => 'Serie más pesada de cada entrenamiento';

  @override
  String get chartMostReps => 'Más repeticiones de cada entrenamiento';

  @override
  String kgValue(String kg) {
    return '$kg kg';
  }

  @override
  String repsValue(String reps) {
    return '$reps reps';
  }

  @override
  String chartSemantics(String first, String last) {
    return 'Gráfica: de $first a $last';
  }

  @override
  String get unitKg => 'kg';

  @override
  String get unitLb => 'lb';

  @override
  String weightInUnit(String unit) {
    return 'Peso ($unit)';
  }

  @override
  String volumeValue(String volume, String unit) {
    return '$volume $unit';
  }

  @override
  String weightWithUnit(String weight, String unit) {
    return '$weight $unit';
  }

  @override
  String get switchToLb => 'Cambiar a libras';

  @override
  String get switchToKg => 'Cambiar a kilos';

  @override
  String get timeColumn => 'Tiempo';

  @override
  String get distanceColumn => 'Km';

  @override
  String get secondsLabel => 'Segundos';

  @override
  String get minutesLabel => 'Minutos';

  @override
  String get distanceKmLabel => 'Distancia en km (opcional)';

  @override
  String durationEquals(String time) {
    return '= $time';
  }

  @override
  String bestDuration(String time) {
    return 'Mayor tiempo: $time';
  }

  @override
  String bestDistance(String km) {
    return 'Mayor distancia: $km km';
  }

  @override
  String get chartDuration => 'Mayor tiempo de cada entrenamiento';

  @override
  String get chartDistance => 'Distancia de cada entrenamiento (km)';

  @override
  String minutesValue(String minutes) {
    return '$minutes min';
  }

  @override
  String kmValue(String km) {
    return '$km km';
  }

  @override
  String setsOnly(int sets) {
    String _temp0 = intl.Intl.pluralLogic(
      sets,
      locale: localeName,
      other: '$sets series',
      one: '1 serie',
    );
    return '$_temp0';
  }

  @override
  String targetSetsOnly(int sets) {
    String _temp0 = intl.Intl.pluralLogic(
      sets,
      locale: localeName,
      other: '$sets series',
      one: '1 serie',
    );
    return 'Objetivo: $_temp0';
  }

  @override
  String get repeatWorkout => 'Repetir';

  @override
  String get saveAsRoutine => 'Guardar como rutina';

  @override
  String get routineDayNameLabel => 'Nombre del día';

  @override
  String get routineNameLabel => 'Nombre de la rutina';

  @override
  String get defaultRoutineName => 'Mi rutina';

  @override
  String addToRoutineOption(String name) {
    return 'Agregar como día a «$name»';
  }

  @override
  String get newRoutineOption => 'Crear una rutina nueva';

  @override
  String routineDaySaved(String name) {
    return 'Guardado en «$name»';
  }

  @override
  String get myRoutines => 'Mis rutinas';

  @override
  String routineDayCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count días',
      one: '1 día',
    );
    return '$_temp0';
  }

  @override
  String get routineInUse => 'En uso';

  @override
  String get useRoutine => 'Usar esta rutina';

  @override
  String routineActivated(String name) {
    return 'Ahora usas «$name»';
  }

  @override
  String get deleteRoutine => 'Borrar rutina';

  @override
  String deleteRoutineConfirmTitle(String name) {
    return '¿Borrar «$name»?';
  }

  @override
  String get deleteRoutineConfirmBody =>
      'Los entrenamientos que ya hiciste no se borran.';

  @override
  String get removeDay => 'Quitar este día';

  @override
  String removeDayConfirmTitle(String name) {
    return '¿Quitar «$name» de la rutina?';
  }

  @override
  String get removeDayConfirmBody =>
      'Los entrenamientos que ya hiciste no se borran.';

  @override
  String get remove => 'Quitar';

  @override
  String get noSavedRoutines => 'Todavía no tienes rutinas guardadas.';

  @override
  String get saveRoutineButton => 'Guardar rutina';

  @override
  String get analysisTitle => 'Cómo te fue';

  @override
  String analysisImproved(int improved, int total) {
    String _temp0 = intl.Intl.pluralLogic(
      total,
      locale: localeName,
      other: '$total ejercicios',
      one: '1 ejercicio',
    );
    return 'Mejoraste en $improved de $_temp0';
  }

  @override
  String analysisRecords(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count récords nuevos',
      one: '1 récord nuevo',
    );
    return '$_temp0';
  }

  @override
  String get insightFirstTime => 'Primera vez: esta es tu marca a superar';

  @override
  String insightRecord(String value) {
    return '¡Nuevo récord! $value';
  }

  @override
  String insightBetter(String diff) {
    return 'Mejor que la vez pasada ($diff)';
  }

  @override
  String insightSame(String value) {
    return 'Igual que la vez pasada ($value)';
  }

  @override
  String insightWorse(String value) {
    return 'Menos que la vez pasada ($value). Un mal día pasa: descansa y come bien.';
  }

  @override
  String insightIncreaseWeight(int reps, String weight) {
    return 'Hiciste $reps reps en todas las series: la próxima vez prueba con $weight';
  }

  @override
  String insightMakeItHarder(int reps) {
    return 'Hiciste $reps reps o más en todas las series: la próxima vez haz más o prueba una variante más difícil';
  }

  @override
  String insightMissedSets(int done, int target) {
    return 'Hiciste $done de $target series';
  }

  @override
  String setWeightReps(String weight, int reps) {
    return '$weight × $reps';
  }

  @override
  String get analysisFooter => 'Análisis automático: funciona sin internet.';

  @override
  String get biggieAltReady => 'Biggie, la mascota, listo para entrenar';

  @override
  String get biggieAltLetsGo =>
      'Biggie, la mascota, celebrando con la boca abierta';

  @override
  String get biggieAltOutOfBreath => 'Biggie, la mascota, sin aire y sudando';

  @override
  String get biggieAltStreak => 'Biggie, la mascota, con estrellas en los ojos';

  @override
  String biggieHomeNextDay(String day) {
    return '¡Epa! Hoy toca $day. Yo ya calenté… creo.';
  }

  @override
  String biggieHomeStreak(int weeks) {
    String _temp0 = intl.Intl.pluralLogic(
      weeks,
      locale: localeName,
      other: '¡$weeks semanas seguidas! Estás más papeado que yo.',
      one: '¡Ya entrenaste esta semana! Estás más papeado que yo.',
    );
    return '$_temp0';
  }

  @override
  String get biggieHomeMissed => 'Te extrañé en el gym. ¿Le damos suave hoy?';

  @override
  String get biggieWorkoutDone =>
      '¡Eso es! Me dejaste sin aire y yo solo estaba mirando.';

  @override
  String get biggieNewRecord =>
      '¡Rompiste un récord! Estás más papeado que yo.';
}
