import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

/// Build-time Supabase environment configuration supplied via `--dart-define`.
///
/// Required compile-time variables:
/// - `SUPABASE_URL`: e.g. `https://<project-ref>.supabase.co`
/// - `SUPABASE_ANON_KEY` (or `SUPABASE_PUBLISHABLE_KEY`): public anon/publishable key only
///
/// SECURITY: Never embed or pass `service_role` or `sb_secret_` keys here.
class SupabaseConfig {
  const SupabaseConfig({required this.url, required this.anonKey});

  final String url;
  final String anonKey;

  static const String _envUrl = String.fromEnvironment('SUPABASE_URL');
  static const String _envAnonKey = String.fromEnvironment('SUPABASE_ANON_KEY');
  static const String _envPublishableKey = String.fromEnvironment(
    'SUPABASE_PUBLISHABLE_KEY',
  );

  /// Reads compile-time `--dart-define` values without storing credentials in source.
  factory SupabaseConfig.fromEnvironment() {
    final key = _envAnonKey.trim().isNotEmpty
        ? _envAnonKey.trim()
        : _envPublishableKey.trim();
    return SupabaseConfig(url: _envUrl.trim(), anonKey: key);
  }

  /// Validates that [url] and [anonKey] are present, well-formed, and not a secret key.
  String? validate() {
    final trimmedUrl = url.trim();
    final trimmedKey = anonKey.trim();

    if (trimmedUrl.isEmpty || trimmedKey.isEmpty) {
      return 'Supabase is not configured. Supply SUPABASE_URL and '
          'SUPABASE_ANON_KEY (or SUPABASE_PUBLISHABLE_KEY) via --dart-define.';
    }

    final uri = Uri.tryParse(trimmedUrl);
    final isHttp =
        uri != null && (uri.scheme == 'https' || uri.scheme == 'http');
    if (!isHttp || uri.host.isEmpty) {
      return 'Invalid SUPABASE_URL configuration. Expected an https:// URL.';
    }

    if (_looksLikeSecretOrServiceRoleKey(trimmedKey)) {
      return 'Invalid Supabase key configuration. A secret or service_role '
          'key must never be bundled in the Flutter client.';
    }

    return null;
  }

  bool get isValid => validate() == null;

  static bool _looksLikeSecretOrServiceRoleKey(String key) {
    if (key.startsWith('sb_secret_')) return true;

    final parts = key.split('.');
    if (parts.length == 3) {
      try {
        final normalized = base64Url.normalize(parts[1]);
        final payloadJson = utf8.decode(base64Url.decode(normalized));
        final decoded = jsonDecode(payloadJson);
        if (decoded is Map<String, dynamic> &&
            decoded['role']?.toString().toLowerCase() == 'service_role') {
          return true;
        }
      } catch (_) {
        // Non-JWT publishable keys (e.g. sb_publishable_...) or opaque strings
        // are allowed to pass through here.
      }
    }
    return false;
  }
}

/// Ensures [Supabase.initialize] executes at most once across app startup/hot restart.
class SupabaseBootstrap {
  SupabaseBootstrap._();

  static bool _attempted = false;
  static bool _isInitialized = false;
  static String? _configurationError;

  static bool get isInitialized => _isInitialized;
  static String? get configurationError => _configurationError;

  static Future<bool> ensureInitialized({
    SupabaseConfig? configOverride,
    Future<void> Function(String url, String anonKey)? initializeFn,
  }) async {
    if (_isInitialized) return true;
    if (_attempted && configOverride == null && _configurationError != null) {
      return false;
    }

    _attempted = true;
    final config = configOverride ?? SupabaseConfig.fromEnvironment();
    final validationError = config.validate();
    if (validationError != null) {
      _configurationError = validationError;
      _isInitialized = false;
      return false;
    }

    try {
      if (initializeFn != null) {
        await initializeFn(config.url.trim(), config.anonKey.trim());
      } else {
        await Supabase.initialize(
          url: config.url.trim(),
          publishableKey: config.anonKey.trim(),
        );
      }
      _configurationError = null;
      _isInitialized = true;
      return true;
    } on AssertionError {
      // Supabase.instance throws AssertionError if already initialized elsewhere;
      // treat an existing initialized singleton as ready without double-init.
      _configurationError = null;
      _isInitialized = true;
      return true;
    } catch (error) {
      final msg = error.toString();
      if (msg.contains('already been initialized')) {
        _configurationError = null;
        _isInitialized = true;
        return true;
      }
      _configurationError = 'Unable to initialize Supabase client. Please verify your configuration.';
      _isInitialized = false;
      return false;
    }
  }

  /// Test helper to reset singleton initialization tracking between unit tests.
  @visibleForTesting
  static void resetForTesting({
    bool isInitialized = false,
    String? configurationError,
  }) {
    _attempted = false;
    _isInitialized = isInitialized;
    _configurationError = configurationError;
  }
}
