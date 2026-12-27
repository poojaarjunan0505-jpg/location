import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';
import 'package:material_ui/material_ui.dart';

import '../core/theme/app_theme.dart';
import '../models/vehicle.dart';
import '../services/api_service.dart';
import '../services/external_map_launcher.dart';
import '../services/socket_service.dart';
import 'history_playback_screen.dart';

enum MapLayerMode { hybrid, satellite, street }

/// Free live Satellite / Hybrid / Street map (flutter_map + Esri World Imagery / OSM)
/// connected directly to backend REST APIs and real-time Socket.IO updates.
class LiveMapScreen extends StatefulWidget {
  const LiveMapScreen({super.key, this.initialVehicleId});

  final String? initialVehicleId;

  @override
  State<LiveMapScreen> createState() => _LiveMapScreenState();
}

class _LiveMapScreenState extends State<LiveMapScreen> {
  final _mapController = MapController();

  List<Vehicle> _vehicles = [];
  List<GeofenceZone> _geofences = [];
  final Map<String, List<LatLng>> _trails = {};
  String? _selectedId;
  bool _showGeofences = true;
  bool _followSelected = false;
  bool _loading = true;
  MapLayerMode _layerMode = MapLayerMode.hybrid;

  @override
  void initState() {
    super.initState();
    _loadData();
    SocketService.instance.connect(
      token: ApiService.instance.token,
      onVehicleUpdate: (payload) {
        final updated = Vehicle.fromJson(payload);
        if (!mounted) return;
        setState(() {
          final idx = _vehicles.indexWhere((v) => v.id == updated.id);
          if (idx >= 0) {
            _vehicles[idx] = updated;
          } else {
            _vehicles = [updated, ..._vehicles];
          }
          final trail = _trails.putIfAbsent(updated.id, () => []);
          trail.add(LatLng(updated.latitude, updated.longitude));
          if (trail.length > 80) trail.removeAt(0);
        });
        if (_followSelected && updated.id == _selectedId) {
          _mapController.move(
            LatLng(updated.latitude, updated.longitude),
            _mapController.camera.zoom,
          );
        }
      },
    );
  }

  Future<void> _loadData() async {
    try {
      final results = await Future.wait([
        ApiService.instance.fetchVehicles(),
        ApiService.instance.fetchGeofences(),
      ]);
      final vList = results[0] as List<Vehicle>;
      final gList = results[1] as List<GeofenceZone>;
      if (!mounted) return;
      setState(() {
        _vehicles = vList;
        _geofences = gList;
        _selectedId = widget.initialVehicleId ??
            (_vehicles.isNotEmpty ? _vehicles.first.id : null);
      });
      final selected = _selectedVehicle;
      if (selected != null) {
        _loadTrail(selected.id);
        _mapController.move(
          LatLng(selected.latitude, selected.longitude),
          widget.initialVehicleId != null ? 15.0 : 11.2,
        );
      }
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('$e'.replaceFirst('Exception: ', ''))),
      );
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  Future<void> _loadTrail(String vehicleId) async {
    try {
      final pts = await ApiService.instance.fetchHistory(vehicleId);
      if (!mounted) return;
      setState(() {
        _trails[vehicleId] = pts.map((p) => LatLng(p.latitude, p.longitude)).toList();
      });
    } catch (_) {
      // Ignore trail load error if no history yet
    }
  }

  @override
  void dispose() {
    _mapController.dispose();
    super.dispose();
  }

  Vehicle? get _selectedVehicle {
    if (_vehicles.isEmpty) return null;
    return _vehicles.firstWhere(
      (v) => v.id == _selectedId,
      orElse: () => _vehicles.first,
    );
  }

  void _centerOnVehicle(Vehicle v, {double zoom = 15.5}) {
    _mapController.move(LatLng(v.latitude, v.longitude), zoom);
  }

  void _fitAllVehicles() {
    if (_vehicles.isEmpty) return;
    final bounds = LatLngBounds.fromPoints(
      _vehicles.map((v) => LatLng(v.latitude, v.longitude)).toList(),
    );
    _mapController.fitCamera(
      CameraFit.bounds(
        bounds: bounds,
        padding: const EdgeInsets.fromLTRB(52, 90, 52, 260),
        maxZoom: 15,
      ),
    );
  }

  void _cycleLayerMode() {
    setState(() {
      switch (_layerMode) {
        case MapLayerMode.hybrid:
          _layerMode = MapLayerMode.satellite;
          break;
        case MapLayerMode.satellite:
          _layerMode = MapLayerMode.street;
          break;
        case MapLayerMode.street:
          _layerMode = MapLayerMode.hybrid;
          break;
      }
    });
  }

  String get _layerLabel {
    switch (_layerMode) {
      case MapLayerMode.satellite:
        return 'Satellite';
      case MapLayerMode.hybrid:
        return 'Hybrid';
      case MapLayerMode.street:
        return 'Street';
    }
  }

  Future<void> _toggleEngineLock(Vehicle v) async {
    final cmd = v.engineLocked ? 'unlock' : 'lock';
    try {
      final updated = await ApiService.instance.sendCommand(v.id, cmd);
      if (!mounted) return;
      if (updated != null) {
        setState(() {
          _vehicles = _vehicles.map((x) => x.id == updated.id ? updated : x).toList();
        });
      }
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('${v.plateNumber}: Engine $cmd sent')),
      );
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('$e'.replaceFirst('Exception: ', ''))),
      );
    }
  }

  List<Widget> _buildTileLayers() {
    if (_layerMode == MapLayerMode.street) {
      return [
        TileLayer(
          urlTemplate: 'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
          userAgentPackageName: 'com.example.location',
          maxNativeZoom: 19,
        ),
      ];
    }

    return [
      TileLayer(
        urlTemplate:
            'https://server.arcgisonline.com/ArcGIS/rest/services/World_Imagery/MapServer/tile/{z}/{y}/{x}',
        userAgentPackageName: 'com.example.location',
        maxNativeZoom: 18,
      ),
      if (_layerMode == MapLayerMode.hybrid) ...[
        TileLayer(
          urlTemplate:
              'https://server.arcgisonline.com/ArcGIS/rest/services/Reference/World_Transportation/MapServer/tile/{z}/{y}/{x}',
          userAgentPackageName: 'com.example.location',
          maxNativeZoom: 18,
        ),
        TileLayer(
          urlTemplate:
              'https://server.arcgisonline.com/ArcGIS/rest/services/Reference/World_Boundaries_and_Places/MapServer/tile/{z}/{y}/{x}',
          userAgentPackageName: 'com.example.location',
          maxNativeZoom: 18,
        ),
      ],
    ];
  }

  @override
  Widget build(BuildContext context) {
    final selected = _selectedVehicle;
    final initialCenter = selected != null
        ? LatLng(selected.latitude, selected.longitude)
        : const LatLng(13.0620, 80.2190);
    final activeGeofences = _geofences.where((g) => g.active).toList();
    final trailPoints = selected != null ? (_trails[selected.id] ?? const <LatLng>[]) : const <LatLng>[];

    return Scaffold(
      appBar: AppBar(
        flexibleSpace: Container(
          decoration: const BoxDecoration(gradient: AppColors.headerGradient),
        ),
        title: const Text('Live Map'),
        actions: [
          IconButton(
            tooltip: 'Fit all vehicles',
            onPressed: _fitAllVehicles,
            icon: const Icon(Icons.fit_screen_rounded),
          ),
          IconButton(
            tooltip: 'Toggle Geofences',
            onPressed: () => setState(() => _showGeofences = !_showGeofences),
            icon: Icon(
              _showGeofences
                  ? Icons.track_changes_rounded
                  : Icons.location_off_outlined,
            ),
          ),
        ],
      ),
      body: Stack(
        children: [
          FlutterMap(
            mapController: _mapController,
            options: MapOptions(
              initialCenter: initialCenter,
              initialZoom: widget.initialVehicleId != null ? 15.0 : 11.2,
              minZoom: 3,
              maxZoom: 19,
            ),
            children: [
              ..._buildTileLayers(),
              if (_showGeofences && activeGeofences.isNotEmpty)
                CircleLayer(
                  circles: activeGeofences
                      .map(
                        (z) => CircleMarker(
                          point: LatLng(z.latitude, z.longitude),
                          radius: z.radiusMeters,
                          useRadiusInMeter: true,
                          color: AppColors.primary.withValues(alpha: 0.16),
                          borderColor: Colors.amberAccent,
                          borderStrokeWidth: 2,
                        ),
                      )
                      .toList(),
                ),
              if (trailPoints.length > 1)
                PolylineLayer(
                  polylines: [
                    Polyline(
                      points: trailPoints,
                      color: const Color(0xFF00E5FF),
                      strokeWidth: 4,
                    ),
                  ],
                ),
              MarkerLayer(
                markers: _vehicles.map((v) {
                  final isSelected = v.id == _selectedId;
                  return Marker(
                    point: LatLng(v.latitude, v.longitude),
                    width: isSelected ? 124 : 46,
                    height: isSelected ? 64 : 46,
                    alignment: Alignment.center,
                    child: GestureDetector(
                      onTap: () {
                        setState(() => _selectedId = v.id);
                        _loadTrail(v.id);
                        _centerOnVehicle(
                          v,
                          zoom: _mapController.camera.zoom.clamp(13.0, 18.0),
                        );
                      },
                      child: _VehicleMarker(
                        vehicle: v,
                        isSelected: isSelected,
                      ),
                    ),
                  );
                }).toList(),
              ),
              Align(
                alignment: Alignment.topCenter,
                child: Container(
                  margin: const EdgeInsets.only(top: 14),
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                  decoration: BoxDecoration(
                    color: Colors.black54,
                    borderRadius: BorderRadius.circular(6),
                  ),
                  child: Text(
                    _layerMode == MapLayerMode.street
                        ? '© OpenStreetMap contributors'
                        : '© Esri World Imagery',
                    style: const TextStyle(color: Colors.white, fontSize: 10),
                  ),
                ),
              ),
            ],
          ),

          if (_loading)
            const Center(child: CircularProgressIndicator()),

          Positioned(
            top: 12,
            left: 12,
            child: Material(
              elevation: 3,
              borderRadius: BorderRadius.circular(22),
              color: Colors.white,
              child: InkWell(
                borderRadius: BorderRadius.circular(22),
                onTap: _cycleLayerMode,
                child: Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 8,
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Icon(
                        Icons.layers_rounded,
                        size: 18,
                        color: AppColors.primary,
                      ),
                      const SizedBox(width: 6),
                      Text(
                        _layerLabel,
                        style: const TextStyle(
                          fontWeight: FontWeight.w700,
                          fontSize: 12.5,
                          color: AppColors.textPrimary,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),

          Positioned(
            top: 12,
            right: 12,
            child: Column(
              children: [
                _MapControlButton(
                  tooltip: _followSelected ? 'Stop following' : 'Follow vehicle',
                  icon: _followSelected
                      ? Icons.gps_fixed_rounded
                      : Icons.gps_not_fixed_rounded,
                  active: _followSelected,
                  onPressed: () {
                    setState(() => _followSelected = !_followSelected);
                    if (_followSelected && selected != null) {
                      _centerOnVehicle(selected);
                    }
                  },
                ),
                const SizedBox(height: 8),
                _MapControlButton(
                  tooltip: 'Zoom in',
                  icon: Icons.add_rounded,
                  onPressed: () {
                    final z = (_mapController.camera.zoom + 1).clamp(3.0, 19.0);
                    _mapController.move(_mapController.camera.center, z);
                  },
                ),
                const SizedBox(height: 6),
                _MapControlButton(
                  tooltip: 'Zoom out',
                  icon: Icons.remove_rounded,
                  onPressed: () {
                    final z = (_mapController.camera.zoom - 1).clamp(3.0, 19.0);
                    _mapController.move(_mapController.camera.center, z);
                  },
                ),
              ],
            ),
          ),

          if (selected != null)
            Positioned(
              left: 12,
              right: 12,
              bottom: 14,
              child: Card(
                elevation: 6,
                child: Padding(
                  padding: const EdgeInsets.all(14),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Row(
                        children: [
                          CircleAvatar(
                            backgroundColor:
                                selected.status.color.withValues(alpha: 0.16),
                            child: Icon(
                              selected.type.icon,
                              color: selected.status.color,
                            ),
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  '${selected.plateNumber} · ${selected.modelName}',
                                  style: const TextStyle(
                                    fontWeight: FontWeight.w700,
                                    fontSize: 14.5,
                                  ),
                                ),
                                Text(
                                  'Driver: ${selected.driverName} (${selected.driverPhone})',
                                  style: const TextStyle(
                                    fontSize: 11.5,
                                    color: AppColors.textSecondary,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 9,
                              vertical: 4,
                            ),
                            decoration: BoxDecoration(
                              color: selected.status.color,
                              borderRadius: BorderRadius.circular(12),
                            ),
                            child: Text(
                              '${selected.speedKmh.round()} km/h',
                              style: const TextStyle(
                                color: Colors.white,
                                fontSize: 11.5,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 8),
                      Row(
                        children: [
                          const Icon(
                            Icons.place_rounded,
                            size: 15,
                            color: Color(0xFFE91E63),
                          ),
                          const SizedBox(width: 4),
                          Expanded(
                            child: Text(
                              '${selected.latitude.toStringAsFixed(5)}, ${selected.longitude.toStringAsFixed(5)} · ${selected.address}',
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(
                                fontSize: 11.5,
                                color: AppColors.textSecondary,
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 10),
                      Row(
                        children: [
                          Expanded(
                            child: _QuickLaunchButton(
                              icon: Icons.map_rounded,
                              label: 'Google Maps',
                              color: const Color(0xFF1A73E8),
                              onTap: () => ExternalMapLauncher.openInGoogleMaps(
                                context,
                                selected.latitude,
                                selected.longitude,
                              ),
                            ),
                          ),
                          const SizedBox(width: 6),
                          Expanded(
                            child: _QuickLaunchButton(
                              icon: Icons.navigation_rounded,
                              label: 'Navigate',
                              color: const Color(0xFF28A745),
                              onTap: () => ExternalMapLauncher.openDirections(
                                context,
                                selected.latitude,
                                selected.longitude,
                              ),
                            ),
                          ),
                          const SizedBox(width: 6),
                          Expanded(
                            child: _QuickLaunchButton(
                              icon: Icons.streetview_rounded,
                              label: 'Street View',
                              color: const Color(0xFFEF6C00),
                              onTap: () => ExternalMapLauncher.openStreetView(
                                context,
                                selected.latitude,
                                selected.longitude,
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 8),
                      Row(
                        children: [
                          Expanded(
                            child: OutlinedButton.icon(
                              onPressed: () {
                                Navigator.push(
                                  context,
                                  MaterialPageRoute(
                                    builder: (_) =>
                                        HistoryPlaybackScreen(vehicle: selected),
                                  ),
                                );
                              },
                              icon: const Icon(Icons.play_arrow_rounded, size: 18),
                              label: const Text('History'),
                            ),
                          ),
                          const SizedBox(width: 8),
                          Expanded(
                            child: ElevatedButton.icon(
                              style: ElevatedButton.styleFrom(
                                backgroundColor: selected.engineLocked
                                    ? const Color(0xFF28A745)
                                    : AppColors.primary,
                                foregroundColor: Colors.white,
                              ),
                              onPressed: () => _toggleEngineLock(selected),
                              icon: Icon(
                                selected.engineLocked
                                    ? Icons.lock_open_rounded
                                    : Icons.lock_rounded,
                                size: 18,
                              ),
                              label: Text(
                                selected.engineLocked ? 'Unlock' : 'Lock Engine',
                              ),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}

class _QuickLaunchButton extends StatelessWidget {
  const _QuickLaunchButton({
    required this.icon,
    required this.label,
    required this.color,
    required this.onTap,
  });

  final IconData icon;
  final String label;
  final Color color;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      borderRadius: BorderRadius.circular(10),
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 6),
        decoration: BoxDecoration(
          color: color.withValues(alpha: 0.10),
          borderRadius: BorderRadius.circular(10),
          border: Border.all(color: color.withValues(alpha: 0.28)),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icon, size: 16, color: color),
            const SizedBox(width: 4),
            Flexible(
              child: Text(
                label,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  fontSize: 11,
                  fontWeight: FontWeight.w700,
                  color: color,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _MapControlButton extends StatelessWidget {
  const _MapControlButton({
    required this.tooltip,
    required this.icon,
    required this.onPressed,
    this.active = false,
  });

  final String tooltip;
  final IconData icon;
  final VoidCallback onPressed;
  final bool active;

  @override
  Widget build(BuildContext context) {
    return Material(
      elevation: 3,
      shape: const CircleBorder(),
      color: active ? AppColors.primary : Colors.white,
      child: IconButton(
        tooltip: tooltip,
        visualDensity: VisualDensity.compact,
        onPressed: onPressed,
        icon: Icon(
          icon,
          size: 20,
          color: active ? Colors.white : AppColors.primary,
        ),
      ),
    );
  }
}

class _VehicleMarker extends StatelessWidget {
  const _VehicleMarker({required this.vehicle, required this.isSelected});

  final Vehicle vehicle;
  final bool isSelected;

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        AnimatedContainer(
          duration: const Duration(milliseconds: 200),
          padding: const EdgeInsets.all(6),
          decoration: BoxDecoration(
            color: vehicle.status.color,
            shape: BoxShape.circle,
            border: Border.all(
              color: Colors.white,
              width: isSelected ? 3 : 2,
            ),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(alpha: 0.4),
                blurRadius: isSelected ? 10 : 5,
                offset: const Offset(0, 2),
              ),
            ],
          ),
          child: Icon(
            vehicle.type.icon,
            color: Colors.white,
            size: isSelected ? 22 : 17,
          ),
        ),
        if (isSelected)
          Container(
            margin: const EdgeInsets.only(top: 2),
            padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
            decoration: BoxDecoration(
              color: AppColors.primary,
              borderRadius: BorderRadius.circular(6),
              boxShadow: const [BoxShadow(color: Colors.black26, blurRadius: 4)],
            ),
            child: Text(
              vehicle.plateNumber,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(
                color: Colors.white,
                fontSize: 9.5,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
      ],
    );
  }
}
