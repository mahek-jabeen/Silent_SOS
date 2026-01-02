# ⏱️ Google Maps Timeout Fix - REQUEST_TIMEOUT Error

## Problem
You're seeing `REQUEST_TIMEOUT` errors from Google Maps:
```
REQUEST_TIMEOUT
Timed out (timeout delayed by 17 ms after scheduled time)
Failed to get a successful parameters response
```

This means Google Maps SDK is trying to fetch configuration from Google's servers but timing out.

## Root Causes

### 1. Maps SDK Not Enabled ⚠️ MOST COMMON
- **Maps SDK for Android** is not enabled in Google Cloud Console
- This causes timeout when Maps tries to initialize

### 2. Network Issues
- Slow or unstable internet connection
- Firewall blocking Google Maps services
- Emulator network problems

### 3. API Key Restrictions
- API key restrictions blocking the request
- Package name mismatch
- SHA-1 fingerprint not added

### 4. Emulator Issues
- Android emulator network configuration
- Google Play Services not updated

## Quick Fixes

### Fix 1: Enable Maps SDK (MOST IMPORTANT!)

1. Go to [Google Cloud Console](https://console.cloud.google.com/)
2. Select project: **silent-sos-c6443**
3. Go to **APIs & Services** → **Library**
4. Search: **"Maps SDK for Android"**
5. Click on it
6. Click **Enable** button
7. Wait 2-3 minutes for propagation
8. Rebuild app: `flutter clean && flutter run`

**This fixes 90% of timeout issues!**

### Fix 2: Check API Key Restrictions

1. Go to **APIs & Services** → **Credentials**
2. Click your API key: `AIzaSyCWipbvcn7Z29Wlk_MHxxH28m5UYtmcQDE`
3. **Temporarily** set:
   - **Application restrictions**: "None"
   - **API restrictions**: "Don't restrict key"
4. Save and test
5. If it works, add restrictions back properly

### Fix 3: Test on Physical Device

Emulators often have network issues. Try on a real device:
```powershell
flutter run
# Select your physical device
```

### Fix 4: Check Internet Connection

1. Open browser on device/emulator
2. Visit: https://www.google.com
3. If it doesn't load, fix network first

## Step-by-Step Solution

### Step 1: Enable Maps SDK
```
Google Cloud Console → APIs & Services → Library
→ Search "Maps SDK for Android" → Enable
```

### Step 2: Verify API Key
```
Google Cloud Console → APIs & Services → Credentials
→ Check your API key is active
```

### Step 3: Remove Restrictions (Testing)
```
API Key Settings:
- Application restrictions: None
- API restrictions: Don't restrict key
```

### Step 4: Rebuild
```powershell
flutter clean
flutter pub get
flutter run
```

## What the Error Means

The error `REQUEST_TIMEOUT` means:
- Google Maps SDK is trying to connect to Google servers
- It's timing out after ~15 seconds
- This usually means Maps SDK is not enabled or network issue

## Verification

### Check if Maps SDK is Enabled
1. Google Cloud Console → APIs & Services → Enabled APIs
2. Look for: **Maps SDK for Android**
3. If not there → Enable it!

### Test API Key
Open in browser:
```
https://maps.googleapis.com/maps/api/staticmap?center=37.7749,-122.4194&zoom=13&size=400x400&key=AIzaSyCWipbvcn7Z29Wlk_MHxxH28m5UYtmcQDE
```

- ✅ Shows map image = API key works
- ❌ Shows error = API key issue

## App Features

The app now has:
- ✅ **Retry button** - Click to retry map loading
- ✅ **Error detection** - Shows timeout errors clearly
- ✅ **Help button** - Shows setup instructions
- ✅ **Auto-retry** - Detects timeout and suggests fixes

## Most Likely Fix

**Enable "Maps SDK for Android" in Google Cloud Console!**

This is the #1 cause of timeout errors. Once enabled, the timeout will stop and the map will load.

## Still Having Issues?

1. Check `flutter logs` for specific errors
2. Verify Maps SDK is enabled
3. Try on physical device
4. Check internet connection
5. Remove API key restrictions temporarily

The timeout is happening because Google Maps can't get its configuration - enabling the Maps SDK fixes this!
