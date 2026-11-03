import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:google_sign_in/google_sign_in.dart';
import 'package:verger/core/app_config.dart';
import 'package:verger/data/exceptions.dart';

/// Google account proven on this phone, to hand over to the Verger server.
class GoogleCredential {
  /// Signed by Google for the server client id; the server verifies it.
  final String idToken;

  /// Stable Google account id (`sub`).
  final String googleId;
  final String email;

  const GoogleCredential({
    required this.idToken,
    required this.googleId,
    required this.email,
  });
}

/// Google Sign-In, behind an interface so tests can fake it.
abstract class GoogleAuth {
  /// Configured (client ids given at build time) and supported here.
  bool get isAvailable;

  /// Shows the Google account picker. `null` when the user cancels.
  /// Throws [GoogleAuthUnavailableException] when misconfigured.
  Future<GoogleCredential?> signIn();

  /// Forgets the chosen account, so the picker shows again next time.
  Future<void> signOut();
}

/// [GoogleAuth] on Android / iOS with the `google_sign_in` plugin.
///
/// Ids come from `config/google.json` (`--dart-define-from-file`); iOS also
/// needs `ios/Flutter/Google.xcconfig` for its return URL.
class PlatformGoogleAuth implements GoogleAuth {
  final AppConfig _config;
  Future<void>? _initialized;

  PlatformGoogleAuth(this._config);

  @override
  bool get isAvailable {
    if (kIsWeb || _config.googleServerClientId == null) return false;
    if (Platform.isAndroid) return true;
    return Platform.isIOS && _config.googleIosClientId != null;
  }

  Future<void> _initialize() =>
      _initialized ??= GoogleSignIn.instance.initialize(
        clientId: Platform.isIOS ? _config.googleIosClientId : null,
        // The ID token is issued for the server, which checks its audience.
        serverClientId: _config.googleServerClientId,
      );

  @override
  Future<GoogleCredential?> signIn() async {
    if (!isAvailable) throw const GoogleAuthUnavailableException();
    final GoogleSignInAccount account;
    try {
      await _initialize();
      if (!GoogleSignIn.instance.supportsAuthenticate()) {
        throw const GoogleAuthUnavailableException();
      }
      account = await GoogleSignIn.instance.authenticate();
    } on GoogleSignInException catch (e) {
      switch (e.code) {
        case GoogleSignInExceptionCode.canceled:
        case GoogleSignInExceptionCode.interrupted:
          return null;
        case GoogleSignInExceptionCode.clientConfigurationError:
        case GoogleSignInExceptionCode.providerConfigurationError:
          // Wrong client id, or SHA-1 / bundle id not registered.
          debugPrint('Google Sign-In misconfigured: ${e.description}');
          throw const GoogleAuthUnavailableException();
        default:
          throw GoogleSignInFailedException(e.description);
      }
    }
    final idToken = account.authentication.idToken;
    if (idToken == null) {
      // No serverClientId: Google only returns a token for the app itself.
      debugPrint('Google Sign-In returned no ID token');
      throw const GoogleAuthUnavailableException();
    }
    return GoogleCredential(
      idToken: idToken,
      googleId: account.id,
      email: account.email,
    );
  }

  @override
  Future<void> signOut() async {
    if (_initialized == null) return;
    await GoogleSignIn.instance.signOut();
  }
}
