import 'dart:convert';

import 'package:http/http.dart' as http;

import '../core/config/api_config.dart';
import '../models/vehicle.dart';

/// REST client connected to the Node.js + Express + MySQL backend (`backend/`).
class ApiService {
  ApiService._();
  static final ApiService instance = ApiService._();

  String? _token;
  String currentUser = '';

  String? get token => _token;

  Map<String, String> get _headers => {
        'Content-Type': 'application/json',
        if (_token != null) 'Authorization': 'Bearer $_token',
      };

  void clearSession() {
    _token = null;
    currentUser = '';
  }

  Future<Map<String, dynamic>> _decodeOrThrow(http.Response res) async {
    Map<String, dynamic> data = {};
    if (res.body.isNotEmpty) {
      data = jsonDecode(res.body) as Map<String, dynamic>;
    }
    if (res.statusCode < 200 || res.statusCode >= 300) {
      throw Exception(data['message'] ?? 'Request failed (${res.statusCode})');
    }
    return data;
  }

  Future<Map<String, dynamic>> login(String username, String password) async {
    final res = await http.post(
      Uri.parse('${ApiConfig.baseUrl}/auth/login'),
      headers: _headers,
      body: jsonEncode({'username': username, 'password': password}),
    );
    final data = await _decodeOrThrow(res);
    _token = data['token'] as String?;
    final user = data['user'] as Map<String, dynamic>?;
    currentUser = '${user?['username'] ?? username}';
    return data;
  }

  Future<Map<String, dynamic>> register({
    required String username,
    required String password,
    required String fullName,
    String? phone,
  }) async {
    final res = await http.post(
      Uri.parse('${ApiConfig.baseUrl}/auth/register'),
      headers: _headers,
      body: jsonEncode({
        'username': username,
        'password': password,
        'full_name': fullName,
        if (phone != null && phone.isNotEmpty) 'phone': phone,
      }),
    );
    return _decodeOrThrow(res);
  }

  Future<List<Vehicle>> fetchVehicles() async {
    final res = await http.get(
      Uri.parse('${ApiConfig.baseUrl}/vehicles'),
      headers: _headers,
    );
    final body = await _decodeOrThrow(res);
    final list = body['vehicles'] as List<dynamic>? ?? [];
    return list
        .map((e) => Vehicle.fromJson(e as Map<String, dynamic>))
        .toList();
  }

  Future<Vehicle> createVehicle(Map<String, dynamic> payload) async {
    final res = await http.post(
      Uri.parse('${ApiConfig.baseUrl}/vehicles'),
      headers: _headers,
      body: jsonEncode(payload),
    );
    final body = await _decodeOrThrow(res);
    return Vehicle.fromJson(body['vehicle'] as Map<String, dynamic>);
  }

  Future<List<GpsPoint>> fetchHistory(String vehicleId) async {
    final res = await http.get(
      Uri.parse('${ApiConfig.baseUrl}/vehicles/$vehicleId/history'),
      headers: _headers,
    );
    final body = await _decodeOrThrow(res);
    final list = body['points'] as List<dynamic>? ?? [];
    return list
        .map((e) => GpsPoint.fromJson(e as Map<String, dynamic>))
        .toList();
  }

  Future<Vehicle?> sendCommand(String vehicleId, String command) async {
    final res = await http.post(
      Uri.parse('${ApiConfig.baseUrl}/vehicles/$vehicleId/command'),
      headers: _headers,
      body: jsonEncode({'command': command}),
    );
    final body = await _decodeOrThrow(res);
    if (body['vehicle'] is Map<String, dynamic>) {
      return Vehicle.fromJson(body['vehicle'] as Map<String, dynamic>);
    }
    return null;
  }

  Future<List<GeofenceZone>> fetchGeofences() async {
    final res = await http.get(
      Uri.parse('${ApiConfig.baseUrl}/geofences'),
      headers: _headers,
    );
    final body = await _decodeOrThrow(res);
    final list = body['geofences'] as List<dynamic>? ?? [];
    return list
        .map((e) => GeofenceZone.fromJson(e as Map<String, dynamic>))
        .toList();
  }

  Future<GeofenceZone> createGeofence({
    required String name,
    required double latitude,
    required double longitude,
    required double radiusMeters,
  }) async {
    final res = await http.post(
      Uri.parse('${ApiConfig.baseUrl}/geofences'),
      headers: _headers,
      body: jsonEncode({
        'name': name,
        'latitude': latitude,
        'longitude': longitude,
        'radius_meters': radiusMeters,
      }),
    );
    final body = await _decodeOrThrow(res);
    return GeofenceZone.fromJson(body['geofence'] as Map<String, dynamic>);
  }

  Future<GeofenceZone> toggleGeofence(String id, bool active) async {
    final res = await http.patch(
      Uri.parse('${ApiConfig.baseUrl}/geofences/$id'),
      headers: _headers,
      body: jsonEncode({'active': active}),
    );
    final body = await _decodeOrThrow(res);
    return GeofenceZone.fromJson(body['geofence'] as Map<String, dynamic>);
  }

  Future<void> deleteGeofence(String id) async {
    final res = await http.delete(
      Uri.parse('${ApiConfig.baseUrl}/geofences/$id'),
      headers: _headers,
    );
    await _decodeOrThrow(res);
  }

  Future<List<AlertItem>> fetchAlerts() async {
    final res = await http.get(
      Uri.parse('${ApiConfig.baseUrl}/alerts'),
      headers: _headers,
    );
    final body = await _decodeOrThrow(res);
    final list = body['alerts'] as List<dynamic>? ?? [];
    return list
        .map((e) => AlertItem.fromJson(e as Map<String, dynamic>))
        .toList();
  }

  Future<Map<String, double>> fetchFuelPrices() async {
    final res = await http.get(
      Uri.parse('${ApiConfig.baseUrl}/fuel-prices'),
      headers: _headers,
    );
    final body = await _decodeOrThrow(res);
    return {
      'diesel': (body['diesel_price'] as num?)?.toDouble() ?? 92.4,
      'petrol': (body['petrol_price'] as num?)?.toDouble() ?? 100.75,
    };
  }

  Future<void> updateFuelPrices(double dieselPrice, double petrolPrice) async {
    final res = await http.put(
      Uri.parse('${ApiConfig.baseUrl}/fuel-prices'),
      headers: _headers,
      body: jsonEncode({
        'diesel_price': dieselPrice,
        'petrol_price': petrolPrice,
      }),
    );
    await _decodeOrThrow(res);
  }

  Future<List<TicketItem>> fetchTickets() async {
    final res = await http.get(
      Uri.parse('${ApiConfig.baseUrl}/tickets'),
      headers: _headers,
    );
    final body = await _decodeOrThrow(res);
    final list = body['tickets'] as List<dynamic>? ?? [];
    return list
        .map((e) => TicketItem.fromJson(e as Map<String, dynamic>))
        .toList();
  }

  Future<TicketItem> createTicket({
    required String subject,
    required String message,
    String? vehiclePlate,
  }) async {
    final res = await http.post(
      Uri.parse('${ApiConfig.baseUrl}/tickets'),
      headers: _headers,
      body: jsonEncode({
        'subject': subject,
        'message': message,
        if (vehiclePlate != null && vehiclePlate.isNotEmpty)
          'vehicle_plate': vehiclePlate,
      }),
    );
    final body = await _decodeOrThrow(res);
    return TicketItem.fromJson(body['ticket'] as Map<String, dynamic>);
  }

  Future<TicketItem> replyTicket(String id, String reply) async {
    final res = await http.put(
      Uri.parse('${ApiConfig.baseUrl}/tickets/$id/reply'),
      headers: _headers,
      body: jsonEncode({'reply': reply}),
    );
    final body = await _decodeOrThrow(res);
    return TicketItem.fromJson(body['ticket'] as Map<String, dynamic>);
  }

  Future<List<Map<String, dynamic>>> fetchReportSummary() async {
    final res = await http.get(
      Uri.parse('${ApiConfig.baseUrl}/reports/summary'),
      headers: _headers,
    );
    final body = await _decodeOrThrow(res);
    final list = body['summary'] as List<dynamic>? ?? [];
    return list.map((e) => Map<String, dynamic>.from(e as Map)).toList();
  }
}
