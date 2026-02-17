import 'package:geolocator/geolocator.dart';
import 'package:get/get.dart';
import '../models/location_model.dart';

class LocationController extends GetxController {
  final currentLocation = Rx<LocationModel?>(null);
  final isLocationPermissionGranted = Rx<bool>(false);
  final isLocationServiceEnabled = Rx<bool>(false);
  final isLoading = Rx<bool>(false);

  @override
  void onInit() {
    super.onInit();
    checkLocationPermission();
    checkLocationService();
    getCurrentLocation();
  }

  Future<void> checkLocationPermission() async {
    try {
      final permission = await Geolocator.checkPermission();
      isLocationPermissionGranted.value = permission == LocationPermission.whileInUse || 
                                          permission == LocationPermission.always;
    } catch (e) {
      isLocationPermissionGranted.value = false;
    }
  }

  Future<void> checkLocationService() async {
    try {
      final isServiceEnabled = await Geolocator.isLocationServiceEnabled();
      isLocationServiceEnabled.value = isServiceEnabled;
    } catch (e) {
      isLocationServiceEnabled.value = false;
    }
  }

  Future<bool> requestLocationPermission() async {
    try {
      final permission = await Geolocator.requestPermission();
      final granted = permission == LocationPermission.whileInUse || 
                      permission == LocationPermission.always;
      isLocationPermissionGranted.value = granted;
      return granted;
    } catch (e) {
      return false;
    }
  }

  Future<void> getCurrentLocation() async {
    try {
      isLoading.value = true;
      if (!isLocationServiceEnabled.value) {
        await Geolocator.openLocationSettings();
        return;
      }

      if (!isLocationPermissionGranted.value) {
        final granted = await requestLocationPermission();
        if (!granted) {
          isLoading.value = false;
          return;
        }
      }

      final position = await Geolocator.getCurrentPosition(
        desiredAccuracy: LocationAccuracy.high,
      );

      currentLocation.value = LocationModel(
        latitude: position.latitude,
        longitude: position.longitude,
        name: 'Current Location',
      );
    } catch (e) {
      Get.snackbar('Error', 'Failed to get location: $e');
    } finally {
      isLoading.value = false;
    }
  }

  Stream<Position> getPositionStream() {
    return Geolocator.getPositionStream(
      locationSettings: const LocationSettings(
        accuracy: LocationAccuracy.high,
        distanceFilter: 10,
      ),
    );
  }
}
