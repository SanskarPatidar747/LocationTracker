import 'package:geolocator/geolocator.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/location_model.dart';
import 'notification_service.dart';

class GeofenceService {
  static final GeofenceService _instance = GeofenceService._internal();
  static const double GEOFENCE_RADIUS = 200.0; // 200 meters
  static const String NOTIFICATION_FIRED_KEY = 'notification_fired';

  late SharedPreferences prefs;
  bool notificationFired = false;

  factory GeofenceService() {
    return _instance;
  }

  GeofenceService._internal();

  Future<void> init() async {
    prefs = await SharedPreferences.getInstance();
    notificationFired = prefs.getBool(NOTIFICATION_FIRED_KEY) ?? false;
  }

  double calculateDistance(double lat1, double lon1, double lat2, double lon2) {
    // Use Geolocator's built-in distance calculation (meters)
    return Geolocator.distanceBetween(lat1, lon1, lat2, lon2);
  }

  Future<bool> checkGeofence(
      LocationModel targetLocation, LocationModel currentLocation) async {
    final distance = calculateDistance(
      currentLocation.latitude,
      currentLocation.longitude,
      targetLocation.latitude,
      targetLocation.longitude,
    );

    if (distance <= GEOFENCE_RADIUS && !notificationFired) {
      notificationFired = true;
      await prefs.setBool(NOTIFICATION_FIRED_KEY, true);
      await NotificationService().showNotification(
        'Geofence Alert',
        'You entered the geofence area around ${targetLocation.name}',
      );
      return true;
    }

    return false;
  }

  Future<void> resetNotificationFired() async {
    notificationFired = false;
    await prefs.setBool(NOTIFICATION_FIRED_KEY, false);
  }

  Future<void> saveTargetLocation(LocationModel location) async {
    await prefs.setString('target_lat', location.latitude.toString());
    await prefs.setString('target_lon', location.longitude.toString());
    await prefs.setString('target_name', location.name);
    await resetNotificationFired();
  }

  LocationModel? getTargetLocation() {
    final lat = prefs.getString('target_lat');
    final lon = prefs.getString('target_lon');
    final name = prefs.getString('target_name');

    if (lat != null && lon != null && name != null) {
      return LocationModel(
        latitude: double.parse(lat),
        longitude: double.parse(lon),
        name: name,
      );
    }
    return null;
  }

  Future<void> clearTargetLocation() async {
    await prefs.remove('target_lat');
    await prefs.remove('target_lon');
    await prefs.remove('target_name');
    await resetNotificationFired();
  }
}
