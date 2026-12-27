import 'package:material_ui/material_ui.dart';

import '../core/config/api_config.dart';
import '../core/theme/app_theme.dart';
import '../models/vehicle.dart';
import '../services/api_service.dart';

class NewVehicleScreen extends StatefulWidget {
  const NewVehicleScreen({super.key});

  @override
  State<NewVehicleScreen> createState() => _NewVehicleScreenState();
}

class _NewVehicleScreenState extends State<NewVehicleScreen> {
  final _formKey = GlobalKey<FormState>();
  final _plateCtrl = TextEditingController();
  final _modelCtrl = TextEditingController();
  final _imeiCtrl = TextEditingController();
  final _driverCtrl = TextEditingController();
  final _phoneCtrl = TextEditingController();
  final _limitCtrl = TextEditingController(text: '80');
  VehicleType _type = VehicleType.bus;
  String _protocol = 'gt06';
  bool _saving = false;

  @override
  void dispose() {
    _plateCtrl.dispose();
    _modelCtrl.dispose();
    _imeiCtrl.dispose();
    _driverCtrl.dispose();
    _phoneCtrl.dispose();
    _limitCtrl.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _saving = true);
    try {
      final created = await ApiService.instance.createVehicle({
        'plate_number': _plateCtrl.text.trim().toUpperCase(),
        'model_name': _modelCtrl.text.trim(),
        'vehicle_type': _type.apiValue,
        'imei': _imeiCtrl.text.trim(),
        'protocol': _protocol,
        'speed_limit_kmh': double.tryParse(_limitCtrl.text) ?? 80,
        'mileage_kmpl': _type.defaultMileageKmPerLiter,
        'driver_name': _driverCtrl.text.trim(),
        'driver_phone': _phoneCtrl.text.trim(),
      });
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Saved ${created.plateNumber} to MySQL')),
      );
      Navigator.pop(context);
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('$e'.replaceFirst('Exception: ', ''))),
      );
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        flexibleSpace: Container(decoration: const BoxDecoration(gradient: AppColors.headerGradient)),
        title: const Text('New Vehicle'),
      ),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            DropdownButtonFormField<VehicleType>(
              initialValue: _type,
              decoration: const InputDecoration(labelText: 'Vehicle Type'),
              items: [
                for (final t in VehicleType.values)
                  DropdownMenuItem(value: t, child: Text(t.label)),
              ],
              onChanged: (v) => setState(() => _type = v ?? VehicleType.bus),
            ),
            const SizedBox(height: 12),
            TextFormField(
              controller: _plateCtrl,
              decoration: const InputDecoration(labelText: 'Registration Number (e.g. TN01AB-1234)'),
              validator: (v) => (v == null || v.trim().isEmpty) ? 'Required' : null,
            ),
            const SizedBox(height: 12),
            TextFormField(
              controller: _modelCtrl,
              decoration: const InputDecoration(labelText: 'Model / Name (e.g. Volvo B9R, Eicher)'),
              validator: (v) => (v == null || v.trim().isEmpty) ? 'Required' : null,
            ),
            const SizedBox(height: 12),
            TextFormField(
              controller: _imeiCtrl,
              keyboardType: TextInputType.number,
              decoration: const InputDecoration(labelText: 'GPS Device IMEI'),
              validator: (v) => (v == null || v.trim().length < 8) ? 'Enter valid IMEI' : null,
            ),
            const SizedBox(height: 12),
            DropdownButtonFormField<String>(
              initialValue: _protocol,
              decoration: const InputDecoration(labelText: 'GPS Hardware Protocol'),
              items: const [
                DropdownMenuItem(value: 'gt06', child: Text('GT06 / Concox')),
                DropdownMenuItem(value: 'teltonika', child: Text('Teltonika')),
                DropdownMenuItem(value: 'coban', child: Text('Coban')),
                DropdownMenuItem(value: 'json', child: Text('Custom JSON over MQTT')),
              ],
              onChanged: (v) => setState(() => _protocol = v ?? 'gt06'),
            ),
            const SizedBox(height: 12),
            TextFormField(
              controller: _limitCtrl,
              keyboardType: TextInputType.number,
              decoration: const InputDecoration(labelText: 'Overspeed Limit (km/h)'),
            ),
            const SizedBox(height: 12),
            TextFormField(
              controller: _driverCtrl,
              decoration: const InputDecoration(labelText: 'Driver Name (optional)'),
            ),
            const SizedBox(height: 12),
            TextFormField(
              controller: _phoneCtrl,
              keyboardType: TextInputType.phone,
              decoration: const InputDecoration(labelText: 'Driver Phone (optional)'),
            ),
            const SizedBox(height: 22),
            ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.primary,
                foregroundColor: Colors.white,
                minimumSize: const Size.fromHeight(48),
              ),
              onPressed: _saving ? null : _save,
              child: Text(_saving ? 'Saving...' : 'Save Vehicle'),
            ),
          ],
        ),
      ),
    );
  }
}

class ReportsScreen extends StatefulWidget {
  const ReportsScreen({super.key});

  @override
  State<ReportsScreen> createState() => _ReportsScreenState();
}

class _ReportsScreenState extends State<ReportsScreen> {
  List<Map<String, dynamic>> _rows = [];
  bool _loading = true;
  String? _error;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    try {
      final rows = await ApiService.instance.fetchReportSummary();
      if (mounted) setState(() => _rows = rows);
    } catch (e) {
      if (mounted) setState(() => _error = '$e'.replaceFirst('Exception: ', ''));
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        flexibleSpace: Container(decoration: const BoxDecoration(gradient: AppColors.headerGradient)),
        title: const Text('Reports'),
      ),
      body: _loading
          ? const Center(child: CircularProgressIndicator())
          : _error != null
              ? Center(child: Text(_error!, style: const TextStyle(color: Colors.redAccent)))
              : _rows.isEmpty
                  ? const Center(child: Text('No report data found.'))
                  : ListView.builder(
                      padding: const EdgeInsets.all(12),
                      itemCount: _rows.length,
                      itemBuilder: (context, index) {
                        final r = _rows[index];
                        final type = VehicleTypeExt.fromString('${r['vehicle_type']}');
                        final status = VehicleStatusExt.fromString('${r['status']}');
                        return Card(
                          child: ListTile(
                            leading: CircleAvatar(
                              backgroundColor: status.color.withValues(alpha: 0.15),
                              child: Icon(type.icon, color: status.color),
                            ),
                            title: Text(
                              '${r['plate_number']} · ${type.label}',
                              style: const TextStyle(fontWeight: FontWeight.w700),
                            ),
                            subtitle: Text(
                              'Today: ${r['today_km'] ?? 0} km  •  Fuel: ${r['fuel_used_liters'] ?? 0} L\n'
                              'Speed: ${r['speed_kmh'] ?? 0}/${r['speed_limit_kmh'] ?? 80} km/h  •  Status: ${status.label}',
                            ),
                            isThreeLine: true,
                          ),
                        );
                      },
                    ),
    );
  }
}

class GeofenceScreen extends StatefulWidget {
  const GeofenceScreen({super.key});

  @override
  State<GeofenceScreen> createState() => _GeofenceScreenState();
}

class _GeofenceScreenState extends State<GeofenceScreen> {
  List<GeofenceZone> _zones = [];
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    try {
      final list = await ApiService.instance.fetchGeofences();
      if (mounted) setState(() => _zones = list);
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('$e'.replaceFirst('Exception: ', ''))),
      );
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  void _addDialog() {
    final nameCtrl = TextEditingController();
    final latCtrl = TextEditingController(text: '13.0827');
    final lngCtrl = TextEditingController(text: '80.2707');
    final radiusCtrl = TextEditingController(text: '1500');
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text('New Geofence Zone'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(controller: nameCtrl, decoration: const InputDecoration(labelText: 'Zone Name')),
            const SizedBox(height: 8),
            TextField(controller: latCtrl, keyboardType: TextInputType.number, decoration: const InputDecoration(labelText: 'Latitude')),
            const SizedBox(height: 8),
            TextField(controller: lngCtrl, keyboardType: TextInputType.number, decoration: const InputDecoration(labelText: 'Longitude')),
            const SizedBox(height: 8),
            TextField(controller: radiusCtrl, keyboardType: TextInputType.number, decoration: const InputDecoration(labelText: 'Radius (meters)')),
          ],
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: const Text('Cancel')),
          ElevatedButton(
            onPressed: () async {
              if (nameCtrl.text.trim().isEmpty) return;
              Navigator.pop(context);
              try {
                final created = await ApiService.instance.createGeofence(
                  name: nameCtrl.text.trim(),
                  latitude: double.tryParse(latCtrl.text) ?? 13.0827,
                  longitude: double.tryParse(lngCtrl.text) ?? 80.2707,
                  radiusMeters: double.tryParse(radiusCtrl.text) ?? 1500,
                );
                if (mounted) setState(() => _zones = [created, ..._zones]);
              } catch (e) {
                if (!mounted) return;
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(content: Text('$e'.replaceFirst('Exception: ', ''))),
                );
              }
            },
            child: const Text('Create'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        flexibleSpace: Container(decoration: const BoxDecoration(gradient: AppColors.headerGradient)),
        title: const Text('Geofence'),
      ),
      body: _loading
          ? const Center(child: CircularProgressIndicator())
          : _zones.isEmpty
              ? const Center(child: Text('No geofences yet.'))
              : ListView.builder(
                  padding: const EdgeInsets.all(12),
                  itemCount: _zones.length,
                  itemBuilder: (context, index) {
                    final z = _zones[index];
                    return Card(
                      child: ListTile(
                        leading: const Icon(Icons.share_location_rounded, color: Color(0xFFFF5722)),
                        title: Text(z.name, style: const TextStyle(fontWeight: FontWeight.w600)),
                        subtitle: Text('Radius: ${z.radiusMeters.round()} m'),
                        trailing: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Switch(
                              value: z.active,
                              onChanged: (val) async {
                                final messenger = ScaffoldMessenger.of(context);
                                try {
                                  final updated = await ApiService.instance.toggleGeofence(z.id, val);
                                  if (!mounted) return;
                                  setState(() {
                                    _zones = _zones.map((x) => x.id == z.id ? updated : x).toList();
                                  });
                                } catch (e) {
                                  if (!mounted) return;
                                  messenger.showSnackBar(
                                    SnackBar(content: Text('$e'.replaceFirst('Exception: ', ''))),
                                  );
                                }
                              },
                            ),
                            IconButton(
                              icon: const Icon(Icons.delete_outline_rounded, color: Colors.redAccent),
                              onPressed: () async {
                                final messenger = ScaffoldMessenger.of(context);
                                try {
                                  await ApiService.instance.deleteGeofence(z.id);
                                  if (mounted) {
                                    setState(() => _zones = _zones.where((x) => x.id != z.id).toList());
                                  }
                                } catch (e) {
                                  if (!mounted) return;
                                  messenger.showSnackBar(
                                    SnackBar(content: Text('$e'.replaceFirst('Exception: ', ''))),
                                  );
                                }
                              },
                            ),
                          ],
                        ),
                      ),
                    );
                  },
                ),
      floatingActionButton: FloatingActionButton.extended(
        backgroundColor: AppColors.primary,
        foregroundColor: Colors.white,
        onPressed: _addDialog,
        icon: const Icon(Icons.add_location_alt_rounded),
        label: const Text('Add Zone'),
      ),
    );
  }
}

class FuelPriceScreen extends StatefulWidget {
  const FuelPriceScreen({super.key});

  @override
  State<FuelPriceScreen> createState() => _FuelPriceScreenState();
}

class _FuelPriceScreenState extends State<FuelPriceScreen> {
  final _dieselCtrl = TextEditingController();
  final _petrolCtrl = TextEditingController();
  bool _loading = true;
  bool _saving = false;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    try {
      final prices = await ApiService.instance.fetchFuelPrices();
      if (!mounted) return;
      _dieselCtrl.text = (prices['diesel'] ?? 92.4).toStringAsFixed(2);
      _petrolCtrl.text = (prices['petrol'] ?? 100.75).toStringAsFixed(2);
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('$e'.replaceFirst('Exception: ', ''))),
      );
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  @override
  void dispose() {
    _dieselCtrl.dispose();
    _petrolCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        flexibleSpace: Container(decoration: const BoxDecoration(gradient: AppColors.headerGradient)),
        title: const Text('Fuel Price'),
      ),
      body: _loading
          ? const Center(child: CircularProgressIndicator())
          : Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                children: [
                  TextField(
                    controller: _dieselCtrl,
                    keyboardType: TextInputType.number,
                    decoration: const InputDecoration(labelText: 'Diesel Price (₹ / Liter)'),
                  ),
                  const SizedBox(height: 12),
                  TextField(
                    controller: _petrolCtrl,
                    keyboardType: TextInputType.number,
                    decoration: const InputDecoration(labelText: 'Petrol Price (₹ / Liter)'),
                  ),
                  const SizedBox(height: 20),
                  ElevatedButton(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppColors.primary,
                      foregroundColor: Colors.white,
                      minimumSize: const Size.fromHeight(48),
                    ),
                    onPressed: _saving
                        ? null
                        : () async {
                            final messenger = ScaffoldMessenger.of(context);
                            setState(() => _saving = true);
                            try {
                              await ApiService.instance.updateFuelPrices(
                                double.tryParse(_dieselCtrl.text) ?? 92.4,
                                double.tryParse(_petrolCtrl.text) ?? 100.75,
                              );
                              if (!mounted) return;
                              messenger.showSnackBar(
                                const SnackBar(content: Text('Fuel prices saved to MySQL')),
                              );
                            } catch (e) {
                              if (!mounted) return;
                              messenger.showSnackBar(
                                SnackBar(content: Text('$e'.replaceFirst('Exception: ', ''))),
                              );
                            } finally {
                              if (mounted) setState(() => _saving = false);
                            }
                          },
                    child: Text(_saving ? 'Saving...' : 'Update Prices'),
                  ),
                ],
              ),
            ),
    );
  }
}

class NotificationsScreen extends StatefulWidget {
  const NotificationsScreen({super.key});

  @override
  State<NotificationsScreen> createState() => _NotificationsScreenState();
}

class _NotificationsScreenState extends State<NotificationsScreen> {
  List<AlertItem> _alerts = [];
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    try {
      final list = await ApiService.instance.fetchAlerts();
      if (mounted) setState(() => _alerts = list);
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('$e'.replaceFirst('Exception: ', ''))),
      );
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        flexibleSpace: Container(decoration: const BoxDecoration(gradient: AppColors.headerGradient)),
        title: const Text('Notifications & Alerts'),
      ),
      body: _loading
          ? const Center(child: CircularProgressIndicator())
          : _alerts.isEmpty
              ? const Center(child: Text('No alerts recorded.'))
              : ListView.builder(
                  padding: const EdgeInsets.all(12),
                  itemCount: _alerts.length,
                  itemBuilder: (context, index) {
                    final a = _alerts[index];
                    return Card(
                      child: ListTile(
                        leading: CircleAvatar(
                          backgroundColor: a.severityColor.withValues(alpha: 0.15),
                          child: Icon(Icons.notifications_active_rounded, color: a.severityColor),
                        ),
                        title: Text(
                          '${a.type} · ${a.vehiclePlate}',
                          style: const TextStyle(fontWeight: FontWeight.w700),
                        ),
                        subtitle: Text(a.message),
                      ),
                    );
                  },
                ),
    );
  }
}

class TicketsScreen extends StatefulWidget {
  const TicketsScreen({super.key, this.openReplyTab = false});

  final bool openReplyTab;

  @override
  State<TicketsScreen> createState() => _TicketsScreenState();
}

class _TicketsScreenState extends State<TicketsScreen> {
  List<TicketItem> _tickets = [];
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    try {
      final list = await ApiService.instance.fetchTickets();
      if (mounted) setState(() => _tickets = list);
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('$e'.replaceFirst('Exception: ', ''))),
      );
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  void _newTicket() {
    final subjectCtrl = TextEditingController();
    final plateCtrl = TextEditingController();
    final msgCtrl = TextEditingController();
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text('Raise Support Ticket'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(controller: subjectCtrl, decoration: const InputDecoration(labelText: 'Subject')),
            const SizedBox(height: 8),
            TextField(controller: plateCtrl, decoration: const InputDecoration(labelText: 'Vehicle Plate')),
            const SizedBox(height: 8),
            TextField(controller: msgCtrl, maxLines: 2, decoration: const InputDecoration(labelText: 'Message')),
          ],
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: const Text('Cancel')),
          ElevatedButton(
            onPressed: () async {
              if (subjectCtrl.text.trim().isEmpty || msgCtrl.text.trim().isEmpty) return;
              Navigator.pop(context);
              try {
                final created = await ApiService.instance.createTicket(
                  subject: subjectCtrl.text.trim(),
                  vehiclePlate: plateCtrl.text.trim().toUpperCase(),
                  message: msgCtrl.text.trim(),
                );
                if (mounted) setState(() => _tickets = [created, ..._tickets]);
              } catch (e) {
                if (!mounted) return;
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(content: Text('$e'.replaceFirst('Exception: ', ''))),
                );
              }
            },
            child: const Text('Submit'),
          ),
        ],
      ),
    );
  }

  void _replyDialog(TicketItem ticket) {
    final replyCtrl = TextEditingController(text: ticket.reply ?? '');
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        title: Text('Reply · T-${ticket.id}'),
        content: TextField(controller: replyCtrl, maxLines: 3, decoration: const InputDecoration(labelText: 'Answer')),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: const Text('Cancel')),
          ElevatedButton(
            onPressed: () async {
              if (replyCtrl.text.trim().isEmpty) return;
              Navigator.pop(context);
              try {
                final updated = await ApiService.instance.replyTicket(
                  ticket.id,
                  replyCtrl.text.trim(),
                );
                if (mounted) {
                  setState(() {
                    _tickets = _tickets.map((t) => t.id == ticket.id ? updated : t).toList();
                  });
                }
              } catch (e) {
                if (!mounted) return;
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(content: Text('$e'.replaceFirst('Exception: ', ''))),
                );
              }
            },
            child: const Text('Save Reply'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        flexibleSpace: Container(decoration: const BoxDecoration(gradient: AppColors.headerGradient)),
        title: Text(widget.openReplyTab ? 'Answer Ticket' : 'Raise Ticket'),
      ),
      body: _loading
          ? const Center(child: CircularProgressIndicator())
          : _tickets.isEmpty
              ? const Center(child: Text('No tickets found.'))
              : ListView.builder(
                  padding: const EdgeInsets.all(12),
                  itemCount: _tickets.length,
                  itemBuilder: (context, index) {
                    final t = _tickets[index];
                    return Card(
                      child: Padding(
                        padding: const EdgeInsets.all(14),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              children: [
                                Text('T-${t.id}', style: const TextStyle(fontWeight: FontWeight.w700, color: AppColors.primary)),
                                const Spacer(),
                                Chip(label: Text(t.status)),
                              ],
                            ),
                            Text(t.subject, style: const TextStyle(fontWeight: FontWeight.w700)),
                            const SizedBox(height: 4),
                            Text(t.message, style: const TextStyle(color: AppColors.textSecondary)),
                            if (t.reply != null && t.reply!.isNotEmpty) ...[
                              const SizedBox(height: 8),
                              Text('Reply: ${t.reply}', style: const TextStyle(color: Color(0xFF2E7D32))),
                            ],
                            Align(
                              alignment: Alignment.centerRight,
                              child: TextButton(
                                onPressed: () => _replyDialog(t),
                                child: const Text('Reply'),
                              ),
                            ),
                          ],
                        ),
                      ),
                    );
                  },
                ),
      floatingActionButton: FloatingActionButton.extended(
        backgroundColor: AppColors.primary,
        foregroundColor: Colors.white,
        onPressed: _newTicket,
        icon: const Icon(Icons.add_comment_rounded),
        label: const Text('New Ticket'),
      ),
    );
  }
}

class CheckDocScreen extends StatefulWidget {
  const CheckDocScreen({super.key, required this.isLicense});

  final bool isLicense;

  @override
  State<CheckDocScreen> createState() => _CheckDocScreenState();
}

class _CheckDocScreenState extends State<CheckDocScreen> {
  final _ctrl = TextEditingController();
  bool _searched = false;

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        flexibleSpace: Container(decoration: const BoxDecoration(gradient: AppColors.headerGradient)),
        title: Text(widget.isLicense ? 'Check License' : 'Check RC'),
      ),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            TextField(
              controller: _ctrl,
              decoration: InputDecoration(
                labelText: widget.isLicense ? 'Driving License Number' : 'Vehicle Registration Number',
              ),
            ),
            const SizedBox(height: 14),
            ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.primary,
                foregroundColor: Colors.white,
                minimumSize: const Size.fromHeight(48),
              ),
              onPressed: () => setState(() => _searched = true),
              child: const Text('Verify'),
            ),
            if (_searched) ...[
              const SizedBox(height: 16),
              const Card(
                child: Padding(
                  padding: EdgeInsets.all(16),
                  child: Text(
                    'Connect your Parivahan / Vahan verification API key in the Node.js backend to fetch live RC and Driving License records.',
                  ),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

class SettingsScreen extends StatefulWidget {
  const SettingsScreen({super.key});

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  final _urlCtrl = TextEditingController(text: ApiConfig.baseUrl);
  final _wsCtrl = TextEditingController(text: ApiConfig.socketUrl);

  @override
  void dispose() {
    _urlCtrl.dispose();
    _wsCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        flexibleSpace: Container(decoration: const BoxDecoration(gradient: AppColors.headerGradient)),
        title: const Text('Settings'),
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          TextField(
            controller: _urlCtrl,
            decoration: const InputDecoration(labelText: 'Backend API Base URL'),
          ),
          const SizedBox(height: 12),
          TextField(
            controller: _wsCtrl,
            decoration: const InputDecoration(labelText: 'Socket.IO Server URL'),
          ),
          const SizedBox(height: 18),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.primary,
              foregroundColor: Colors.white,
              minimumSize: const Size.fromHeight(46),
            ),
            onPressed: () {
              ApiConfig.baseUrl = _urlCtrl.text.trim();
              ApiConfig.socketUrl = _wsCtrl.text.trim();
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text('Server settings saved')),
              );
            },
            child: const Text('Save Server Settings'),
          ),
        ],
      ),
    );
  }
}

class ContactUsScreen extends StatelessWidget {
  const ContactUsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        flexibleSpace: Container(decoration: const BoxDecoration(gradient: AppColors.headerGradient)),
        title: const Text('Contact Us'),
      ),
      body: const Padding(
        padding: EdgeInsets.all(16),
        child: Card(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              ListTile(
                leading: Icon(Icons.phone_rounded, color: AppColors.primary),
                title: Text('Support Helpline'),
                subtitle: Text('+91 90000 00000'),
              ),
              Divider(height: 1),
              ListTile(
                leading: Icon(Icons.email_rounded, color: AppColors.primary),
                title: Text('Email'),
                subtitle: Text('support@yourcompany.com'),
              ),
              Divider(height: 1),
              ListTile(
                leading: Icon(Icons.schedule_rounded, color: AppColors.primary),
                title: Text('Hours'),
                subtitle: Text('24x7 GPS Monitoring Support'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
