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
  /// **'Algo salió mal. Intenta de nuevo.'**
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

  /// No description provided for @kgColumn.
  ///
  /// In es, this message translates to:
  /// **'Kg'**
  String get kgColumn;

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

  /// No description provided for @weightKgLabel.
  ///
  /// In es, this message translates to:
  /// **'Peso (kg)'**
  String get weightKgLabel;

  /// No description provided for @repsLabel.
  ///
  /// In es, this message translates to:
  /// **'Repeticiones'**
  String get repsLabel;

  /// No description provided for @bodyweightHint.
  ///
  /// In es, this message translates to:
  /// **'0 kg = peso corporal'**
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

  /// No description provided for @volumeKg.
  ///
  /// In es, this message translates to:
  /// **'{volume} kg'**
  String volumeKg(String volume);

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
