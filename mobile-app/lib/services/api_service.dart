import 'dart:convert';

import 'package:http/http.dart' as http;

import '../core/config/api_config.dart';
import '../models/vehicle.dart';

/// REST client targeting the Node.js + Express + MySQL backend (`backend/`).
class ApiService {
  ApiService._();
  static final ApiService instance = ApiService._();

  String? _token;

  String? get token => _token;

  Map<String, String> get _headers => {
        'Content-Type': 'application/json',
        if (_token != null) 'Authorization': 'Bearer $_token',
      };

  Future<Map<String, dynamic>> login(String username, String password) async {
    final res = await http.post(
      Uri.parse('${ApiConfig.baseUrl}/auth/login'),
      headers: _headers,
      body: jsonEncode({'username': username, 'password': password}),
    );
    final data = jsonDecode(res.body) as Map<String, dynamic>;
    if (res.statusCode >= 200 && res.statusCode < 300) {
      _token = data['token'] as String?;
      return data;
    }
    throw Exception(data['message'] ?? 'Login failed (${res.statusCode})');
  }

  Future<List<Vehicle>> fetchVehicles() async {
    final res = await http.get(
      Uri.parse('${ApiConfig.baseUrl}/vehicles'),
      headers: _headers,
    );
    if (res.statusCode != 200) {
      throw Exception('Failed to load vehicles (${res.statusCode})');
    }
    final body = jsonDecode(res.body) as Map<String, dynamic>;
    final list = (body['vehicles'] as List<dynamic>? ?? []);
    return list
        .map((e) => Vehicle.fromJson(e as Map<String, dynamic>))
        .toList();
  }

  Future<List<GpsPoint>> fetchHistory(String vehicleId) async {
    final res = await http.get(
      Uri.parse('${ApiConfig.baseUrl}/vehicles/$vehicleId/history'),
      headers: _headers,
    );
    if (res.statusCode != 200) {
      throw Exception('Failed to load history (${res.statusCode})');
    }
    final body = jsonDecode(res.body) as Map<String, dynamic>;
    final list = (body['points'] as List<dynamic>? ?? []);
    return list
        .map((e) => GpsPoint.fromJson(e as Map<String, dynamic>))
        .toList();
  }

  Future<void> sendCommand(String vehicleId, String command) async {
    final res = await http.post(
      Uri.parse('${ApiConfig.baseUrl}/vehicles/$vehicleId/command'),
      headers: _headers,
      body: jsonEncode({'command': command}),
    );
    if (res.statusCode < 200 || res.statusCode >= 300) {
      throw Exception('Command failed (${res.statusCode})');
    }
  }
}
