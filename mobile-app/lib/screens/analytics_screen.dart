import 'package:material_ui/material_ui.dart';

import '../core/theme/app_theme.dart';
import '../models/vehicle.dart';
import '../services/api_service.dart';

class AnalyticsScreen extends StatefulWidget {
  const AnalyticsScreen({super.key});

  @override
  State<AnalyticsScreen> createState() => _AnalyticsScreenState();
}

class _AnalyticsScreenState extends State<AnalyticsScreen> {
  List<Vehicle> _vehicles = [];
  double _dieselPrice = 92.4;
  bool _loading = true;
  String? _error;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    try {
      final results = await Future.wait([
        ApiService.instance.fetchVehicles(),
        ApiService.instance.fetchFuelPrices(),
      ]);
      if (!mounted) return;
      setState(() {
        _vehicles = results[0] as List<Vehicle>;
        final fuel = results[1] as Map<String, double>;
        _dieselPrice = fuel['diesel'] ?? 92.4;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() => _error = '$e'.replaceFirst('Exception: ', ''));
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final totalKm = _vehicles.fold<double>(0, (s, v) => s + v.todayKm);
    final totalFuel = _vehicles.fold<double>(0, (s, v) => s + v.fuelUsedLiters);
    final fuelCost = totalFuel * _dieselPrice;

    final byType = <VehicleType, int>{};
    for (final t in VehicleType.values) {
      byType[t] = _vehicles.where((v) => v.type == t).length;
    }

    return Scaffold(
      appBar: AppBar(
        flexibleSpace: Container(
          decoration: const BoxDecoration(gradient: AppColors.headerGradient),
        ),
        title: const Text('Analytics Dashboard'),
      ),
      body: _loading
          ? const Center(child: CircularProgressIndicator())
          : _error != null
              ? Center(
                  child: Padding(
                    padding: const EdgeInsets.all(20),
                    child: Text(_error!, style: const TextStyle(color: Colors.redAccent)),
                  ),
                )
              : ListView(
                  padding: const EdgeInsets.all(14),
                  children: [
                    Row(
                      children: [
                        _kpi('Total Vehicles', '${_vehicles.length}', AppColors.statusAll, Icons.directions_car_rounded),
                        const SizedBox(width: 10),
                        _kpi('Today Distance', '${totalKm.toStringAsFixed(0)} km', AppColors.statusRunning, Icons.route_rounded),
                      ],
                    ),
                    const SizedBox(height: 10),
                    Row(
                      children: [
                        _kpi('Fuel Used', '${totalFuel.toStringAsFixed(1)} L', AppColors.statusIdle, Icons.local_gas_station_rounded),
                        const SizedBox(width: 10),
                        _kpi('Est. Fuel Cost', '₹${fuelCost.toStringAsFixed(0)}', AppColors.statusOverspeed, Icons.currency_rupee_rounded),
                      ],
                    ),
                    const SizedBox(height: 16),
                    Card(
                      child: Padding(
                        padding: const EdgeInsets.all(16),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Text(
                              'Fleet Status Breakdown',
                              style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700),
                            ),
                            const SizedBox(height: 14),
                            for (final status in [
                              VehicleStatus.running,
                              VehicleStatus.overspeed,
                              VehicleStatus.idle,
                              VehicleStatus.stopped,
                            ]) ...[
                              Builder(
                                builder: (_) {
                                  final count = _vehicles.where((v) => v.status == status).length;
                                  final ratio = _vehicles.isEmpty ? 0.0 : count / _vehicles.length;
                                  return Padding(
                                    padding: const EdgeInsets.only(bottom: 12),
                                    child: Column(
                                      children: [
                                        Row(
                                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                          children: [
                                            Text(status.label, style: const TextStyle(fontWeight: FontWeight.w600)),
                                            Text('$count vehicles (${(ratio * 100).round()}%)'),
                                          ],
                                        ),
                                        const SizedBox(height: 6),
                                        LinearProgressIndicator(
                                          value: ratio,
                                          minHeight: 9,
                                          borderRadius: BorderRadius.circular(5),
                                          backgroundColor: Colors.grey.shade200,
                                          valueColor: AlwaysStoppedAnimation(status.color),
                                        ),
                                      ],
                                    ),
                                  );
                                },
                              ),
                            ],
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(height: 12),
                    Card(
                      child: Padding(
                        padding: const EdgeInsets.all(16),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Text(
                              'Vehicles by Category',
                              style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700),
                            ),
                            const SizedBox(height: 10),
                            for (final entry in byType.entries)
                              ListTile(
                                dense: true,
                                contentPadding: EdgeInsets.zero,
                                leading: Icon(entry.key.icon, color: AppColors.primary),
                                title: Text(entry.key.label),
                                trailing: Text(
                                  '${entry.value}',
                                  style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 15),
                                ),
                              ),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
    );
  }

  Widget _kpi(String title, String value, Color color, IconData icon) {
    return Expanded(
      child: Card(
        margin: EdgeInsets.zero,
        child: Padding(
          padding: const EdgeInsets.all(14),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Icon(icon, color: color),
              const SizedBox(height: 8),
              Text(value, style: const TextStyle(fontSize: 20, fontWeight: FontWeight.w800)),
              Text(title, style: const TextStyle(fontSize: 12, color: AppColors.textSecondary)),
            ],
          ),
        ),
      ),
    );
  }
}
