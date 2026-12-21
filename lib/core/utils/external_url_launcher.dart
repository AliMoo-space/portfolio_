import 'package:flutter/foundation.dart';
import 'package:url_launcher/url_launcher.dart';

/// Test hook allowing widget tests to assert outbound store/repo URL launches.
@visibleForTesting
Future<bool> Function(String url)? debugExternalUrlLauncherOverride;

/// Opens an external URL (Apple App Store, Google Play Store, GitHub, etc.)
/// reliably across Web (new browser tab) and native mobile/desktop (external app).
Future<bool> openExternalUrl(String rawUrl) async {
  final trimmed = rawUrl.trim();
  if (trimmed.isEmpty) return false;

  final override = debugExternalUrlLauncherOverride;
  if (override != null) {
    return override(trimmed);
  }

  final uri = Uri.tryParse(trimmed);
  if (uri == null) return false;

  try {
    if (kIsWeb) {
      final launched = await launchUrl(
        uri,
        webOnlyWindowName: '_blank',
      );
      if (launched) return true;
      return await launchUrl(uri, mode: LaunchMode.platformDefault);
    }

    final launchedExternal = await launchUrl(
      uri,
      mode: LaunchMode.externalApplication,
    );
    if (launchedExternal) return true;

    return await launchUrl(uri, mode: LaunchMode.platformDefault);
  } catch (e) {
    debugPrint('Could not launch $trimmed: $e');
    return false;
  }
}
