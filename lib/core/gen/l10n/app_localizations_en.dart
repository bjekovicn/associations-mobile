// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get touchControl => 'Touch';

  @override
  String get motionControl => 'Motion';

  @override
  String get startGame => 'Start Game';

  @override
  String get customGame => 'Custom';

  @override
  String get randomGame => 'Random';

  @override
  String get categories => 'Categories';

  @override
  String get cancel => 'Cancel';

  @override
  String get categoriesInfo =>
      'Select the categories you want by tapping on a specific category below. If no category is selected, a random selection will be used.';

  @override
  String get selectGameDuration => 'Select game duration';

  @override
  String get settings => 'Settings';

  @override
  String get selectControlsForGame =>
      'Select the controls you will use during the game';

  @override
  String get selectLanguage => 'Select language';

  @override
  String get noSound => 'No Sound';

  @override
  String get withSound => 'With Sound';

  @override
  String get enableSoundEffect => 'Enable sound effect on each answer';

  @override
  String get enableDescription => 'Show helpful descriptions during the game';

  @override
  String get off => 'Off';

  @override
  String get on => 'On';

  @override
  String get back => 'Back';

  @override
  String get shareYourOpinion =>
      'Share your opinion about Associations with us!';

  @override
  String get yourVoiceMatters => 'Your voice is very important to us!';

  @override
  String get bestExperience =>
      'We want playing Associations to be the best possible experience for you and your group. That\'s why your honest opinion is extremely important to us!';

  @override
  String get whatCanYouSuggest => 'What can you suggest to us?';

  @override
  String get suggestionsExamples =>
      'Whether it\'s adding new categories, improving existing concepts from categories, corrections, or ideas for completely new features – we listen carefully!';

  @override
  String get feedbackHint =>
      'Describe your suggestion, problem, or perhaps give constructive criticism - for example: \'Add a new category Famous Personalities...\'';

  @override
  String get sendSuggestion => 'Send Suggestion';

  @override
  String get successfullySent => 'Successfully sent.';

  @override
  String get errorSendingFeedback => 'Error sending feedback';

  @override
  String get gameStartsSoon => 'Game starts soon\nHold the phone at head level';

  @override
  String get tiltInstructions =>
      'Tilt FORWARD for CORRECT,\nor BACKWARD for INCORRECT.';

  @override
  String get touchInstructions =>
      'Click on GREEN for CORRECT,\nor on RED for INCORRECT.';

  @override
  String get correct => 'Correct';

  @override
  String get incorrect => 'Incorrect';

  @override
  String get report => 'Report';

  @override
  String get reportAssociationError => 'Report error in association:';

  @override
  String get reportErrorHint =>
      'Describe what the problem is – for example: wrong name, wrong category, typo...';

  @override
  String get send => 'Send';

  @override
  String get errorReportSuccess => 'Error in association successfully reported';

  @override
  String get errorReportFailed => 'Error sending report';

  @override
  String get rateOurGame => 'Rate our game';

  @override
  String get rateGameHint =>
      'Tell us what\'s wrong and help us fix it together.\nTry to send us constructive criticism or suggestions so we can improve our solution.';

  @override
  String get cancelAction => 'Cancel';

  @override
  String get continueAction => 'Continue';

  @override
  String get submit => 'Submit';

  @override
  String get errorOccurred => 'Error Occurred!';

  @override
  String get selectGameTime => 'Select game duration';

  @override
  String get errorInAssociation =>
      'If you notice an error in the name of an association or perhaps an inappropriate category, report it by clicking the \'Report\' button.';

  @override
  String get noDataFound => 'No data found...';

  @override
  String get loadingDataTitle => 'Please wait';

  @override
  String get loadingDataMessage =>
      'We are loading all associations and categories. Please be patient.';

  @override
  String get loadingDataDuration => 'This may take up to a minute.';

  @override
  String get adPrivacy => 'Ad privacy';

  @override
  String get gameReminders => 'Reminders to play';

  @override
  String get reminderChannelName => 'Reminders';

  @override
  String get reminderChannelDescription =>
      'A reminder after a few days without playing';

  @override
  String get reminderTitle1 => 'Time for Associations?';

  @override
  String get reminderBody1 => 'Gather your friends and play a round.';

  @override
  String get reminderTitle2 => 'Up for a quick round?';

  @override
  String get reminderBody2 => 'All you need is your phone and a few friends.';

  @override
  String get reminderTitle3 => 'Associations is ready when you are';

  @override
  String get reminderBody3 =>
      'Pick your categories and start a round whenever you like.';

  @override
  String get otherGameLabel => 'Our new game';

  @override
  String get otherGamePlay => 'Try it';

  @override
  String get locked => 'Locked';

  @override
  String openUntil(Object time) {
    return 'until $time';
  }

  @override
  String lockedCategoriesInfo(Object hours) {
    return 'Watch an ad to unlock a locked category for $hours hours.';
  }

  @override
  String unlockText(Object hours) {
    return 'Watch an ad to the end and this category is unlocked for the next $hours hours.';
  }

  @override
  String unlockButton(Object hours) {
    return 'Unlock for $hours hours';
  }

  @override
  String get unlockNoAd =>
      'No ad is available right now. Check your internet connection and try again.';

  @override
  String get unlockClosedEarly =>
      'The ad was closed too early, so the category stays locked.';
}
