# Adding the Android app

The web app and Capacitor plugins are already Android-ready (`@capacitor/android` is installed). Android 6.0+ (API 23), phones and tablets.

## 1. Install the tools

- [Android Studio](https://developer.android.com/studio) (includes the Android SDK and an emulator)
- JDK 21 (Android Studio bundles one)

## 2. Create the Android project

```bash
npx cap add android
npm run android        # syncs www/ and opens Android Studio
```

## 3. Microphone permission

Add to `android/app/src/main/AndroidManifest.xml`, inside `<manifest>`:

```xml
<uses-permission android:name="android.permission.RECORD_AUDIO" />
<uses-permission android:name="android.permission.MODIFY_AUDIO_SETTINGS" />
```

Capacitor's WebView asks the user for the microphone the first time **● Record** is pressed.

## 4. App icon

In Android Studio: right-click `app/src/main/res` › **New › Image Asset**, choose `resources/icon-1024.png`.

## 5. Publish on Google Play

1. Create a [Google Play Console](https://play.google.com/console) account (US$25 one-off).
2. In Android Studio: **Build › Generate Signed App Bundle** (.aab). Keep the keystore file and passwords safe: you need them for every update.
3. Create the app in Play Console, fill in the store listing and the **Data safety** form ("No data collected"), upload the .aab to **Internal testing**, then promote to **Production**.

Note: new personal Play developer accounts must run a closed test with at least 12 testers for 14 days before going to production.
