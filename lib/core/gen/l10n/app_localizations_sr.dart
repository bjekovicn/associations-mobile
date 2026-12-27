// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Serbian (`sr`).
class AppLocalizationsSr extends AppLocalizations {
  AppLocalizationsSr([String locale = 'sr']) : super(locale);

  @override
  String get touchControl => 'Dodir';

  @override
  String get motionControl => 'Pokret';

  @override
  String get startGame => 'Počni Igru';

  @override
  String get customGame => 'Prilagođeno';

  @override
  String get randomGame => 'Nasumično';

  @override
  String get categories => 'Kategorije';

  @override
  String get cancel => 'Poništi';

  @override
  String get categoriesInfo =>
      'Odaberi željene kategorije za igru pritiskom na određenu kategoriju u nastavku. U slučaju da nijedna kategorija nije izabrana koristiće se nasumičan izbor.';

  @override
  String get selectGameDuration => 'Izaberi vreme trajanja igre';

  @override
  String get settings => 'Postavke';

  @override
  String get selectControlsForGame =>
      'Izaberi kontrole koje ćeš koristiti tokom igre';

  @override
  String get selectLanguage => 'Izaberi jezik';

  @override
  String get noSound => 'Bez zvuka';

  @override
  String get withSound => 'Sa zvukom';

  @override
  String get enableSoundEffect =>
      'Omogući zvučni efekat prilikom svakog odgovora';

  @override
  String get enableDescription => 'Prikaži korisne opise tokom igre';

  @override
  String get off => 'Isključeno';

  @override
  String get on => 'Uključeno';

  @override
  String get back => 'Nazad';

  @override
  String get shareYourOpinion =>
      'Podeli sa nama svoje mišljenje o Asocijacijama!';

  @override
  String get yourVoiceMatters => 'Tvoj glas je veoma bitan za nas!';

  @override
  String get bestExperience =>
      'Želimo da igranje Asocijacija bude najbolje moguće iskustvo za tebe i tvoje društvo. Zato nam je tvoje iskreno mišljenje izuzetno važno!';

  @override
  String get whatCanYouSuggest => 'Šta sve možeš da nam predložiš?';

  @override
  String get suggestionsExamples =>
      'Bilo da je reč o dodavanju novih kategorija, poboljšanju postojećih pojmova iz kategorija, ispravkama, ili idejama za skroz nove funkcije – pažljivo te slušamo!';

  @override
  String get feedbackHint =>
      'Opiši svoj predlog, problem ili možda uputi konstruktivnu kritiku - na primer: \"Dodajte novu kategoriju Poznate ličnosti...\"';

  @override
  String get sendSuggestion => 'Pošalji predlog';

  @override
  String get successfullySent => 'Uspešno poslato.';

  @override
  String get errorSendingFeedback => 'Došlo je do greške pri slanju prijave';

  @override
  String get gameStartsSoon =>
      'Igra uskoro počinje\nDrži telefon u visini čela';

  @override
  String get tiltInstructions =>
      'Nagni NAPRED za TAČNO,\nili NAZAD za NETAČNO.';

  @override
  String get touchInstructions =>
      'Klikni na ZELENO za TAČNO,\nili na CRVENO za NETAČNO.';

  @override
  String get correct => 'Tačno';

  @override
  String get incorrect => 'Netačno';

  @override
  String get report => 'Prijavi';

  @override
  String get reportAssociationError => 'Prijavi grešku u asocijaciji:';

  @override
  String get reportErrorHint =>
      'Opišite u čemu je problem – na primer: netačan naziv, pogrešna kategorija, greška u kucanju...';

  @override
  String get send => 'Pošalji';

  @override
  String get errorReportSuccess => 'Uspešno prijavljena greška u asocijaciji';

  @override
  String get errorReportFailed => 'Došlo je do greške pri slanju prijave';

  @override
  String get rateOurGame => 'Oceni našu igru';

  @override
  String get rateGameHint =>
      'Reci nam šta nije u redu i pomozi nam da to rešimo zajedničkim snagama.\nPotrudi se da nam pošalješ konstruktivnu kritiku ili predlog da bismo mogli unaprediti dosadašnje rešenje.';

  @override
  String get cancelAction => 'Odustani';

  @override
  String get continueAction => 'Nastavi';

  @override
  String get submit => 'Pošalji';

  @override
  String get errorOccurred => 'Došlo je do greške!';

  @override
  String get selectGameTime => 'Izaberi vreme trajanja igre';

  @override
  String get errorInAssociation =>
      'Ako ste primetili grešku u nazivu asocijacije ili možda neodgovarajuću kategoriju, prijavite je pritiskom na dugme \'Prijavi\'.';

  @override
  String get noDataFound => 'Nema pronađenih podataka...';

  @override
  String get loadingDataTitle => 'Molimo sačekajte';

  @override
  String get loadingDataMessage =>
      'Učitavamo sve asocijacije i kategorije. Budite strpljivi.';

  @override
  String get loadingDataDuration => 'Ovo može potrajati i do jednog minuta.';

  @override
  String get adPrivacy => 'Privatnost reklama';

  @override
  String get gameReminders => 'Podsetnici za igru';

  @override
  String get reminderChannelName => 'Podsetnici';

  @override
  String get reminderChannelDescription =>
      'Podsetnik posle nekoliko dana bez igre';

  @override
  String get reminderTitle1 => 'Vreme je za Asocijacije?';

  @override
  String get reminderBody1 => 'Okupi društvo i odigrajte jednu rundu.';

  @override
  String get reminderTitle2 => 'Jedna brza runda?';

  @override
  String get reminderBody2 => 'Treba ti samo telefon i par prijatelja.';

  @override
  String get reminderTitle3 => 'Asocijacije su spremne kad i ti';

  @override
  String get reminderBody3 =>
      'Izaberi kategorije i pokreni rundu kad god poželiš.';

  @override
  String get otherGameLabel => 'Naša nova igra';

  @override
  String get otherGamePlay => 'Probaj';

  @override
  String get locked => 'Zaključano';

  @override
  String openUntil(Object time) {
    return 'do $time';
  }

  @override
  String lockedCategoriesInfo(Object hours) {
    return 'Zaključane kategorije otključavaš na $hours sata kada pogledaš reklamu.';
  }

  @override
  String unlockText(Object hours) {
    return 'Pogledaj reklamu do kraja i ova kategorija je otključana naredna $hours sata.';
  }

  @override
  String unlockButton(Object hours) {
    return 'Otključaj na $hours sata';
  }

  @override
  String get unlockNoAd =>
      'Reklama trenutno nije dostupna. Proveri internet i pokušaj ponovo.';

  @override
  String get unlockClosedEarly =>
      'Reklama nije odgledana do kraja, pa kategorija ostaje zaključana.';
}
