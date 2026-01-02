# Firebase Authentication Setup Guide

## Issue: reCAPTCHA Network Errors on Emulator

If you're getting network errors when trying to login or signup, it's likely because your app's SHA-1 fingerprint is not registered in Firebase Console.

## Solution: Add SHA-1 Fingerprint to Firebase

### Step 1: Get Your SHA-1 Fingerprint

**On Windows (PowerShell):**
```powershell
cd android
.\gradlew signingReport
```

Look for the SHA1 value under `Variant: debug` → `Config: debug`

**Or use keytool:**
```powershell
keytool -list -v -keystore "%USERPROFILE%\.android\debug.keystore" -alias androiddebugkey -storepass android -keypass android
```

Look for the `SHA1:` value in the output.

### Step 2: Add SHA-1 to Firebase Console

1. Go to [Firebase Console](https://console.firebase.google.com/)
2. Select your project: **silent-sos-c6443**
3. Click the gear icon ⚙️ next to "Project Overview"
4. Select **Project settings**
5. Scroll down to **Your apps** section
6. Find your Android app (package: `com.example.dev`)
7. Click **Add fingerprint**
8. Paste your SHA-1 fingerprint
9. Click **Save**

### Step 3: Download Updated google-services.json

1. In Firebase Console, go to Project settings
2. Under **Your apps**, find your Android app
3. Click **Download google-services.json**
4. Replace the file at: `android/app/google-services.json`

### Step 4: Rebuild and Test

```powershell
flutter clean
flutter pub get
flutter run
```

## Alternative Solutions

### Option 1: Use a Physical Device
Physical devices with Google Play Services don't have reCAPTCHA issues. Connect your phone via USB and run:
```powershell
flutter run
```

### Option 2: Check Emulator Internet Connection
1. Open the emulator
2. Open Chrome browser
3. Try visiting google.com
4. If it doesn't load, restart the emulator with internet access

### Option 3: Use Firebase Emulator Suite (Advanced)
For local testing without reCAPTCHA, you can use Firebase Emulator Suite, but this requires additional setup.

## Common Error Messages

- `A network error (such as timeout, interrupted connection or unreachable host) has occurred`
  - **Solution**: Add SHA-1 fingerprint to Firebase Console

- `reCAPTCHA verification failed`
  - **Solution**: Ensure SHA-1 is added and emulator has internet access

## Verification

After adding SHA-1:
1. Wait 5-10 minutes for Firebase to update
2. Restart your app
3. Try login/signup again

If issues persist, try:
- Using a physical device instead of emulator
- Checking Firebase Console → Authentication → Sign-in method → Email/Password is enabled
- Verifying your `google-services.json` is up to date
