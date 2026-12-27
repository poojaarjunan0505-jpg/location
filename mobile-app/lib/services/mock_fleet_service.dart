import 'dart:async';
import 'dart:math';

import 'package:material_ui/material_ui.dart';

import '../models/vehicle.dart';

/// Live in-memory fleet simulator covering Bus, Lorry, Car, Van, and Bike.
/// Mimics the exact real-time update stream that Socket.IO + MQTT will send.
class MockFleetService {
  MockFleetService._();
  static final MockFleetService instance = MockFleetService._();

  final Random _random = Random(42);
  final StreamController<List<Vehicle>> _controller =
      StreamController<List<Vehicle>>.broadcast();
  Timer? _timer;
  bool _initialized = false;

  String currentUser = 'admin';
  double dieselPrice = 92.40;
  double petrolPrice = 100.75;
  bool pushAlertsEnabled = true;

  late List<Vehicle> _vehicles;
  late List<GeofenceZone> _geofences;
  late List<AlertItem> _alerts;
  late List<TicketItem> _tickets;
  final Map<String, List<GpsPoint>> _history = {};

  static const List<String> _addresses = [
    'Mount Road, Anna Salai, Chennai, Tamil Nadu 600002',
    'NH-48, Sriperumbudur Toll Plaza, Tamil Nadu 602105',
    'GST Road, Tambaram, Chennai, Tamil Nadu 600045',
    'Bypass Road, Maduravoyal, Chennai, Tamil Nadu 600095',
    'Avinashi Road, Peelamedu, Coimbatore, Tamil Nadu 641004',
    'OMR IT Corridor, Sholinganallur, Chennai, Tamil Nadu 600119',
    'Koyambedu Bus Terminus, Chennai, Tamil Nadu 600107',
    'SIPCOT Industrial Park, Oragadam, Tamil Nadu 602105',
    'Outer Ring Road, Ambattur, Chennai, Tamil Nadu 600053',
  ];

  void ensureInitialized() {
    if (_initialized) return;
    _initialized = true;
    final now = DateTime.now();

    _vehicles = [
      Vehicle(
        id: 'v1',
        plateNumber: 'TN01AB-4410',
        modelName: 'Volvo B9R AC',
        type: VehicleType.bus,
        imei: '864201050011221',
        protocol: 'gt06',
        status: VehicleStatus.running,
        latitude: 13.0620,
        longitude: 80.2190,
        heading: 62,
        speedKmh: 58,
        speedLimitKmh: 80,
        todayKm: 142.6,
        fuelUsedLiters: 31.69,
        mileageKmPerLiter: 4.5,
        lastUpdated: now,
        statusSince: now.subtract(const Duration(hours: 2, minutes: 14)),
        address: _addresses[6],
        batteryPercent: 92,
        gsmSignal: 4,
        satellites: 13,
        ignitionOn: true,
        acOn: true,
        engineLocked: false,
        driverName: 'Karthik M',
        driverPhone: '+91 98401 11220',
        colorHex: 0xFF1E88E5,
      ),
      Vehicle(
        id: 'v2',
        plateNumber: 'TN09CL-7821',
        modelName: 'Ashok Leyland 16T',
        type: VehicleType.lorry,
        imei: '864201050011222',
        protocol: 'teltonika',
        status: VehicleStatus.overspeed,
        latitude: 12.9780,
        longitude: 79.9610,
        heading: 255,
        speedKmh: 88,
        speedLimitKmh: 75,
        todayKm: 218.4,
        fuelUsedLiters: 39.71,
        mileageKmPerLiter: 5.5,
        lastUpdated: now,
        statusSince: now.subtract(const Duration(minutes: 18)),
        address: _addresses[1],
        batteryPercent: 78,
        gsmSignal: 3,
        satellites: 12,
        ignitionOn: true,
        acOn: false,
        engineLocked: false,
        driverName: 'Suresh R',
        driverPhone: '+91 98402 44551',
        colorHex: 0xFFE65100,
      ),
      Vehicle(
        id: 'v3',
        plateNumber: 'TN10DX-2953',
        modelName: 'Swift Dzire',
        type: VehicleType.car,
        imei: '864201050011223',
        protocol: 'gt06',
        status: VehicleStatus.stopped,
        latitude: 13.0580,
        longitude: 80.2640,
        heading: 0,
        speedKmh: 0,
        speedLimitKmh: 90,
        todayKm: 0,
        fuelUsedLiters: 0,
        mileageKmPerLiter: 16.0,
        lastUpdated: now.subtract(const Duration(minutes: 2)),
        statusSince: now.subtract(const Duration(days: 1, hours: 4, minutes: 29)),
        address: _addresses[0],
        batteryPercent: 86,
        gsmSignal: 4,
        satellites: 10,
        ignitionOn: false,
        acOn: false,
        engineLocked: true,
        driverName: 'Prakash V',
        driverPhone: '+91 98403 33119',
        colorHex: 0xFFD93832,
      ),
      Vehicle(
        id: 'v4',
        plateNumber: 'TN22BV-7366',
        modelName: 'Force Traveller',
        type: VehicleType.van,
        imei: '864201050011224',
        protocol: 'coban',
        status: VehicleStatus.idle,
        latitude: 12.9249,
        longitude: 80.1000,
        heading: 180,
        speedKmh: 0,
        speedLimitKmh: 80,
        todayKm: 46.2,
        fuelUsedLiters: 3.85,
        mileageKmPerLiter: 12.0,
        lastUpdated: now,
        statusSince: now.subtract(const Duration(minutes: 24)),
        address: _addresses[2],
        batteryPercent: 64,
        gsmSignal: 3,
        satellites: 14,
        ignitionOn: true,
        acOn: true,
        engineLocked: false,
        driverName: 'Manikandan S',
        driverPhone: '+91 98404 77882',
        colorHex: 0xFF6A1B9A,
      ),
      Vehicle(
        id: 'v5',
        plateNumber: 'TN07EH-5190',
        modelName: 'BharatBenz Cargo',
        type: VehicleType.lorry,
        imei: '864201050011225',
        protocol: 'teltonika',
        status: VehicleStatus.running,
        latitude: 12.8380,
        longitude: 79.9690,
        heading: 310,
        speedKmh: 52,
        speedLimitKmh: 75,
        todayKm: 164.8,
        fuelUsedLiters: 29.96,
        mileageKmPerLiter: 5.5,
        lastUpdated: now,
        statusSince: now.subtract(const Duration(hours: 3, minutes: 5)),
        address: _addresses[7],
        batteryPercent: 81,
        gsmSignal: 4,
        satellites: 11,
        ignitionOn: true,
        acOn: false,
        engineLocked: false,
        driverName: 'Selvam K',
        driverPhone: '+91 98405 66001',
        colorHex: 0xFF2E7D32,
      ),
      Vehicle(
        id: 'v6',
        plateNumber: 'TN02AZ-1104',
        modelName: 'Tata Starbus',
        type: VehicleType.bus,
        imei: '864201050011226',
        protocol: 'gt06',
        status: VehicleStatus.stopped,
        latitude: 13.1143,
        longitude: 80.1548,
        heading: 90,
        speedKmh: 0,
        speedLimitKmh: 70,
        todayKm: 78.5,
        fuelUsedLiters: 17.44,
        mileageKmPerLiter: 4.5,
        lastUpdated: now.subtract(const Duration(minutes: 4)),
        statusSince: now.subtract(const Duration(hours: 5, minutes: 12)),
        address: _addresses[8],
        batteryPercent: 52,
        gsmSignal: 2,
        satellites: 9,
        ignitionOn: false,
        acOn: false,
        engineLocked: false,
        driverName: 'Arun P',
        driverPhone: '+91 98406 88221',
        colorHex: 0xFFF9A825,
      ),
      Vehicle(
        id: 'v7',
        plateNumber: 'TN14MK-9012',
        modelName: 'Toyota Innova Crysta',
        type: VehicleType.car,
        imei: '864201050011227',
        protocol: 'gt06',
        status: VehicleStatus.running,
        latitude: 12.9010,
        longitude: 80.2279,
        heading: 15,
        speedKmh: 44,
        speedLimitKmh: 90,
        todayKm: 92.3,
        fuelUsedLiters: 6.59,
        mileageKmPerLiter: 14.0,
        lastUpdated: now,
        statusSince: now.subtract(const Duration(hours: 1, minutes: 8)),
        address: _addresses[5],
        batteryPercent: 95,
        gsmSignal: 4,
        satellites: 15,
        ignitionOn: true,
        acOn: true,
        engineLocked: false,
        driverName: 'Dinesh B',
        driverPhone: '+91 98407 55330',
        colorHex: 0xFF3949AB,
      ),
      Vehicle(
        id: 'v8',
        plateNumber: 'TN04QB-3328',
        modelName: 'Honda Activa 6G',
        type: VehicleType.bike,
        imei: '864201050011228',
        protocol: 'gt06',
        status: VehicleStatus.idle,
        latitude: 13.0680,
        longitude: 80.1710,
        heading: 120,
        speedKmh: 0,
        speedLimitKmh: 60,
        todayKm: 23.1,
        fuelUsedLiters: 0.48,
        mileageKmPerLiter: 48.0,
        lastUpdated: now,
        statusSince: now.subtract(const Duration(minutes: 9)),
        address: _addresses[3],
        batteryPercent: 44,
        gsmSignal: 3,
        satellites: 10,
        ignitionOn: true,
        acOn: false,
        engineLocked: false,
        driverName: 'Vignesh N',
        driverPhone: '+91 98408 22014',
        colorHex: 0xFF00838F,
      ),
    ];

    for (final v in _vehicles) {
      _history[v.id] = _generateInitialHistory(v);
    }

    _geofences = [
      GeofenceZone(
        id: 'g1',
        name: 'Chennai Central Depot',
        latitude: 13.0620,
        longitude: 80.2190,
        radiusMeters: 1500,
      ),
      GeofenceZone(
        id: 'g2',
        name: 'Oragadam Industrial Hub',
        latitude: 12.8380,
        longitude: 79.9690,
        radiusMeters: 2500,
      ),
      GeofenceZone(
        id: 'g3',
        name: 'Sriperumbudur Highway Check',
        latitude: 12.9780,
        longitude: 79.9610,
        radiusMeters: 1800,
      ),
    ];

    _alerts = [
      AlertItem(
        id: 'a1',
        vehiclePlate: 'TN09CL-7821',
        type: 'Overspeed',
        message: 'Exceeded 75 km/h limit (recorded 88 km/h near NH-48 Toll).',
        timestamp: now.subtract(const Duration(minutes: 6)),
        severityColor: const Color(0xFFEF6C42),
      ),
      AlertItem(
        id: 'a2',
        vehiclePlate: 'TN22BV-7366',
        type: 'Idle Alert',
        message: 'Engine running while stationary for 24 minutes.',
        timestamp: now.subtract(const Duration(minutes: 24)),
        severityColor: const Color(0xFFE3B834),
      ),
      AlertItem(
        id: 'a3',
        vehiclePlate: 'TN02AZ-1104',
        type: 'Geofence Exit',
        message: 'Exited Chennai Central Depot boundary.',
        timestamp: now.subtract(const Duration(hours: 1, minutes: 12)),
        severityColor: const Color(0xFF3BA8D8),
      ),
      AlertItem(
        id: 'a4',
        vehiclePlate: 'TN04QB-3328',
        type: 'Low Battery',
        message: 'GPS tracker internal battery dropped below 45%.',
        timestamp: now.subtract(const Duration(hours: 2, minutes: 35)),
        severityColor: const Color(0xFFB3322F),
      ),
    ];

    _tickets = [
      TicketItem(
        id: 'T-1042',
        subject: 'GPS signal drift on Bus TN02AZ-1104',
        vehiclePlate: 'TN02AZ-1104',
        message: 'Satellite count occasionally drops to 7 inside depot roof.',
        status: 'Answered',
        createdAt: now.subtract(const Duration(days: 1)),
        reply: 'Please reposition the GT06 antenna away from metal windshield frame.',
      ),
      TicketItem(
        id: 'T-1049',
        subject: 'Request fuel sensor calibration',
        vehiclePlate: 'TN09CL-7821',
        message: 'Need calibration chart added for 250L diesel tank.',
        status: 'Open',
        createdAt: now.subtract(const Duration(hours: 5)),
      ),
    ];

    _startLiveSimulation();
  }

  List<GpsPoint> _generateInitialHistory(Vehicle v) {
    final points = <GpsPoint>[];
    final now = DateTime.now();
    var lat = v.latitude - 0.035;
    var lng = v.longitude - 0.03;
    for (var i = 0; i < 24; i++) {
      final t = i / 23.0;
      final curve = sin(t * pi * 2) * 0.008;
      lat += 0.035 / 23 + curve * 0.15;
      lng += 0.03 / 23 - curve * 0.12;
      final speed = v.status == VehicleStatus.stopped
          ? (i < 16 ? 35.0 + _random.nextDouble() * 25 : 0.0)
          : 25.0 + _random.nextDouble() * (v.speedLimitKmh * 0.9);
      points.add(
        GpsPoint(
          latitude: lat,
          longitude: lng,
          speedKmh: speed,
          heading: (v.heading + curve * 400) % 360,
          ignition: speed > 0,
          timestamp: now.subtract(Duration(minutes: (24 - i) * 5)),
        ),
      );
    }
    return points;
  }

  void _startLiveSimulation() {
    _timer?.cancel();
    _timer = Timer.periodic(const Duration(seconds: 3), (_) {
      final now = DateTime.now();
      _vehicles = _vehicles.map((v) {
        if (v.engineLocked || v.status == VehicleStatus.stopped) {
          return v;
        }
        if (v.status == VehicleStatus.idle) {
          return v.copyWith(
            lastUpdated: now,
            fuelUsedLiters: v.fuelUsedLiters + 0.002,
          );
        }
        final deltaSpeed = (_random.nextDouble() - 0.45) * 6;
        final newSpeed = (v.speedKmh + deltaSpeed).clamp(18.0, v.speedLimitKmh + 16);
        final headingRad = v.heading * pi / 180;
        final stepDeg = (newSpeed / 3600) * 0.025;
        final newLat = (v.latitude + cos(headingRad) * stepDeg).clamp(12.80, 13.18);
        final newLng = (v.longitude + sin(headingRad) * stepDeg).clamp(79.92, 80.32);
        final newHeading = (v.heading + (_random.nextDouble() - 0.5) * 14) % 360;
        final addedKm = newSpeed * (3 / 3600);
        final addedFuel = addedKm / v.mileageKmPerLiter;
        final newStatus = newSpeed > v.speedLimitKmh
            ? VehicleStatus.overspeed
            : VehicleStatus.running;

        final updated = v.copyWith(
          latitude: newLat,
          longitude: newLng,
          heading: newHeading,
          speedKmh: newSpeed,
          todayKm: v.todayKm + addedKm,
          fuelUsedLiters: v.fuelUsedLiters + addedFuel,
          lastUpdated: now,
          status: newStatus,
        );
        final list = _history.putIfAbsent(v.id, () => []);
        list.add(
          GpsPoint(
            latitude: newLat,
            longitude: newLng,
            speedKmh: newSpeed,
            heading: newHeading,
            ignition: true,
            timestamp: now,
          ),
        );
        if (list.length > 80) list.removeAt(0);
        return updated;
      }).toList();

      _controller.add(List.unmodifiable(_vehicles));
    });
  }

  Stream<List<Vehicle>> get vehiclesStream => _controller.stream;

  List<Vehicle> get vehicles {
    ensureInitialized();
    return List.unmodifiable(_vehicles);
  }

  List<GeofenceZone> get geofences {
    ensureInitialized();
    return _geofences;
  }

  List<AlertItem> get alerts {
    ensureInitialized();
    return List.unmodifiable(_alerts);
  }

  List<TicketItem> get tickets {
    ensureInitialized();
    return _tickets;
  }

  List<GpsPoint> historyFor(String vehicleId) {
    ensureInitialized();
    return List.unmodifiable(_history[vehicleId] ?? []);
  }

  void addVehicle(Vehicle vehicle) {
    ensureInitialized();
    _vehicles = [vehicle, ..._vehicles];
    _history[vehicle.id] = _generateInitialHistory(vehicle);
    _controller.add(List.unmodifiable(_vehicles));
  }

  void toggleEngineLock(String vehicleId) {
    ensureInitialized();
    final now = DateTime.now();
    _vehicles = _vehicles.map((v) {
      if (v.id != vehicleId) return v;
      final locking = !v.engineLocked;
      _alerts = [
        AlertItem(
          id: 'a_${now.millisecondsSinceEpoch}',
          vehiclePlate: v.plateNumber,
          type: locking ? 'Engine Locked' : 'Engine Unlocked',
          message: locking
              ? 'Remote immobilizer command queued via MQTT.'
              : 'Remote unlock command queued via MQTT.',
          timestamp: now,
          severityColor:
              locking ? const Color(0xFF6A1B9A) : const Color(0xFF28A745),
        ),
        ..._alerts,
      ];
      return v.copyWith(
        engineLocked: locking,
        ignitionOn: locking ? false : v.ignitionOn,
        speedKmh: locking ? 0 : v.speedKmh,
        status: locking ? VehicleStatus.stopped : v.status,
        lastUpdated: now,
        statusSince: locking ? now : v.statusSince,
      );
    }).toList();
    _controller.add(List.unmodifiable(_vehicles));
  }

  void addGeofence(GeofenceZone zone) {
    ensureInitialized();
    _geofences.insert(0, zone);
  }

  void addTicket(TicketItem ticket) {
    ensureInitialized();
    _tickets.insert(0, ticket);
  }

  void replyTicket(String ticketId, String reply) {
    ensureInitialized();
    for (final t in _tickets) {
      if (t.id == ticketId) {
        t.reply = reply;
        t.status = 'Answered';
      }
    }
  }
}
