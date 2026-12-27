import 'package:material_ui/material_ui.dart';

import '../core/theme/app_theme.dart';

enum VehicleType { bus, lorry, car, van, bike }

extension VehicleTypeExt on VehicleType {
  String get label {
    switch (this) {
      case VehicleType.bus:
        return 'Bus';
      case VehicleType.lorry:
        return 'Lorry';
      case VehicleType.car:
        return 'Car';
      case VehicleType.van:
        return 'Van';
      case VehicleType.bike:
        return 'Bike';
    }
  }

  String get apiValue => name;

  IconData get icon {
    switch (this) {
      case VehicleType.bus:
        return Icons.directions_bus_rounded;
      case VehicleType.lorry:
        return Icons.local_shipping_rounded;
      case VehicleType.car:
        return Icons.directions_car_rounded;
      case VehicleType.van:
        return Icons.airport_shuttle_rounded;
      case VehicleType.bike:
        return Icons.two_wheeler_rounded;
    }
  }

  int get defaultColorHex {
    switch (this) {
      case VehicleType.bus:
        return 0xFF1E88E5;
      case VehicleType.lorry:
        return 0xFFE65100;
      case VehicleType.car:
        return 0xFFD93832;
      case VehicleType.van:
        return 0xFF6A1B9A;
      case VehicleType.bike:
        return 0xFF00838F;
    }
  }

  double get defaultMileageKmPerLiter {
    switch (this) {
      case VehicleType.bus:
        return 4.5;
      case VehicleType.lorry:
        return 5.5;
      case VehicleType.car:
        return 16.0;
      case VehicleType.van:
        return 12.0;
      case VehicleType.bike:
        return 48.0;
    }
  }

  static VehicleType fromString(String? value) {
    switch (value?.toLowerCase()) {
      case 'bus':
        return VehicleType.bus;
      case 'lorry':
      case 'truck':
        return VehicleType.lorry;
      case 'van':
        return VehicleType.van;
      case 'bike':
      case 'motorcycle':
        return VehicleType.bike;
      default:
        return VehicleType.car;
    }
  }
}

enum VehicleStatus { all, overspeed, running, idle, stopped }

extension VehicleStatusExt on VehicleStatus {
  String get label {
    switch (this) {
      case VehicleStatus.all:
        return 'All';
      case VehicleStatus.overspeed:
        return 'Overspeed';
      case VehicleStatus.running:
        return 'Running';
      case VehicleStatus.idle:
        return 'Idle';
      case VehicleStatus.stopped:
        return 'Stop';
    }
  }

  Color get color {
    switch (this) {
      case VehicleStatus.all:
        return AppColors.statusAll;
      case VehicleStatus.overspeed:
        return AppColors.statusOverspeed;
      case VehicleStatus.running:
        return AppColors.statusRunning;
      case VehicleStatus.idle:
        return AppColors.statusIdle;
      case VehicleStatus.stopped:
        return AppColors.statusStopped;
    }
  }

  static VehicleStatus fromString(String? value) {
    switch (value?.toLowerCase()) {
      case 'overspeed':
        return VehicleStatus.overspeed;
      case 'running':
        return VehicleStatus.running;
      case 'idle':
        return VehicleStatus.idle;
      default:
        return VehicleStatus.stopped;
    }
  }
}

double _toDouble(dynamic value, [double fallback = 0]) {
  if (value == null) return fallback;
  if (value is num) return value.toDouble();
  return double.tryParse('$value') ?? fallback;
}

int _toInt(dynamic value, [int fallback = 0]) {
  if (value == null) return fallback;
  if (value is num) return value.toInt();
  return int.tryParse('$value') ?? fallback;
}

class GpsPoint {
  const GpsPoint({
    required this.latitude,
    required this.longitude,
    required this.speedKmh,
    required this.timestamp,
    this.heading = 0,
    this.ignition = true,
  });

  final double latitude;
  final double longitude;
  final double speedKmh;
  final double heading;
  final bool ignition;
  final DateTime timestamp;

  factory GpsPoint.fromJson(Map<String, dynamic> json) {
    return GpsPoint(
      latitude: _toDouble(json['latitude']),
      longitude: _toDouble(json['longitude']),
      speedKmh: _toDouble(json['speed_kmh'] ?? json['speedKmh']),
      heading: _toDouble(json['heading']),
      ignition: json['ignition'] == true || json['ignition'] == 1,
      timestamp:
          DateTime.tryParse('${json['recorded_at'] ?? json['timestamp']}') ??
              DateTime.now(),
    );
  }
}

class Vehicle {
  const Vehicle({
    required this.id,
    required this.plateNumber,
    required this.modelName,
    required this.type,
    required this.imei,
    required this.protocol,
    required this.status,
    required this.latitude,
    required this.longitude,
    required this.heading,
    required this.speedKmh,
    required this.speedLimitKmh,
    required this.todayKm,
    required this.fuelUsedLiters,
    required this.mileageKmPerLiter,
    required this.lastUpdated,
    required this.statusSince,
    required this.address,
    required this.batteryPercent,
    required this.gsmSignal,
    required this.satellites,
    required this.ignitionOn,
    required this.acOn,
    required this.engineLocked,
    required this.driverName,
    required this.driverPhone,
    this.colorHex = 0xFFD93832,
  });

  final String id;
  final String plateNumber;
  final String modelName;
  final VehicleType type;
  final String imei;
  final String protocol;
  final VehicleStatus status;
  final double latitude;
  final double longitude;
  final double heading;
  final double speedKmh;
  final double speedLimitKmh;
  final double todayKm;
  final double fuelUsedLiters;
  final double mileageKmPerLiter;
  final DateTime lastUpdated;
  final DateTime statusSince;
  final String address;
  final int batteryPercent;
  final int gsmSignal;
  final int satellites;
  final bool ignitionOn;
  final bool acOn;
  final bool engineLocked;
  final String driverName;
  final String driverPhone;
  final int colorHex;

  Color get bodyColor => Color(colorHex);

  String get sinceFormatted {
    final diff = DateTime.now().difference(statusSince);
    final days = diff.inDays;
    final hours = diff.inHours % 24;
    final mins = diff.inMinutes % 60;
    if (days > 0) return '${days}d ${hours}h ${mins}m';
    if (hours > 0) return '${hours}h ${mins}m';
    return '${mins}m';
  }

  factory Vehicle.fromJson(Map<String, dynamic> json) {
    final now = DateTime.now();
    final type = VehicleTypeExt.fromString('${json['vehicle_type'] ?? json['type']}');
    return Vehicle(
      id: '${json['id']}',
      plateNumber: '${json['plate_number'] ?? json['plateNumber'] ?? 'UNKNOWN'}',
      modelName: '${json['model_name'] ?? json['modelName'] ?? ''}',
      type: type,
      imei: '${json['imei'] ?? ''}',
      protocol: '${json['protocol'] ?? 'gt06'}',
      status: VehicleStatusExt.fromString('${json['status']}'),
      latitude: _toDouble(json['latitude'], 13.0827),
      longitude: _toDouble(json['longitude'], 80.2707),
      heading: _toDouble(json['heading']),
      speedKmh: _toDouble(json['speed_kmh']),
      speedLimitKmh: _toDouble(json['speed_limit_kmh'], 80),
      todayKm: _toDouble(json['today_km']),
      fuelUsedLiters: _toDouble(json['fuel_used_liters']),
      mileageKmPerLiter: _toDouble(json['mileage_kmpl'], 10),
      lastUpdated: DateTime.tryParse('${json['last_updated']}') ?? now,
      statusSince: DateTime.tryParse('${json['status_since']}') ?? now,
      address: '${json['address'] ?? 'Awaiting first GPS packet...'}',
      batteryPercent: _toInt(json['battery_percent'], 100),
      gsmSignal: _toInt(json['gsm_signal'], 3),
      satellites: _toInt(json['satellites'], 0),
      ignitionOn: json['ignition_on'] == true || json['ignition_on'] == 1,
      acOn: json['ac_on'] == true || json['ac_on'] == 1,
      engineLocked: json['engine_locked'] == true || json['engine_locked'] == 1,
      driverName: '${json['driver_name'] ?? 'Unassigned'}',
      driverPhone: '${json['driver_phone'] ?? ''}',
      colorHex: type.defaultColorHex,
    );
  }
}

class GeofenceZone {
  GeofenceZone({
    required this.id,
    required this.name,
    required this.latitude,
    required this.longitude,
    required this.radiusMeters,
    this.notifyEnter = true,
    this.notifyExit = true,
    this.active = true,
  });

  final String id;
  final String name;
  final double latitude;
  final double longitude;
  final double radiusMeters;
  final bool notifyEnter;
  final bool notifyExit;
  bool active;

  factory GeofenceZone.fromJson(Map<String, dynamic> json) {
    return GeofenceZone(
      id: '${json['id']}',
      name: '${json['name'] ?? ''}',
      latitude: _toDouble(json['latitude'], 13.0827),
      longitude: _toDouble(json['longitude'], 80.2707),
      radiusMeters: _toDouble(json['radius_meters'], 1500),
      notifyEnter: json['notify_enter'] == true || json['notify_enter'] == 1,
      notifyExit: json['notify_exit'] == true || json['notify_exit'] == 1,
      active: json['active'] == true || json['active'] == 1,
    );
  }
}

class AlertItem {
  const AlertItem({
    required this.id,
    required this.vehiclePlate,
    required this.type,
    required this.message,
    required this.timestamp,
    required this.severityColor,
  });

  final String id;
  final String vehiclePlate;
  final String type;
  final String message;
  final DateTime timestamp;
  final Color severityColor;

  static Color _colorForType(String raw) {
    switch (raw.toLowerCase()) {
      case 'overspeed':
        return AppColors.statusOverspeed;
      case 'idle':
        return AppColors.statusIdle;
      case 'low_battery':
        return AppColors.statusStopped;
      case 'engine_lock':
        return AppColors.primaryLight;
      case 'engine_unlock':
      case 'geofence_enter':
        return AppColors.statusRunning;
      default:
        return AppColors.statusAll;
    }
  }

  factory AlertItem.fromJson(Map<String, dynamic> json) {
    final rawType = '${json['alert_type'] ?? 'alert'}';
    final label = rawType
        .replaceAll('_', ' ')
        .split(' ')
        .where((w) => w.isNotEmpty)
        .map((w) => '${w[0].toUpperCase()}${w.substring(1)}')
        .join(' ');
    return AlertItem(
      id: '${json['id'] ?? DateTime.now().millisecondsSinceEpoch}',
      vehiclePlate: '${json['plate_number'] ?? ''}',
      type: label,
      message: '${json['message'] ?? ''}',
      timestamp: DateTime.tryParse('${json['created_at']}') ?? DateTime.now(),
      severityColor: _colorForType(rawType),
    );
  }
}

class TicketItem {
  TicketItem({
    required this.id,
    required this.subject,
    required this.vehiclePlate,
    required this.message,
    required this.status,
    required this.createdAt,
    this.reply,
  });

  final String id;
  final String subject;
  final String vehiclePlate;
  final String message;
  String status;
  final DateTime createdAt;
  String? reply;

  factory TicketItem.fromJson(Map<String, dynamic> json) {
    final rawStatus = '${json['status'] ?? 'open'}'.toLowerCase();
    return TicketItem(
      id: '${json['id']}',
      subject: '${json['subject'] ?? ''}',
      vehiclePlate: '${json['vehicle_plate'] ?? ''}',
      message: '${json['message'] ?? ''}',
      status: rawStatus.isEmpty
          ? 'Open'
          : '${rawStatus[0].toUpperCase()}${rawStatus.substring(1)}',
      createdAt: DateTime.tryParse('${json['created_at']}') ?? DateTime.now(),
      reply: json['reply'] == null ? null : '${json['reply']}',
    );
  }
}
