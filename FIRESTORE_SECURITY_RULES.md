# Firestore Security Rules for Emergency Contacts

## Required Security Rules

Add these rules to your Firestore database to secure emergency contacts:

### Go to Firebase Console
1. Open [Firebase Console](https://console.firebase.google.com/)
2. Select your project: **silent-sos-c6443**
3. Go to **Firestore Database** → **Rules**

### Security Rules

```javascript
rules_version = '2';
service cloud.firestore {
  match /databases/{database}/documents {
    
    // Helper function to check if user is authenticated
    function isAuthenticated() {
      return request.auth != null;
    }
    
    // Helper function to check if user owns the document
    function isOwner(userId) {
      return isAuthenticated() && request.auth.uid == userId;
    }
    
    // User documents
    match /users/{userId} {
      // Allow users to read/write their own user document
      allow read, write: if isOwner(userId);
      
      // Emergency Contacts subcollection
      match /emergency_contacts/{contactId} {
        // Users can only access their own emergency contacts
        allow read, write: if isOwner(userId);
        
        // Validation rules
        allow create: if isOwner(userId) 
          && request.resource.data.keys().hasAll(['name', 'phoneNumber', 'type', 'relation', 'isEnabled', 'isPrimary', 'createdAt', 'updatedAt'])
          && request.resource.data.name is string
          && request.resource.data.name.size() >= 2
          && request.resource.data.phoneNumber is string
          && request.resource.data.phoneNumber.size() >= 10
          && request.resource.data.relation is string
          && request.resource.data.isEnabled is bool
          && request.resource.data.isPrimary is bool;
          
        allow update: if isOwner(userId)
          && request.resource.data.diff(resource.data).unchangedKeys().hasAll(['createdAt'])
          && request.resource.data.name is string
          && request.resource.data.name.size() >= 2
          && request.resource.data.phoneNumber is string
          && request.resource.data.phoneNumber.size() >= 10;
          
        allow delete: if isOwner(userId);
      }
    }
    
    // Other collections (volunteers, hospitals, etc.)
    match /volunteers/{volunteerId} {
      allow read: if isAuthenticated();
      allow write: if false; // Only admins can write (set via Cloud Functions)
    }
    
    match /hospitals/{hospitalId} {
      allow read: if isAuthenticated();
      allow write: if false; // Only admins can write
    }
    
    match /ambulances/{ambulanceId} {
      allow read: if isAuthenticated();
      allow write: if false; // Only admins can write
    }
    
    // SOS Events
    match /sosEvents/{eventId} {
      allow read: if isAuthenticated() && request.auth.uid == resource.data.userId;
      allow create: if isAuthenticated() && request.resource.data.userId == request.auth.uid;
      allow update, delete: if false; // Events are immutable
    }
  }
}
```

## Testing the Rules

### Test Mode (Development Only)
For initial testing, you can use test mode:

```javascript
rules_version = '2';
service cloud.firestore {
  match /databases/{database}/documents {
    match /{document=**} {
      allow read, write: if request.time < timestamp.date(2025, 12, 31);
    }
  }
}
```

**⚠️ WARNING**: Test mode allows anyone to read/write. Only use for development!

## Publishing Rules

1. Click **Publish** button in Firebase Console
2. Rules will be active within a few seconds
3. Test your app to ensure everything works

## Verification

After publishing rules:
1. Try adding a contact - should work if logged in
2. Try accessing another user's contacts - should fail
3. Try accessing without login - should fail

## Indexes

If you use `orderBy` queries, you may need to create indexes:

1. Go to Firestore → **Indexes** tab
2. Click **Create Index** if prompted
3. Or create manually:
   - Collection: `users/{userId}/emergency_contacts`
   - Fields: `createdAt` (Ascending)
