import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'controllers/location_controller.dart';
import 'controllers/permission_controller.dart';
import 'services/geofence_service.dart';
import 'views/permission_screen.dart';
import 'views/home_page.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  
  // Initialize services
  final geofenceService = GeofenceService();
  await geofenceService.init();
  
  // Initialize GetX controllers
  Get.put(LocationController());
  Get.put(PermissionController());
  
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return GetMaterialApp(
      title: 'Location Tracer',
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.blue),
        useMaterial3: true,
      ),
      home: const _RootDecider(),
      debugShowCheckedModeBanner: false,
    );
  }
}

class _RootDecider extends GetView<PermissionController> {
  const _RootDecider({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Obx(() {
      if (controller.isLoadingPermissions.value) {
        return const Scaffold(
          body: Center(child: CircularProgressIndicator()),
        );
      }

      if (controller.allPermissionsGranted) {
        return const HomePage();
      }

      return const PermissionScreen();
    });
  }
}
