/// Base class for errors shown to the user. [message] is displayed as is.
sealed class AppException implements Exception {
  final String message;

  const AppException(this.message);

  @override
  String toString() => '$runtimeType: $message';
}

class ValidationException extends AppException {
  const ValidationException(super.message);
}

class InvalidCredentialsException extends AppException {
  const InvalidCredentialsException()
    : super('Identifiant ou mot de passe incorrect');
}

class EmailAlreadyUsedException extends AppException {
  const EmailAlreadyUsedException() : super('Cet email est déjà utilisé');
}

class UsernameAlreadyUsedException extends AppException {
  const UsernameAlreadyUsedException()
    : super("Ce nom d'utilisateur est déjà pris");
}

class GoogleAuthUnavailableException extends AppException {
  const GoogleAuthUnavailableException()
    : super('La connexion Google est indisponible pour le moment');
}

/// The user closed the Google account picker: not an error to display.
class GoogleSignInCanceledException extends AppException {
  const GoogleSignInCanceledException() : super('Connexion Google annulée');
}

class GoogleSignInFailedException extends AppException {
  const GoogleSignInFailedException([String? detail])
    : super(
        'La connexion Google a échoué${detail == null ? '' : ' ($detail)'}',
      );
}

/// The Google email already belongs to a password account: it must be
/// linked from that account (Réglages) instead of creating a second one.
class GoogleLinkRequiredException extends AppException {
  const GoogleLinkRequiredException()
    : super(
        'Un compte utilise déjà cet email : connectez-vous avec votre mot de '
        'passe, puis liez Google depuis les Réglages',
      );
}

class NotFoundException extends AppException {
  const NotFoundException(super.message);
}

/// The local account could not be linked to the Verger server.
class ServerLinkException extends AppException {
  const ServerLinkException(super.message);
}
