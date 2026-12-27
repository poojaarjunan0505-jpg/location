import 'package:material_ui/material_ui.dart';

import '../core/theme/app_theme.dart';
import '../models/vehicle.dart';
import 'vehicle_illustration.dart';

class VehicleCard extends StatelessWidget {
  const VehicleCard({
    super.key,
    required this.vehicle,
    required this.onTap,
  });

  final Vehicle vehicle;
  final VoidCallback onTap;

  String _formatDateTime(DateTime dt) {
    String two(int n) => n.toString().padLeft(2, '0');
    return '${two(dt.day)}/${two(dt.month)}/${dt.year}\n'
        '${two(dt.hour)}:${two(dt.minute)}:${two(dt.second)}';
  }

  @override
  Widget build(BuildContext context) {
    final statusColor = vehicle.status.color;

    return Card(
      margin: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      child: InkWell(
        borderRadius: BorderRadius.circular(14),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(12, 12, 10, 12),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Left column: Vehicle illustration + plate + model
                  SizedBox(
                    width: 112,
                    child: Column(
                      children: [
                        VehicleIllustration(
                          type: vehicle.type,
                          bodyColor: vehicle.bodyColor,
                          statusColor: statusColor,
                          width: 92,
                          height: 52,
                        ),
                        const SizedBox(height: 6),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Container(
                              width: 8,
                              height: 8,
                              decoration: BoxDecoration(
                                color: statusColor,
                                shape: BoxShape.circle,
                              ),
                            ),
                            const SizedBox(width: 4),
                            Flexible(
                              child: Text(
                                vehicle.plateNumber,
                                overflow: TextOverflow.ellipsis,
                                style: const TextStyle(
                                  fontWeight: FontWeight.w700,
                                  fontSize: 12.5,
                                  color: AppColors.textPrimary,
                                ),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 2),
                        Text(
                          '(${vehicle.modelName})',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          textAlign: TextAlign.center,
                          style: const TextStyle(
                            fontSize: 10.5,
                            color: AppColors.textSecondary,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 7,
                            vertical: 2,
                          ),
                          decoration: BoxDecoration(
                            color: AppColors.primary.withValues(alpha: 0.08),
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: Text(
                            vehicle.type.label,
                            style: const TextStyle(
                              fontSize: 9.5,
                              fontWeight: FontWeight.w600,
                              color: AppColors.primary,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 6),
                  // Center column: dotted telemetry metrics
                  Expanded(
                    child: Column(
                      children: [
                        _MetricRow(
                          label: 'Last Updated',
                          dotColor: const Color(0xFF7B1FA2),
                          value: _formatDateTime(vehicle.lastUpdated),
                        ),
                        _MetricRow(
                          label: 'Today km',
                          dotColor: const Color(0xFFE91E63),
                          value: '${vehicle.todayKm.toStringAsFixed(1)} km',
                        ),
                        _MetricRow(
                          label: 'Speed',
                          dotColor: const Color(0xFF00A896),
                          value: '${vehicle.speedKmh.round()} km/h',
                          valueColor: vehicle.status == VehicleStatus.overspeed
                              ? AppColors.statusOverspeed
                              : null,
                        ),
                        _MetricRow(
                          label: 'Fuel Used',
                          dotColor: const Color(0xFFC0CA33),
                          value: '${vehicle.fuelUsedLiters.toStringAsFixed(2)} L',
                        ),
                        _MetricRow(
                          label: 'Since',
                          dotColor: const Color(0xFF5E35B1),
                          value: vehicle.sinceFormatted,
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 6),
                  // Right column: AC, battery, GSM signal, GPS satellites, lock
                  Column(
                    children: [
                      if (vehicle.acOn)
                        const Padding(
                          padding: EdgeInsets.only(bottom: 5),
                          child: Icon(
                            Icons.ac_unit_rounded,
                            size: 16,
                            color: Color(0xFF1E88E5),
                          ),
                        ),
                      if (vehicle.engineLocked)
                        const Padding(
                          padding: EdgeInsets.only(bottom: 5),
                          child: Icon(
                            Icons.lock_rounded,
                            size: 16,
                            color: AppColors.primary,
                          ),
                        ),
                      Icon(
                        vehicle.batteryPercent > 60
                            ? Icons.battery_5_bar_rounded
                            : vehicle.batteryPercent > 30
                                ? Icons.battery_3_bar_rounded
                                : Icons.battery_alert_rounded,
                        size: 18,
                        color: vehicle.batteryPercent > 30
                            ? const Color(0xFF4CAF50)
                            : Colors.redAccent,
                      ),
                      const SizedBox(height: 5),
                      Icon(
                        vehicle.gsmSignal >= 3
                            ? Icons.signal_cellular_alt_rounded
                            : Icons.signal_cellular_alt_2_bar_rounded,
                        size: 17,
                        color: const Color(0xFF2E7D32),
                      ),
                      const SizedBox(height: 6),
                      Container(
                        width: 24,
                        height: 24,
                        alignment: Alignment.center,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          border: Border.all(color: Colors.grey.shade400),
                        ),
                        child: Text(
                          '${vehicle.satellites}',
                          style: TextStyle(
                            fontSize: 9.5,
                            fontWeight: FontWeight.w700,
                            color: Colors.grey.shade700,
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
              const SizedBox(height: 8),
              const Divider(height: 1, color: AppColors.divider),
              const SizedBox(height: 7),
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Container(
                    margin: const EdgeInsets.only(top: 5),
                    width: 6,
                    height: 6,
                    decoration: const BoxDecoration(
                      color: Color(0xFFE91E63),
                      shape: BoxShape.circle,
                    ),
                  ),
                  const SizedBox(width: 7),
                  Expanded(
                    child: Text(
                      vehicle.address,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        fontSize: 12,
                        color: AppColors.textPrimary,
                        height: 1.3,
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _MetricRow extends StatelessWidget {
  const _MetricRow({
    required this.label,
    required this.dotColor,
    required this.value,
    this.valueColor,
  });

  final String label;
  final Color dotColor;
  final String value;
  final Color? valueColor;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 3.5),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 66,
            child: Text(
              label,
              style: const TextStyle(
                fontSize: 10.5,
                color: AppColors.textSecondary,
              ),
            ),
          ),
          Container(
            margin: const EdgeInsets.only(top: 4, right: 6),
            width: 6,
            height: 6,
            decoration: BoxDecoration(
              color: dotColor,
              shape: BoxShape.circle,
            ),
          ),
          Expanded(
            child: Text(
              value,
              style: TextStyle(
                fontSize: 10.8,
                fontWeight: FontWeight.w600,
                color: valueColor ?? AppColors.textPrimary,
                height: 1.2,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
