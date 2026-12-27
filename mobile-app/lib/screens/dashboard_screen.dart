import 'package:material_ui/material_ui.dart';

import '../core/theme/app_theme.dart';
import '../models/vehicle.dart';
import '../services/api_service.dart';
import '../services/external_map_launcher.dart';
import '../services/socket_service.dart';
import '../widgets/app_drawer.dart';
import '../widgets/quick_action_sheet.dart';
import '../widgets/status_summary_bar.dart';
import '../widgets/vehicle_card.dart';
import 'analytics_screen.dart';
import 'feature_screens.dart';
import 'history_playback_screen.dart';
import 'live_map_screen.dart';
import 'login_screen.dart';

class DashboardScreen extends StatefulWidget {
  const DashboardScreen({super.key, required this.username});

  final String username;

  @override
  State<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends State<DashboardScreen> {
  final _searchCtrl = TextEditingController();

  List<Vehicle> _allVehicles = [];
  VehicleStatus _selectedStatus = VehicleStatus.all;
  VehicleType? _selectedType;
  bool _showSearch = false;
  bool _loading = true;
  bool _socketConnected = false;

  @override
  void initState() {
    super.initState();
    _loadFromBackend();
    _connectSocket();
  }

  void _connectSocket() {
    SocketService.instance.connect(
      token: ApiService.instance.token,
      onStatus: (connected) {
        if (mounted) setState(() => _socketConnected = connected);
      },
      onVehicleUpdate: (payload) {
        final updated = Vehicle.fromJson(payload);
        if (!mounted) return;
        setState(() {
          final idx = _allVehicles.indexWhere((v) => v.id == updated.id);
          if (idx >= 0) {
            final next = List<Vehicle>.from(_allVehicles);
            next[idx] = updated;
            _allVehicles = next;
          } else {
            _allVehicles = [updated, ..._allVehicles];
          }
        });
      },
      onAlert: (alertMap) {
        if (!mounted) return;
        final alert = AlertItem.fromJson(alertMap);
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('${alert.type}: ${alert.vehiclePlate}')),
        );
      },
    );
  }

  Future<void> _loadFromBackend() async {
    setState(() => _loading = true);
    try {
      final list = await ApiService.instance.fetchVehicles();
      if (mounted) setState(() => _allVehicles = list);
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Failed to load vehicles: $e'.replaceFirst('Exception: ', ''))),
      );
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  @override
  void dispose() {
    _searchCtrl.dispose();
    SocketService.instance.disconnect();
    super.dispose();
  }

  List<Vehicle> get _filteredVehicles {
    final query = _searchCtrl.text.trim().toLowerCase();
    return _allVehicles.where((v) {
      if (_selectedStatus != VehicleStatus.all && v.status != _selectedStatus) {
        return false;
      }
      if (_selectedType != null && v.type != _selectedType) {
        return false;
      }
      if (query.isNotEmpty) {
        final match = v.plateNumber.toLowerCase().contains(query) ||
            v.modelName.toLowerCase().contains(query) ||
            v.address.toLowerCase().contains(query) ||
            v.type.label.toLowerCase().contains(query);
        if (!match) return false;
      }
      return true;
    }).toList();
  }

  void _openFilterSheet() {
    showModalBottomSheet(
      context: context,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (context) {
        return SafeArea(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Filter by Vehicle Type',
                  style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700),
                ),
                const SizedBox(height: 12),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: [
                    ChoiceChip(
                      label: const Text('All Types'),
                      selected: _selectedType == null,
                      onSelected: (_) {
                        setState(() => _selectedType = null);
                        Navigator.pop(context);
                      },
                    ),
                    for (final type in VehicleType.values)
                      ChoiceChip(
                        avatar: Icon(type.icon, size: 17),
                        label: Text(type.label),
                        selected: _selectedType == type,
                        onSelected: (_) {
                          setState(() => _selectedType = type);
                          Navigator.pop(context);
                        },
                      ),
                  ],
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  void _openVehicleActions(Vehicle vehicle) {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      builder: (_) => QuickActionSheet(
        vehicle: vehicle,
        onAction: (action) => _handleVehicleAction(action, vehicle),
      ),
    );
  }

  Future<void> _toggleEngineLock(Vehicle vehicle) async {
    final command = vehicle.engineLocked ? 'unlock' : 'lock';
    try {
      final updated = await ApiService.instance.sendCommand(vehicle.id, command);
      if (!mounted) return;
      if (updated != null) {
        setState(() {
          _allVehicles = _allVehicles
              .map((v) => v.id == updated.id ? updated : v)
              .toList();
        });
      }
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('${vehicle.plateNumber}: Engine $command sent')),
      );
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('$e'.replaceFirst('Exception: ', ''))),
      );
    }
  }

  void _handleVehicleAction(String action, Vehicle vehicle) {
    switch (action) {
      case 'live_map':
      case 'parking':
      case 'nearby':
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (_) => LiveMapScreen(initialVehicleId: vehicle.id),
          ),
        );
        break;
      case 'history':
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (_) => HistoryPlaybackScreen(vehicle: vehicle),
          ),
        );
        break;
      case 'reports':
        Navigator.push(
          context,
          MaterialPageRoute(builder: (_) => const ReportsScreen()),
        );
        break;
      case 'analytics':
        Navigator.push(
          context,
          MaterialPageRoute(builder: (_) => const AnalyticsScreen()),
        );
        break;
      case 'notification':
        Navigator.push(
          context,
          MaterialPageRoute(builder: (_) => const NotificationsScreen()),
        );
        break;
      case 'share':
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              'https://www.google.com/maps/search/?api=1&query=${vehicle.latitude.toStringAsFixed(5)},${vehicle.longitude.toStringAsFixed(5)}',
            ),
          ),
        );
        break;
      case 'street_view':
        ExternalMapLauncher.openStreetView(
          context,
          vehicle.latitude,
          vehicle.longitude,
        );
        break;
      case 'lock':
        _toggleEngineLock(vehicle);
        break;
    }
  }

  Future<void> _navigateFromDrawer(String route) async {
    Widget? target;
    switch (route) {
      case 'live_map':
        target = const LiveMapScreen();
        break;
      case 'analytics':
        target = const AnalyticsScreen();
        break;
      case 'new_vehicle':
        target = const NewVehicleScreen();
        break;
      case 'reports':
        target = const ReportsScreen();
        break;
      case 'geofence':
        target = const GeofenceScreen();
        break;
      case 'settings':
        target = const SettingsScreen();
        break;
      case 'fuel_price':
        target = const FuelPriceScreen();
        break;
      case 'check_license':
        target = const CheckDocScreen(isLicense: true);
        break;
      case 'check_rc':
        target = const CheckDocScreen(isLicense: false);
        break;
      case 'raise_ticket':
      case 'answer_ticket':
        target = TicketsScreen(openReplyTab: route == 'answer_ticket');
        break;
      case 'contact_us':
        target = const ContactUsScreen();
        break;
    }
    if (target != null) {
      await Navigator.push(context, MaterialPageRoute(builder: (_) => target!));
      if (route == 'new_vehicle' || route == 'settings') {
        _connectSocket();
        _loadFromBackend();
      }
    }
  }

  void _logout() {
    SocketService.instance.disconnect();
    ApiService.instance.clearSession();
    Navigator.of(context).pushAndRemoveUntil(
      MaterialPageRoute(builder: (_) => const LoginScreen()),
      (_) => false,
    );
  }

  @override
  Widget build(BuildContext context) {
    final filtered = _filteredVehicles;

    return Scaffold(
      drawer: AppDrawer(
        username: widget.username,
        socketConnected: _socketConnected,
        onNavigate: _navigateFromDrawer,
        onLogout: _logout,
      ),
      appBar: AppBar(
        flexibleSpace: Container(
          decoration: const BoxDecoration(gradient: AppColors.headerGradient),
        ),
        title: _showSearch
            ? TextField(
                controller: _searchCtrl,
                autofocus: true,
                style: const TextStyle(color: Colors.white),
                cursorColor: Colors.white,
                decoration: const InputDecoration(
                  hintText: 'Search plate, bus, lorry, address...',
                  hintStyle: TextStyle(color: Colors.white70),
                  filled: false,
                  border: InputBorder.none,
                  focusedBorder: InputBorder.none,
                ),
                onChanged: (_) => setState(() {}),
              )
            : const Text(
                'Dashboard',
                style: TextStyle(fontWeight: FontWeight.w600, fontSize: 20),
              ),
        actions: [
          IconButton(
            tooltip: 'Refresh',
            onPressed: _loadFromBackend,
            icon: const Icon(Icons.refresh_rounded),
          ),
          IconButton(
            tooltip: 'Search',
            onPressed: () {
              setState(() {
                _showSearch = !_showSearch;
                if (!_showSearch) _searchCtrl.clear();
              });
            },
            icon: Icon(_showSearch ? Icons.close_rounded : Icons.search_rounded),
          ),
          IconButton(
            tooltip: 'Filter vehicle type',
            onPressed: _openFilterSheet,
            icon: Icon(
              _selectedType == null
                  ? Icons.filter_alt_outlined
                  : Icons.filter_alt_rounded,
            ),
          ),
        ],
      ),
      body: Column(
        children: [
          Container(
            color: const Color(0xFFEEEBF2),
            child: StatusSummaryBar(
              vehicles: _allVehicles,
              selectedStatus: _selectedStatus,
              onSelect: (s) => setState(() => _selectedStatus = s),
            ),
          ),
          if (_selectedType != null)
            Padding(
              padding: const EdgeInsets.fromLTRB(12, 8, 12, 0),
              child: Row(
                children: [
                  Chip(
                    avatar: Icon(_selectedType!.icon, size: 16),
                    label: Text('Showing: ${_selectedType!.label}'),
                    onDeleted: () => setState(() => _selectedType = null),
                  ),
                ],
              ),
            ),
          Expanded(
            child: _loading && _allVehicles.isEmpty
                ? const Center(child: CircularProgressIndicator())
                : filtered.isEmpty
                    ? const Center(
                        child: Text(
                          'No vehicles found.',
                          style: TextStyle(color: AppColors.textSecondary),
                        ),
                      )
                    : RefreshIndicator(
                        onRefresh: _loadFromBackend,
                        child: ListView.builder(
                          padding: const EdgeInsets.only(top: 4, bottom: 84),
                          itemCount: filtered.length,
                          itemBuilder: (context, index) {
                            final vehicle = filtered[index];
                            return VehicleCard(
                              vehicle: vehicle,
                              onTap: () => _openVehicleActions(vehicle),
                            );
                          },
                        ),
                      ),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        backgroundColor: AppColors.primary,
        foregroundColor: Colors.white,
        onPressed: () {
          Navigator.push(
            context,
            MaterialPageRoute(builder: (_) => const LiveMapScreen()),
          );
        },
        icon: const Icon(Icons.map_rounded),
        label: const Text('Live Map'),
      ),
    );
  }
}
