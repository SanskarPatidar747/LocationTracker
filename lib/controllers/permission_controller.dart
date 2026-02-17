import 'package:get/get.dart';
import 'package:geolocator/geolocator.dart';
import '../services/notification_service.dart';
import 'location_controller.dart';

class PermissionController extends GetxController {
  final isLocationPermissionGranted = Rx<bool>(false);
  final isNotificationPermissionGranted = Rx<bool>(false);
  final isLocationServiceEnabled = Rx<bool>(false);
  final isLoadingPermissions = Rx<bool>(false);

  late NotificationService notificationService;

  @override
  void onInit() {
    super.onInit();
    notificationService = NotificationService();
    _initializePermissions();
  }

  Future<void> _initializePermissions() async {
    try {
      isLoadingPermissions.value = true;
      await notificationService.init();
      await checkLocationPermission();
      if (isLocationPermissionGranted.value) {
        try {
          await Get.find<LocationController>().getCurrentLocation();
        } catch (_) {}
      }
      await checkLocationService();
      await checkNotificationPermission();
    } finally {
      isLoadingPermissions.value = false;
    }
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

  Future<void> checkNotificationPermission() async {
    try {
      final enabled = await notificationService.areNotificationsEnabled();
      isNotificationPermissionGranted.value = enabled;
    } catch (e) {
      isNotificationPermissionGranted.value = false;
    }
  }

  Future<void> requestLocationPermission() async {
    try {
      final permission = await Geolocator.requestPermission();
      if (permission == LocationPermission.denied) {
        isLocationPermissionGranted.value = false;
      } else if (permission == LocationPermission.deniedForever) {
        await Geolocator.openAppSettings();
        isLocationPermissionGranted.value = false;
      } else {
        isLocationPermissionGranted.value = true;
        // fetch current location now that permission is granted
        try {
          final locCtrl = Get.find<LocationController>();
          await locCtrl.getCurrentLocation();
        } catch (_) {}
      }
    } catch (e) {
      Get.snackbar('Error', 'Failed to request location permission: $e');
    }
  }

  Future<void> requestNotificationPermission() async {
    try {
      final granted = await notificationService.requestPermission();
      if (granted) {
        isNotificationPermissionGranted.value = true;
        Get.snackbar('Success', 'Notification permission enabled');
        return;
      }

      // If requestPermission did not grant, open app settings and ask user to enable
      final opened = await Geolocator.openAppSettings();
      if (opened) {
        Get.snackbar('Enable Notifications', 'Please enable notifications for this app in settings and return.');
      } else {
        Get.snackbar('Enable Notifications', 'Please enable notifications in your device settings.');
      }
      // Re-check after user returns
      await checkNotificationPermission();
    } catch (e) {
      Get.snackbar('Error', 'Failed to enable notifications: $e');
    }
  }

  bool get allPermissionsGranted =>
      isLocationPermissionGranted.value && isNotificationPermissionGranted.value;

  Rx<bool> get allPermissionsGrantedRx =>
      Rx<bool>(allPermissionsGranted);
}
