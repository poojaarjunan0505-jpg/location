import 'package:material_ui/material_ui.dart';

import '../core/config/api_config.dart';
import '../core/theme/app_theme.dart';

class AppDrawer extends StatefulWidget {
  const AppDrawer({
    super.key,
    required this.username,
    required this.socketConnected,
    required this.onNavigate,
    required this.onLogout,
  });

  final String username;
  final bool socketConnected;
  final ValueChanged<String> onNavigate;
  final VoidCallback onLogout;

  @override
  State<AppDrawer> createState() => _AppDrawerState();
}

class _AppDrawerState extends State<AppDrawer> {
  bool _reportsExpanded = false;

  @override
  Widget build(BuildContext context) {
    return Drawer(
      backgroundColor: Colors.white,
      child: Column(
        children: [
          Container(
            width: double.infinity,
            padding: EdgeInsets.fromLTRB(
              20,
              MediaQuery.of(context).padding.top + 20,
              14,
              18,
            ),
            decoration: const BoxDecoration(gradient: AppColors.headerGradient),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Center(
                  child: Container(
                    width: 72,
                    height: 72,
                    alignment: Alignment.center,
                    decoration: BoxDecoration(
                      color: Colors.white.withValues(alpha: 0.14),
                      shape: BoxShape.circle,
                      border: Border.all(
                        color: Colors.white.withValues(alpha: 0.25),
                        width: 1.5,
                      ),
                    ),
                    child: const Text(
                      ApiConfig.appMonogram,
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 28,
                        fontWeight: FontWeight.w800,
                        letterSpacing: 1.5,
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 16),
                Row(
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            widget.username,
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 18,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                          const Text(
                            ApiConfig.appName,
                            style: TextStyle(
                              color: Colors.white70,
                              fontSize: 11.5,
                            ),
                          ),
                        ],
                      ),
                    ),
                    IconButton(
                      tooltip: 'Logout',
                      onPressed: widget.onLogout,
                      icon: const Icon(
                        Icons.arrow_forward_rounded,
                        color: Colors.white,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
          Expanded(
            child: ListView(
              padding: const EdgeInsets.symmetric(vertical: 8),
              children: [
                _tile('live_map', 'Live Map', Icons.person_pin_circle_rounded, const Color(0xFF7B1FA2)),
                _tile('analytics', 'Analytics Dashboard', Icons.pie_chart_rounded, const Color(0xFFEF6C42)),
                _tile('new_vehicle', 'New Vehicle', Icons.directions_bus_filled_rounded, const Color(0xFF1E88E5)),
                ListTile(
                  leading: const Icon(Icons.article_rounded, color: Color(0xFF28A745)),
                  title: const Text('Reports', style: TextStyle(fontSize: 14.5, fontWeight: FontWeight.w500)),
                  trailing: Icon(
                    _reportsExpanded
                        ? Icons.keyboard_arrow_up_rounded
                        : Icons.keyboard_arrow_down_rounded,
                  ),
                  onTap: () => setState(() => _reportsExpanded = !_reportsExpanded),
                ),
                if (_reportsExpanded) ...[
                  _subTile('reports', 'Trip Summary'),
                  _subTile('reports', 'Stoppage & Idle Report'),
                  _subTile('reports', 'Overspeed & Fuel Report'),
                ],
                _tile('geofence', 'Geofence', Icons.share_location_rounded, const Color(0xFFFF5722)),
                _tile('settings', 'Settings', Icons.settings_rounded, const Color(0xFF29B6F6)),
                _tile('fuel_price', 'Fuel Price', Icons.local_gas_station_rounded, const Color(0xFF2E7D32)),
                _tile('check_license', 'Check License', Icons.badge_rounded, const Color(0xFF37474F)),
                _tile('check_rc', 'Check RC', Icons.directions_car_rounded, const Color(0xFF37474F)),
                _tile('raise_ticket', 'Raise Ticket', Icons.person_add_alt_1_rounded, const Color(0xFF43A047)),
                _tile('answer_ticket', 'Answer Ticket', Icons.forum_rounded, const Color(0xFFEF5350)),
                _tile('contact_us', 'Contact Us', Icons.call_rounded, const Color(0xFF8E24AA)),
              ],
            ),
          ),
          const Divider(height: 1),
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 12),
            child: Text(
              'v ${ApiConfig.appVersion}  •  ${widget.socketConnected ? 'Live Connected' : 'Connecting...'}',
              style: TextStyle(
                color: widget.socketConnected
                    ? const Color(0xFF28A745)
                    : AppColors.textSecondary,
                fontSize: 12,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _tile(String route, String title, IconData icon, Color color) {
    return ListTile(
      dense: true,
      leading: Icon(icon, color: color, size: 23),
      title: Text(
        title,
        style: const TextStyle(
          fontSize: 14.5,
          fontWeight: FontWeight.w500,
          color: AppColors.textPrimary,
        ),
      ),
      onTap: () {
        Navigator.pop(context);
        widget.onNavigate(route);
      },
    );
  }

  Widget _subTile(String route, String title) {
    return ListTile(
      dense: true,
      contentPadding: const EdgeInsets.only(left: 56, right: 16),
      title: Text(
        title,
        style: const TextStyle(fontSize: 13, color: AppColors.textSecondary),
      ),
      onTap: () {
        Navigator.pop(context);
        widget.onNavigate(route);
      },
    );
  }
}
