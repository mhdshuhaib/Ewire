# LuxeShop

LuxeShop is a premium Flutter e-commerce application built with Firebase Authentication, Fake Store API product data, encrypted local persistence, voice search, cart/wishlist management, profile utilities, and light/dark theming.

## Environment

This project was developed and verified with:

| Tool | Version |
| --- | --- |
| Flutter | 3.41.1 |
| Dart | 3.11.0 |
| DevTools | 2.54.1 |
| Android compile SDK | Flutter default from installed SDK |

The project SDK constraint is:

```yaml
environment:
  sdk: ^3.11.0
```

## Features

- Firebase email/password authentication
- Google sign-in
- Splash routing based on Firebase auth state
- Home product listing from `https://fakestoreapi.com/products`
- Product category filtering
- Product search by title and category
- Inline voice search with microphone permission handling
- Product details with recommendations
- Cart with encrypted Hive persistence
- Cart quantity controls with minimum quantity of `1`
- Wishlist with encrypted Hive persistence
- Saved addresses and local order history
- Checkout processing and success flow
- Profile screen with Firebase display name/photo support
- Custom top-positioned toast system for success, warning, and error states
- Light and dark theme support
- Responsive UI using `flutter_screenutil`

## Tech Stack

- Flutter Material UI
- Provider for state management
- GetIt for dependency injection
- Dio and HTTP for networking
- Firebase Core and Firebase Auth
- Google Sign-In
- Hive and Hive Flutter for local storage
- Flutter Secure Storage for secrets and preferences
- Permission Handler for runtime permissions
- Speech To Text for voice search
- Cached Network Image and Shimmer for product imagery/loading states
- URL Launcher for external support actions

## Project Structure

```text
lib/
  core/
    constants/       App constants and API endpoints
    network/         Dio client setup
    routes/          Named routes
    storage/         Secure storage and encrypted Hive setup
    theme/           Colors, typography, and app themes
    utils/           Shared utility types
  features/
    auth/            Login, signup, Firebase auth service
    cart/            Cart data, domain, providers, and UI
    notifications/   Notifications page
    products/        Products data, domain, providers, home/details UI
    profile/         Profile, addresses, orders, help center
    settings/        Theme provider/settings
    splash/          Splash and auth-state routing
  shared/
    providers/       Service locator registration
    widgets/         Reusable app widgets
```

## API

Product data is loaded from Fake Store API:

```text
GET https://fakestoreapi.com/products
```

The API base URL is configured in:

```text
lib/core/constants/app_constants.dart
```

Products are fetched only when the Home screen is reached, not during app startup.

## Firebase

Firebase is already configured in the project through:

```text
lib/firebase_options.dart
android/app/google-services.json
ios/Runner/GoogleService-Info.plist
```

For Android Google sign-in, make sure the Firebase console contains the required SHA fingerprints for every app variant you release.

Recommended Firebase/Google Cloud hardening:

- Restrict Firebase API keys by Android package name and SHA fingerprints.
- Restrict iOS keys by bundle identifier.
- Enable only the sign-in providers used by the app.
- Configure production release SHA-1/SHA-256 fingerprints before publishing.

## Platform Permissions

### Android

The app uses:

```xml
<uses-permission android:name="android.permission.INTERNET"/>
<uses-permission android:name="android.permission.RECORD_AUDIO"/>
```

### iOS

The app declares:

```xml
NSMicrophoneUsageDescription
NSSpeechRecognitionUsageDescription
```

These are required for inline voice search.

## Local Storage

Local app data uses encrypted Hive boxes. The Hive encryption key is generated with `Hive.generateSecureKey()` and stored in `flutter_secure_storage`.

Encrypted boxes include:

- Cart
- Wishlist
- Saved addresses
- Order history

Secure preferences are also stored through `flutter_secure_storage`; SharedPreferences is not used.

## Setup

1. Install Flutter 3.41.1 or a compatible Flutter version with Dart 3.11.

2. Fetch dependencies:

```bash
flutter pub get
```

3. Verify Firebase files are present:

```text
android/app/google-services.json
ios/Runner/GoogleService-Info.plist
lib/firebase_options.dart
```

4. Run the app:

```bash
flutter run
```

## Quality Checks

Run static analysis:

```bash
flutter analyze
```

Run tests:

```bash
flutter test
```

Build a debug APK:

```bash
flutter build apk --debug
```

Build a release APK:

```bash
flutter build apk --release
```

Before release, configure a real release signing key in `android/app/build.gradle.kts`. Do not publish builds signed with the debug key.

## App Behavior Notes

- Search matches product title and category only.
- Search remains scoped to the currently selected category.
- Voice search replaces existing search text with recognized speech.
- Voice listening stops when the user changes tabs or navigates away.
- Cart badges display distinct product count, not total unit quantity.
- Product details lets users update cart quantity after adding an item.
- Cart quantity cannot be reduced below `1`.

## Security Notes

- No user password is stored locally.
- Firebase handles authentication.
- Hive local boxes are encrypted.
- Secure storage is used for app preferences and Hive encryption key material.
- Product data is loaded over HTTPS.
- For production, configure release signing, Firebase API restrictions, and backup policy according to your deployment requirements.

## Useful Commands

```bash
flutter pub get
flutter analyze
flutter test
flutter build apk --debug
flutter build apk --release
```

## License

This project is private/internal unless a license is added.
