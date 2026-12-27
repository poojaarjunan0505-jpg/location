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
      latitude: (json['latitude'] as num).toDouble(),
      longitude: (json['longitude'] as num).toDouble(),
      speedKmh: (json['speed_kmh'] ?? json['speedKmh'] ?? 0).toDouble(),
      heading: (json['heading'] ?? 0).toDouble(),
      ignition: json['ignition'] == true || json['ignition'] == 1,
      timestamp: DateTime.tryParse('${json['recorded_at'] ?? json['timestamp']}') ??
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
  final int gsmSignal; // 0..4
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

  Vehicle copyWith({
    VehicleStatus? status,
    double? latitude,
    double? longitude,
    double? heading,
    double? speedKmh,
    double? todayKm,
    double? fuelUsedLiters,
    DateTime? lastUpdated,
    DateTime? statusSince,
    String? address,
    int? batteryPercent,
    int? gsmSignal,
    int? satellites,
    bool? ignitionOn,
    bool? acOn,
    bool? engineLocked,
  }) {
    return Vehicle(
      id: id,
      plateNumber: plateNumber,
      modelName: modelName,
      type: type,
      imei: imei,
      protocol: protocol,
      status: status ?? this.status,
      latitude: latitude ?? this.latitude,
      longitude: longitude ?? this.longitude,
      heading: heading ?? this.heading,
      speedKmh: speedKmh ?? this.speedKmh,
      speedLimitKmh: speedLimitKmh,
      todayKm: todayKm ?? this.todayKm,
      fuelUsedLiters: fuelUsedLiters ?? this.fuelUsedLiters,
      mileageKmPerLiter: mileageKmPerLiter,
      lastUpdated: lastUpdated ?? this.lastUpdated,
      statusSince: statusSince ?? this.statusSince,
      address: address ?? this.address,
      batteryPercent: batteryPercent ?? this.batteryPercent,
      gsmSignal: gsmSignal ?? this.gsmSignal,
      satellites: satellites ?? this.satellites,
      ignitionOn: ignitionOn ?? this.ignitionOn,
      acOn: acOn ?? this.acOn,
      engineLocked: engineLocked ?? this.engineLocked,
      driverName: driverName,
      driverPhone: driverPhone,
      colorHex: colorHex,
    );
  }

  factory Vehicle.fromJson(Map<String, dynamic> json) {
    final now = DateTime.now();
    return Vehicle(
      id: '${json['id']}',
      plateNumber: '${json['plate_number'] ?? json['plateNumber'] ?? 'UNKNOWN'}',
      modelName: '${json['model_name'] ?? json['modelName'] ?? ''}',
      type: VehicleTypeExt.fromString('${json['vehicle_type'] ?? json['type']}'),
      imei: '${json['imei'] ?? ''}',
      protocol: '${json['protocol'] ?? 'gt06'}',
      status: VehicleStatusExt.fromString('${json['status']}'),
      latitude: (json['latitude'] ?? 13.0827).toDouble(),
      longitude: (json['longitude'] ?? 80.2707).toDouble(),
      heading: (json['heading'] ?? 0).toDouble(),
      speedKmh: (json['speed_kmh'] ?? 0).toDouble(),
      speedLimitKmh: (json['speed_limit_kmh'] ?? 80).toDouble(),
      todayKm: (json['today_km'] ?? 0).toDouble(),
      fuelUsedLiters: (json['fuel_used_liters'] ?? 0).toDouble(),
      mileageKmPerLiter: (json['mileage_kmpl'] ?? 10).toDouble(),
      lastUpdated: DateTime.tryParse('${json['last_updated']}') ?? now,
      statusSince: DateTime.tryParse('${json['status_since']}') ?? now,
      address: '${json['address'] ?? 'Address pending...'}',
      batteryPercent: (json['battery_percent'] ?? 80) as int,
      gsmSignal: (json['gsm_signal'] ?? 3) as int,
      satellites: (json['satellites'] ?? 10) as int,
      ignitionOn: json['ignition_on'] == true || json['ignition_on'] == 1,
      acOn: json['ac_on'] == true || json['ac_on'] == 1,
      engineLocked: json['engine_locked'] == true || json['engine_locked'] == 1,
      driverName: '${json['driver_name'] ?? 'Unassigned'}',
      driverPhone: '${json['driver_phone'] ?? ''}',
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
}
