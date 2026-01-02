# Google Maps API Setup Instructions

## Why the map shows "Loading map..." 

The Volunteer Map requires Google Maps API keys to function properly. Without these keys, Google Maps cannot load.

## Quick Fix (Mock Map)

I've added a fallback mock map view that will work without API keys for testing purposes. The mock map shows:
- Visual representation of volunteers, hospitals, and ambulances
- Interactive markers that you can tap
- All the same functionality (call, chat, details)

## To Enable Real Google Maps

### 1. Get Google Maps API Key

1. Go to [Google Cloud Console](https://console.cloud.google.com/)
2. Create a new project or select existing one
3. Enable these APIs:
   - Maps SDK for Android
   - Maps SDK for iOS  
   - Places API
   - Geocoding API
4. Create credentials → API Key
5. Restrict the API key (recommended for production)

### 2. Add API Key to Android

Add to `android/app/src/main/AndroidManifest.xml`:

```xml
<manifest ...>
  <application ...>
    <meta-data
      android:name="com.google.android.geo.API_KEY"
      android:value="YOUR_API_KEY_HERE"/>
  </application>
</manifest>
```

### 3. Add API Key to iOS

Add to `ios/Runner/AppDelegate.swift`:

```swift
import UIKit
import Flutter
import GoogleMaps

@UIApplicationMain
@objc class AppDelegate: FlutterAppDelegate {
  override func application(
    _ application: UIApplication,
    didFinishLaunchingWithOptions launchOptions: [UIApplication.LaunchOptionsKey: Any]?
  ) -> Bool {
    GMSServices.provideAPIKey("YOUR_API_KEY_HERE")
    GeneratedPluginRegistrant.register(with: self)
    return super.application(application, didFinishLaunchingWithOptions: launchOptions)
  }
}
```

### 4. Test the App

After adding the API keys:
1. Run `flutter clean`
2. Run `flutter pub get`
3. Run `flutter run`

## Current Status

✅ **Mock Map Working**: You can test all functionality with the mock map
✅ **All Features Available**: Call, chat, details, filters all work
✅ **Ready for Real Maps**: Just add API keys when ready

The mock map provides the same user experience for testing purposes!
