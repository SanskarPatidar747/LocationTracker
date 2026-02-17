import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';
import '../controllers/geofence_controller.dart';
import '../controllers/location_controller.dart';
import '../models/location_model.dart';

class HomePage extends GetView<LocationController> {
  const HomePage({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    final geofenceController = Get.isRegistered<GeofenceController>()
        ? Get.find<GeofenceController>()
        : Get.put(GeofenceController());
    geofenceController.startMonitoring();

    return Scaffold(
      appBar: AppBar(
        title: const Text('Location Tracer'),
        backgroundColor: Colors.blue,
        actions: [
          Obx(
            () => geofenceController.targetLocation.value != null
                ? IconButton(
                    icon: const Icon(Icons.clear),
                    onPressed: () => geofenceController.clearTargetLocation(),
                  )
                : const SizedBox(),
          ),
        ],
      ),
      body: Obx(() {
        final currentLoc = controller.currentLocation.value;
        final hasPerm = controller.isLocationPermissionGranted.value && controller.isLocationServiceEnabled.value;

        // If permissions are granted but location is not yet fetched, trigger fetch
        if (hasPerm && currentLoc == null) {
          // Only call once per build
          Future.microtask(() => controller.getCurrentLocation());
        }

        if (!hasPerm) {
          return Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const Icon(Icons.location_off, size: 60, color: Colors.red),
                const SizedBox(height: 16),
                const Text('Location Not Available', style: TextStyle(fontWeight: FontWeight.bold)),
                const SizedBox(height: 24),
                ElevatedButton(
                  onPressed: () async {
                    await controller.requestLocationPermission();
                    await controller.checkLocationService();
                  },
                  child: const Text('Enable Location'),
                ),
              ],
            ),
          );
        }

        if (currentLoc == null) {
          return const Center(child: CircularProgressIndicator());
        }

        return Stack(
          children: [
            MapView(
              currentLocation: currentLoc,
              geofenceController: geofenceController,
            ),
            Positioned(
              bottom: 20,
              left: 20,
              right: 20,
              child: Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(12),
                  boxShadow: [BoxShadow(color: Colors.black12, blurRadius: 8)],
                ),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Text('Tap map to set target', style: TextStyle(fontWeight: FontWeight.bold)),
                    const SizedBox(height: 8),
                    Obx(() {
                      final distance = geofenceController.lastCheckedDistance.value;
                      if (geofenceController.targetLocation.value == null) return const Text("No target set");
                      if (distance == null) return const Text("Calculating...");
                      return Text(
                        'Distance: ${distance.toStringAsFixed(0)}m',
                        style: TextStyle(color: distance <= 200 ? Colors.green : Colors.orange),
                      );
                    }),
                  ],
                ),
              ),
            ),
          ],
        );
      }),
    );
  }
}

class MapView extends StatefulWidget {
  final LocationModel currentLocation;
  final GeofenceController geofenceController;

  const MapView({required this.currentLocation, required this.geofenceController, Key? key}) : super(key: key);

  @override
  State<MapView> createState() => _MapViewState();
}

class _MapViewState extends State<MapView> {
  final MapController mapController = MapController();

  @override
  void initState() {
    super.initState();
    ever(Get.find<LocationController>().currentLocation, (LocationModel? loc) {
      if (loc != null && mounted) {
        mapController.move(LatLng(loc.latitude, loc.longitude), 17);
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return FlutterMap(
      mapController: mapController,
      options: MapOptions(
        // FIXED: Back to 'center' and 'zoom' for your version
        center: LatLng(widget.currentLocation.latitude, widget.currentLocation.longitude),
        zoom: 17,
        onTap: (tapPosition, latLng) {
          widget.geofenceController.setTargetLocation(LocationModel(
            latitude: latLng.latitude,
            longitude: latLng.longitude,
            name: "Target",
          ));
        },
      ),
      children: [
        TileLayer(
  urlTemplate: 'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
  userAgentPackageName: 'com.myuniqueapp.geotracer.2026', // Use a unique name here
),
        Obx(() {
          final markers = <Marker>[];
          
          // Current Position
          markers.add(Marker(
            point: LatLng(widget.currentLocation.latitude, widget.currentLocation.longitude),
            width: 40,
            height: 40,
            // FIXED: Back to 'builder' for your version
            builder: (ctx) => const Icon(Icons.my_location, color: Colors.blue, size: 30),
          ));

          // Target Position
          final target = widget.geofenceController.targetLocation.value;
          if (target != null) {
            markers.add(Marker(
              point: LatLng(target.latitude, target.longitude),
              width: 40,
              height: 40,
              builder: (ctx) => const Icon(Icons.location_on, color: Colors.red, size: 40),
            ));
          }
          return MarkerLayer(markers: markers);
        }),
        Obx(() {
          final target = widget.geofenceController.targetLocation.value;
          if (target == null) return const SizedBox.shrink();

          return CircleLayer(
            circles: [
              CircleMarker(
                point: LatLng(target.latitude, target.longitude),
                radius: widget.geofenceController.getGeofenceRadius().toDouble(),
                useRadiusInMeter: true,
                color: Colors.red.withOpacity(0.2),
                borderColor: Colors.red,
                borderStrokeWidth: 2,
              ),
            ],
          );
        }),
      ],
    );
  }
}