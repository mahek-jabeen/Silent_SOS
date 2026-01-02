# 🗺️ Google Maps API Key Setup - Fix Crash Issue

## Problem
The app crashes when opening Volunteer Map because Google Maps API key is not configured.

## Quick Fix - Add API Key

### Step 1: Get Google Maps API Key

1. Go to [Google Cloud Console](https://console.cloud.google.com/)
2. Select your project: **silent-sos-c6443**
3. Go to **APIs & Services** → **Library**
4. Search for and enable:
   - ✅ **Maps SDK for Android**
   - ✅ **Maps SDK for iOS** (if needed)
5. Go to **APIs & Services** → **Credentials**
6. Click **Create Credentials** → **API Key**
7. Copy your API key

### Step 2: Add API Key to Android

**Edit `android/app/src/main/AndroidManifest.xml`:**

Add this inside the `<application>` tag (around line 36):

```xml
<application
    android:label="dev"
    android:name="${applicationName}"
    android:icon="@mipmap/ic_launcher">
    
    <!-- Add this Google Maps API Key -->
    <meta-data
        android:name="com.google.android.geo.API_KEY"
        android:value="YOUR_API_KEY_HERE"/>
    
    <activity
        android:name=".MainActivity"
        ...
```

**Replace `YOUR_API_KEY_HERE` with your actual API key from Step 1.**

### Step 3: Rebuild the App

```powershell
flutter clean
flutter pub get
flutter run
```

## After Adding API Key

✅ The map will load without crashing
✅ Real-time Google Maps will work
✅ All features will be available

## If You Don't Have API Key Yet

The app now has a **fallback UI** that:
- ✅ Won't crash the app
- ✅ Shows instructions to add API key
- ✅ Allows you to use other features

## Security Note

For production, restrict your API key:
1. In Google Cloud Console → Credentials
2. Click on your API key
3. Under **Application restrictions**, select **Android apps**
4. Add your package name: `com.example.dev`
5. Add your SHA-1 fingerprint (see `FIREBASE_SETUP.md`)

## Troubleshooting

### Still Crashing?
1. Make sure API key is inside `<application>` tag
2. Check for typos in API key
3. Verify Maps SDK for Android is enabled
4. Run `flutter clean` and rebuild

### Map Not Showing?
1. Check device logs: `flutter logs`
2. Look for "API key" errors
3. Verify API key is correct
4. Check internet connection

## Current Status

- ✅ **Crash Fixed**: App won't crash without API key (shows fallback)
- ✅ **Error Handling**: Graceful fallback UI
- ✅ **Instructions**: Built-in setup guide
- ⚠️ **API Key Required**: For full Google Maps functionality

Add your API key to enable full Google Maps features!
