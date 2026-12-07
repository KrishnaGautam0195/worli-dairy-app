import 'package:flutter/foundation.dart';
import 'package:url_launcher/url_launcher.dart';

typedef MapUriCanLaunch = Future<bool> Function(Uri uri);
typedef MapUriLauncher = Future<bool> Function(Uri uri, LaunchMode mode);

/// Outcome returned when attempting to open an external map application.
class RiderMapLaunchResult {
  const RiderMapLaunchResult({
    required this.launched,
    this.launchedUri,
    this.errorMessage,
  });

  final bool launched;
  final Uri? launchedUri;
  final String? errorMessage;
}

/// Launches external map navigation preferring Google Maps with default map fallback.
class RiderMapLauncherService {
  RiderMapLauncherService({
    MapUriCanLaunch? canLaunch,
    MapUriLauncher? launch,
    this.platformOverride,
  }) : _canLaunch = canLaunch ?? canLaunchUrl,
       _launch = launch ?? ((uri, mode) => launchUrl(uri, mode: mode));

  final MapUriCanLaunch _canLaunch;
  final MapUriLauncher _launch;
  final TargetPlatform? platformOverride;

  TargetPlatform get _platform => platformOverride ?? defaultTargetPlatform;

  /// Builds ordered candidate navigation URIs for the stop destination.
  List<Uri> buildNavigationUris({
    required String address,
    double? latitude,
    double? longitude,
  }) {
    final trimmedAddress = address.trim();
    final hasCoordinates = latitude != null && longitude != null;
    if (!hasCoordinates && trimmedAddress.isEmpty) {
      return const [];
    }

    final coordinateDest = hasCoordinates
        ? '${latitude.toStringAsFixed(6)},${longitude.toStringAsFixed(6)}'
        : null;
    final destination = coordinateDest ?? trimmedAddress;
    final encodedDestination = Uri.encodeComponent(destination);
    final encodedAddress = Uri.encodeComponent(
      trimmedAddress.isNotEmpty ? trimmedAddress : destination,
    );

    final uris = <Uri>[];

    // 1. Prefer Google Maps native navigation/directions mode when installed.
    if (_platform == TargetPlatform.android) {
      uris.add(Uri.parse('google.navigation:q=$encodedDestination&mode=d'));
    } else if (_platform == TargetPlatform.iOS) {
      uris.add(
        Uri.parse(
          'comgooglemaps://?daddr=$encodedDestination&directionsmode=driving',
        ),
      );
    }

    // 2. Google Maps universal directions URL (opens Google Maps app or browser).
    uris.add(
      Uri.https('www.google.com', '/maps/dir/', {
        'api': '1',
        'destination': destination,
        'travelmode': 'driving',
      }),
    );

    // 3. Device-default map application fallback.
    if (_platform == TargetPlatform.iOS) {
      uris.add(
        Uri.https('maps.apple.com', '/', {
          'daddr': destination,
          'dirflg': 'd',
        }),
      );
    } else if (hasCoordinates) {
      uris.add(
        Uri.parse(
          'geo:$coordinateDest?q=$coordinateDest($encodedAddress)',
        ),
      );
    } else {
      uris.add(Uri.parse('geo:0,0?q=$encodedAddress'));
    }

    return uris;
  }

  /// Attempts to launch Google Maps directions first, then device-default map apps.
  Future<RiderMapLaunchResult> openDirections({
    required String address,
    double? latitude,
    double? longitude,
  }) async {
    final candidates = buildNavigationUris(
      address: address,
      latitude: latitude,
      longitude: longitude,
    );

    if (candidates.isEmpty) {
      return const RiderMapLaunchResult(
        launched: false,
        errorMessage:
            'No delivery address or coordinates are available for this stop.',
      );
    }

    // Pass 1: honor handlers positively reported by canLaunchUrl.
    for (final uri in candidates) {
      try {
        if (await _canLaunch(uri) &&
            await _launch(uri, LaunchMode.externalApplication)) {
          return RiderMapLaunchResult(launched: true, launchedUri: uri);
        }
      } catch (_) {
        // Continue trying fallback map schemes.
      }
    }

    // Pass 2: Android 11+ / emulator package visibility may cause canLaunchUrl
    // to return false even when launchUrl opens Google Maps or the browser.
    for (final uri in candidates) {
      try {
        if (await _launch(uri, LaunchMode.externalApplication)) {
          return RiderMapLaunchResult(launched: true, launchedUri: uri);
        }
      } catch (_) {
        // Continue trying remaining schemes.
      }
    }

    // Pass 3: platformDefault fallback for HTTPS Google Maps directions if external
    // browser resolution failed cleanly.
    final httpsCandidate = candidates.where((u) => u.scheme == 'https');
    for (final uri in httpsCandidate) {
      try {
        if (await _launch(uri, LaunchMode.platformDefault)) {
          return RiderMapLaunchResult(launched: true, launchedUri: uri);
        }
      } catch (_) {
        // Surface user-friendly fallback error below.
      }
    }

    return const RiderMapLaunchResult(
      launched: false,
      errorMessage:
          'Unable to open a map application on this device. You can copy the '
          'delivery address below and paste it into your preferred maps app.',
    );
  }
}
