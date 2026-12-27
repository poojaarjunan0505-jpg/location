import 'package:material_ui/material_ui.dart';

import '../core/theme/app_theme.dart';
import '../models/vehicle.dart';

/// 2x5 quick action sheet mirroring the dashboard overlay actions.
class QuickActionSheet extends StatelessWidget {
  const QuickActionSheet({
    super.key,
    required this.vehicle,
    required this.onAction,
  });

  final Vehicle vehicle;
  final ValueChanged<String> onAction;

  @override
  Widget build(BuildContext context) {
    final actions = [
      _ActionItem('live_map', 'Live Map', Icons.location_on_rounded, const Color(0xFF7B1FA2)),
      _ActionItem('history', 'History', Icons.play_arrow_rounded, const Color(0xFFE57373)),
      _ActionItem('reports', 'Reports', Icons.assessment_rounded, const Color(0xFF26A69A)),
      _ActionItem('share', 'Share', Icons.share_rounded, const Color(0xFF29B6F6)),
      _ActionItem('notification', 'Notification', Icons.notifications_rounded, const Color(0xFFFBC02D)),
      _ActionItem('parking', 'Parking', Icons.local_parking_rounded, const Color(0xFFAD1457)),
      _ActionItem('nearby', 'Nearby', Icons.radar_rounded, const Color(0xFFEF6C00)),
      _ActionItem('analytics', 'Analytics', Icons.bar_chart_rounded, const Color(0xFF1E88E5)),
      _ActionItem('street_view', 'Street View', Icons.accessibility_new_rounded, const Color(0xFFF9A825)),
      _ActionItem(
        'lock',
        vehicle.engineLocked ? 'Unlock' : 'Lock',
        vehicle.engineLocked ? Icons.lock_open_rounded : Icons.lock_rounded,
        const Color(0xFF7E57C2),
      ),
    ];

    return Container(
      decoration: const BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      padding: const EdgeInsets.fromLTRB(16, 10, 16, 20),
      child: SafeArea(
        top: false,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 38,
              height: 4,
              decoration: BoxDecoration(
                color: Colors.grey.shade300,
                borderRadius: BorderRadius.circular(2),
              ),
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                Icon(vehicle.type.icon, color: AppColors.primary, size: 22),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    '${vehicle.plateNumber} · ${vehicle.modelName}',
                    style: const TextStyle(
                      fontWeight: FontWeight.w700,
                      fontSize: 15,
                      color: AppColors.textPrimary,
                    ),
                  ),
                ),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                  decoration: BoxDecoration(
                    color: vehicle.status.color.withValues(alpha: 0.14),
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Text(
                    vehicle.status.label,
                    style: TextStyle(
                      color: vehicle.status.color,
                      fontSize: 11,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 14),
            GridView.builder(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              itemCount: actions.length,
              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 5,
                mainAxisSpacing: 12,
                crossAxisSpacing: 6,
                childAspectRatio: 0.86,
              ),
              itemBuilder: (context, index) {
                final item = actions[index];
                return InkWell(
                  borderRadius: BorderRadius.circular(12),
                  onTap: () {
                    Navigator.pop(context);
                    onAction(item.id);
                  },
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Container(
                        width: 42,
                        height: 42,
                        decoration: BoxDecoration(
                          color: item.color.withValues(alpha: 0.12),
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Icon(item.icon, color: item.color, size: 24),
                      ),
                      const SizedBox(height: 5),
                      Text(
                        item.label,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          fontSize: 10.5,
                          fontWeight: FontWeight.w500,
                          color: AppColors.textPrimary,
                        ),
                      ),
                    ],
                  ),
                );
              },
            ),
          ],
        ),
      ),
    );
  }
}

class _ActionItem {
  const _ActionItem(this.id, this.label, this.icon, this.color);
  final String id;
  final String label;
  final IconData icon;
  final Color color;
}
