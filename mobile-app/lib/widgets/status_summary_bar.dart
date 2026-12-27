import 'package:material_ui/material_ui.dart';

import '../models/vehicle.dart';

class StatusSummaryBar extends StatelessWidget {
  const StatusSummaryBar({
    super.key,
    required this.vehicles,
    required this.selectedStatus,
    required this.onSelect,
  });

  final List<Vehicle> vehicles;
  final VehicleStatus selectedStatus;
  final ValueChanged<VehicleStatus> onSelect;

  int _countFor(VehicleStatus status) {
    if (status == VehicleStatus.all) return vehicles.length;
    return vehicles.where((v) => v.status == status).length;
  }

  @override
  Widget build(BuildContext context) {
    const statuses = [
      VehicleStatus.all,
      VehicleStatus.overspeed,
      VehicleStatus.running,
      VehicleStatus.idle,
      VehicleStatus.stopped,
    ];

    return SizedBox(
      height: 88,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
        itemCount: statuses.length,
        separatorBuilder: (_, _) => const SizedBox(width: 8),
        itemBuilder: (context, index) {
          final status = statuses[index];
          final count = _countFor(status);
          final isSelected = selectedStatus == status;

          return GestureDetector(
            onTap: () => onSelect(status),
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 180),
              width: 74,
              decoration: BoxDecoration(
                color: status.color,
                borderRadius: BorderRadius.circular(12),
                border: isSelected
                    ? Border.all(color: Colors.white, width: 2.5)
                    : null,
                boxShadow: [
                  BoxShadow(
                    color: status.color.withValues(alpha: isSelected ? 0.50 : 0.25),
                    blurRadius: isSelected ? 10 : 5,
                    offset: const Offset(0, 3),
                  ),
                ],
              ),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(
                    '$count',
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 22,
                      fontWeight: FontWeight.w700,
                      height: 1.05,
                    ),
                  ),
                  const SizedBox(height: 3),
                  Text(
                    status.label,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 11,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}
