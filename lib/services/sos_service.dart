import 'package:geolocator/geolocator.dart';
import 'package:url_launcher/url_launcher.dart';
import 'location_service.dart';

class SOSService {
  static final SOSService _instance = SOSService._internal();
  factory SOSService() => _instance;
  SOSService._internal();

  final LocationService _locationService = LocationService();

  /// Gets current GPS location
  Future<Position?> getCurrentLocation() async {
    return await _locationService.getCurrentLocation();
  }

  /// Generates emergency message with Google Maps link
  String generateEmergencyMessage(Position position) {
    final mapsUrl = _locationService.getMapsUrl(position);
    final coordinates = _locationService.formatLocation(position);

    return '''🚨 SOS! I need emergency help!

📍 My current location:
$mapsUrl

Coordinates: $coordinates

Please help me immediately!''';
  }

  /// Opens SMS app with pre-filled emergency message (does not auto-send)
  Future<bool> openSMS(String message) async {
    try {
      // Encode the message for URL
      final encodedMessage = Uri.encodeComponent(message);

      // Create SMS URL without phone number (opens SMS app with message pre-filled)
      final smsUrl = Uri.parse('sms:?body=$encodedMessage');

      if (await canLaunchUrl(smsUrl)) {
        await launchUrl(
          smsUrl,
          mode: LaunchMode.externalApplication,
        );
        return true;
      }
      return false;
    } catch (e) {
      print('Error opening SMS: $e');
      return false;
    }
  }

  /// Opens WhatsApp with pre-filled emergency message (does not auto-send)
  Future<bool> openWhatsApp(String message) async {
    try {
      // Encode the message for URL
      final encodedMessage = Uri.encodeComponent(message);

      // Try WhatsApp URL scheme
      final whatsappUrl = Uri.parse('https://wa.me/?text=$encodedMessage');

      if (await canLaunchUrl(whatsappUrl)) {
        await launchUrl(
          whatsappUrl,
          mode: LaunchMode.externalApplication,
        );
        return true;
      }

      // Fallback: Try alternative WhatsApp URL
      final whatsappUrlAlt = Uri.parse('whatsapp://send?text=$encodedMessage');
      if (await canLaunchUrl(whatsappUrlAlt)) {
        await launchUrl(
          whatsappUrlAlt,
          mode: LaunchMode.externalApplication,
        );
        return true;
      }

      return false;
    } catch (e) {
      print('Error opening WhatsApp: $e');
      return false;
    }
  }

  /// Main SOS function: Gets location, generates message, and shows options
  Future<SOSResult> triggerSOS() async {
    try {
      // Get current location
      final position = await getCurrentLocation();

      if (position == null) {
        return SOSResult(
          success: false,
          error:
              'Unable to get location. Please check GPS and location permissions.',
        );
      }

      // Generate emergency message
      final message = generateEmergencyMessage(position);

      return SOSResult(
        success: true,
        message: message,
        position: position,
      );
    } catch (e) {
      return SOSResult(
        success: false,
        error: 'Error: ${e.toString()}',
      );
    }
  }
}

/// Result class for SOS operation
class SOSResult {
  final bool success;
  final String? message;
  final Position? position;
  final String? error;

  SOSResult({
    required this.success,
    this.message,
    this.position,
    this.error,
  });
}
