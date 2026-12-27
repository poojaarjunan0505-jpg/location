import 'package:material_ui/material_ui.dart';
import 'package:url_launcher/url_launcher.dart';

/// Opens live vehicle coordinates directly in the Google Maps app (or browser)
/// with zero API key or billing account required.
class ExternalMapLauncher {
  ExternalMapLauncher._();

  static Future<void> _launch(BuildContext context, Uri uri) async {
    final launched = await launchUrl(uri, mode: LaunchMode.externalApplication);
    if (!launched && context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Could not open Google Maps.')),
      );
    }
  }

  static Future<void> openInGoogleMaps(
    BuildContext context,
    double lat,
    double lng,
  ) {
    final uri = Uri.parse(
      'https://www.google.com/maps/search/?api=1&query=$lat,$lng',
    );
    return _launch(context, uri);
  }

  static Future<void> openDirections(
    BuildContext context,
    double lat,
    double lng,
  ) {
    final uri = Uri.parse(
      'https://www.google.com/maps/dir/?api=1&destination=$lat,$lng&travelmode=driving',
    );
    return _launch(context, uri);
  }

  static Future<void> openStreetView(
    BuildContext context,
    double lat,
    double lng,
  ) {
    final uri = Uri.parse(
      'https://www.google.com/maps/@?api=1&map_action=pano&viewpoint=$lat,$lng',
    );
    return _launch(context, uri);
  }
}
