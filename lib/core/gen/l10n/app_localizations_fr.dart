// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for French (`fr`).
class AppLocalizationsFr extends AppLocalizations {
  AppLocalizationsFr([String locale = 'fr']) : super(locale);

  @override
  String get touchControl => 'Tactile';

  @override
  String get motionControl => 'Mouvement';

  @override
  String get startGame => 'Démarrer le jeu';

  @override
  String get customGame => 'Personnalisé';

  @override
  String get randomGame => 'Aléatoire';

  @override
  String get categories => 'Catégories';

  @override
  String get cancel => 'Annuler';

  @override
  String get categoriesInfo =>
      'Choisissez les catégories souhaitées en appuyant sur une catégorie spécifique ci-dessous. Si aucune catégorie n\'est sélectionnée, une sélection aléatoire sera utilisée.';

  @override
  String get selectGameDuration => 'Sélectionner la durée de jeu';

  @override
  String get settings => 'Paramètres';

  @override
  String get selectControlsForGame =>
      'Choisissez les commandes à utiliser pendant le jeu';

  @override
  String get selectLanguage => 'Choisir la langue';

  @override
  String get noSound => 'Sans son';

  @override
  String get withSound => 'Avec son';

  @override
  String get enableSoundEffect => 'Activer l\'effet sonore à chaque réponse';

  @override
  String get enableDescription =>
      'Afficher des descriptions utiles pendant le jeu';

  @override
  String get off => 'Désactivé';

  @override
  String get on => 'Activé';

  @override
  String get back => 'Retour';

  @override
  String get shareYourOpinion =>
      'Partagez votre avis sur Associations avec nous !';

  @override
  String get yourVoiceMatters => 'Votre avis compte beaucoup pour nous !';

  @override
  String get bestExperience =>
      'Nous voulons que jouer à Associations soit la meilleure expérience possible pour vous et votre groupe. C\'est pourquoi votre avis honnête est extrêmement important pour nous !';

  @override
  String get whatCanYouSuggest => 'Qu\'est-ce que vous pouvez nous suggérer ?';

  @override
  String get suggestionsExamples =>
      'Que ce soit pour ajouter de nouvelles catégories, améliorer des concepts existants, apporter des corrections ou proposer des idées pour de nouvelles fonctionnalités – nous écoutons attentivement !';

  @override
  String get feedbackHint =>
      'Décrivez votre suggestion, votre problème, ou peut-être une critique constructive - par exemple : \'Ajouter une nouvelle catégorie Personnalités célèbres...\'';

  @override
  String get sendSuggestion => 'Envoyer la suggestion';

  @override
  String get successfullySent => 'Envoyé avec succès.';

  @override
  String get errorSendingFeedback => 'Erreur lors de l\'envoi du commentaire';

  @override
  String get gameStartsSoon =>
      'Le jeu commence bientôt\nTenez le téléphone à hauteur de tête';

  @override
  String get tiltInstructions =>
      'Inclinez vers l\'AVANT pour CORRECT,\nou vers l\'ARRIÈRE pour INCORRECT.';

  @override
  String get touchInstructions =>
      'Appuyez sur VERT pour CORRECT,\nou sur ROUGE pour INCORRECT.';

  @override
  String get correct => 'Correct';

  @override
  String get incorrect => 'Incorrect';

  @override
  String get report => 'Signaler';

  @override
  String get reportAssociationError =>
      'Signaler une erreur dans l\'association :';

  @override
  String get reportErrorHint =>
      'Décrivez le problème – par exemple : mauvais nom, mauvaise catégorie, faute de frappe...';

  @override
  String get send => 'Envoyer';

  @override
  String get errorReportSuccess => 'Erreur d\'association signalée avec succès';

  @override
  String get errorReportFailed => 'Erreur lors de l\'envoi du rapport';

  @override
  String get rateOurGame => 'Évaluez notre jeu';

  @override
  String get rateGameHint =>
      'Dites-nous ce qui ne va pas et aidez-nous à le corriger ensemble.\nEssayez de nous envoyer des critiques constructives ou des suggestions afin que nous puissions améliorer notre solution.';

  @override
  String get cancelAction => 'Annuler';

  @override
  String get continueAction => 'Continuer';

  @override
  String get submit => 'Soumettre';

  @override
  String get errorOccurred => 'Une erreur s\'est produite !';

  @override
  String get selectGameTime => 'Sélectionner la durée de jeu';

  @override
  String get errorInAssociation =>
      'Si vous remarquez une erreur dans le nom d\'une association ou peut-être une catégorie inappropriée, signalez-le en cliquant sur le bouton \'Signaler\'.';

  @override
  String get noDataFound => 'Aucune donnée trouvée...';

  @override
  String get loadingDataTitle => 'Veuillez patienter';

  @override
  String get loadingDataMessage =>
      'Nous chargeons toutes les associations et catégories. Soyez patient.';

  @override
  String get loadingDataDuration => 'Cela peut prendre jusqu\'à une minute.';

  @override
  String get adPrivacy => 'Confidentialité des annonces';

  @override
  String get gameReminders => 'Rappels pour jouer';

  @override
  String get reminderChannelName => 'Rappels';

  @override
  String get reminderChannelDescription =>
      'Un rappel après quelques jours sans jouer';

  @override
  String get reminderTitle1 => 'C\'est l\'heure d\'Associations ?';

  @override
  String get reminderBody1 => 'Réunissez vos amis et jouez une partie.';

  @override
  String get reminderTitle2 => 'Une partie rapide ?';

  @override
  String get reminderBody2 =>
      'Il vous suffit de votre téléphone et de quelques amis.';

  @override
  String get reminderTitle3 => 'Associations est prêt quand vous l\'êtes';

  @override
  String get reminderBody3 =>
      'Choisissez vos catégories et lancez une partie quand vous voulez.';

  @override
  String get otherGameLabel => 'Notre nouveau jeu';

  @override
  String get otherGamePlay => 'Essayer';

  @override
  String get locked => 'Verrouillée';

  @override
  String openUntil(Object time) {
    return 'jusqu’à $time';
  }

  @override
  String lockedCategoriesInfo(Object hours) {
    return 'Regarde une publicité pour déverrouiller une catégorie pendant $hours heures.';
  }

  @override
  String unlockText(Object hours) {
    return 'Regarde une publicité jusqu’au bout et cette catégorie sera déverrouillée pendant $hours heures.';
  }

  @override
  String unlockButton(Object hours) {
    return 'Déverrouiller $hours heures';
  }

  @override
  String get unlockNoAd =>
      'Aucune publicité disponible pour le moment. Vérifie ta connexion internet et réessaie.';

  @override
  String get unlockClosedEarly =>
      'La publicité a été fermée trop tôt, la catégorie reste verrouillée.';
}
