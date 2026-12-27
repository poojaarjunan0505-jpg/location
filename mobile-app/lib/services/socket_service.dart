import 'package:socket_io_client/socket_io_client.dart' as io;

import '../core/config/api_config.dart';

/// Real-time Socket.IO listener for live telemetry pushed from MQTT -> Node.js.
class SocketService {
  SocketService._();
  static final SocketService instance = SocketService._();

  io.Socket? _socket;

  void connect({
    String? token,
    required void Function(Map<String, dynamic> payload) onVehicleUpdate,
    void Function(Map<String, dynamic> alert)? onAlert,
  }) {
    if (ApiConfig.useMockMode) return;

    disconnect();
    _socket = io.io(
      ApiConfig.socketUrl,
      io.OptionBuilder()
          .setTransports(['websocket'])
          .enableAutoConnect()
          .setAuth({'token': token ?? ''})
          .build(),
    );

    _socket?.on('vehicle:update', (data) {
      if (data is Map) {
        onVehicleUpdate(Map<String, dynamic>.from(data));
      }
    });

    if (onAlert != null) {
      _socket?.on('vehicle:alert', (data) {
        if (data is Map) {
          onAlert(Map<String, dynamic>.from(data));
        }
      });
    }
  }

  void disconnect() {
    _socket?.dispose();
    _socket = null;
  }
}
