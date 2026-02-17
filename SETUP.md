# Location Tracer - Geofencing App

A Flutter app that uses geofencing to monitor when users enter a 200m radius around a target location.

## Features

- **Location Permission Handling**: Requests and validates location permissions before showing map
- **Notification Permission Handling**: Requests notification permissions for geofence alerts
- **Map Integration**: Google Maps to select target locations
- **Geofencing**: 200m radius geofence with notifications when entering
- **Persistent Storage**: Uses SharedPreferences to save target location
- **Real-time Monitoring**: Continuous location tracking with geofence checks
- **Simple UI**: Clean permission screens and intuitive map interface
- **GetX Architecture**: MVC pattern with GetX for state management

## Project Structure

```
lib/
├── main.dart                           # App initialization with GetX
├── models/
│   └── location_model.dart             # LocationModel class
├── controllers/
│   ├── location_controller.dart        # Location tracking logic
│   └── geofence_controller.dart        # Geofence management logic
├── services/
│   ├── notification_service.dart       # Local notifications
│   └── geofence_service.dart           # Geofence calculations
└── views/
    ├── permission_screen.dart          # Permission handling UI
    └── home_page.dart                  # Map and main interface
```

## Setup Instructions

### Android Setup

1. **Google Maps API Key**
   - Go to [Google Cloud Console](https://console.cloud.google.com/)
   - Create a new project
   - Enable Maps SDK for Android
   - Create an API key
   - Add to `android/app/src/main/AndroidManifest.xml`:

```xml
<meta-data
    android:name="com.google.android.geo.API_KEY"
    android:value="YOUR_API_KEY_HERE"/>
```

2. **Location Permissions** (Already configured in AndroidManifest.xml)
   - ACCESS_FINE_LOCATION
   - ACCESS_COARSE_LOCATION
   - POST_NOTIFICATIONS

### iOS Setup

1. **Google Maps API Key**
   - Same as Android, get API from Google Cloud Console
   - Add to `ios/Runner/GeneratedPluginRegistrant.m` or use pubspec configuration

2. **Location Permissions** (Already configured in Info.plist)
   - NSLocationWhenInUseUsageDescription
   - NSLocationAlwaysAndWhenInUseUsageDescription

### Dependencies

Run to get dependencies:
```bash
flutter pub get
```

Key packages:
- `get`: State management with GetX
- `geolocator`: Location services
- `google_maps_flutter`: Map display
- `flutter_local_notifications`: Push notifications
- `shared_preferences`: Persistent storage

## How to Use

1. **Start the app** - You'll see the permission screen
2. **Grant Permissions** - Enable location and notification permissions
3. **View Map** - The app shows your current location (blue marker)
4. **Set Target** - Tap on the map to set a target location (red marker)
5. **Geofence Circle** - A 200m radius circle appears around the target
6. **Get Alerts** - When you enter the 200m radius, you'll get a notification
7. **Change Target** - Tap the X button to clear and set a new target

## Key Features Implementation

### Geofence Monitoring
- 200m hardcoded radius
- Distance calculated using Haversine formula
- Notification fires once per target location
- SharedPreferences stores target location persistently
- Location updates checked continuously

### Permission Flow
- App won't show map without both location and notification permissions
- Permission screen shows clear enable/disable status
- Failure to grant permissions shows button to enable
- Users must grant permissions and restart app to proceed

### Notifications
- Uses flutter_local_notifications
- Fires when user enters 200m radius
- Won't repeat until target location changes
- Supports both Android and iOS

## Technical Details

### Controllers
- **LocationController**: Manages user's current position and permissions
- **GeofenceController**: Manages target location and geofence logic

### Services
- **NotificationService**: Handles local push notifications
- **GeofenceService**: Calculates distances and manages geofence state

### Distance Calculation
Uses custom Math implementation for Haversine distance calculation:
- Converts degrees to radians
- Calculates great-circle distance between coordinates
- Returns distance in meters

## Running the App

```bash
# Get dependencies
flutter pub get

# Run development
flutter run

# Build release
flutter build apk      # Android
flutter build ios      # iOS
```

## Troubleshooting

### Map not showing
- Verify Google Maps API key is added correctly
- Check location permission is granted
- Ensure notification permission is granted
- Try restarting the app

### Geofence not triggering
- Ensure both permissions are granted
- Check that target location is set (red marker visible)
- Distance must be within 200m for notification
- Same target location must be selected (notification won't repeat)

### Location not updating
- Enable location services on device
- Check if app has location permission in settings
- Allow fine location permission (not just approximate)

## Notes

- The app uses a hardcoded 200m radius for geofencing
- Notifications are stored in SharedPreferences to prevent duplicates
- Background location tracking depends on OS limitations
- Distance calculation uses simplified math library for reliability
