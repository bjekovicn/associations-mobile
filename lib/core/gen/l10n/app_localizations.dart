import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/intl.dart' as intl;

import 'app_localizations_de.dart';
import 'app_localizations_en.dart';
import 'app_localizations_es.dart';
import 'app_localizations_fr.dart';
import 'app_localizations_it.dart';
import 'app_localizations_no.dart';
import 'app_localizations_sr.dart';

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
  /// GlobalMaterialLocalizations.delegate, GlobalCupertinoLocalizations.delegate,
  /// and GlobalWidgetsLocalizations.delegate.
  ///
  /// Additional delegates can be added by appending to this list in
  /// MaterialApp. This list does not have to be used at all if a custom list
  /// of delegates is preferred or required.
  static const List<LocalizationsDelegate<dynamic>> localizationsDelegates =
      <LocalizationsDelegate<dynamic>>[
    delegate,
    GlobalMaterialLocalizations.delegate,
    GlobalCupertinoLocalizations.delegate,
    GlobalWidgetsLocalizations.delegate,
  ];

  /// A list of this localizations delegate's supported locales.
  static const List<Locale> supportedLocales = <Locale>[
    Locale('de'),
    Locale('en'),
    Locale('es'),
    Locale('fr'),
    Locale('it'),
    Locale('no'),
    Locale('sr')
  ];

  /// No description provided for @touchControl.
  ///
  /// In en, this message translates to:
  /// **'Touch'**
  String get touchControl;

  /// No description provided for @motionControl.
  ///
  /// In en, this message translates to:
  /// **'Motion'**
  String get motionControl;

  /// No description provided for @startGame.
  ///
  /// In en, this message translates to:
  /// **'Start Game'**
  String get startGame;

  /// No description provided for @customGame.
  ///
  /// In en, this message translates to:
  /// **'Custom'**
  String get customGame;

  /// No description provided for @randomGame.
  ///
  /// In en, this message translates to:
  /// **'Random'**
  String get randomGame;

  /// No description provided for @categories.
  ///
  /// In en, this message translates to:
  /// **'Categories'**
  String get categories;

  /// No description provided for @cancel.
  ///
  /// In en, this message translates to:
  /// **'Cancel'**
  String get cancel;

  /// No description provided for @categoriesInfo.
  ///
  /// In en, this message translates to:
  /// **'Select the categories you want by tapping on a specific category below. If no category is selected, a random selection will be used.'**
  String get categoriesInfo;

  /// No description provided for @selectGameDuration.
  ///
  /// In en, this message translates to:
  /// **'Select game duration'**
  String get selectGameDuration;

  /// No description provided for @settings.
  ///
  /// In en, this message translates to:
  /// **'Settings'**
  String get settings;

  /// No description provided for @selectControlsForGame.
  ///
  /// In en, this message translates to:
  /// **'Select the controls you will use during the game'**
  String get selectControlsForGame;

  /// No description provided for @selectLanguage.
  ///
  /// In en, this message translates to:
  /// **'Select language'**
  String get selectLanguage;

  /// No description provided for @noSound.
  ///
  /// In en, this message translates to:
  /// **'No Sound'**
  String get noSound;

  /// No description provided for @withSound.
  ///
  /// In en, this message translates to:
  /// **'With Sound'**
  String get withSound;

  /// No description provided for @enableSoundEffect.
  ///
  /// In en, this message translates to:
  /// **'Enable sound effect on each answer'**
  String get enableSoundEffect;

  /// No description provided for @enableDescription.
  ///
  /// In en, this message translates to:
  /// **'Show helpful descriptions during the game'**
  String get enableDescription;

  /// No description provided for @off.
  ///
  /// In en, this message translates to:
  /// **'Off'**
  String get off;

  /// No description provided for @on.
  ///
  /// In en, this message translates to:
  /// **'On'**
  String get on;

  /// No description provided for @back.
  ///
  /// In en, this message translates to:
  /// **'Back'**
  String get back;

  /// No description provided for @shareYourOpinion.
  ///
  /// In en, this message translates to:
  /// **'Share your opinion about Associations with us!'**
  String get shareYourOpinion;

  /// No description provided for @yourVoiceMatters.
  ///
  /// In en, this message translates to:
  /// **'Your voice is very important to us!'**
  String get yourVoiceMatters;

  /// No description provided for @bestExperience.
  ///
  /// In en, this message translates to:
  /// **'We want playing Associations to be the best possible experience for you and your group. That\'s why your honest opinion is extremely important to us!'**
  String get bestExperience;

  /// No description provided for @whatCanYouSuggest.
  ///
  /// In en, this message translates to:
  /// **'What can you suggest to us?'**
  String get whatCanYouSuggest;

  /// No description provided for @suggestionsExamples.
  ///
  /// In en, this message translates to:
  /// **'Whether it\'s adding new categories, improving existing concepts from categories, corrections, or ideas for completely new features – we listen carefully!'**
  String get suggestionsExamples;

  /// No description provided for @feedbackHint.
  ///
  /// In en, this message translates to:
  /// **'Describe your suggestion, problem, or perhaps give constructive criticism - for example: \'Add a new category Famous Personalities...\''**
  String get feedbackHint;

  /// No description provided for @sendSuggestion.
  ///
  /// In en, this message translates to:
  /// **'Send Suggestion'**
  String get sendSuggestion;

  /// No description provided for @successfullySent.
  ///
  /// In en, this message translates to:
  /// **'Successfully sent.'**
  String get successfullySent;

  /// No description provided for @errorSendingFeedback.
  ///
  /// In en, this message translates to:
  /// **'Error sending feedback'**
  String get errorSendingFeedback;

  /// No description provided for @gameStartsSoon.
  ///
  /// In en, this message translates to:
  /// **'Game starts soon\nHold the phone at head level'**
  String get gameStartsSoon;

  /// No description provided for @tiltInstructions.
  ///
  /// In en, this message translates to:
  /// **'Tilt FORWARD for CORRECT,\nor BACKWARD for INCORRECT.'**
  String get tiltInstructions;

  /// No description provided for @touchInstructions.
  ///
  /// In en, this message translates to:
  /// **'Click on GREEN for CORRECT,\nor on RED for INCORRECT.'**
  String get touchInstructions;

  /// No description provided for @correct.
  ///
  /// In en, this message translates to:
  /// **'Correct'**
  String get correct;

  /// No description provided for @incorrect.
  ///
  /// In en, this message translates to:
  /// **'Incorrect'**
  String get incorrect;

  /// No description provided for @report.
  ///
  /// In en, this message translates to:
  /// **'Report'**
  String get report;

  /// No description provided for @reportAssociationError.
  ///
  /// In en, this message translates to:
  /// **'Report error in association:'**
  String get reportAssociationError;

  /// No description provided for @reportErrorHint.
  ///
  /// In en, this message translates to:
  /// **'Describe what the problem is – for example: wrong name, wrong category, typo...'**
  String get reportErrorHint;

  /// No description provided for @send.
  ///
  /// In en, this message translates to:
  /// **'Send'**
  String get send;

  /// No description provided for @errorReportSuccess.
  ///
  /// In en, this message translates to:
  /// **'Error in association successfully reported'**
  String get errorReportSuccess;

  /// No description provided for @errorReportFailed.
  ///
  /// In en, this message translates to:
  /// **'Error sending report'**
  String get errorReportFailed;

  /// No description provided for @rateOurGame.
  ///
  /// In en, this message translates to:
  /// **'Rate our game'**
  String get rateOurGame;

  /// No description provided for @rateGameHint.
  ///
  /// In en, this message translates to:
  /// **'Tell us what\'s wrong and help us fix it together.\nTry to send us constructive criticism or suggestions so we can improve our solution.'**
  String get rateGameHint;

  /// No description provided for @cancelAction.
  ///
  /// In en, this message translates to:
  /// **'Cancel'**
  String get cancelAction;

  /// No description provided for @continueAction.
  ///
  /// In en, this message translates to:
  /// **'Continue'**
  String get continueAction;

  /// No description provided for @submit.
  ///
  /// In en, this message translates to:
  /// **'Submit'**
  String get submit;

  /// No description provided for @errorOccurred.
  ///
  /// In en, this message translates to:
  /// **'Error Occurred!'**
  String get errorOccurred;

  /// No description provided for @selectGameTime.
  ///
  /// In en, this message translates to:
  /// **'Select game duration'**
  String get selectGameTime;

  /// No description provided for @errorInAssociation.
  ///
  /// In en, this message translates to:
  /// **'If you notice an error in the name of an association or perhaps an inappropriate category, report it by clicking the \'Report\' button.'**
  String get errorInAssociation;

  /// No description provided for @noDataFound.
  ///
  /// In en, this message translates to:
  /// **'No data found...'**
  String get noDataFound;

  /// No description provided for @loadingDataTitle.
  ///
  /// In en, this message translates to:
  /// **'Please wait'**
  String get loadingDataTitle;

  /// No description provided for @loadingDataMessage.
  ///
  /// In en, this message translates to:
  /// **'We are loading all associations and categories. Please be patient.'**
  String get loadingDataMessage;

  /// No description provided for @loadingDataDuration.
  ///
  /// In en, this message translates to:
  /// **'This may take up to a minute.'**
  String get loadingDataDuration;

  /// No description provided for @adPrivacy.
  ///
  /// In en, this message translates to:
  /// **'Ad privacy'**
  String get adPrivacy;

  /// No description provided for @gameReminders.
  ///
  /// In en, this message translates to:
  /// **'Reminders to play'**
  String get gameReminders;

  /// No description provided for @reminderChannelName.
  ///
  /// In en, this message translates to:
  /// **'Reminders'**
  String get reminderChannelName;

  /// No description provided for @reminderChannelDescription.
  ///
  /// In en, this message translates to:
  /// **'A reminder after a few days without playing'**
  String get reminderChannelDescription;

  /// No description provided for @reminderTitle1.
  ///
  /// In en, this message translates to:
  /// **'Time for Associations?'**
  String get reminderTitle1;

  /// No description provided for @reminderBody1.
  ///
  /// In en, this message translates to:
  /// **'Gather your friends and play a round.'**
  String get reminderBody1;

  /// No description provided for @reminderTitle2.
  ///
  /// In en, this message translates to:
  /// **'Up for a quick round?'**
  String get reminderTitle2;

  /// No description provided for @reminderBody2.
  ///
  /// In en, this message translates to:
  /// **'All you need is your phone and a few friends.'**
  String get reminderBody2;

  /// No description provided for @reminderTitle3.
  ///
  /// In en, this message translates to:
  /// **'Associations is ready when you are'**
  String get reminderTitle3;

  /// No description provided for @reminderBody3.
  ///
  /// In en, this message translates to:
  /// **'Pick your categories and start a round whenever you like.'**
  String get reminderBody3;

  /// No description provided for @otherGameLabel.
  ///
  /// In en, this message translates to:
  /// **'Our new game'**
  String get otherGameLabel;

  /// No description provided for @otherGamePlay.
  ///
  /// In en, this message translates to:
  /// **'Try it'**
  String get otherGamePlay;

  /// No description provided for @locked.
  ///
  /// In en, this message translates to:
  /// **'Locked'**
  String get locked;

  /// No description provided for @openUntil.
  ///
  /// In en, this message translates to:
  /// **'until {time}'**
  String openUntil(Object time);

  /// No description provided for @lockedCategoriesInfo.
  ///
  /// In en, this message translates to:
  /// **'Watch an ad to unlock a locked category for {hours} hours.'**
  String lockedCategoriesInfo(Object hours);

  /// No description provided for @unlockText.
  ///
  /// In en, this message translates to:
  /// **'Watch an ad to the end and this category is unlocked for the next {hours} hours.'**
  String unlockText(Object hours);

  /// No description provided for @unlockButton.
  ///
  /// In en, this message translates to:
  /// **'Unlock for {hours} hours'**
  String unlockButton(Object hours);

  /// No description provided for @unlockNoAd.
  ///
  /// In en, this message translates to:
  /// **'No ad is available right now. Check your internet connection and try again.'**
  String get unlockNoAd;

  /// No description provided for @unlockClosedEarly.
  ///
  /// In en, this message translates to:
  /// **'The ad was closed too early, so the category stays locked.'**
  String get unlockClosedEarly;
}

class _AppLocalizationsDelegate
    extends LocalizationsDelegate<AppLocalizations> {
  const _AppLocalizationsDelegate();

  @override
  Future<AppLocalizations> load(Locale locale) {
    return SynchronousFuture<AppLocalizations>(lookupAppLocalizations(locale));
  }

  @override
  bool isSupported(Locale locale) => <String>[
        'de',
        'en',
        'es',
        'fr',
        'it',
        'no',
        'sr'
      ].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'de':
      return AppLocalizationsDe();
    case 'en':
      return AppLocalizationsEn();
    case 'es':
      return AppLocalizationsEs();
    case 'fr':
      return AppLocalizationsFr();
    case 'it':
      return AppLocalizationsIt();
    case 'no':
      return AppLocalizationsNo();
    case 'sr':
      return AppLocalizationsSr();
  }

  throw FlutterError(
      'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
      'an issue with the localizations generation tool. Please file an issue '
      'on GitHub with a reproducible sample app and the gen-l10n configuration '
      'that was used.');
}
