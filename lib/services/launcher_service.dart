import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';
import 'package:url_launcher/url_launcher.dart';
import '../core/constants.dart';

/// Cross-platform launcher for phone, WhatsApp, maps, and clipboard copy.
class LauncherService {
  LauncherService._();

  static Future<void> call(BuildContext context, [String? rawPhone]) async {
    final uri = Uri(scheme: 'tel', path: rawPhone ?? HotelConstants.primaryPhoneRaw);
    await _launchSafe(context, uri, 'Could not open dialer');
  }

  static Future<void> openMaps(BuildContext context) async {
    final uri = Uri.parse(HotelConstants.googleMapsUrl);
    await _launchSafe(context, uri, 'Could not open Google Maps');
  }

  static Future<void> openWhatsApp(BuildContext context, String message) async {
    final encoded = Uri.encodeComponent(message);
    final uri = Uri.parse(
      'https://wa.me/${HotelConstants.whatsappNumber}?text=$encoded',
    );
    await _launchSafe(context, uri, 'Could not open WhatsApp');
  }

  static Future<void> copyText(
    BuildContext context,
    String text,
    String label,
  ) async {
    await Clipboard.setData(ClipboardData(text: text));
    if (context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('$label copied'),
          behavior: SnackBarBehavior.floating,
          duration: const Duration(seconds: 2),
        ),
      );
    }
  }

  static Future<void> _launchSafe(
    BuildContext context,
    Uri uri,
    String fallbackMsg,
  ) async {
    try {
      final launched = await launchUrl(
        uri,
        mode: LaunchMode.externalApplication,
      );
      if (!launched && context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(fallbackMsg), behavior: SnackBarBehavior.floating),
        );
      }
    } catch (_) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(fallbackMsg), behavior: SnackBarBehavior.floating),
        );
      }
    }
  }
}
