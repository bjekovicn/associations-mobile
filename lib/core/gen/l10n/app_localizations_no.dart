// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Norwegian (`no`).
class AppLocalizationsNo extends AppLocalizations {
  AppLocalizationsNo([String locale = 'no']) : super(locale);

  @override
  String get touchControl => 'Berør';

  @override
  String get motionControl => 'Bevegelse';

  @override
  String get startGame => 'Start Spill';

  @override
  String get customGame => 'Tilpasset';

  @override
  String get randomGame => 'Tilfeldig';

  @override
  String get categories => 'Kategorier';

  @override
  String get cancel => 'Avbryt';

  @override
  String get categoriesInfo =>
      'Velg kategoriene du vil ha ved å trykke på en bestemt kategori nedenfor. Hvis ingen kategori er valgt, vil et tilfeldig utvalg bli brukt.';

  @override
  String get selectGameDuration => 'Velg spillvarighet';

  @override
  String get settings => 'Innstillinger';

  @override
  String get selectControlsForGame =>
      'Velg kontrollene du vil bruke under spillet';

  @override
  String get selectLanguage => 'Velg språk';

  @override
  String get noSound => 'Ingen lyd';

  @override
  String get withSound => 'Med lyd';

  @override
  String get enableSoundEffect => 'Aktiver lydeffekt på hvert svar';

  @override
  String get enableDescription => 'Vis hjelpsomme beskrivelser under spillet';

  @override
  String get off => 'Av';

  @override
  String get on => 'På';

  @override
  String get back => 'Tilbake';

  @override
  String get shareYourOpinion => 'Del din mening om Associations med oss!';

  @override
  String get yourVoiceMatters => 'Din stemme er veldig viktig for oss!';

  @override
  String get bestExperience =>
      'Vi ønsker at det å spille Associations skal være en best mulig opplevelse for deg og gruppen din. Derfor er din ærlige mening ekstremt viktig for oss!';

  @override
  String get whatCanYouSuggest => 'Hva kan du foreslå for oss?';

  @override
  String get suggestionsExamples =>
      'Enten det er å legge til nye kategorier, forbedre eksisterende konsepter fra kategorier, korrigeringer eller ideer til helt nye funksjoner – vi lytter nøye!';

  @override
  String get feedbackHint =>
      'Beskriv forslaget ditt, problemet, eller kanskje gi konstruktiv kritikk - for eksempel: \'Legg til en ny kategori Kjente Personligheter...\'';

  @override
  String get sendSuggestion => 'Send forslag';

  @override
  String get successfullySent => 'Sendt vellykket.';

  @override
  String get errorSendingFeedback => 'Feil ved sending av tilbakemelding';

  @override
  String get gameStartsSoon =>
      'Spillet starter snart\nHold telefonen i hodehøyde';

  @override
  String get tiltInstructions =>
      'Vipp FREMOVER for RIKTIG,\neller BAKOVER for FEIL.';

  @override
  String get touchInstructions =>
      'Klikk på GRØNN for RIKTIG,\neller på RØD for FEIL.';

  @override
  String get correct => 'Riktig';

  @override
  String get incorrect => 'Feil';

  @override
  String get report => 'Rapporter';

  @override
  String get reportAssociationError => 'Rapporter feil i assosiasjon:';

  @override
  String get reportErrorHint =>
      'Beskriv hva problemet er – for eksempel: feil navn, feil kategori, skrivefeil...';

  @override
  String get send => 'Send';

  @override
  String get errorReportSuccess => 'Feil i assosiasjon rapportert vellykket';

  @override
  String get errorReportFailed => 'Feil ved sending av rapport';

  @override
  String get rateOurGame => 'Vurder spillet vårt';

  @override
  String get rateGameHint =>
      'Fortell oss hva som er galt og hjelp oss med å fikse det sammen.\nPrøv å sende oss konstruktiv kritikk eller forslag slik at vi kan forbedre løsningen vår.';

  @override
  String get cancelAction => 'Avbryt';

  @override
  String get continueAction => 'Fortsett';

  @override
  String get submit => 'Send inn';

  @override
  String get errorOccurred => 'Det oppstod en feil!';

  @override
  String get selectGameTime => 'Velg spillvarighet';

  @override
  String get errorInAssociation =>
      'Hvis du oppdager en feil i navnet på en assosiasjon eller kanskje en upassende kategori, rapporter det ved å klikke på \'Rapporter\'-knappen.';

  @override
  String get noDataFound => 'Ingen data funnet...';

  @override
  String get loadingDataTitle => 'Vennligst vent';

  @override
  String get loadingDataMessage =>
      'Vi laster inn alle assosiasjoner og kategorier. Vær tålmodig.';

  @override
  String get loadingDataDuration => 'Dette kan ta opptil ett minutt.';

  @override
  String get adPrivacy => 'Annonsepersonvern';

  @override
  String get gameReminders => 'Påminnelser om å spille';

  @override
  String get reminderChannelName => 'Påminnelser';

  @override
  String get reminderChannelDescription =>
      'En påminnelse etter noen dager uten å spille';

  @override
  String get reminderTitle1 => 'Tid for Associations?';

  @override
  String get reminderBody1 => 'Samle vennene og spill en runde.';

  @override
  String get reminderTitle2 => 'Klar for en rask runde?';

  @override
  String get reminderBody2 => 'Alt du trenger er mobilen og noen venner.';

  @override
  String get reminderTitle3 => 'Associations er klar når du er';

  @override
  String get reminderBody3 => 'Velg kategorier og start en runde når du vil.';

  @override
  String get otherGameLabel => 'Vårt nye spill';

  @override
  String get otherGamePlay => 'Prøv det';

  @override
  String get locked => 'Låst';

  @override
  String openUntil(Object time) {
    return 'til $time';
  }

  @override
  String lockedCategoriesInfo(Object hours) {
    return 'Se en annonse for å låse opp en låst kategori i $hours timer.';
  }

  @override
  String unlockText(Object hours) {
    return 'Se en annonse helt til slutten, så er denne kategorien låst opp de neste $hours timene.';
  }

  @override
  String unlockButton(Object hours) {
    return 'Lås opp i $hours timer';
  }

  @override
  String get unlockNoAd =>
      'Ingen annonse er tilgjengelig akkurat nå. Sjekk internettforbindelsen og prøv igjen.';

  @override
  String get unlockClosedEarly =>
      'Annonsen ble lukket for tidlig, så kategorien er fortsatt låst.';
}
