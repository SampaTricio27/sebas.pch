import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:material_ui/material_ui.dart' show GlobalMaterialLocalizations;
import 'package:intl/intl.dart' as intl;

import 'app_localizations_es.dart';

// ignore_for_file: type=lint

/// Callers can lookup localized strings with an instance of AppLocalizations
/// returned by `AppLocalizations.of(context)`.
///
/// Applications need to include `AppLocalizations.delegate()` in their app's
/// `localizationDelegates` list, and the locales they support in the app's
/// `supportedLocales` list. For example:
///
/// ```dart
/// import 'l10n/app_localizations.dart';
///
/// return MaterialApp(
///   localizationsDelegates: AppLocalizations.localizationsDelegates,
///   supportedLocales: AppLocalizations.supportedLocales,
///   home: MyApplicationHome(),
/// );
/// ```
///
/// ## Update pubspec.yaml
///
/// Please make sure to update your pubspec.yaml to include the following
/// packages:
///
/// ```yaml
/// dependencies:
///   # Internationalization support.
///   flutter_localizations:
///     sdk: flutter
///   intl: any # Use the pinned version from flutter_localizations
///
///   # Rest of dependencies
/// ```
///
/// ## iOS Applications
///
/// iOS applications define key application metadata, including supported
/// locales, in an Info.plist file that is built into the application bundle.
/// To configure the locales supported by your app, you’ll need to edit this
/// file.
///
/// First, open your project’s ios/Runner.xcworkspace Xcode workspace file.
/// Then, in the Project Navigator, open the Info.plist file under the Runner
/// project’s Runner folder.
///
/// Next, select the Information Property List item, select Add Item from the
/// Editor menu, then select Localizations from the pop-up menu.
///
/// Select and expand the newly-created Localizations item then, for each
/// locale your application supports, add a new item and select the locale
/// you wish to add from the pop-up menu in the Value field. This list should
/// be consistent with the languages listed in the AppLocalizations.supportedLocales
/// property.
abstract class AppLocalizations {
  AppLocalizations(String locale)
    : localeName = intl.Intl.canonicalizedLocale(locale.toString());

  final String localeName;

  static AppLocalizations of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations)!;
  }

  static const LocalizationsDelegate<AppLocalizations> delegate =
      _AppLocalizationsDelegate();

  /// A list of this localizations delegate along with the default localizations
  /// delegates.
  ///
  /// Returns a list of localizations delegates containing this delegate along with
  /// GlobalMaterialLocalizations.delegates.
  ///
  /// Additional delegates can be added by appending to this list in
  /// MaterialApp. This list does not have to be used at all if a custom list
  /// of delegates is preferred or required.
  static const List<LocalizationsDelegate<dynamic>> localizationsDelegates =
      <LocalizationsDelegate<dynamic>>[
        delegate,
        ...GlobalMaterialLocalizations.delegates,
      ];

  /// A list of this localizations delegate's supported locales.
  static const List<Locale> supportedLocales = <Locale>[Locale('es')];

  /// Nombre de la app (provisional).
  ///
  /// In es, this message translates to:
  /// **'Gym App'**
  String get appTitle;

  /// No description provided for @cancel.
  ///
  /// In es, this message translates to:
  /// **'Cancelar'**
  String get cancel;

  /// No description provided for @genericError.
  ///
  /// In es, this message translates to:
  /// **'Algo salió mal. Respira e intenta de nuevo.'**
  String get genericError;

  /// No description provided for @startWorkout.
  ///
  /// In es, this message translates to:
  /// **'Empezar entrenamiento'**
  String get startWorkout;

  /// No description provided for @continueWorkout.
  ///
  /// In es, this message translates to:
  /// **'Continuar entrenamiento'**
  String get continueWorkout;

  /// No description provided for @workoutInProgressSince.
  ///
  /// In es, this message translates to:
  /// **'En curso desde las {time}'**
  String workoutInProgressSince(String time);

  /// No description provided for @homeNoWorkoutHint.
  ///
  /// In es, this message translates to:
  /// **'¿Listo para entrenar? Todo se guarda en tu teléfono, aunque no tengas internet.'**
  String get homeNoWorkoutHint;

  /// No description provided for @activeWorkoutTitle.
  ///
  /// In es, this message translates to:
  /// **'Entrenamiento'**
  String get activeWorkoutTitle;

  /// No description provided for @finishWorkout.
  ///
  /// In es, this message translates to:
  /// **'Terminar'**
  String get finishWorkout;

  /// No description provided for @finishWorkoutConfirmTitle.
  ///
  /// In es, this message translates to:
  /// **'¿Terminar entrenamiento?'**
  String get finishWorkoutConfirmTitle;

  /// No description provided for @finishWorkoutConfirmBody.
  ///
  /// In es, this message translates to:
  /// **'Se guardará en tu historial.'**
  String get finishWorkoutConfirmBody;

  /// No description provided for @workoutSaved.
  ///
  /// In es, this message translates to:
  /// **'¡Entrenamiento guardado!'**
  String get workoutSaved;

  /// No description provided for @discardWorkout.
  ///
  /// In es, this message translates to:
  /// **'Descartar entrenamiento'**
  String get discardWorkout;

  /// No description provided for @discardWorkoutConfirmTitle.
  ///
  /// In es, this message translates to:
  /// **'¿Descartar entrenamiento?'**
  String get discardWorkoutConfirmTitle;

  /// No description provided for @discardWorkoutConfirmBody.
  ///
  /// In es, this message translates to:
  /// **'Se borrarán todos los ejercicios y series de este entrenamiento.'**
  String get discardWorkoutConfirmBody;

  /// No description provided for @discard.
  ///
  /// In es, this message translates to:
  /// **'Descartar'**
  String get discard;

  /// No description provided for @workoutDiscarded.
  ///
  /// In es, this message translates to:
  /// **'Entrenamiento descartado'**
  String get workoutDiscarded;

  /// No description provided for @noExercisesYet.
  ///
  /// In es, this message translates to:
  /// **'Todavía no has agregado ejercicios.'**
  String get noExercisesYet;

  /// No description provided for @setsCount.
  ///
  /// In es, this message translates to:
  /// **'{count, plural, =0{Sin series} =1{1 serie} other{{count} series}}'**
  String setsCount(int count);

  /// No description provided for @save.
  ///
  /// In es, this message translates to:
  /// **'Guardar'**
  String get save;

  /// No description provided for @delete.
  ///
  /// In es, this message translates to:
  /// **'Borrar'**
  String get delete;

  /// No description provided for @addExercise.
  ///
  /// In es, this message translates to:
  /// **'Agregar ejercicio'**
  String get addExercise;

  /// No description provided for @searchExercises.
  ///
  /// In es, this message translates to:
  /// **'Buscar ejercicio'**
  String get searchExercises;

  /// No description provided for @noExercisesFound.
  ///
  /// In es, this message translates to:
  /// **'No hay ejercicios con ese nombre.'**
  String get noExercisesFound;

  /// No description provided for @createExerciseNamed.
  ///
  /// In es, this message translates to:
  /// **'Crear «{name}»'**
  String createExerciseNamed(String name);

  /// No description provided for @newExerciseTitle.
  ///
  /// In es, this message translates to:
  /// **'Nuevo ejercicio'**
  String get newExerciseTitle;

  /// No description provided for @exerciseNameLabel.
  ///
  /// In es, this message translates to:
  /// **'Nombre'**
  String get exerciseNameLabel;

  /// No description provided for @exerciseNameRequired.
  ///
  /// In es, this message translates to:
  /// **'Escribe un nombre'**
  String get exerciseNameRequired;

  /// No description provided for @muscleGroupLabel.
  ///
  /// In es, this message translates to:
  /// **'Músculo'**
  String get muscleGroupLabel;

  /// No description provided for @equipmentLabel.
  ///
  /// In es, this message translates to:
  /// **'Equipo'**
  String get equipmentLabel;

  /// No description provided for @removeExercise.
  ///
  /// In es, this message translates to:
  /// **'Quitar ejercicio'**
  String get removeExercise;

  /// No description provided for @addSet.
  ///
  /// In es, this message translates to:
  /// **'Agregar serie'**
  String get addSet;

  /// No description provided for @setColumn.
  ///
  /// In es, this message translates to:
  /// **'Serie'**
  String get setColumn;

  /// No description provided for @repsColumn.
  ///
  /// In es, this message translates to:
  /// **'Reps'**
  String get repsColumn;

  /// No description provided for @newSetTitle.
  ///
  /// In es, this message translates to:
  /// **'Nueva serie'**
  String get newSetTitle;

  /// No description provided for @editSetTitle.
  ///
  /// In es, this message translates to:
  /// **'Serie {number}'**
  String editSetTitle(int number);

  /// No description provided for @repsLabel.
  ///
  /// In es, this message translates to:
  /// **'Repeticiones'**
  String get repsLabel;

  /// No description provided for @bodyweightHint.
  ///
  /// In es, this message translates to:
  /// **'0 = peso corporal'**
  String get bodyweightHint;

  /// No description provided for @warmupLabel.
  ///
  /// In es, this message translates to:
  /// **'Serie de calentamiento'**
  String get warmupLabel;

  /// No description provided for @warmupShort.
  ///
  /// In es, this message translates to:
  /// **'C'**
  String get warmupShort;

  /// No description provided for @setDeleted.
  ///
  /// In es, this message translates to:
  /// **'Serie borrada'**
  String get setDeleted;

  /// No description provided for @invalidNumber.
  ///
  /// In es, this message translates to:
  /// **'Número no válido'**
  String get invalidNumber;

  /// No description provided for @muscleChest.
  ///
  /// In es, this message translates to:
  /// **'Pecho'**
  String get muscleChest;

  /// No description provided for @muscleBack.
  ///
  /// In es, this message translates to:
  /// **'Espalda'**
  String get muscleBack;

  /// No description provided for @muscleShoulders.
  ///
  /// In es, this message translates to:
  /// **'Hombros'**
  String get muscleShoulders;

  /// No description provided for @muscleBiceps.
  ///
  /// In es, this message translates to:
  /// **'Bíceps'**
  String get muscleBiceps;

  /// No description provided for @muscleTriceps.
  ///
  /// In es, this message translates to:
  /// **'Tríceps'**
  String get muscleTriceps;

  /// No description provided for @muscleForearms.
  ///
  /// In es, this message translates to:
  /// **'Antebrazos'**
  String get muscleForearms;

  /// No description provided for @muscleQuadriceps.
  ///
  /// In es, this message translates to:
  /// **'Cuádriceps'**
  String get muscleQuadriceps;

  /// No description provided for @muscleHamstrings.
  ///
  /// In es, this message translates to:
  /// **'Isquiotibiales'**
  String get muscleHamstrings;

  /// No description provided for @muscleGlutes.
  ///
  /// In es, this message translates to:
  /// **'Glúteos'**
  String get muscleGlutes;

  /// No description provided for @muscleCalves.
  ///
  /// In es, this message translates to:
  /// **'Pantorrillas'**
  String get muscleCalves;

  /// No description provided for @muscleAbs.
  ///
  /// In es, this message translates to:
  /// **'Abdomen'**
  String get muscleAbs;

  /// No description provided for @muscleFullBody.
  ///
  /// In es, this message translates to:
  /// **'Cuerpo completo'**
  String get muscleFullBody;

  /// No description provided for @muscleCardio.
  ///
  /// In es, this message translates to:
  /// **'Cardio'**
  String get muscleCardio;

  /// No description provided for @equipmentBarbell.
  ///
  /// In es, this message translates to:
  /// **'Barra'**
  String get equipmentBarbell;

  /// No description provided for @equipmentDumbbell.
  ///
  /// In es, this message translates to:
  /// **'Mancuernas'**
  String get equipmentDumbbell;

  /// No description provided for @equipmentMachine.
  ///
  /// In es, this message translates to:
  /// **'Máquina'**
  String get equipmentMachine;

  /// No description provided for @equipmentCable.
  ///
  /// In es, this message translates to:
  /// **'Polea'**
  String get equipmentCable;

  /// No description provided for @equipmentKettlebell.
  ///
  /// In es, this message translates to:
  /// **'Kettlebell'**
  String get equipmentKettlebell;

  /// No description provided for @equipmentBand.
  ///
  /// In es, this message translates to:
  /// **'Banda elástica'**
  String get equipmentBand;

  /// No description provided for @equipmentBodyweight.
  ///
  /// In es, this message translates to:
  /// **'Peso corporal'**
  String get equipmentBodyweight;

  /// No description provided for @equipmentOther.
  ///
  /// In es, this message translates to:
  /// **'Otro'**
  String get equipmentOther;

  /// No description provided for @navHome.
  ///
  /// In es, this message translates to:
  /// **'Inicio'**
  String get navHome;

  /// No description provided for @navHistory.
  ///
  /// In es, this message translates to:
  /// **'Historial'**
  String get navHistory;

  /// No description provided for @statThisMonth.
  ///
  /// In es, this message translates to:
  /// **'Este mes'**
  String get statThisMonth;

  /// No description provided for @statStreak.
  ///
  /// In es, this message translates to:
  /// **'Racha'**
  String get statStreak;

  /// No description provided for @statBestStreak.
  ///
  /// In es, this message translates to:
  /// **'Mejor racha'**
  String get statBestStreak;

  /// No description provided for @streakHint.
  ///
  /// In es, this message translates to:
  /// **'Semanas seguidas con al menos un entrenamiento.'**
  String get streakHint;

  /// No description provided for @weeksCount.
  ///
  /// In es, this message translates to:
  /// **'{count, plural, =1{1 semana} other{{count} semanas}}'**
  String weeksCount(int count);

  /// No description provided for @workoutsCount.
  ///
  /// In es, this message translates to:
  /// **'{count, plural, =0{0 entrenamientos} =1{1 entrenamiento} other{{count} entrenamientos}}'**
  String workoutsCount(int count);

  /// No description provided for @exercisesCount.
  ///
  /// In es, this message translates to:
  /// **'{count, plural, =1{1 ejercicio} other{{count} ejercicios}}'**
  String exercisesCount(int count);

  /// No description provided for @historyEmpty.
  ///
  /// In es, this message translates to:
  /// **'Aún no has terminado ningún entrenamiento. ¡El primero es el más importante!'**
  String get historyEmpty;

  /// No description provided for @noWorkoutsThisMonth.
  ///
  /// In es, this message translates to:
  /// **'No hay entrenamientos este mes.'**
  String get noWorkoutsThisMonth;

  /// No description provided for @noWorkoutsThisDay.
  ///
  /// In es, this message translates to:
  /// **'No entrenaste este día.'**
  String get noWorkoutsThisDay;

  /// No description provided for @workoutDefaultName.
  ///
  /// In es, this message translates to:
  /// **'Entrenamiento'**
  String get workoutDefaultName;

  /// No description provided for @previousMonth.
  ///
  /// In es, this message translates to:
  /// **'Mes anterior'**
  String get previousMonth;

  /// No description provided for @nextMonth.
  ///
  /// In es, this message translates to:
  /// **'Mes siguiente'**
  String get nextMonth;

  /// No description provided for @deleteWorkout.
  ///
  /// In es, this message translates to:
  /// **'Borrar entrenamiento'**
  String get deleteWorkout;

  /// No description provided for @deleteWorkoutConfirmTitle.
  ///
  /// In es, this message translates to:
  /// **'¿Borrar entrenamiento?'**
  String get deleteWorkoutConfirmTitle;

  /// No description provided for @deleteWorkoutConfirmBody.
  ///
  /// In es, this message translates to:
  /// **'Se borrará de tu historial.'**
  String get deleteWorkoutConfirmBody;

  /// No description provided for @workoutDeleted.
  ///
  /// In es, this message translates to:
  /// **'Entrenamiento borrado'**
  String get workoutDeleted;

  /// No description provided for @durationLabel.
  ///
  /// In es, this message translates to:
  /// **'Duración'**
  String get durationLabel;

  /// No description provided for @volumeLabel.
  ///
  /// In es, this message translates to:
  /// **'Volumen'**
  String get volumeLabel;

  /// No description provided for @setsLabel.
  ///
  /// In es, this message translates to:
  /// **'Series'**
  String get setsLabel;

  /// No description provided for @navNutrition.
  ///
  /// In es, this message translates to:
  /// **'Nutrición'**
  String get navNutrition;

  /// No description provided for @next.
  ///
  /// In es, this message translates to:
  /// **'Siguiente'**
  String get next;

  /// No description provided for @back.
  ///
  /// In es, this message translates to:
  /// **'Atrás'**
  String get back;

  /// No description provided for @notNow.
  ///
  /// In es, this message translates to:
  /// **'Ahora no'**
  String get notNow;

  /// No description provided for @edit.
  ///
  /// In es, this message translates to:
  /// **'Editar'**
  String get edit;

  /// No description provided for @goalCut.
  ///
  /// In es, this message translates to:
  /// **'Definición'**
  String get goalCut;

  /// No description provided for @goalCutDescription.
  ///
  /// In es, this message translates to:
  /// **'Perder grasa sin perder músculo.'**
  String get goalCutDescription;

  /// No description provided for @goalBulk.
  ///
  /// In es, this message translates to:
  /// **'Volumen'**
  String get goalBulk;

  /// No description provided for @goalBulkDescription.
  ///
  /// In es, this message translates to:
  /// **'Ganar músculo y fuerza.'**
  String get goalBulkDescription;

  /// No description provided for @goalRecomp.
  ///
  /// In es, this message translates to:
  /// **'Recomposición'**
  String get goalRecomp;

  /// No description provided for @goalRecompDescription.
  ///
  /// In es, this message translates to:
  /// **'¿Eres «gordiflaco»? Perder grasa y ganar músculo a la vez. Ideal si estás empezando.'**
  String get goalRecompDescription;

  /// No description provided for @goalMaintain.
  ///
  /// In es, this message translates to:
  /// **'Mantenimiento'**
  String get goalMaintain;

  /// No description provided for @goalMaintainDescription.
  ///
  /// In es, this message translates to:
  /// **'Mantener tu peso y mejorar tu forma física.'**
  String get goalMaintainDescription;

  /// No description provided for @sexMale.
  ///
  /// In es, this message translates to:
  /// **'Hombre'**
  String get sexMale;

  /// No description provided for @sexFemale.
  ///
  /// In es, this message translates to:
  /// **'Mujer'**
  String get sexFemale;

  /// No description provided for @experienceBeginner.
  ///
  /// In es, this message translates to:
  /// **'Principiante'**
  String get experienceBeginner;

  /// No description provided for @experienceIntermediate.
  ///
  /// In es, this message translates to:
  /// **'Intermedio'**
  String get experienceIntermediate;

  /// No description provided for @experienceAdvanced.
  ///
  /// In es, this message translates to:
  /// **'Avanzado'**
  String get experienceAdvanced;

  /// No description provided for @dailySitting.
  ///
  /// In es, this message translates to:
  /// **'Paso el día sentado'**
  String get dailySitting;

  /// No description provided for @dailySittingDescription.
  ///
  /// In es, this message translates to:
  /// **'Oficina, estudio, manejar.'**
  String get dailySittingDescription;

  /// No description provided for @dailyOnFeet.
  ///
  /// In es, this message translates to:
  /// **'Paso el día de pie o caminando'**
  String get dailyOnFeet;

  /// No description provided for @dailyOnFeetDescription.
  ///
  /// In es, this message translates to:
  /// **'Comercio, docencia, caminar mucho.'**
  String get dailyOnFeetDescription;

  /// No description provided for @dailyPhysicalJob.
  ///
  /// In es, this message translates to:
  /// **'Tengo un trabajo físico'**
  String get dailyPhysicalJob;

  /// No description provided for @dailyPhysicalJobDescription.
  ///
  /// In es, this message translates to:
  /// **'Construcción, carga, campo.'**
  String get dailyPhysicalJobDescription;

  /// No description provided for @locationGym.
  ///
  /// In es, this message translates to:
  /// **'Gimnasio'**
  String get locationGym;

  /// No description provided for @locationHome.
  ///
  /// In es, this message translates to:
  /// **'Casa'**
  String get locationHome;

  /// No description provided for @onboardingWelcome.
  ///
  /// In es, this message translates to:
  /// **'¡Bienvenido! Responde 3 preguntas y te armamos tu plan. Todo se queda en tu teléfono.'**
  String get onboardingWelcome;

  /// No description provided for @questionGoal.
  ///
  /// In es, this message translates to:
  /// **'¿Cuál es tu objetivo?'**
  String get questionGoal;

  /// No description provided for @questionAboutYou.
  ///
  /// In es, this message translates to:
  /// **'Sobre ti'**
  String get questionAboutYou;

  /// No description provided for @questionActivity.
  ///
  /// In es, this message translates to:
  /// **'Tu actividad'**
  String get questionActivity;

  /// No description provided for @sexLabel.
  ///
  /// In es, this message translates to:
  /// **'Sexo'**
  String get sexLabel;

  /// No description provided for @ageLabel.
  ///
  /// In es, this message translates to:
  /// **'Edad'**
  String get ageLabel;

  /// No description provided for @heightCmLabel.
  ///
  /// In es, this message translates to:
  /// **'Estatura (cm)'**
  String get heightCmLabel;

  /// No description provided for @weightLabel.
  ///
  /// In es, this message translates to:
  /// **'Peso (kg)'**
  String get weightLabel;

  /// No description provided for @trainingDaysLabel.
  ///
  /// In es, this message translates to:
  /// **'¿Cuántos días a la semana vas a entrenar?'**
  String get trainingDaysLabel;

  /// No description provided for @trainingLocationLabel.
  ///
  /// In es, this message translates to:
  /// **'¿Dónde entrenas?'**
  String get trainingLocationLabel;

  /// No description provided for @experienceLabel.
  ///
  /// In es, this message translates to:
  /// **'Tu experiencia'**
  String get experienceLabel;

  /// No description provided for @seeMyPlan.
  ///
  /// In es, this message translates to:
  /// **'Ver mi plan'**
  String get seeMyPlan;

  /// No description provided for @numberBetween.
  ///
  /// In es, this message translates to:
  /// **'Debe estar entre {min} y {max}'**
  String numberBetween(int min, int max);

  /// No description provided for @createPlanTitle.
  ///
  /// In es, this message translates to:
  /// **'Crea tu plan'**
  String get createPlanTitle;

  /// No description provided for @createPlanBody.
  ///
  /// In es, this message translates to:
  /// **'Calcula cuántas calorías y cuánta proteína necesitas según tu objetivo.'**
  String get createPlanBody;

  /// No description provided for @caloriesPerDay.
  ///
  /// In es, this message translates to:
  /// **'{calories} kcal al día'**
  String caloriesPerDay(String calories);

  /// No description provided for @maintenanceCalories.
  ///
  /// In es, this message translates to:
  /// **'Tu mantenimiento: {calories} kcal'**
  String maintenanceCalories(String calories);

  /// No description provided for @weeklyChange.
  ///
  /// In es, this message translates to:
  /// **'Cambio esperado: {change} kg por semana'**
  String weeklyChange(String change);

  /// No description provided for @protein.
  ///
  /// In es, this message translates to:
  /// **'Proteína'**
  String get protein;

  /// No description provided for @carbs.
  ///
  /// In es, this message translates to:
  /// **'Carbohidratos'**
  String get carbs;

  /// No description provided for @fat.
  ///
  /// In es, this message translates to:
  /// **'Grasa'**
  String get fat;

  /// No description provided for @gramsValue.
  ///
  /// In es, this message translates to:
  /// **'{grams} g'**
  String gramsValue(int grams);

  /// No description provided for @minorNote.
  ///
  /// In es, this message translates to:
  /// **'Eres menor de edad: no te recomendamos comer por debajo de tu mantenimiento. Enfócate en entrenar bien y comer variado, y consulta a un médico o nutricionista.'**
  String get minorNote;

  /// No description provided for @minimumNote.
  ///
  /// In es, this message translates to:
  /// **'Tu meta se subió al mínimo recomendado. No comas menos sin supervisión de un profesional.'**
  String get minimumNote;

  /// No description provided for @missingWeight.
  ///
  /// In es, this message translates to:
  /// **'Registra tu peso para calcular tu plan.'**
  String get missingWeight;

  /// No description provided for @yourWeight.
  ///
  /// In es, this message translates to:
  /// **'Tu peso'**
  String get yourWeight;

  /// No description provided for @logWeight.
  ///
  /// In es, this message translates to:
  /// **'Registrar peso'**
  String get logWeight;

  /// No description provided for @weightLogged.
  ///
  /// In es, this message translates to:
  /// **'Peso guardado'**
  String get weightLogged;

  /// No description provided for @tipsTitle.
  ///
  /// In es, this message translates to:
  /// **'Consejos'**
  String get tipsTitle;

  /// No description provided for @tipCut1.
  ///
  /// In es, this message translates to:
  /// **'Come proteína en cada comida: pollo, huevos, atún, queso blanco o caraotas.'**
  String get tipCut1;

  /// No description provided for @tipCut2.
  ///
  /// In es, this message translates to:
  /// **'Llena medio plato con vegetales: quitan el hambre con pocas calorías.'**
  String get tipCut2;

  /// No description provided for @tipCut3.
  ///
  /// In es, this message translates to:
  /// **'Cuidado con lo frito: una empanada frita tiene mucho más aceite que una arepa asada.'**
  String get tipCut3;

  /// No description provided for @tipCut4.
  ///
  /// In es, this message translates to:
  /// **'Baja entre 0,5 y 1 % de tu peso por semana. Más rápido suele costarte músculo.'**
  String get tipCut4;

  /// No description provided for @tipBulk1.
  ///
  /// In es, this message translates to:
  /// **'Come un poco más de lo que gastas, no «todo lo que puedas»: así ganas músculo y no tanta grasa.'**
  String get tipBulk1;

  /// No description provided for @tipBulk2.
  ///
  /// In es, this message translates to:
  /// **'Suma calorías fáciles: arepa con queso y aguacate, plátano, avena, mantequilla de maní.'**
  String get tipBulk2;

  /// No description provided for @tipBulk3.
  ///
  /// In es, this message translates to:
  /// **'Reparte la proteína en 3 o 4 comidas al día.'**
  String get tipBulk3;

  /// No description provided for @tipBulk4.
  ///
  /// In es, this message translates to:
  /// **'Si no subes de peso en 2 semanas, agrega unas 200 kcal al día.'**
  String get tipBulk4;

  /// No description provided for @tipRecomp1.
  ///
  /// In es, this message translates to:
  /// **'Si estás empezando, puedes perder grasa y ganar músculo a la vez. ¡Aprovéchalo!'**
  String get tipRecomp1;

  /// No description provided for @tipRecomp2.
  ///
  /// In es, this message translates to:
  /// **'La prioridad es entrenar fuerte y llegar a tu proteína todos los días.'**
  String get tipRecomp2;

  /// No description provided for @tipRecomp3.
  ///
  /// In es, this message translates to:
  /// **'No te guíes solo por la balanza: mide tu cintura y tómate fotos cada mes.'**
  String get tipRecomp3;

  /// No description provided for @tipRecomp4.
  ///
  /// In es, this message translates to:
  /// **'Duerme de 7 a 9 horas: ahí es donde se construye el músculo.'**
  String get tipRecomp4;

  /// No description provided for @tipMaintain1.
  ///
  /// In es, this message translates to:
  /// **'Come parecido a lo que gastas y pésate una vez por semana.'**
  String get tipMaintain1;

  /// No description provided for @tipMaintain2.
  ///
  /// In es, this message translates to:
  /// **'Si tu peso sube o baja más de 1 kg en un mes, ajusta un poco tus porciones.'**
  String get tipMaintain2;

  /// No description provided for @tipGeneral1.
  ///
  /// In es, this message translates to:
  /// **'Toma agua durante el día, sobre todo si entrenas con calor.'**
  String get tipGeneral1;

  /// No description provided for @tipGeneral2.
  ///
  /// In es, this message translates to:
  /// **'Esto es una guía, no un consejo médico. Si tienes una condición de salud, consulta a un profesional.'**
  String get tipGeneral2;

  /// No description provided for @navRoutine.
  ///
  /// In es, this message translates to:
  /// **'Rutina'**
  String get navRoutine;

  /// No description provided for @dayKindFullBody.
  ///
  /// In es, this message translates to:
  /// **'Cuerpo completo'**
  String get dayKindFullBody;

  /// No description provided for @dayKindUpper.
  ///
  /// In es, this message translates to:
  /// **'Tren superior'**
  String get dayKindUpper;

  /// No description provided for @dayKindLower.
  ///
  /// In es, this message translates to:
  /// **'Tren inferior'**
  String get dayKindLower;

  /// No description provided for @dayKindPush.
  ///
  /// In es, this message translates to:
  /// **'Empuje'**
  String get dayKindPush;

  /// No description provided for @dayKindPull.
  ///
  /// In es, this message translates to:
  /// **'Tirón'**
  String get dayKindPull;

  /// No description provided for @dayKindLegs.
  ///
  /// In es, this message translates to:
  /// **'Piernas'**
  String get dayKindLegs;

  /// No description provided for @daysCount.
  ///
  /// In es, this message translates to:
  /// **'{count, plural, =1{1 día} other{{count} días}}'**
  String daysCount(int count);

  /// No description provided for @routineEmptyBody.
  ///
  /// In es, this message translates to:
  /// **'Te armamos una rutina según tu objetivo, tu nivel y los días que tienes. Gratis y sin internet. También puedes guardar como rutina un entrenamiento que ya hiciste (desde el Historial).'**
  String get routineEmptyBody;

  /// No description provided for @createMyRoutine.
  ///
  /// In es, this message translates to:
  /// **'Crear mi rutina'**
  String get createMyRoutine;

  /// No description provided for @createRoutineNeedsProfile.
  ///
  /// In es, this message translates to:
  /// **'Primero cuéntanos tu objetivo'**
  String get createRoutineNeedsProfile;

  /// No description provided for @presetsTitle.
  ///
  /// In es, this message translates to:
  /// **'Rutinas prediseñadas'**
  String get presetsTitle;

  /// No description provided for @presetBeginner.
  ///
  /// In es, this message translates to:
  /// **'Principiante'**
  String get presetBeginner;

  /// No description provided for @presetBeginnerDescription.
  ///
  /// In es, this message translates to:
  /// **'3 días · cuerpo completo · gimnasio'**
  String get presetBeginnerDescription;

  /// No description provided for @presetHypertrophy.
  ///
  /// In es, this message translates to:
  /// **'Hipertrofia'**
  String get presetHypertrophy;

  /// No description provided for @presetHypertrophyDescription.
  ///
  /// In es, this message translates to:
  /// **'4 días · tren superior e inferior · gimnasio'**
  String get presetHypertrophyDescription;

  /// No description provided for @presetHome.
  ///
  /// In es, this message translates to:
  /// **'En casa sin equipos'**
  String get presetHome;

  /// No description provided for @presetHomeDescription.
  ///
  /// In es, this message translates to:
  /// **'3 días · cuerpo completo · sin pesas'**
  String get presetHomeDescription;

  /// No description provided for @routineSaved.
  ///
  /// In es, this message translates to:
  /// **'¡Rutina lista!'**
  String get routineSaved;

  /// No description provided for @nextDayTitle.
  ///
  /// In es, this message translates to:
  /// **'Hoy te toca'**
  String get nextDayTitle;

  /// No description provided for @startDay.
  ///
  /// In es, this message translates to:
  /// **'Empezar'**
  String get startDay;

  /// No description provided for @startThisDay.
  ///
  /// In es, this message translates to:
  /// **'Empezar este día'**
  String get startThisDay;

  /// No description provided for @changeRoutine.
  ///
  /// In es, this message translates to:
  /// **'Cambiar rutina'**
  String get changeRoutine;

  /// No description provided for @daysCappedNote.
  ///
  /// In es, this message translates to:
  /// **'Como estás empezando, te recomendamos máximo 4 días a la semana: el músculo crece cuando descansas.'**
  String get daysCappedNote;

  /// No description provided for @setsTimesReps.
  ///
  /// In es, this message translates to:
  /// **'{sets} × {min}–{max}'**
  String setsTimesReps(int sets, int min, int max);

  /// No description provided for @restTime.
  ///
  /// In es, this message translates to:
  /// **'descanso {time}'**
  String restTime(String time);

  /// No description provided for @targetSetsReps.
  ///
  /// In es, this message translates to:
  /// **'Objetivo: {sets} × {min}–{max}'**
  String targetSetsReps(int sets, int min, int max);

  /// No description provided for @workoutAlreadyInProgress.
  ///
  /// In es, this message translates to:
  /// **'Ya tienes un entrenamiento en curso'**
  String get workoutAlreadyInProgress;

  /// No description provided for @freeWorkout.
  ///
  /// In es, this message translates to:
  /// **'Entrenamiento libre'**
  String get freeWorkout;

  /// No description provided for @nutritionTabToday.
  ///
  /// In es, this message translates to:
  /// **'Hoy'**
  String get nutritionTabToday;

  /// No description provided for @nutritionTabPlan.
  ///
  /// In es, this message translates to:
  /// **'Mi plan'**
  String get nutritionTabPlan;

  /// No description provided for @today.
  ///
  /// In es, this message translates to:
  /// **'Hoy'**
  String get today;

  /// No description provided for @yesterday.
  ///
  /// In es, this message translates to:
  /// **'Ayer'**
  String get yesterday;

  /// No description provided for @previousDay.
  ///
  /// In es, this message translates to:
  /// **'Día anterior'**
  String get previousDay;

  /// No description provided for @nextDay.
  ///
  /// In es, this message translates to:
  /// **'Día siguiente'**
  String get nextDay;

  /// No description provided for @mealBreakfast.
  ///
  /// In es, this message translates to:
  /// **'Desayuno'**
  String get mealBreakfast;

  /// No description provided for @mealLunch.
  ///
  /// In es, this message translates to:
  /// **'Almuerzo'**
  String get mealLunch;

  /// No description provided for @mealDinner.
  ///
  /// In es, this message translates to:
  /// **'Cena'**
  String get mealDinner;

  /// No description provided for @mealSnack.
  ///
  /// In es, this message translates to:
  /// **'Merienda'**
  String get mealSnack;

  /// No description provided for @foodCategoryArepas.
  ///
  /// In es, this message translates to:
  /// **'Arepas, cachapas y frituras'**
  String get foodCategoryArepas;

  /// No description provided for @foodCategoryDishes.
  ///
  /// In es, this message translates to:
  /// **'Platos'**
  String get foodCategoryDishes;

  /// No description provided for @foodCategoryProteins.
  ///
  /// In es, this message translates to:
  /// **'Carnes y proteínas'**
  String get foodCategoryProteins;

  /// No description provided for @foodCategorySides.
  ///
  /// In es, this message translates to:
  /// **'Contornos'**
  String get foodCategorySides;

  /// No description provided for @foodCategoryDairyEggs.
  ///
  /// In es, this message translates to:
  /// **'Huevos y lácteos'**
  String get foodCategoryDairyEggs;

  /// No description provided for @foodCategoryBreads.
  ///
  /// In es, this message translates to:
  /// **'Panes y desayunos'**
  String get foodCategoryBreads;

  /// No description provided for @foodCategoryFruits.
  ///
  /// In es, this message translates to:
  /// **'Frutas'**
  String get foodCategoryFruits;

  /// No description provided for @foodCategorySweets.
  ///
  /// In es, this message translates to:
  /// **'Dulces'**
  String get foodCategorySweets;

  /// No description provided for @foodCategoryDrinks.
  ///
  /// In es, this message translates to:
  /// **'Bebidas'**
  String get foodCategoryDrinks;

  /// No description provided for @foodCategoryOther.
  ///
  /// In es, this message translates to:
  /// **'Mis comidas'**
  String get foodCategoryOther;

  /// No description provided for @addFood.
  ///
  /// In es, this message translates to:
  /// **'Agregar comida'**
  String get addFood;

  /// No description provided for @searchFood.
  ///
  /// In es, this message translates to:
  /// **'Buscar comida (arepa, pabellón…)'**
  String get searchFood;

  /// No description provided for @noFoodFound.
  ///
  /// In es, this message translates to:
  /// **'No encontramos esa comida.'**
  String get noFoodFound;

  /// No description provided for @createFoodNamed.
  ///
  /// In es, this message translates to:
  /// **'Crear «{name}»'**
  String createFoodNamed(Object name);

  /// No description provided for @createFood.
  ///
  /// In es, this message translates to:
  /// **'Crear comida'**
  String get createFood;

  /// No description provided for @approxValuesNote.
  ///
  /// In es, this message translates to:
  /// **'Valores aproximados por porción típica: cada receta casera es distinta.'**
  String get approxValuesNote;

  /// No description provided for @kcalValue.
  ///
  /// In es, this message translates to:
  /// **'{kcal} kcal'**
  String kcalValue(String kcal);

  /// No description provided for @kcalOfTarget.
  ///
  /// In es, this message translates to:
  /// **'{eaten} de {target} kcal'**
  String kcalOfTarget(String eaten, String target);

  /// No description provided for @kcalLeft.
  ///
  /// In es, this message translates to:
  /// **'Te quedan {kcal} kcal'**
  String kcalLeft(String kcal);

  /// No description provided for @kcalOver.
  ///
  /// In es, this message translates to:
  /// **'Te pasaste por {kcal} kcal'**
  String kcalOver(String kcal);

  /// No description provided for @eatenToday.
  ///
  /// In es, this message translates to:
  /// **'Comido: {kcal} kcal'**
  String eatenToday(String kcal);

  /// No description provided for @noPlanForTargets.
  ///
  /// In es, this message translates to:
  /// **'Crea tu plan en «Mi plan» para ver cuánto te toca comer.'**
  String get noPlanForTargets;

  /// No description provided for @gramsOfTarget.
  ///
  /// In es, this message translates to:
  /// **'{eaten} / {target} g'**
  String gramsOfTarget(int eaten, int target);

  /// No description provided for @diaryEmpty.
  ///
  /// In es, this message translates to:
  /// **'Todavía no has anotado comida este día.'**
  String get diaryEmpty;

  /// No description provided for @servingsOf.
  ///
  /// In es, this message translates to:
  /// **'{servings} × {serving}'**
  String servingsOf(String servings, String serving);

  /// No description provided for @servingsLabel.
  ///
  /// In es, this message translates to:
  /// **'Porciones'**
  String get servingsLabel;

  /// No description provided for @approxGrams.
  ///
  /// In es, this message translates to:
  /// **'≈ {grams} g'**
  String approxGrams(String grams);

  /// No description provided for @mealLabel.
  ///
  /// In es, this message translates to:
  /// **'Comida'**
  String get mealLabel;

  /// No description provided for @macrosShort.
  ///
  /// In es, this message translates to:
  /// **'P {protein} g · C {carbs} g · G {fat} g'**
  String macrosShort(int protein, int carbs, int fat);

  /// No description provided for @foodAdded.
  ///
  /// In es, this message translates to:
  /// **'Anotado: {name}'**
  String foodAdded(Object name);

  /// No description provided for @foodDeleted.
  ///
  /// In es, this message translates to:
  /// **'Comida borrada'**
  String get foodDeleted;

  /// No description provided for @newFoodTitle.
  ///
  /// In es, this message translates to:
  /// **'Nueva comida'**
  String get newFoodTitle;

  /// No description provided for @foodNameLabel.
  ///
  /// In es, this message translates to:
  /// **'Nombre'**
  String get foodNameLabel;

  /// No description provided for @servingNameLabel.
  ///
  /// In es, this message translates to:
  /// **'Porción'**
  String get servingNameLabel;

  /// No description provided for @servingNameHint.
  ///
  /// In es, this message translates to:
  /// **'Ej.: 1 empanada, 1 plato, 1 vaso'**
  String get servingNameHint;

  /// No description provided for @servingGramsLabel.
  ///
  /// In es, this message translates to:
  /// **'Gramos por porción (opcional)'**
  String get servingGramsLabel;

  /// No description provided for @kcalPerServingLabel.
  ///
  /// In es, this message translates to:
  /// **'Calorías por porción'**
  String get kcalPerServingLabel;

  /// No description provided for @proteinGLabel.
  ///
  /// In es, this message translates to:
  /// **'Proteína (g)'**
  String get proteinGLabel;

  /// No description provided for @carbsGLabel.
  ///
  /// In es, this message translates to:
  /// **'Carbohidratos (g)'**
  String get carbsGLabel;

  /// No description provided for @fatGLabel.
  ///
  /// In es, this message translates to:
  /// **'Grasa (g)'**
  String get fatGLabel;

  /// No description provided for @fieldRequired.
  ///
  /// In es, this message translates to:
  /// **'Este campo es obligatorio'**
  String get fieldRequired;

  /// No description provided for @historyTabCalendar.
  ///
  /// In es, this message translates to:
  /// **'Calendario'**
  String get historyTabCalendar;

  /// No description provided for @historyTabProgress.
  ///
  /// In es, this message translates to:
  /// **'Progreso'**
  String get historyTabProgress;

  /// No description provided for @bodyWeightTitle.
  ///
  /// In es, this message translates to:
  /// **'Peso corporal'**
  String get bodyWeightTitle;

  /// No description provided for @bodyWeightEmpty.
  ///
  /// In es, this message translates to:
  /// **'Registra tu peso en Nutrición › Mi plan para ver cómo cambia.'**
  String get bodyWeightEmpty;

  /// No description provided for @bodyWeightOnePoint.
  ///
  /// In es, this message translates to:
  /// **'Registra tu peso otra vez en unos días para ver la gráfica.'**
  String get bodyWeightOnePoint;

  /// No description provided for @changeSince.
  ///
  /// In es, this message translates to:
  /// **'{change} desde el {date}'**
  String changeSince(String change, String date);

  /// No description provided for @exerciseProgressTitle.
  ///
  /// In es, this message translates to:
  /// **'Ejercicios'**
  String get exerciseProgressTitle;

  /// No description provided for @exerciseProgressEmpty.
  ///
  /// In es, this message translates to:
  /// **'Termina un entrenamiento para ver tu progreso en cada ejercicio.'**
  String get exerciseProgressEmpty;

  /// No description provided for @exerciseLabel.
  ///
  /// In es, this message translates to:
  /// **'Ejercicio'**
  String get exerciseLabel;

  /// No description provided for @sessionsCount.
  ///
  /// In es, this message translates to:
  /// **'{count, plural, =1{1 sesión} other{{count} sesiones}}'**
  String sessionsCount(int count);

  /// No description provided for @personalRecord.
  ///
  /// In es, this message translates to:
  /// **'Mejor serie: {weight} {unit} × {reps}'**
  String personalRecord(String weight, String unit, int reps);

  /// No description provided for @bestReps.
  ///
  /// In es, this message translates to:
  /// **'Mejor serie: {reps} repeticiones'**
  String bestReps(int reps);

  /// No description provided for @chartHeaviestSet.
  ///
  /// In es, this message translates to:
  /// **'Serie más pesada de cada entrenamiento'**
  String get chartHeaviestSet;

  /// No description provided for @chartMostReps.
  ///
  /// In es, this message translates to:
  /// **'Más repeticiones de cada entrenamiento'**
  String get chartMostReps;

  /// No description provided for @kgValue.
  ///
  /// In es, this message translates to:
  /// **'{kg} kg'**
  String kgValue(String kg);

  /// No description provided for @repsValue.
  ///
  /// In es, this message translates to:
  /// **'{reps} reps'**
  String repsValue(String reps);

  /// No description provided for @chartSemantics.
  ///
  /// In es, this message translates to:
  /// **'Gráfica: de {first} a {last}'**
  String chartSemantics(String first, String last);

  /// No description provided for @unitKg.
  ///
  /// In es, this message translates to:
  /// **'kg'**
  String get unitKg;

  /// No description provided for @unitLb.
  ///
  /// In es, this message translates to:
  /// **'lb'**
  String get unitLb;

  /// No description provided for @weightInUnit.
  ///
  /// In es, this message translates to:
  /// **'Peso ({unit})'**
  String weightInUnit(String unit);

  /// No description provided for @volumeValue.
  ///
  /// In es, this message translates to:
  /// **'{volume} {unit}'**
  String volumeValue(String volume, String unit);

  /// No description provided for @weightWithUnit.
  ///
  /// In es, this message translates to:
  /// **'{weight} {unit}'**
  String weightWithUnit(String weight, String unit);

  /// No description provided for @switchToLb.
  ///
  /// In es, this message translates to:
  /// **'Cambiar a libras'**
  String get switchToLb;

  /// No description provided for @switchToKg.
  ///
  /// In es, this message translates to:
  /// **'Cambiar a kilos'**
  String get switchToKg;

  /// No description provided for @timeColumn.
  ///
  /// In es, this message translates to:
  /// **'Tiempo'**
  String get timeColumn;

  /// No description provided for @distanceColumn.
  ///
  /// In es, this message translates to:
  /// **'Km'**
  String get distanceColumn;

  /// No description provided for @secondsLabel.
  ///
  /// In es, this message translates to:
  /// **'Segundos'**
  String get secondsLabel;

  /// No description provided for @minutesLabel.
  ///
  /// In es, this message translates to:
  /// **'Minutos'**
  String get minutesLabel;

  /// No description provided for @distanceKmLabel.
  ///
  /// In es, this message translates to:
  /// **'Distancia en km (opcional)'**
  String get distanceKmLabel;

  /// No description provided for @durationEquals.
  ///
  /// In es, this message translates to:
  /// **'= {time}'**
  String durationEquals(String time);

  /// No description provided for @bestDuration.
  ///
  /// In es, this message translates to:
  /// **'Mayor tiempo: {time}'**
  String bestDuration(String time);

  /// No description provided for @bestDistance.
  ///
  /// In es, this message translates to:
  /// **'Mayor distancia: {km} km'**
  String bestDistance(String km);

  /// No description provided for @chartDuration.
  ///
  /// In es, this message translates to:
  /// **'Mayor tiempo de cada entrenamiento'**
  String get chartDuration;

  /// No description provided for @chartDistance.
  ///
  /// In es, this message translates to:
  /// **'Distancia de cada entrenamiento (km)'**
  String get chartDistance;

  /// No description provided for @minutesValue.
  ///
  /// In es, this message translates to:
  /// **'{minutes} min'**
  String minutesValue(String minutes);

  /// No description provided for @kmValue.
  ///
  /// In es, this message translates to:
  /// **'{km} km'**
  String kmValue(String km);

  /// No description provided for @setsOnly.
  ///
  /// In es, this message translates to:
  /// **'{sets, plural, =1{1 serie} other{{sets} series}}'**
  String setsOnly(int sets);

  /// No description provided for @targetSetsOnly.
  ///
  /// In es, this message translates to:
  /// **'Objetivo: {sets, plural, =1{1 serie} other{{sets} series}}'**
  String targetSetsOnly(int sets);

  /// No description provided for @repeatWorkout.
  ///
  /// In es, this message translates to:
  /// **'Repetir'**
  String get repeatWorkout;

  /// No description provided for @saveAsRoutine.
  ///
  /// In es, this message translates to:
  /// **'Guardar como rutina'**
  String get saveAsRoutine;

  /// No description provided for @routineDayNameLabel.
  ///
  /// In es, this message translates to:
  /// **'Nombre del día'**
  String get routineDayNameLabel;

  /// No description provided for @routineNameLabel.
  ///
  /// In es, this message translates to:
  /// **'Nombre de la rutina'**
  String get routineNameLabel;

  /// No description provided for @defaultRoutineName.
  ///
  /// In es, this message translates to:
  /// **'Mi rutina'**
  String get defaultRoutineName;

  /// No description provided for @addToRoutineOption.
  ///
  /// In es, this message translates to:
  /// **'Agregar como día a «{name}»'**
  String addToRoutineOption(String name);

  /// No description provided for @newRoutineOption.
  ///
  /// In es, this message translates to:
  /// **'Crear una rutina nueva'**
  String get newRoutineOption;

  /// No description provided for @routineDaySaved.
  ///
  /// In es, this message translates to:
  /// **'Guardado en «{name}»'**
  String routineDaySaved(String name);

  /// No description provided for @myRoutines.
  ///
  /// In es, this message translates to:
  /// **'Mis rutinas'**
  String get myRoutines;

  /// No description provided for @routineDayCount.
  ///
  /// In es, this message translates to:
  /// **'{count, plural, =1{1 día} other{{count} días}}'**
  String routineDayCount(int count);

  /// No description provided for @routineInUse.
  ///
  /// In es, this message translates to:
  /// **'En uso'**
  String get routineInUse;

  /// No description provided for @useRoutine.
  ///
  /// In es, this message translates to:
  /// **'Usar esta rutina'**
  String get useRoutine;

  /// No description provided for @routineActivated.
  ///
  /// In es, this message translates to:
  /// **'Ahora usas «{name}»'**
  String routineActivated(String name);

  /// No description provided for @deleteRoutine.
  ///
  /// In es, this message translates to:
  /// **'Borrar rutina'**
  String get deleteRoutine;

  /// No description provided for @deleteRoutineConfirmTitle.
  ///
  /// In es, this message translates to:
  /// **'¿Borrar «{name}»?'**
  String deleteRoutineConfirmTitle(String name);

  /// No description provided for @deleteRoutineConfirmBody.
  ///
  /// In es, this message translates to:
  /// **'Los entrenamientos que ya hiciste no se borran.'**
  String get deleteRoutineConfirmBody;

  /// No description provided for @removeDay.
  ///
  /// In es, this message translates to:
  /// **'Quitar este día'**
  String get removeDay;

  /// No description provided for @removeDayConfirmTitle.
  ///
  /// In es, this message translates to:
  /// **'¿Quitar «{name}» de la rutina?'**
  String removeDayConfirmTitle(String name);

  /// No description provided for @removeDayConfirmBody.
  ///
  /// In es, this message translates to:
  /// **'Los entrenamientos que ya hiciste no se borran.'**
  String get removeDayConfirmBody;

  /// No description provided for @remove.
  ///
  /// In es, this message translates to:
  /// **'Quitar'**
  String get remove;

  /// No description provided for @noSavedRoutines.
  ///
  /// In es, this message translates to:
  /// **'Todavía no tienes rutinas guardadas.'**
  String get noSavedRoutines;

  /// No description provided for @saveRoutineButton.
  ///
  /// In es, this message translates to:
  /// **'Guardar rutina'**
  String get saveRoutineButton;

  /// No description provided for @analysisTitle.
  ///
  /// In es, this message translates to:
  /// **'Cómo te fue'**
  String get analysisTitle;

  /// No description provided for @analysisImproved.
  ///
  /// In es, this message translates to:
  /// **'Mejoraste en {improved} de {total, plural, =1{1 ejercicio} other{{total} ejercicios}}'**
  String analysisImproved(int improved, int total);

  /// No description provided for @analysisRecords.
  ///
  /// In es, this message translates to:
  /// **'{count, plural, =1{1 récord nuevo} other{{count} récords nuevos}}'**
  String analysisRecords(int count);

  /// No description provided for @insightFirstTime.
  ///
  /// In es, this message translates to:
  /// **'Primera vez: esta es tu marca a superar'**
  String get insightFirstTime;

  /// No description provided for @insightRecord.
  ///
  /// In es, this message translates to:
  /// **'¡Nuevo récord! {value}'**
  String insightRecord(String value);

  /// No description provided for @insightBetter.
  ///
  /// In es, this message translates to:
  /// **'Mejor que la vez pasada ({diff})'**
  String insightBetter(String diff);

  /// No description provided for @insightSame.
  ///
  /// In es, this message translates to:
  /// **'Igual que la vez pasada ({value})'**
  String insightSame(String value);

  /// No description provided for @insightWorse.
  ///
  /// In es, this message translates to:
  /// **'Menos que la vez pasada ({value}). Un mal día pasa: descansa y come bien.'**
  String insightWorse(String value);

  /// No description provided for @insightIncreaseWeight.
  ///
  /// In es, this message translates to:
  /// **'Hiciste {reps} reps en todas las series: la próxima vez prueba con {weight}'**
  String insightIncreaseWeight(int reps, String weight);

  /// No description provided for @insightMakeItHarder.
  ///
  /// In es, this message translates to:
  /// **'Hiciste {reps} reps o más en todas las series: la próxima vez haz más o prueba una variante más difícil'**
  String insightMakeItHarder(int reps);

  /// No description provided for @insightMissedSets.
  ///
  /// In es, this message translates to:
  /// **'Hiciste {done} de {target} series'**
  String insightMissedSets(int done, int target);

  /// No description provided for @setWeightReps.
  ///
  /// In es, this message translates to:
  /// **'{weight} × {reps}'**
  String setWeightReps(String weight, int reps);

  /// No description provided for @analysisFooter.
  ///
  /// In es, this message translates to:
  /// **'Análisis automático: funciona sin internet.'**
  String get analysisFooter;

  /// No description provided for @biggieAltReady.
  ///
  /// In es, this message translates to:
  /// **'Biggie, la mascota, listo para entrenar'**
  String get biggieAltReady;

  /// No description provided for @biggieAltLetsGo.
  ///
  /// In es, this message translates to:
  /// **'Biggie, la mascota, celebrando con la boca abierta'**
  String get biggieAltLetsGo;

  /// No description provided for @biggieAltOutOfBreath.
  ///
  /// In es, this message translates to:
  /// **'Biggie, la mascota, sin aire y sudando'**
  String get biggieAltOutOfBreath;

  /// No description provided for @biggieAltStreak.
  ///
  /// In es, this message translates to:
  /// **'Biggie, la mascota, con estrellas en los ojos'**
  String get biggieAltStreak;

  /// No description provided for @biggieHomeNextDay.
  ///
  /// In es, this message translates to:
  /// **'¡Epa! Hoy toca {day}. Yo ya calenté… creo.'**
  String biggieHomeNextDay(String day);

  /// No description provided for @biggieHomeStreak.
  ///
  /// In es, this message translates to:
  /// **'{weeks, plural, =1{¡Ya entrenaste esta semana! Estás más papeado que yo.} other{¡{weeks} semanas seguidas! Estás más papeado que yo.}}'**
  String biggieHomeStreak(int weeks);

  /// No description provided for @biggieHomeMissed.
  ///
  /// In es, this message translates to:
  /// **'Te extrañé en el gym. ¿Le damos suave hoy?'**
  String get biggieHomeMissed;

  /// No description provided for @biggieWorkoutDone.
  ///
  /// In es, this message translates to:
  /// **'¡Eso es! Me dejaste sin aire y yo solo estaba mirando.'**
  String get biggieWorkoutDone;

  /// No description provided for @biggieNewRecord.
  ///
  /// In es, this message translates to:
  /// **'¡Rompiste un récord! Estás más papeado que yo.'**
  String get biggieNewRecord;
}

class _AppLocalizationsDelegate
    extends LocalizationsDelegate<AppLocalizations> {
  const _AppLocalizationsDelegate();

  @override
  Future<AppLocalizations> load(Locale locale) {
    return SynchronousFuture<AppLocalizations>(lookupAppLocalizations(locale));
  }

  @override
  bool isSupported(Locale locale) =>
      <String>['es'].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'es':
      return AppLocalizationsEs();
  }

  throw FlutterError(
    'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
    'an issue with the localizations generation tool. Please file an issue '
    'on GitHub with a reproducible sample app and the gen-l10n configuration '
    'that was used.',
  );
}
