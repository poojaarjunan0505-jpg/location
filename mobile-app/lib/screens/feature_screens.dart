import 'package:material_ui/material_ui.dart';

import '../core/config/api_config.dart';
import '../core/theme/app_theme.dart';
import '../models/vehicle.dart';
import '../services/mock_fleet_service.dart';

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

  void _save() {
    if (!_formKey.currentState!.validate()) return;
    final now = DateTime.now();
    final v = Vehicle(
      id: 'v_${now.millisecondsSinceEpoch}',
      plateNumber: _plateCtrl.text.trim().toUpperCase(),
      modelName: _modelCtrl.text.trim(),
      type: _type,
      imei: _imeiCtrl.text.trim(),
      protocol: _protocol,
      status: VehicleStatus.stopped,
      latitude: 13.0827,
      longitude: 80.2707,
      heading: 0,
      speedKmh: 0,
      speedLimitKmh: double.tryParse(_limitCtrl.text) ?? 80,
      todayKm: 0,
      fuelUsedLiters: 0,
      mileageKmPerLiter: _type.defaultMileageKmPerLiter,
      lastUpdated: now,
      statusSince: now,
      address: 'Awaiting first GPS packet from IMEI ${_imeiCtrl.text.trim()}',
      batteryPercent: 100,
      gsmSignal: 4,
      satellites: 11,
      ignitionOn: false,
      acOn: false,
      engineLocked: false,
      driverName: _driverCtrl.text.trim().isEmpty ? 'Unassigned' : _driverCtrl.text.trim(),
      driverPhone: _phoneCtrl.text.trim(),
    );
    MockFleetService.instance.addVehicle(v);
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text('Added ${v.plateNumber} (${v.type.label})')),
    );
    Navigator.pop(context);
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
              onPressed: _save,
              child: const Text('Save Vehicle'),
            ),
          ],
        ),
      ),
    );
  }
}

class ReportsScreen extends StatelessWidget {
  const ReportsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final vehicles = MockFleetService.instance.vehicles;
    return Scaffold(
      appBar: AppBar(
        flexibleSpace: Container(decoration: const BoxDecoration(gradient: AppColors.headerGradient)),
        title: const Text('Reports'),
      ),
      body: ListView.builder(
        padding: const EdgeInsets.all(12),
        itemCount: vehicles.length,
        itemBuilder: (context, index) {
          final v = vehicles[index];
          return Card(
            child: ListTile(
              leading: CircleAvatar(
                backgroundColor: v.status.color.withValues(alpha: 0.15),
                child: Icon(v.type.icon, color: v.status.color),
              ),
              title: Text('${v.plateNumber} · ${v.type.label}', style: const TextStyle(fontWeight: FontWeight.w700)),
              subtitle: Text(
                'Today: ${v.todayKm.toStringAsFixed(1)} km  •  Fuel: ${v.fuelUsedLiters.toStringAsFixed(2)} L\n'
                'Max/Limit: ${v.speedKmh.round()}/${v.speedLimitKmh.round()} km/h  •  Since: ${v.sinceFormatted}',
              ),
              isThreeLine: true,
              trailing: const Icon(Icons.download_rounded, color: AppColors.primary),
              onTap: () {
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(content: Text('CSV export will connect to GET /api/reports/summary')),
                );
              },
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
  final _fleet = MockFleetService.instance;

  void _addDialog() {
    final nameCtrl = TextEditingController();
    final radiusCtrl = TextEditingController(text: '1500');
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text('New Geofence Zone'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(controller: nameCtrl, decoration: const InputDecoration(labelText: 'Zone Name')),
            const SizedBox(height: 10),
            TextField(
              controller: radiusCtrl,
              keyboardType: TextInputType.number,
              decoration: const InputDecoration(labelText: 'Radius (meters)'),
            ),
          ],
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: const Text('Cancel')),
          ElevatedButton(
            onPressed: () {
              if (nameCtrl.text.trim().isEmpty) return;
              setState(() {
                _fleet.addGeofence(
                  GeofenceZone(
                    id: 'g_${DateTime.now().millisecondsSinceEpoch}',
                    name: nameCtrl.text.trim(),
                    latitude: 13.0827,
                    longitude: 80.2707,
                    radiusMeters: double.tryParse(radiusCtrl.text) ?? 1500,
                  ),
                );
              });
              Navigator.pop(context);
            },
            child: const Text('Create'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final zones = _fleet.geofences;
    return Scaffold(
      appBar: AppBar(
        flexibleSpace: Container(decoration: const BoxDecoration(gradient: AppColors.headerGradient)),
        title: const Text('Geofence'),
      ),
      body: ListView.builder(
        padding: const EdgeInsets.all(12),
        itemCount: zones.length,
        itemBuilder: (context, index) {
          final z = zones[index];
          return Card(
            child: SwitchListTile(
              secondary: const Icon(Icons.share_location_rounded, color: Color(0xFFFF5722)),
              title: Text(z.name, style: const TextStyle(fontWeight: FontWeight.w600)),
              subtitle: Text('Radius: ${z.radiusMeters.round()} m  •  Enter/Exit Alerts'),
              value: z.active,
              onChanged: (val) => setState(() => z.active = val),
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
  final _fleet = MockFleetService.instance;
  late final _dieselCtrl = TextEditingController(text: _fleet.dieselPrice.toStringAsFixed(2));
  late final _petrolCtrl = TextEditingController(text: _fleet.petrolPrice.toStringAsFixed(2));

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
      body: Padding(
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
              onPressed: () {
                _fleet.dieselPrice = double.tryParse(_dieselCtrl.text) ?? _fleet.dieselPrice;
                _fleet.petrolPrice = double.tryParse(_petrolCtrl.text) ?? _fleet.petrolPrice;
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text('Fuel prices updated')),
                );
              },
              child: const Text('Update Prices'),
            ),
          ],
        ),
      ),
    );
  }
}

class NotificationsScreen extends StatelessWidget {
  const NotificationsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final alerts = MockFleetService.instance.alerts;
    return Scaffold(
      appBar: AppBar(
        flexibleSpace: Container(decoration: const BoxDecoration(gradient: AppColors.headerGradient)),
        title: const Text('Notifications & Alerts'),
      ),
      body: ListView.builder(
        padding: const EdgeInsets.all(12),
        itemCount: alerts.length,
        itemBuilder: (context, index) {
          final a = alerts[index];
          return Card(
            child: ListTile(
              leading: CircleAvatar(
                backgroundColor: a.severityColor.withValues(alpha: 0.15),
                child: Icon(Icons.notifications_active_rounded, color: a.severityColor),
              ),
              title: Text('${a.type} · ${a.vehiclePlate}', style: const TextStyle(fontWeight: FontWeight.w700)),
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
  final _fleet = MockFleetService.instance;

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
            onPressed: () {
              if (subjectCtrl.text.trim().isEmpty) return;
              setState(() {
                _fleet.addTicket(
                  TicketItem(
                    id: 'T-${1050 + _fleet.tickets.length}',
                    subject: subjectCtrl.text.trim(),
                    vehiclePlate: plateCtrl.text.trim(),
                    message: msgCtrl.text.trim(),
                    status: 'Open',
                    createdAt: DateTime.now(),
                  ),
                );
              });
              Navigator.pop(context);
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
        title: Text('Reply · ${ticket.id}'),
        content: TextField(controller: replyCtrl, maxLines: 3, decoration: const InputDecoration(labelText: 'Answer')),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: const Text('Cancel')),
          ElevatedButton(
            onPressed: () {
              setState(() => _fleet.replyTicket(ticket.id, replyCtrl.text.trim()));
              Navigator.pop(context);
            },
            child: const Text('Save Reply'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final tickets = _fleet.tickets;
    return Scaffold(
      appBar: AppBar(
        flexibleSpace: Container(decoration: const BoxDecoration(gradient: AppColors.headerGradient)),
        title: Text(widget.openReplyTab ? 'Answer Ticket' : 'Raise Ticket'),
      ),
      body: ListView.builder(
        padding: const EdgeInsets.all(12),
        itemCount: tickets.length,
        itemBuilder: (context, index) {
          final t = tickets[index];
          return Card(
            child: Padding(
              padding: const EdgeInsets.all(14),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Text(t.id, style: const TextStyle(fontWeight: FontWeight.w700, color: AppColors.primary)),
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
  final _fleet = MockFleetService.instance;

  @override
  void dispose() {
    _urlCtrl.dispose();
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
          SwitchListTile(
            title: const Text('Use Demo / Simulated GPS Mode'),
            subtitle: const Text('Turn off after starting the Node.js + MySQL + MQTT backend'),
            value: ApiConfig.useMockMode,
            onChanged: (val) => setState(() => ApiConfig.useMockMode = val),
          ),
          SwitchListTile(
            title: const Text('Overspeed & Geofence Alerts'),
            value: _fleet.pushAlertsEnabled,
            onChanged: (val) => setState(() => _fleet.pushAlertsEnabled = val),
          ),
          const SizedBox(height: 12),
          TextField(
            controller: _urlCtrl,
            decoration: const InputDecoration(labelText: 'Backend API Base URL'),
          ),
          const SizedBox(height: 12),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.primary,
              foregroundColor: Colors.white,
              minimumSize: const Size.fromHeight(46),
            ),
            onPressed: () {
              ApiConfig.baseUrl = _urlCtrl.text.trim();
              ApiConfig.socketUrl = ApiConfig.baseUrl.replaceAll('/api', '');
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text('Settings saved')),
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
