# verger

Simple mobile app to manage orchard

# Google Sign-In

Google sign-in is optional: without its settings the app runs normally and
the "Se connecter avec Google" button is hidden. The settings are kept out of
git; only the `.example` files are committed.

1. In [Google Cloud Console](https://console.cloud.google.com) (Google Auth
   Platform), create three OAuth clients:
   - **Web application**: its id is the *server client id*. The backend
     (`verger_back`, `config/google.env`) accepts tokens issued for it.
   - **Android**: package `com.example.verger` and the SHA-1 of the signing
     key (`cd android && ./gradlew signingReport`; add the release key and,
     with Play App Signing, the Play key too).
   - **iOS**: bundle id `com.example.verger`.
2. Copy `config/google.example.json` to `config/google.json`:
   - `GOOGLE_SERVER_CLIENT_ID`: the Web application client id.
   - `GOOGLE_IOS_CLIENT_ID`: the iOS client id.
3. iOS only: copy `ios/Flutter/Google.xcconfig.example` to
   `ios/Flutter/Google.xcconfig` and set the reversed iOS client id.
4. Run or build with the file:

   ```sh
   flutter run --dart-define-from-file=config/google.json
   flutter build apk --dart-define-from-file=config/google.json
   ```

A Google account that signs in with an email already used by a password
account must be linked instead: log in with the password, then
Réglages > Sécurité > "Lier un compte Google".

# Todo

- Build a clean read me
- Make a little bit of cleaning in the code
- and more ...
