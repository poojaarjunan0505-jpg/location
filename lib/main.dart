import 'package:material_ui/material_ui.dart';

import 'core/config/api_config.dart';
import 'core/theme/app_theme.dart';
import 'screens/login_screen.dart';

void main() {
  runApp(const GpsTrackApp());
}

class GpsTrackApp extends StatelessWidget {
  const GpsTrackApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: ApiConfig.appName,
      debugShowCheckedModeBanner: false,
      theme: AppTheme.light(),
      home: const LoginScreen(),
    );
  }
}
