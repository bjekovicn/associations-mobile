// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Italian (`it`).
class AppLocalizationsIt extends AppLocalizations {
  AppLocalizationsIt([String locale = 'it']) : super(locale);

  @override
  String get touchControl => 'Tocco';

  @override
  String get motionControl => 'Movimento';

  @override
  String get startGame => 'Inizia il Gioco';

  @override
  String get customGame => 'Personalizzato';

  @override
  String get randomGame => 'Casuale';

  @override
  String get categories => 'Categorie';

  @override
  String get cancel => 'Annulla';

  @override
  String get categoriesInfo =>
      'Seleziona le categorie desiderate toccando una categoria specifica qui sotto. Se non viene selezionata nessuna categoria, verrà utilizzata una selezione casuale.';

  @override
  String get selectGameDuration => 'Seleziona la durata del gioco';

  @override
  String get settings => 'Impostazioni';

  @override
  String get selectControlsForGame =>
      'Seleziona i controlli che utilizzerai durante il gioco';

  @override
  String get selectLanguage => 'Seleziona la lingua';

  @override
  String get noSound => 'Senza suono';

  @override
  String get withSound => 'Con suono';

  @override
  String get enableSoundEffect => 'Attiva l\'effetto sonoro ad ogni risposta';

  @override
  String get enableDescription => 'Mostra descrizioni utili durante il gioco';

  @override
  String get off => 'Disattivato';

  @override
  String get on => 'Attivato';

  @override
  String get back => 'Indietro';

  @override
  String get shareYourOpinion =>
      'Condividi la tua opinione su Associazioni con noi!';

  @override
  String get yourVoiceMatters => 'La tua voce è molto importante per noi!';

  @override
  String get bestExperience =>
      'Vogliamo che giocare ad Associazioni sia la migliore esperienza possibile per te e il tuo gruppo. Ecco perché la tua opinione sincera è estremamente importante per noi!';

  @override
  String get whatCanYouSuggest => 'Cosa puoi suggerirci?';

  @override
  String get suggestionsExamples =>
      'Che si tratti di aggiungere nuove categorie, migliorare concetti esistenti, correzioni o idee per nuove funzionalità – ti ascoltiamo attentamente!';

  @override
  String get feedbackHint =>
      'Descrivi il tuo suggerimento, problema o magari una critica costruttiva - ad esempio: \'Aggiungere una nuova categoria Personaggi Famosi...\'';

  @override
  String get sendSuggestion => 'Invia Suggerimento';

  @override
  String get successfullySent => 'Inviato con successo.';

  @override
  String get errorSendingFeedback => 'Errore nell\'invio del feedback';

  @override
  String get gameStartsSoon =>
      'Il gioco inizia presto\nTieni il telefono all\'altezza della testa';

  @override
  String get tiltInstructions =>
      'Inclina in AVANTI per CORRETTO,\no all\'INDIETRO per SBAGLIATO.';

  @override
  String get touchInstructions =>
      'Clicca su VERDE per CORRETTO,\no su ROSSO per SBAGLIATO.';

  @override
  String get correct => 'Corretto';

  @override
  String get incorrect => 'Sbagliato';

  @override
  String get report => 'Segnala';

  @override
  String get reportAssociationError => 'Segnala un errore nell\'associazione:';

  @override
  String get reportErrorHint =>
      'Descrivi qual è il problema – ad esempio: nome sbagliato, categoria errata, errore di battitura...';

  @override
  String get send => 'Invia';

  @override
  String get errorReportSuccess =>
      'Errore nell\'associazione segnalato con successo';

  @override
  String get errorReportFailed => 'Errore nell\'invio della segnalazione';

  @override
  String get rateOurGame => 'Valuta il nostro gioco';

  @override
  String get rateGameHint =>
      'Dicci cosa non va e aiutaci a risolverlo insieme.\nCerca di inviarci una critica costruttiva o un suggerimento per migliorare la nostra soluzione.';

  @override
  String get cancelAction => 'Annulla';

  @override
  String get continueAction => 'Continua';

  @override
  String get submit => 'Invia';

  @override
  String get errorOccurred => 'Si è verificato un errore!';

  @override
  String get selectGameTime => 'Seleziona la durata del gioco';

  @override
  String get errorInAssociation =>
      'Se noti un errore nel nome di un\'associazione o una categoria inappropriata, segnalalo cliccando il pulsante \'Segnala\'.';

  @override
  String get noDataFound => 'Nessun dato trovato...';

  @override
  String get loadingDataTitle => 'Attendere prego';

  @override
  String get loadingDataMessage =>
      'Stiamo caricando tutte le associazioni e le categorie. Per favore sii paziente.';

  @override
  String get loadingDataDuration =>
      'Questo potrebbe richiedere fino a un minuto.';

  @override
  String get adPrivacy => 'Privacy degli annunci';

  @override
  String get gameReminders => 'Promemoria per giocare';

  @override
  String get reminderChannelName => 'Promemoria';

  @override
  String get reminderChannelDescription =>
      'Un promemoria dopo qualche giorno senza giocare';

  @override
  String get reminderTitle1 => 'È ora di Associazioni?';

  @override
  String get reminderBody1 => 'Riunisci gli amici e fate una partita.';

  @override
  String get reminderTitle2 => 'Una partita veloce?';

  @override
  String get reminderBody2 => 'Ti servono solo il telefono e qualche amico.';

  @override
  String get reminderTitle3 => 'Associazioni è pronto quando lo sei tu';

  @override
  String get reminderBody3 =>
      'Scegli le categorie e inizia una partita quando vuoi.';

  @override
  String get otherGameLabel => 'Il nostro nuovo gioco';

  @override
  String get otherGamePlay => 'Provalo';

  @override
  String get locked => 'Bloccata';

  @override
  String openUntil(Object time) {
    return 'fino alle $time';
  }

  @override
  String lockedCategoriesInfo(Object hours) {
    return 'Guarda una pubblicità per sbloccare una categoria per $hours ore.';
  }

  @override
  String unlockText(Object hours) {
    return 'Guarda una pubblicità fino alla fine e questa categoria sarà sbloccata per $hours ore.';
  }

  @override
  String unlockButton(Object hours) {
    return 'Sblocca per $hours ore';
  }

  @override
  String get unlockNoAd =>
      'Al momento non ci sono pubblicità disponibili. Controlla la connessione a internet e riprova.';

  @override
  String get unlockClosedEarly =>
      'La pubblicità è stata chiusa troppo presto, quindi la categoria resta bloccata.';
}
