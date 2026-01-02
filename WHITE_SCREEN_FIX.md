# 🔧 White Screen Fix - Google Maps Not Showing

## Problem
Map shows white screen instead of Google Maps.

## Common Causes

### 1. API Key Not Valid or Restricted
- API key might be invalid
- API key might have restrictions that block your app
- Maps SDK for Android might not be enabled

### 2. API Key Not Enabled for Your App
- Check if Maps SDK for Android is enabled in Google Cloud Console
- Verify API key restrictions allow your package name

### 3. Network Issues
- Check internet connection
- Firewall might be blocking Google Maps

## Quick Fixes

### Step 1: Verify API Key in Google Cloud Console

1. Go to [Google Cloud Console](https://console.cloud.google.com/)
2. Select project: **silent-sos-c6443**
3. Go to **APIs & Services** → **Enabled APIs**
4. Verify **Maps SDK for Android** is enabled
5. If not enabled:
   - Go to **APIs & Services** → **Library**
   - Search "Maps SDK for Android"
   - Click **Enable**

### Step 2: Check API Key Restrictions

1. Go to **APIs & Services** → **Credentials**
2. Click on your API key: `AIzaSyCWipbvcn7Z29Wlk_MHxxH28m5UYtmcQDE`
3. Check **Application restrictions**:
   - If set to "Android apps", verify package name: `com.example.dev`
   - If set to "None", that's fine for testing
4. Check **API restrictions**:
   - Should include "Maps SDK for Android"
   - Or set to "Don't restrict key" for testing

### Step 3: Test API Key

**Option A: Remove Restrictions Temporarily**
1. In API key settings, set **Application restrictions** to "None"
2. Set **API restrictions** to "Don't restrict key"
3. Save and rebuild app
4. If map works, then add restrictions back properly

**Option B: Verify Package Name**
1. Check `android/app/build.gradle` for `applicationId`
2. Should match: `com.example.dev`
3. Update API key restrictions to match

### Step 4: Rebuild App

```powershell
flutter clean
flutter pub get
flutter run
```

## Debugging

### Check Device Logs

```powershell
flutter logs
```

Look for:
- `API key not valid`
- `Maps SDK not enabled`
- `Package name mismatch`

### Verify AndroidManifest.xml

Check that API key is correctly added:

```xml
<meta-data
    android:name="com.google.android.geo.API_KEY"
    android:value="AIzaSyCWipbvcn7Z29Wlk_MHxxH28m5UYtmcQDE"/>
```

### Test API Key Directly

1. Open browser
2. Go to: `https://maps.googleapis.com/maps/api/staticmap?center=37.7749,-122.4194&zoom=13&size=400x400&key=AIzaSyCWipbvcn7Z29Wlk_MHxxH28m5UYtmcQDE`
3. If you see a map image, API key works
4. If you see an error, API key has issues

## Common Solutions

### Solution 1: Enable Maps SDK
- Go to Google Cloud Console
- Enable "Maps SDK for Android"
- Wait 5 minutes for propagation
- Rebuild app

### Solution 2: Fix Package Name
- Check `android/app/build.gradle` → `applicationId`
- Update API key restrictions to match
- Rebuild app

### Solution 3: Remove Restrictions (Testing Only)
- Set API key restrictions to "None"
- Test if map works
- If works, add restrictions back properly

### Solution 4: Create New API Key
1. Create new API key in Google Cloud Console
2. Enable Maps SDK for Android
3. Set restrictions properly
4. Update AndroidManifest.xml
5. Rebuild app

## What the App Shows

- **White Screen**: API key issue or Maps SDK not enabled
- **Map with Error Message**: API key restrictions
- **Map Loads**: Everything working!

## Next Steps

1. ✅ Check Maps SDK is enabled
2. ✅ Verify API key restrictions
3. ✅ Check package name matches
4. ✅ Rebuild app
5. ✅ Check logs for errors

If still white screen, check `flutter logs` for specific error messages!
