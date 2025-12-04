# Meal App

A Flutter application that allows users to browse recipes, save favorites, and receive daily recipe notifications.

## Features

### 1. Recipe Browsing
- Browse recipes by category
- View detailed recipe information including ingredients and instructions
- Search for recipes by name
- View random recipe suggestions

### 2. Favorite Recipes (NEW)
- Save your favorite recipes with a single tap (heart icon)
- View all favorites in a dedicated Favorites screen
- Favorites are synced in real-time across the app using Firebase Firestore
- Favorites persist even after closing the app

### 3. Notifications (NEW)
- Daily "Recipe of the Day" notifications at 9:00 AM
- Local notifications that work offline
- Push notifications support via Firebase Cloud Messaging
- Tap on notification to open the app

### 4. Firebase Integration (NEW)
- User authentication ready (optional)
- Cloud storage for favorites (Firestore)
- Cloud messaging for push notifications
- Real-time synchronization

## Getting Started

### Prerequisites
1. Flutter SDK installed (3.9.2 or higher)
2. Dart SDK (comes with Flutter)
3. Node.js and npm (for Firebase CLI)
4. Firebase CLI installed globally: `npm install -g firebase-tools`

### Setup Instructions

#### 1. Install Firebase CLI
```bash
npm install -g firebase-tools
```

#### 2. Firebase Configuration
```bash
cd meal_app
firebase login
flutterfire configure
```

Follow the prompts to:
- Select or create a Firebase project
- Choose your target platforms (Android, iOS, Web, etc.)
- Let flutterfire configure your Firebase settings

#### 3. Install Dependencies
```bash
flutter pub get
```

#### 4. Run the App
```bash
flutter run
```

## Project Structure

```
lib/
├── main.dart                 # App entry point with Firebase initialization
├── firebase_options.dart     # Firebase configuration (generated or manual)
├── models/
│   ├── category.dart
│   ├── meal_summary.dart
│   └── meal_detail.dart
├── screens/
│   ├── categories_screen.dart     # Home screen with category listing
│   ├── meals_by_category_screen.dart
│   ├── meal_detail_screen.dart    # Recipe details with favorite button
│   └── favorites_screen.dart      # NEW: Favorites listing
├── services/
│   ├── api_service.dart           # TheMealDB API integration
│   ├── favorites_service.dart     # NEW: Firestore favorites management
│   └── notification_service.dart  # NEW: Local and push notifications
└── widgets/
    ├── category_card.dart
    └── meal_card.dart             # Updated with favorite button
```

## Configuration Files

### Android (`android/app/`)
- `google-services.json` - Downloaded from Firebase Console during flutterfire configure

### iOS (`ios/Runner/`)
- `GoogleService-Info.plist` - Downloaded from Firebase Console during flutterfire configure

### Firebase
- Security rules for Firestore should allow authenticated users and guests (development mode)

## Usage

### Browsing Recipes
1. Launch the app - Categories screen appears
2. Tap a category to view recipes
3. Tap a recipe to see details

### Managing Favorites
1. On any meal card or detail screen, tap the heart icon (♡)
2. The icon changes to a filled heart (♥)
3. View all favorites by tapping the favorite icon (♥) in the top-right

### Getting Recipe Recommendations
1. Tap the dice icon (🎲) on the home screen for a random recipe
2. Enable notifications to receive daily recommendations

## Notification Configuration

To change the notification time, edit `lib/services/notification_service.dart`:

```dart
await scheduleDailyRecipeNotification(hour: 9, minute: 0); // 9:00 AM
```

## Firebase Firestore Structure

Favorites are stored in the following structure:
```
users/{userId}/favorites/{mealId}
├── idMeal: string
├── strMeal: string
├── strMealThumb: string
└── addedAt: timestamp
```

## Security Notes

For production, update your Firestore security rules:

```javascript
rules_version = '2';
service cloud.firestore {
  match /databases/{database}/documents {
    match /users/{userId}/favorites/{document=**} {
      allow read, write: if request.auth != null && request.auth.uid == userId;
    }
  }
}
```

## Troubleshooting

### Issue: Firebase not initializing
- Ensure `google-services.json` and `GoogleService-Info.plist` are in correct locations
- Run `flutterfire configure` again
- Check Firebase Console for project credentials

### Issue: Notifications not showing
- Grant notification permissions in system settings
- Ensure `flutter_local_notifications` is properly configured
- Check device Do Not Disturb settings

### Issue: Favorites not saving
- Verify Firebase Firestore is enabled in Firebase Console
- Check Firestore security rules allow read/write
- Ensure user is authenticated (or using guest mode)

### Issue: Dependencies not resolving
```bash
flutter clean
flutter pub get
```

## API Integration

This app uses [TheMealDB API](https://www.themealdb.com/) for recipe data:
- Free to use
- No authentication required
- Provides 1000+ recipes

## Additional Resources

- [Flutter Documentation](https://docs.flutter.dev/)
- [Firebase Documentation](https://firebase.google.com/docs)
- [TheMealDB API](https://www.themealdb.com/api.php)
- [Flutter Local Notifications](https://pub.dev/packages/flutter_local_notifications)
- [Firebase Cloud Messaging](https://firebase.google.com/docs/cloud-messaging)

## License

This project is open source and available under the MIT License.
