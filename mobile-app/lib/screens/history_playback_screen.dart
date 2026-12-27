import 'dart:async';
import 'dart:math';

import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';
import 'package:material_ui/material_ui.dart';

import '../core/theme/app_theme.dart';
import '../models/vehicle.dart';
import '../services/api_service.dart';
import '../services/external_map_launcher.dart';

class HistoryPlaybackScreen extends StatefulWidget {
  const HistoryPlaybackScreen({super.key, required this.vehicle});

  final Vehicle vehicle;

  @override
  State<HistoryPlaybackScreen> createState() => _HistoryPlaybackScreenState();
}

class _HistoryPlaybackScreenState extends State<HistoryPlaybackScreen> {
  final _mapController = MapController();
  List<GpsPoint> _points = [];
  bool _loading = true;
  String? _error;
  int _currentIndex = 0;
  bool _playing = false;
  int _speedMultiplier = 1;
  bool _satellite = true;
  Timer? _timer;

  @override
  void initState() {
    super.initState();
    _loadHistory();
  }

  Future<void> _loadHistory() async {
    try {
      final pts = await ApiService.instance.fetchHistory(widget.vehicle.id);
      if (!mounted) return;
      setState(() {
        _points = pts;
        _currentIndex = pts.isNotEmpty ? pts.length - 1 : 0;
      });
      if (pts.isNotEmpty) {
        final last = pts.last;
        _mapController.move(LatLng(last.latitude, last.longitude), 13.0);
      }
    } catch (e) {
      if (!mounted) return;
      setState(() => _error = '$e'.replaceFirst('Exception: ', ''));
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  @override
  void dispose() {
    _timer?.cancel();
    _mapController.dispose();
    super.dispose();
  }

  void _togglePlay() {
    if (_points.isEmpty) return;
    if (_playing) {
      _timer?.cancel();
      setState(() => _playing = false);
      return;
    }
    if (_currentIndex >= _points.length - 1) _currentIndex = 0;
    setState(() => _playing = true);
    _timer = Timer.periodic(
      Duration(milliseconds: (600 / _speedMultiplier).round()),
      (_) {
        if (_currentIndex >= _points.length - 1) {
          _timer?.cancel();
          setState(() => _playing = false);
        } else {
          setState(() => _currentIndex++);
          final p = _points[_currentIndex];
          _mapController.move(
            LatLng(p.latitude, p.longitude),
            _mapController.camera.zoom,
          );
        }
      },
    );
  }

  void _cycleSpeed() {
    setState(() {
      _speedMultiplier = _speedMultiplier == 1
          ? 2
          : _speedMultiplier == 2
              ? 4
              : 1;
    });
    if (_playing) {
      _timer?.cancel();
      _playing = false;
      _togglePlay();
    }
  }

  @override
  Widget build(BuildContext context) {
    final point = _points.isNotEmpty ? _points[_currentIndex] : null;
    final maxSpeed = _points.isEmpty
        ? 0.0
        : _points.map((e) => e.speedKmh).reduce(max);
    final avgSpeed = _points.isEmpty
        ? 0.0
        : _points.map((e) => e.speedKmh).reduce((a, b) => a + b) / _points.length;

    final latLngs =
        _points.map((p) => LatLng(p.latitude, p.longitude)).toList();
    final traveled = latLngs.isEmpty
        ? const <LatLng>[]
        : latLngs.sublist(0, (_currentIndex + 1).clamp(1, latLngs.length));
    final initialCenter = point != null
        ? LatLng(point.latitude, point.longitude)
        : LatLng(widget.vehicle.latitude, widget.vehicle.longitude);

    return Scaffold(
      appBar: AppBar(
        flexibleSpace: Container(
          decoration: const BoxDecoration(gradient: AppColors.headerGradient),
        ),
        title: Text('History · ${widget.vehicle.plateNumber}'),
        actions: [
          if (point != null)
            IconButton(
              tooltip: 'Open point in Google Maps',
              onPressed: () => ExternalMapLauncher.openInGoogleMaps(
                context,
                point.latitude,
                point.longitude,
              ),
              icon: const Icon(Icons.open_in_new_rounded),
            ),
          IconButton(
            tooltip: _satellite ? 'Switch to Street' : 'Switch to Satellite',
            onPressed: () => setState(() => _satellite = !_satellite),
            icon: Icon(_satellite ? Icons.map_rounded : Icons.satellite_alt_rounded),
          ),
        ],
      ),
      body: Column(
        children: [
          Expanded(
            child: Padding(
              padding: const EdgeInsets.all(10),
              child: ClipRRect(
                borderRadius: BorderRadius.circular(14),
                child: FlutterMap(
                  mapController: _mapController,
                  options: MapOptions(
                    initialCenter: initialCenter,
                    initialZoom: 13.0,
                    minZoom: 4,
                    maxZoom: 19,
                  ),
                  children: [
                    if (_satellite) ...[
                      TileLayer(
                        urlTemplate:
                            'https://server.arcgisonline.com/ArcGIS/rest/services/World_Imagery/MapServer/tile/{z}/{y}/{x}',
                        userAgentPackageName: 'com.example.location',
                        maxNativeZoom: 18,
                      ),
                      TileLayer(
                        urlTemplate:
                            'https://server.arcgisonline.com/ArcGIS/rest/services/Reference/World_Transportation/MapServer/tile/{z}/{y}/{x}',
                        userAgentPackageName: 'com.example.location',
                        maxNativeZoom: 18,
                      ),
                    ] else
                      TileLayer(
                        urlTemplate:
                            'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
                        userAgentPackageName: 'com.example.location',
                        maxNativeZoom: 19,
                      ),
                    if (latLngs.length > 1)
                      PolylineLayer(
                        polylines: [
                          Polyline(
                            points: latLngs,
                            color: Colors.white.withValues(alpha: 0.65),
                            strokeWidth: 4,
                          ),
                          if (traveled.length > 1)
                            Polyline(
                              points: traveled,
                              color: const Color(0xFF00E5FF),
                              strokeWidth: 5,
                            ),
                        ],
                      ),
                    if (latLngs.isNotEmpty)
                      MarkerLayer(
                        markers: [
                          Marker(
                            point: latLngs.first,
                            width: 24,
                            height: 24,
                            child: Container(
                              decoration: BoxDecoration(
                                color: const Color(0xFF28A745),
                                shape: BoxShape.circle,
                                border: Border.all(
                                  color: Colors.white,
                                  width: 2.5,
                                ),
                              ),
                            ),
                          ),
                          Marker(
                            point: latLngs[
                                _currentIndex.clamp(0, latLngs.length - 1)],
                            width: 40,
                            height: 40,
                            child: Container(
                              decoration: BoxDecoration(
                                color: AppColors.statusOverspeed,
                                shape: BoxShape.circle,
                                border: Border.all(
                                  color: Colors.white,
                                  width: 3,
                                ),
                                boxShadow: const [
                                  BoxShadow(
                                    color: Colors.black38,
                                    blurRadius: 6,
                                  ),
                                ],
                              ),
                              child: Icon(
                                widget.vehicle.type.icon,
                                color: Colors.white,
                                size: 20,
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
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 12),
            child: Row(
              children: [
                _statCard(
                  'Distance',
                  '${widget.vehicle.todayKm.toStringAsFixed(1)} km',
                ),
                const SizedBox(width: 8),
                _statCard('Max Speed', '${maxSpeed.round()} km/h'),
                const SizedBox(width: 8),
                _statCard('Avg Speed', '${avgSpeed.round()} km/h'),
              ],
            ),
          ),
          Card(
            margin: const EdgeInsets.all(12),
            child: Padding(
              padding: const EdgeInsets.all(14),
              child: _loading
                  ? const Center(child: CircularProgressIndicator())
                  : _error != null
                      ? Text(_error!, style: const TextStyle(color: Colors.redAccent))
                      : _points.isEmpty
                          ? Text(
                              'No GPS history recorded yet for ${widget.vehicle.plateNumber}.',
                              textAlign: TextAlign.center,
                              style: const TextStyle(color: AppColors.textSecondary),
                            )
                          : Column(
                              children: [
                                if (point != null)
                                  Row(
                                    mainAxisAlignment:
                                        MainAxisAlignment.spaceBetween,
                                    children: [
                                      Text(
                                        '${point.timestamp.hour.toString().padLeft(2, '0')}:${point.timestamp.minute.toString().padLeft(2, '0')}:${point.timestamp.second.toString().padLeft(2, '0')}',
                                        style: const TextStyle(
                                          fontWeight: FontWeight.w700,
                                        ),
                                      ),
                                      Text(
                                        '${point.speedKmh.round()} km/h  •  ${point.ignition ? 'IGN ON' : 'IGN OFF'}',
                                        style: const TextStyle(
                                          color: AppColors.primary,
                                          fontWeight: FontWeight.w600,
                                        ),
                                      ),
                                    ],
                                  ),
                                Slider(
                                  value: _currentIndex.toDouble(),
                                  min: 0,
                                  max: max(1, _points.length - 1).toDouble(),
                                  activeColor: AppColors.primary,
                                  onChanged: (v) {
                                    setState(() => _currentIndex = v.round());
                                    final p = _points[_currentIndex];
                                    _mapController.move(
                                      LatLng(p.latitude, p.longitude),
                                      _mapController.camera.zoom,
                                    );
                                  },
                                ),
                                Row(
                                  mainAxisAlignment: MainAxisAlignment.center,
                                  children: [
                                    IconButton.filled(
                                      style: IconButton.styleFrom(
                                        backgroundColor: AppColors.primary,
                                      ),
                                      onPressed: _togglePlay,
                                      icon: Icon(
                                        _playing
                                            ? Icons.pause_rounded
                                            : Icons.play_arrow_rounded,
                                      ),
                                    ),
                                    const SizedBox(width: 14),
                                    OutlinedButton(
                                      onPressed: _cycleSpeed,
                                      child: Text('${_speedMultiplier}x Speed'),
                                    ),
                                  ],
                                ),
                              ],
                            ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _statCard(String label, String value) {
    return Expanded(
      child: Card(
        margin: EdgeInsets.zero,
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 8),
          child: Column(
            children: [
              Text(
                value,
                style: const TextStyle(
                  fontWeight: FontWeight.w700,
                  fontSize: 15,
                ),
              ),
              const SizedBox(height: 2),
              Text(
                label,
                style: const TextStyle(
                  fontSize: 11,
                  color: AppColors.textSecondary,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
