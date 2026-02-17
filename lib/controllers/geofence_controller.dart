import 'package:get/get.dart';
import 'package:geolocator/geolocator.dart';
import '../models/location_model.dart';
import '../services/geofence_service.dart';
import 'location_controller.dart';

class GeofenceController extends GetxController {
  final targetLocation = Rx<LocationModel?>(null);
  final isMonitoring = Rx<bool>(false);
  final lastCheckedDistance = Rx<double?>(null);

  final GeofenceService _geofenceService = GeofenceService();
  late LocationController _locationController;

  @override
  void onInit() {
    super.onInit();
    _locationController = Get.find<LocationController>();
    _loadTargetLocation();
  }

  Future<void> _loadTargetLocation() async {
    targetLocation.value = _geofenceService.getTargetLocation();
  }

  Future<void> setTargetLocation(LocationModel location) async {
    targetLocation.value = location;
    await _geofenceService.saveTargetLocation(location);
    startMonitoring();
  }

  void startMonitoring() {
    if (isMonitoring.value) return;
    isMonitoring.value = true;

    _locationController.getPositionStream().listen((Position position) {
      if (targetLocation.value != null && _locationController.currentLocation.value != null) {
        _checkGeofence(
          LocationModel(
            latitude: position.latitude,
            longitude: position.longitude,
            name: 'Current Location',
          ),
        );
      }
    });
  }

  void stopMonitoring() {
    isMonitoring.value = false;
  }

  Future<void> _checkGeofence(LocationModel currentLoc) async {
    if (targetLocation.value == null) return;

    final distance = _geofenceService.calculateDistance(
      currentLoc.latitude,
      currentLoc.longitude,
      targetLocation.value!.latitude,
      targetLocation.value!.longitude,
    );

    final radius = getGeofenceRadius();

    if (distance <= radius) {
      // inside geofence: show 0 to indicate within
      lastCheckedDistance.value = 0;
    } else {
      // outside geofence: show actual distance
      lastCheckedDistance.value = distance;
    }

    await _geofenceService.checkGeofence(targetLocation.value!, currentLoc);
  }

  Future<void> clearTargetLocation() async {
    targetLocation.value = null;
    stopMonitoring();
    await _geofenceService.clearTargetLocation();
  }

  double getGeofenceRadius() {
    return GeofenceService.GEOFENCE_RADIUS;
  }
}
