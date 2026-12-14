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
