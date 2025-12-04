# Meal App - Firebase Setup Instructions

## Prerequisites
Before running `flutterfire configure`, you need to have the following installed:

1. **Node.js and npm** - Download from https://nodejs.org/
2. **Firebase CLI** - Install globally after Node.js:
   ```bash
   npm install -g firebase-tools
   ```

## Firebase Configuration Steps

### 1. Install Firebase CLI
```bash
npm install -g firebase-tools
```

### 2. Login to Firebase
```bash
firebase login
```

### 3. Run FlutterFire Configuration
```bash
flutterfire configure
```

Follow the prompts to:
- Select or create a Firebase project
- Select your target platforms (Android, iOS, Web, etc.)
- Configure Firebase services

### 4. Manual Configuration (if flutterfire configure fails)

If you can't use `flutterfire configure`, you can manually create the configuration files:

#### For Android:
1. Download `google-services.json` from Firebase Console
2. Place it in `android/app/google-services.json`
3. Ensure your Android build.gradle has the Google services plugin:
   ```gradle
   classpath 'com.google.gms:google-services:4.3.15'
   ```

#### For iOS:
1. Download `GoogleService-Info.plist` from Firebase Console
2. Add it to your Xcode project under `ios/Runner/`
3. Run `flutter pub get` and `flutter run` to ensure the file is recognized

#### For Web:
1. Get your Firebase configuration object from Firebase Console
2. Add it to `web/index.html` in the body before the Firebase scripts

## Project Configuration

This meal app project includes:
- ✅ **Favorites Management** - Save favorite recipes to Firestore
- ✅ **Local Notifications** - Daily recipe reminders
- ✅ **Firebase Cloud Messaging** - Push notifications support
- ✅ **Real-time Sync** - Favorites sync across devices

## Running the App

After Firebase configuration:

```bash
flutter pub get
flutter run
```

## Features

### 1. Favorite Recipes
- Tap the heart icon on any meal card to add/remove from favorites
- View all favorites in the Favorites screen
- Favorites are stored in Firestore and synced in real-time

### 2. Notifications
- The app schedules a daily "Recipe of the Day" notification at 9:00 AM
- Tap the notification to open the app
- Customize notification time in `notification_service.dart`

### 3. Random Meal
- Tap the dice icon to see a random recipe

## Troubleshooting

If you encounter issues:

1. **Firebase not initializing** - Ensure google-services.json and GoogleService-Info.plist are in the correct locations
2. **Notifications not showing** - Check notification permissions in system settings
3. **Firestore errors** - Ensure your Firebase Firestore is in "Start in test mode" or configure appropriate security rules

## Security Rules for Firestore

Add these security rules to your Firestore (for development):

```javascript
rules_version = '2';
service cloud.firestore {
  match /databases/{database}/documents {
    match /users/{userId}/favorites/{document=**} {
      allow read, write: if request.auth != null && request.auth.uid == userId;
      allow read, write: if userId == 'guest_user'; // Allow guest access for testing
    }
  }
}
```

## Support

For more information on Firebase setup with Flutter:
- https://firebase.google.com/docs/flutter/setup
- https://firebase.google.com/docs/cloud-messaging/flutter/client
