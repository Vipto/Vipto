import 'package:url_launcher/url_launcher.dart';

class MapsService {
  MapsService._();

  static Future<void> openMaps({
    required String lat,
    required String lng,
    String? label,
  }) async {
    final encodedLabel = Uri.encodeComponent(label ?? 'Store');
    final googleUrl = Uri.parse(
      'https://www.google.com/maps/search/?api=1&query=$lat,$lng',
    );
    final googleMapsApp = Uri.parse(
      'comgooglemaps://?q=$lat,$lng&zoom=15',
    );
    final appleMaps = Uri.parse(
      'https://maps.apple.com/?q=$encodedLabel&ll=$lat,$lng',
    );

    if (await canLaunchUrl(googleMapsApp)) {
      await launchUrl(googleMapsApp);
    } else if (await canLaunchUrl(googleUrl)) {
      await launchUrl(googleUrl, mode: LaunchMode.externalApplication);
    } else if (await canLaunchUrl(appleMaps)) {
      await launchUrl(appleMaps, mode: LaunchMode.externalApplication);
    }
  }
}
