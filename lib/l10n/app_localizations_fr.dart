// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for French (`fr`).
class AppLocalizationsFr extends AppLocalizations {
  AppLocalizationsFr([String locale = 'fr']) : super(locale);

  @override
  String get appName => 'Delti';

  @override
  String get navMyQueue => 'Ma file';

  @override
  String get navVisitors => 'Visiteurs';

  @override
  String get navMyService => 'Mon service';

  @override
  String get cancel => 'Annuler';

  @override
  String get update => 'Mettre ? jour';

  @override
  String get saveChanges => 'Enregistrer';

  @override
  String get saving => 'Enregistrement...';

  @override
  String get deleteAccount => 'Supprimer le compte';

  @override
  String get changePassword => 'Changer le mot de passe';

  @override
  String get retry => 'R?essayer';

  @override
  String get open => 'Ouvert';

  @override
  String get closed => 'Ferm?';

  @override
  String get myQueueTitle => 'Ma file d\'attente';

  @override
  String closesAt(String time) {
    return 'Ferme ? $time';
  }

  @override
  String get branchClosed => 'Agence ferm?e';

  @override
  String get queueIsActive => 'File active';

  @override
  String get queueIsPaused => 'File en pause';

  @override
  String get suspendQueue => 'Suspendre la file';

  @override
  String get resumeQueue => 'Reprendre la file';

  @override
  String get nowServing => 'En cours';

  @override
  String get waiting => 'en attente';

  @override
  String get inService => 'En service';

  @override
  String get completedToday => 'Termin?s aujourd\'hui';

  @override
  String get next => 'Suivant';

  @override
  String get callNextSubtitle => 'Appeler le prochain visiteur';

  @override
  String get skip => 'Passer';

  @override
  String get markAbsent => 'Marquer absent';

  @override
  String get addWalkIn => 'Ajouter visiteur';

  @override
  String get registerVisitor => 'Inscrire un visiteur';

  @override
  String get addCustomerViaQr => 'Ajouter un client via QR';

  @override
  String get queueVisitors => 'Visiteurs de la file';

  @override
  String get servedToday => 'Servis aujourd\'hui';

  @override
  String get skippedToday => 'Pass?s aujourd\'hui';

  @override
  String waitingTab(int count) {
    return 'En attente ($count)';
  }

  @override
  String historyTab(int count) {
    return 'Historique ($count)';
  }

  @override
  String get noVisitorsWaiting => 'Aucun visiteur en attente';

  @override
  String get noVisitorHistoryYet => 'Aucun historique pour l\'instant';

  @override
  String get ticket => 'Ticket';

  @override
  String get upNext => '? suivre';

  @override
  String positionInLine(int position) {
    return 'N?$position dans la file';
  }

  @override
  String servedAt(String time) {
    return 'Servi ? $time';
  }

  @override
  String skippedAt(String time) {
    return 'Pass? ? $time';
  }

  @override
  String get visitorFallback => 'Visiteur';

  @override
  String get typeWalkIn => 'Sur place';

  @override
  String get typeQr => 'QR';

  @override
  String get typeApp => 'App';

  @override
  String get registerWalkInTitle => 'Inscrire un visiteur';

  @override
  String get walkInSubtitle => 'Cr?er un ticket pour un visiteur sur place.';

  @override
  String get visitorNameOptional => 'Nom du visiteur (optionnel)';

  @override
  String get issueTicket => 'Cr?er le ticket';

  @override
  String get branchQrTitle => 'Code QR de l\'agence';

  @override
  String get branchQrSubtitle =>
      'Faites scanner ce code pour rejoindre la file.';

  @override
  String branchId(String id) {
    return 'ID agence : $id';
  }

  @override
  String get simulateScan => 'Simuler un scan';

  @override
  String get qrClient => 'Client QR';

  @override
  String get walkInGuest => 'Visiteur sur place';

  @override
  String get qrGuest => 'Invit? QR';

  @override
  String get accountSettings => 'Param?tres du compte';

  @override
  String get manageBranchSubtitle => 'G?rer l\'agence et le responsable';

  @override
  String get queueCounters => 'File et guichets';

  @override
  String countersStatus(int counters, String status) {
    return '$counters guichets ? $status';
  }

  @override
  String get closingHours => 'Heure de fermeture';

  @override
  String closingHoursSubtitle(String time) {
    return 'Ferme ? $time';
  }

  @override
  String get privacyTerms => 'Confidentialit? et conditions';

  @override
  String get privacySubtitle => 'Votre vie priv?e compte';

  @override
  String get logOut => 'Se d?connecter';

  @override
  String get avgService => 'Dur?e moy.\npar visiteur';

  @override
  String get servedTodayLabel => 'Visiteurs servis\naujourd\'hui';

  @override
  String minutesShort(int minutes) {
    return '$minutes min';
  }

  @override
  String get queueCountersTitle => 'File et guichets';

  @override
  String get activeCounters => 'Guichets actifs';

  @override
  String get walkInVisitors => 'Visiteurs sur place';

  @override
  String get closeQueueNow => 'Fermer la file';

  @override
  String get reopenQueue => 'Rouvrir la file';

  @override
  String get branchManagerInfo => 'Infos agence et responsable';

  @override
  String get managerName => 'Nom du responsable';

  @override
  String get emailAddress => 'Adresse e-mail';

  @override
  String get phoneOptional => 'T?l?phone (optionnel)';

  @override
  String get branchName => 'Nom de l\'agence';

  @override
  String get address => 'Adresse';

  @override
  String get city => 'Ville';

  @override
  String get municipality => 'Commune';

  @override
  String get municipalityHint => 'Choisir une commune';

  @override
  String get wilaya => 'Wilaya';

  @override
  String get category => 'Cat?gorie';

  @override
  String get categoryAlgeriePoste => 'Alg?rie Poste';

  @override
  String get categoryBureau => 'Bureau';

  @override
  String get categoryHealth => 'Sant?';

  @override
  String get categoryBank => 'Banque';

  @override
  String get categoryOther => 'Autre';

  @override
  String get openingTime => 'Heure d\'ouverture';

  @override
  String get closingTime => 'Heure de fermeture';

  @override
  String get updateLoginPassword => 'Mettre ? jour le mot de passe';

  @override
  String get currentPassword => 'Mot de passe actuel';

  @override
  String get newPassword => 'Nouveau mot de passe';

  @override
  String get confirmNewPassword => 'Confirmer le mot de passe';

  @override
  String get passwordUpdated => 'Mot de passe mis ? jour !';

  @override
  String get accountUpdated => 'Compte mis ? jour avec succ?s !';

  @override
  String get validationNameRequired => 'Le nom complet est requis';

  @override
  String get validationEmailInvalid => 'Veuillez saisir un e-mail valide';

  @override
  String get passwordRequired => 'Tous les champs sont requis';

  @override
  String get passwordTooShort =>
      'Le mot de passe doit contenir au moins 6 caract?res';

  @override
  String get passwordMismatch => 'Les mots de passe ne correspondent pas';

  @override
  String get language => 'Langue';

  @override
  String get languageEnglish => 'Anglais';

  @override
  String get languageFrench => 'Fran?ais';

  @override
  String get languageArabic => 'Arabe';

  @override
  String get languageSystem => 'Par d?faut du syst?me';

  @override
  String get errorNotProvider => 'Ce compte n\'est pas un compte prestataire.';

  @override
  String get errorMissingService =>
      'Aucune agence n\'est li?e ? ce compte. Compl?tez l\'inscription ou ajoutez une agence.';

  @override
  String get errorBranchClosed =>
      'L\'agence est ferm?e. Rouvrez-la d\'abord depuis les param?tres.';

  @override
  String get errorQueuePaused =>
      'La file est en pause. Reprenez-la avant d\'appeler un visiteur.';

  @override
  String get errorQueueClosed =>
      'La file est ferm?e ou en pause. Impossible d\'ajouter un visiteur.';

  @override
  String get errorUpdateFailed =>
      'Impossible d\'enregistrer. Veuillez r?essayer.';

  @override
  String get errorLoad => 'Impossible de charger le compte prestataire.';

  @override
  String get errorUnknown => 'Une erreur s\'est produite. Veuillez r?essayer.';

  @override
  String get noticeAccountUpdated => 'Compte mis ? jour.';

  @override
  String get noticeQueueUpdated => 'File mise ? jour.';

  @override
  String get noticeVisitorAdded => 'Visiteur ajout? ? la file.';

  @override
  String get noticeVisitorServed => 'Visiteur servi.';

  @override
  String get noticeVisitorSkipped => 'Visiteur pass?.';

  @override
  String get providerProfile => 'Profil prestataire';

  @override
  String get providerName => 'Responsable';

  @override
  String get providerPhone => 'T?l?phone';

  @override
  String get linkedBranch => 'Agence li?e';

  @override
  String get role => 'R?le';

  @override
  String get providerRole => 'Prestataire';

  @override
  String get noBranch => 'Aucune agence li?e';

  @override
  String get deleteAccountQuestion => 'Supprimer le compte ?';

  @override
  String get confirmPasswordTitle => 'Confirmer le mot de passe';

  @override
  String get deleteAccountPrompt =>
      'Saisissez votre mot de passe pour supprimer d?finitivement votre compte Delti.';

  @override
  String get deleteAccountProviderWarning =>
      'Voulez-vous vraiment supprimer votre compte ? Les d?tails de l\'agence et la file active seront supprim?s d?finitivement.';

  @override
  String get deleteAccountClientWarning =>
      'Voulez-vous vraiment supprimer votre compte ? Vos tickets actifs et votre historique seront supprim?s d?finitivement.';

  @override
  String get yesContinue => 'Oui, continuer';

  @override
  String get deletePermanently => 'Supprimer d?finitivement';

  @override
  String get enterPassword => 'Saisissez votre mot de passe';

  @override
  String get enterPasswordRequired => 'Veuillez saisir votre mot de passe';

  @override
  String get accountDeleted => 'Votre compte a ?t? supprim?.';

  @override
  String get noticeSyncCompleted => 'Synchronisation termin?e.';

  @override
  String get syncOnline => 'En ligne - synchronis?';

  @override
  String get syncOffline => 'Hors ligne - donn?es en cache';

  @override
  String get syncPending => 'En attente - changements ? synchroniser';

  @override
  String get syncFailed => '?chec de synchro - action requise';

  @override
  String get syncNow => 'Synchroniser';

  @override
  String pendingChanges(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count changements en attente',
      one: '1 changement en attente',
      zero: 'Aucun changement en attente',
    );
    return '$_temp0';
  }

  @override
  String get qrDemoNotice =>
      'Code QR pr?t. Le scan n?cessite l\'endpoint d\'inscription du serveur.';
}
