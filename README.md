# ResepKu

Flutter recipe app with local favorites and Firebase Authentication.

## Firebase Authentication

Follow Modul Praktikum 10 to connect Firebase with FlutterFire CLI:

```powershell
npm install -g firebase-tools
firebase login
dart pub global activate flutterfire_cli
flutterfire configure
```

Select the Firebase project and Android platform. The CLI generates
`lib/firebase_options.dart`, `android/app/google-services.json`, and the
required Gradle configuration. In Firebase Console, enable **Authentication >
Sign-in method > Email/Password**. The app shows a setup screen until its
required Firebase settings are supplied. Never put service-account keys in the
app.

If FlutterFire CLI is not configured yet, the current options adapter also
accepts Firebase app settings through Dart defines. Use the same values from one
Firebase project:

```powershell
flutter run `
  --dart-define=FIREBASE_API_KEY=your-api-key `
  --dart-define=FIREBASE_APP_ID=your-android-app-id `
  --dart-define=FIREBASE_MESSAGING_SENDER_ID=your-sender-id `
  --dart-define=FIREBASE_PROJECT_ID=your-project-id
```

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

Build a separate signed APK for each Android ABI:

```powershell
flutter build apk --split-per-abi
```

The generated APKs are in `build\app\outputs\flutter-apk\`, such as
`app-arm64-v8a-release.apk` and `app-x86_64-release.apk`.
Never commit `android\key.properties`, the upload keystore, or its passwords.

## Validation

```powershell
flutter analyze
flutter test
```
