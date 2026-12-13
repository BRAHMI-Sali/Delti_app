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
  String get update => 'Mettre à jour';

  @override
  String get saveChanges => 'Enregistrer';

  @override
  String get saving => 'Enregistrement...';

  @override
  String get deleteAccount => 'Supprimer le compte';

  @override
  String get changePassword => 'Changer le mot de passe';

  @override
  String get retry => 'Réessayer';

  @override
  String get open => 'Ouvert';

  @override
  String get closed => 'Fermé';

  @override
  String get myQueueTitle => 'Ma file d\'attente';

  @override
  String closesAt(String time) {
    return 'Ferme à $time';
  }

  @override
  String get branchClosed => 'Agence fermée';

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
  String get completedToday => 'Terminés aujourd\'hui';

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
  String get skippedToday => 'Passés aujourd\'hui';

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
  String get upNext => 'À suivre';

  @override
  String positionInLine(int position) {
    return 'N°$position dans la file';
  }

  @override
  String servedAt(String time) {
    return 'Servi à $time';
  }

  @override
  String skippedAt(String time) {
    return 'Passé à $time';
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
  String get walkInSubtitle => 'Créer un ticket pour un visiteur sur place.';

  @override
  String get visitorNameOptional => 'Nom du visiteur (optionnel)';

  @override
  String get issueTicket => 'Créer le ticket';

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
  String get qrGuest => 'Invité QR';

  @override
  String get accountSettings => 'Paramètres du compte';

  @override
  String get manageBranchSubtitle => 'Gérer l\'agence et le responsable';

  @override
  String get queueCounters => 'File et guichets';

  @override
  String countersStatus(int counters, String status) {
    return '$counters guichets • $status';
  }

  @override
  String get closingHours => 'Heure de fermeture';

  @override
  String closingHoursSubtitle(String time) {
    return 'Ferme à $time';
  }

  @override
  String get privacyTerms => 'Confidentialité et conditions';

  @override
  String get privacySubtitle => 'Votre vie privée compte';

  @override
  String get logOut => 'Se déconnecter';

  @override
  String get avgService => 'Durée moy.\npar visiteur';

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
  String get phoneOptional => 'Téléphone (optionnel)';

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
  String get category => 'Catégorie';

  @override
  String get categoryAlgeriePoste => 'Algérie Poste';

  @override
  String get categoryBureau => 'Bureau';

  @override
  String get categoryHealth => 'Santé';

  @override
  String get categoryBank => 'Banque';

  @override
  String get categoryOther => 'Autre';

  @override
  String get openingTime => 'Heure d\'ouverture';

  @override
  String get closingTime => 'Heure de fermeture';

  @override
  String get updateLoginPassword => 'Mettre à jour le mot de passe';

  @override
  String get currentPassword => 'Mot de passe actuel';

  @override
  String get newPassword => 'Nouveau mot de passe';

  @override
  String get confirmNewPassword => 'Confirmer le mot de passe';

  @override
  String get passwordUpdated => 'Mot de passe mis à jour !';

  @override
  String get accountUpdated => 'Compte mis à jour avec succès !';

  @override
  String get validationNameRequired => 'Le nom complet est requis';

  @override
  String get validationEmailInvalid => 'Veuillez saisir un e-mail valide';

  @override
  String get passwordRequired => 'Saisissez votre mot de passe';

  @override
  String get passwordTooShort =>
      'Le mot de passe doit contenir au moins 6 caractères';

  @override
  String get passwordMismatch => 'Les mots de passe ne correspondent pas';

  @override
  String get language => 'Langue';

  @override
  String get languageEnglish => 'Anglais';

  @override
  String get languageFrench => 'Français';

  @override
  String get languageArabic => 'Arabe';

  @override
  String get languageSystem => 'Par défaut du système';

  @override
  String get errorNotProvider => 'Ce compte n\'est pas un compte prestataire.';

  @override
  String get errorMissingService =>
      'Aucune agence n\'est liée à ce compte. Complétez l\'inscription ou ajoutez une agence.';

  @override
  String get errorBranchClosed =>
      'L\'agence est fermée. Rouvrez-la d\'abord depuis les paramètres.';

  @override
  String get errorQueuePaused =>
      'La file est en pause. Reprenez-la avant d\'appeler un visiteur.';

  @override
  String get errorQueueClosed =>
      'La file est fermée ou en pause. Impossible d\'ajouter un visiteur.';

  @override
  String get errorUpdateFailed =>
      'Impossible d\'enregistrer. Veuillez réessayer.';

  @override
  String get errorLoad => 'Impossible de charger le compte prestataire.';

  @override
  String get errorUnknown => 'Une erreur s\'est produite. Veuillez réessayer.';

  @override
  String get noticeAccountUpdated => 'Compte mis à jour.';

  @override
  String get noticeQueueUpdated => 'File mise à jour.';

  @override
  String get noticeVisitorAdded => 'Visiteur ajouté à la file.';

  @override
  String get noticeVisitorServed => 'Visiteur servi.';

  @override
  String get noticeVisitorSkipped => 'Visiteur passé.';

  @override
  String get providerProfile => 'Profil prestataire';

  @override
  String get providerName => 'Responsable';

  @override
  String get providerPhone => 'Téléphone';

  @override
  String get linkedBranch => 'Agence liée';

  @override
  String get role => 'Rôle';

  @override
  String get providerRole => 'Prestataire';

  @override
  String get noBranch => 'Aucune agence liée';

  @override
  String get deleteAccountQuestion => 'Supprimer le compte ?';

  @override
  String get confirmPasswordTitle => 'Confirmer le mot de passe';

  @override
  String get deleteAccountPrompt =>
      'Saisissez votre mot de passe pour supprimer définitivement votre compte Delti.';

  @override
  String get deleteAccountProviderWarning =>
      'Voulez-vous vraiment supprimer votre compte ? Les détails de l\'agence et la file active seront supprimés définitivement.';

  @override
  String get deleteAccountClientWarning =>
      'Voulez-vous vraiment supprimer votre compte ? Vos tickets actifs et votre historique seront supprimés définitivement.';

  @override
  String get yesContinue => 'Oui, continuer';

  @override
  String get deletePermanently => 'Supprimer définitivement';

  @override
  String get enterPassword => 'Saisissez votre mot de passe';

  @override
  String get enterPasswordRequired => 'Veuillez saisir votre mot de passe';

  @override
  String get accountDeleted => 'Votre compte a été supprimé.';

  @override
  String get noticeSyncCompleted => 'Synchronisation terminée.';

  @override
  String get syncOnline => 'En ligne - synchronisé';

  @override
  String get syncOffline => 'Hors ligne - données en cache';

  @override
  String get syncPending => 'En attente - changements à synchroniser';

  @override
  String get syncFailed => 'Échec de synchro - action requise';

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
      'Code QR prêt. Le scan nécessite l\'endpoint d\'inscription du serveur.';

  @override
  String get welcomeBack => 'Bienvenue !';

  @override
  String get loginSubtitle =>
      'Connectez-vous avec votre e-mail pour gérer les files d’attente';

  @override
  String get userRole => 'Utilisateur';

  @override
  String get emailHint => 'E-mail (ex. nom@gmail.com)';

  @override
  String get emailRequired => 'Saisissez votre adresse e-mail';

  @override
  String get emailInvalid => 'Saisissez une adresse e-mail valide';

  @override
  String get passwordHint => 'Mot de passe';

  @override
  String get signingIn => 'Connexion...';

  @override
  String get logIn => 'Se connecter';

  @override
  String get orText => 'ou';

  @override
  String get continueAsGuest => 'Continuer en invité';

  @override
  String get noAccountPrompt => 'Vous n\'avez pas de compte ?  ';

  @override
  String get signUpPrompt => 'Inscription';
}
