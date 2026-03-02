# Tailor Shop Flutter App

Android app for the Tailor Shop Management System.

## Setup

### Prerequisites
1. Install Flutter SDK: https://flutter.dev/docs/get-started/install/windows
2. Add Flutter to PATH
3. Install Android Studio + Android SDK
4. Run `flutter doctor` to verify setup

### Install Dependencies
```
flutter pub get
```

### Run on Android Emulator
Make sure the Express.js backend is running on port 3000.
The emulator uses `10.0.2.2` to reach `localhost` on your PC.

```
flutter run
```

### Run on Real Device
Pass the server IP as a dart-define:

```
flutter run --dart-define=API_BASE_URL=http://192.168.x.x:3000
```

### Build APK
```
flutter build apk --dart-define=API_BASE_URL=http://YOUR_SERVER_IP:3000
```
APK will be at `build/app/outputs/flutter-apk/app-release.apk`

## Backend Setup

The Flutter app connects to the Express.js backend REST API.
Make sure to:
1. `npm install` in the `ta/` directory
2. Add `JWT_SECRET` to `ta/.env`
3. Run `npm run dev` or `npm start`

## Architecture

- **State Management**: Riverpod (StateNotifier pattern)
- **Navigation**: go_router
- **HTTP**: http package with JWT bearer tokens
- **Storage**: shared_preferences for JWT token persistence

## Screens

### Public
- Role Selection (Home)
- Track Order by phone number

### Admin
- Dashboard (stats, recent orders, low stock alerts)
- Customers (list, create, edit, view)
- Orders (list with status filter, create, edit, view, status update)
- Inventory (grid view, increment/decrement)
- Tailors (list, create, delete)

### Tailor
- Dashboard (stats, active orders)
- Order Detail (measurements view, status update)
- Edit Measurements (per garment type)
