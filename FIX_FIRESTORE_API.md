# Fix Firestore API Issue

## Problem
Your app can't write to Firestore because the Cloud Firestore API is not enabled in your Google Cloud project.

## Quick Fix (2 minutes)

### Step 1: Enable Firestore API
1. Go to: https://console.developers.google.com/apis/api/firestore.googleapis.com/overview?project=silent-sos-c6443
2. Click **"Enable"** button
3. Wait 1-2 minutes for it to activate

### Step 2: Verify in Firebase Console
1. Go to: https://console.firebase.google.com/project/silent-sos-c6443/firestore
2. Click **"Create database"** if you haven't already
3. Choose **"Start in test mode"** (for development)
4. Select a location (choose closest to you)
5. Click **"Enable"**

### Step 3: Test Again
After enabling, wait 2-3 minutes, then try login/signup again.

## Alternative: Enable via Firebase Console
1. Go to: https://console.firebase.google.com/project/silent-sos-c6443
2. Click **Firestore Database** in the left menu
3. If you see "Get started", click it and create the database
4. If database exists, check that it's in "test mode" or has proper rules

## Firestore Security Rules (for testing)
Once enabled, set these rules in Firebase Console → Firestore → Rules:

```javascript
rules_version = '2';
service cloud.firestore {
  match /databases/{database}/documents {
    match /users/{userId} {
      allow read, write: if request.auth != null && request.auth.uid == userId;
      allow create: if request.auth != null;
    }
  }
}
```

**Note**: These are test rules. Update for production!


