# ResepKu

Flutter recipe app with local favorites and Firebase Authentication.

## Firebase Authentication

1. Create a Firebase project and register the app for the platforms you use.
2. In Firebase Console, enable **Authentication > Sign-in method > Email/Password**.
3. Supply the Firebase app settings as Dart defines when running or building. The
   API key and app ID are app configuration values, not service-account
   credentials; do not put service-account keys in the app.

Example for Android in PowerShell (replace values with the Firebase settings
for your Android app):

```powershell
flutter run `
  --dart-define=FIREBASE_API_KEY=your-api-key `
  --dart-define=FIREBASE_APP_ID=your-android-app-id `
  --dart-define=FIREBASE_MESSAGING_SENDER_ID=your-sender-id `
  --dart-define=FIREBASE_PROJECT_ID=your-project-id
```

For web, also pass `FIREBASE_AUTH_DOMAIN`. For iOS, pass
`FIREBASE_IOS_BUNDLE_ID` and use the registered iOS app settings. The app
displays an actionable configuration screen if required Firebase values are
missing or initialization fails.

## Android release APK

Create a private upload key and keep it outside version control:

```powershell
keytool -genkey -v -keystore android\upload-keystore.jks `
  -keyalg RSA -keysize 2048 -validity 10000 -alias upload
```

Create `android\key.properties` with the generated values:

```properties
storePassword=your-store-password
keyPassword=your-key-password
keyAlias=upload
storeFile=../upload-keystore.jks
```

Build the APK with the Firebase app settings supplied as Dart defines:

```powershell
flutter build apk --release `
  --dart-define=FIREBASE_API_KEY=your-api-key `
  --dart-define=FIREBASE_APP_ID=your-android-app-id `
  --dart-define=FIREBASE_MESSAGING_SENDER_ID=your-sender-id `
  --dart-define=FIREBASE_PROJECT_ID=your-project-id
```

The generated APK is at `build\app\outputs\flutter-apk\app-release.apk`.
Never commit `android\key.properties`, the upload keystore, or its passwords.

## Validation

```powershell
flutter analyze
flutter test
```
