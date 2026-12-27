// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for German (`de`).
class AppLocalizationsDe extends AppLocalizations {
  AppLocalizationsDe([String locale = 'de']) : super(locale);

  @override
  String get touchControl => 'Berührung';

  @override
  String get motionControl => 'Bewegung';

  @override
  String get startGame => 'Spiel starten';

  @override
  String get customGame => 'Benutzerdefiniert';

  @override
  String get randomGame => 'Zufällig';

  @override
  String get categories => 'Kategorien';

  @override
  String get cancel => 'Abbrechen';

  @override
  String get categoriesInfo =>
      'Wählen Sie die gewünschten Kategorien durch Antippen einer bestimmten Kategorie unten aus. Falls keine Kategorie ausgewählt wird, erfolgt eine zufällige Auswahl.';

  @override
  String get selectGameDuration => 'Wählen Sie die Spieldauer';

  @override
  String get settings => 'Einstellungen';

  @override
  String get selectControlsForGame =>
      'Wählen Sie die Steuerelemente aus, die Sie während des Spiels verwenden möchten';

  @override
  String get selectLanguage => 'Wählen Sie die Sprache';

  @override
  String get noSound => 'Ohne Ton';

  @override
  String get withSound => 'Mit Ton';

  @override
  String get enableSoundEffect =>
      'Aktivieren Sie Soundeffekte für jede Antwort';

  @override
  String get enableDescription => 'Hilfreiche Beschreibungen im Spiel anzeigen';

  @override
  String get off => 'Aus';

  @override
  String get on => 'An';

  @override
  String get back => 'Zurück';

  @override
  String get shareYourOpinion =>
      'Teilen Sie uns Ihre Meinung zu Assoziationen mit!';

  @override
  String get yourVoiceMatters => 'Deine Stimme ist uns sehr wichtig!';

  @override
  String get bestExperience =>
      'Wir möchten, dass das Spielen von Assoziationen das beste mögliche Erlebnis für Sie und Ihre Gruppe ist. Deshalb ist Ihre ehrliche Meinung für uns äußerst wichtig!';

  @override
  String get whatCanYouSuggest => 'Was können Sie uns alles vorschlagen?';

  @override
  String get suggestionsExamples =>
      'Ob es sich um neue Kategorien, Verbesserungen bestehender Konzepte, Korrektionen oder neue Funktionen handelt – wir hören sorgfältig zu!';

  @override
  String get feedbackHint =>
      'Beschreiben Sie Ihren Vorschlag, Problem oder konstruktive Kritik - zum Beispiel: \"Neue Kategorie Berühmte Persönlichkeiten hinzufügen...\"';

  @override
  String get sendSuggestion => 'Vorschlag senden';

  @override
  String get successfullySent => 'Erfolgreich versendet.';

  @override
  String get errorSendingFeedback => 'Fehler beim Senden des Berichts';

  @override
  String get gameStartsSoon =>
      'Das Spiel beginnt in Kürze\nHalten Sie das Telefon auf Kopfhöhe';

  @override
  String get tiltInstructions =>
      'Nach VORNE neigen für RICHTIG,\noder nach HINTEN für FALSCH.';

  @override
  String get touchInstructions =>
      'Klicken Sie auf GRÜN für RICHTIG,\noder auf ROT für FALSCH.';

  @override
  String get correct => 'Richtig';

  @override
  String get incorrect => 'Falsch';

  @override
  String get report => 'Melden';

  @override
  String get reportAssociationError => 'Fehler in der Assoziation melden:';

  @override
  String get reportErrorHint =>
      'Beschreiben Sie das Problem – zum Beispiel: falscher Name, falsche Kategorie, Tippfehler...';

  @override
  String get send => 'Senden';

  @override
  String get errorReportSuccess =>
      'Fehler in der Assoziation erfolgreich gemeldet';

  @override
  String get errorReportFailed => 'Fehler beim Senden des Berichts';

  @override
  String get rateOurGame => 'Bewerten Sie unser Spiel';

  @override
  String get rateGameHint =>
      'Sagen Sie uns, was nicht stimmt, und helfen Sie uns, das gemeinsam zu lösen.\nBemühen Sie sich, uns konstruktive Kritik oder einen Vorschlag zu geben, um unsere bisherige Lösung zu verbessern.';

  @override
  String get cancelAction => 'Abbrechen';

  @override
  String get continueAction => 'Fortfahren';

  @override
  String get submit => 'Absenden';

  @override
  String get errorOccurred => 'Ein Fehler ist aufgetreten!';

  @override
  String get selectGameTime => 'Wählen Sie die Spieldauer';

  @override
  String get errorInAssociation =>
      'Falls Sie einen Fehler im Namen der Assoziation oder einer unangemessenen Kategorie bemerkt haben, melden Sie ihn durch Drücken der Schaltfläche \'Melden\'.';

  @override
  String get noDataFound => 'Keine Daten gefunden...';

  @override
  String get loadingDataTitle => 'Bitte warten';

  @override
  String get loadingDataMessage =>
      'Wir laden alle Assoziationen und Kategorien. Bitte haben Sie Geduld.';

  @override
  String get loadingDataDuration => 'Dies kann bis zu einer Minute dauern.';

  @override
  String get adPrivacy => 'Werbe-Datenschutz';

  @override
  String get gameReminders => 'Erinnerungen ans Spielen';

  @override
  String get reminderChannelName => 'Erinnerungen';

  @override
  String get reminderChannelDescription =>
      'Eine Erinnerung nach ein paar Tagen ohne Spiel';

  @override
  String get reminderTitle1 => 'Zeit für Assoziationen?';

  @override
  String get reminderBody1 =>
      'Holen Sie Ihre Freunde zusammen und spielen Sie eine Runde.';

  @override
  String get reminderTitle2 => 'Lust auf eine schnelle Runde?';

  @override
  String get reminderBody2 =>
      'Sie brauchen nur Ihr Handy und ein paar Freunde.';

  @override
  String get reminderTitle3 => 'Assoziationen ist bereit, wenn Sie es sind';

  @override
  String get reminderBody3 =>
      'Wählen Sie Ihre Kategorien und starten Sie eine Runde, wann immer Sie möchten.';

  @override
  String get otherGameLabel => 'Unser neues Spiel';

  @override
  String get otherGamePlay => 'Testen';

  @override
  String get locked => 'Gesperrt';

  @override
  String openUntil(Object time) {
    return 'bis $time';
  }

  @override
  String lockedCategoriesInfo(Object hours) {
    return 'Sieh dir eine Werbung an, um eine gesperrte Kategorie für $hours Stunden freizuschalten.';
  }

  @override
  String unlockText(Object hours) {
    return 'Sieh dir eine Werbung bis zum Ende an und diese Kategorie ist für die nächsten $hours Stunden frei.';
  }

  @override
  String unlockButton(Object hours) {
    return 'Für $hours Stunden freischalten';
  }

  @override
  String get unlockNoAd =>
      'Gerade ist keine Werbung verfügbar. Prüfe deine Internetverbindung und versuche es erneut.';

  @override
  String get unlockClosedEarly =>
      'Die Werbung wurde zu früh geschlossen, die Kategorie bleibt gesperrt.';
}
