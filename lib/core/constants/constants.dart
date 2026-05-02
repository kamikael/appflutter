class AppConstants {
  // Storage keys
  static const String accessTokenKey = 'access_token';
  static const String refreshTokenKey = 'refresh_token';
  static const String currentUserKey = 'current_user';

  // API
  static const Duration connectTimeout = Duration(seconds: 10);
  static const Duration receiveTimeout = Duration(seconds: 15);
}

class AppStrings {
  // Auth
  static const String loginTitle = 'Connexion';
  static const String signupTitle = 'Inscription';
  static const String emailLabel = 'Email';
  static const String passwordLabel = 'Mot de passe';
  static const String firstNameLabel = 'Prénom';
  static const String lastNameLabel = 'Nom';
  static const String loginButton = 'Se connecter';
  static const String signupButton = "S'inscrire";
  static const String noAccount = "Pas encore de compte ? S'inscrire";
  static const String hasAccount = 'Déjà un compte ? Se connecter';
  static const String logout = 'Déconnexion';

  // Events
  static const String eventsTitle = 'Événements';
  static const String createEventTitle = 'Créer un événement';
  static const String eventTitleLabel = "Titre de l'événement";
  static const String eventDescLabel = 'Description';
  static const String eventDateLabel = 'Date (optionnelle)';
  static const String createButton = 'Créer l\'événement';
  static const String joinButton = 'Rejoindre';
  static const String leaveButton = 'Quitter';
  static const String participantsTitle = 'Participants';
  static const String noEvents = 'Aucun événement pour le moment.';
  static const String createdBy = 'Créé par';

  // Errors
  static const String errorRequired = 'Ce champ est requis';
  static const String errorEmail = 'Email invalide';
  static const String errorPassword = '6 caractères minimum';
  static const String errorGeneric = 'Une erreur est survenue';
  static const String errorNetwork = 'Vérifiez votre connexion internet';
  static const String errorUnauthorized = 'Session expirée, reconnectez-vous';
}