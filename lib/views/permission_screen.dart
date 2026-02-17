import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../controllers/permission_controller.dart';
import 'home_page.dart';

class PermissionScreen extends GetView<PermissionController> {
  const PermissionScreen({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Enable Permissions'),
        backgroundColor: Colors.blue,
      ),
      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(24.0),
          child: Obx(
            () => Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const Icon(
                  Icons.location_on,
                  size: 60,
                  color: Colors.blue,
                ),
                const SizedBox(height: 32),
                const Text(
                  'Location Tracer',
                  style: TextStyle(
                    fontSize: 24,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 32),
                // Location Permission
                _buildPermissionItem(
                  icon: Icons.location_on,
                  title: 'Location Permission',
                  subtitle: 'Required to track your location',
                  isGranted: controller.isLocationPermissionGranted.value,
                  onTap: controller.requestLocationPermission,
                ),
                const SizedBox(height: 20),
                // Notification Permission
                _buildPermissionItem(
                  icon: Icons.notifications,
                  title: 'Notification Permission',
                  subtitle:
                      'Required to send geofence alerts. If denied, open app settings to enable notifications.',
                  isGranted: controller.isNotificationPermissionGranted.value,
                  onTap: controller.requestNotificationPermission,
                  buttonLabel: 'Open Settings',
                ),
                const SizedBox(height: 40),
                if (controller.allPermissionsGranted)
                  ElevatedButton(
                    onPressed: () {
                      Get.off(() => const HomePage());
                    },
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.green,
                      padding: const EdgeInsets.symmetric(
                        horizontal: 48,
                        vertical: 16,
                      ),
                    ),
                    child: const Text(
                      'Continue to App',
                      style: TextStyle(fontSize: 16, color: Colors.white),
                    ),
                  )
                else
                  const Text(
                    'Please enable both permissions to continue',
                    style: TextStyle(
                      color: Colors.red,
                      fontWeight: FontWeight.bold,
                    ),
                  )
              ],
            ),
          ),
        ),
      ),
    );
  }



  Widget _buildPermissionItem({
    required IconData icon,
    required String title,
    required String subtitle,
    required bool isGranted,
    required VoidCallback onTap,
    String buttonLabel = 'Enable',
  }) {
    return Container(
      decoration: BoxDecoration(
        border: Border.all(
          color: isGranted ? Colors.green : Colors.orange,
          width: 2,
        ),
        borderRadius: BorderRadius.circular(12),
      ),
      padding: const EdgeInsets.all(16),
      child: Row(
        children: [
          Icon(
            icon,
            size: 40,
            color: isGranted ? Colors.green : Colors.orange,
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  subtitle,
                  style: TextStyle(
                    fontSize: 14,
                    color: Colors.grey[600],
                  ),
                ),
              ],
            ),
          ),
          if (isGranted)
            const Icon(
              Icons.check_circle,
              color: Colors.green,
              size: 28,
            )
          else
            ElevatedButton(
              onPressed: onTap,
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.blue,
              ),
              child: Text(
                buttonLabel,
                style: const TextStyle(color: Colors.white),
              ),
            ),
        ],
      ),
    );
  }
}
