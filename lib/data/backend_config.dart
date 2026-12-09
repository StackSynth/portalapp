import 'dart:async';
import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;

const _backendUrl = String.fromEnvironment('BACKEND_URL');

class BackendConfig {
  const BackendConfig({
    required this.supabaseUrl,
    required this.supabasePublishableKey,
  });

  final String supabaseUrl;
  final String supabasePublishableKey;

  static Future<BackendConfig> fetch() async {
    final uri = _configUri(_backendUrl);
    final response = await http.get(uri).timeout(const Duration(seconds: 10));
    if (response.statusCode != 200) {
      throw Exception(
        'Backend configuration request failed with HTTP '
        '${response.statusCode} at $uri.',
      );
    }

    final Object? decoded = jsonDecode(response.body);
    if (decoded is! Map<String, dynamic>) {
      throw const FormatException('Backend returned invalid configuration.');
    }

    final supabaseUrl = decoded['supabaseUrl'];
    final publishableKey = decoded['supabasePublishableKey'];
    if (supabaseUrl is! String ||
        supabaseUrl.isEmpty ||
        publishableKey is! String ||
        publishableKey.isEmpty) {
      throw const FormatException(
        'Backend response is missing Supabase connection settings.',
      );
    }

    return BackendConfig(
      supabaseUrl: supabaseUrl,
      supabasePublishableKey: publishableKey,
    );
  }

  static Uri _configUri(String backendUrl) {
    final configuredUrl = backendUrl.trim();
    if (configuredUrl.isEmpty) {
      throw const FormatException(
        'BACKEND_URL is required. Set it with --dart-define=BACKEND_URL=... '
        'when starting or building the app.',
      );
    }

    final uri = Uri.tryParse(configuredUrl);
    if (uri == null ||
        !uri.hasAuthority ||
        uri.host.isEmpty ||
        uri.userInfo.isNotEmpty ||
        (uri.path.isNotEmpty && uri.path != '/') ||
        uri.hasQuery ||
        uri.hasFragment) {
      throw const FormatException(
        'BACKEND_URL must be an origin such as https://api.example.com.',
      );
    }

    final isHttps = uri.scheme == 'https';
    final isLocalDevelopmentHttp = kDebugMode &&
        uri.scheme == 'http' &&
        isLocalDevelopmentHost(uri.host);
    if (!isHttps && !isLocalDevelopmentHttp) {
      throw FormatException(
        kDebugMode
            ? 'BACKEND_URL must use HTTPS, or HTTP with a local development '
                'host (localhost, 127.0.0.1, ::1, 10.0.2.2, or a private '
                'LAN IPv4 address).'
            : 'BACKEND_URL must use HTTPS outside debug development builds.',
      );
    }

    return uri.replace(path: '/config');
  }

  @visibleForTesting
  static bool isLocalDevelopmentHost(String host) {
    final normalizedHost = host.toLowerCase();
    if (const {'localhost', '127.0.0.1', '::1', '10.0.2.2'}
        .contains(normalizedHost)) {
      return true;
    }

    final octets = normalizedHost.split('.');
    if (octets.length != 4 ||
        octets.any((octet) =>
            octet.isEmpty ||
            octet.length > 3 ||
            !RegExp(r'^\d+$').hasMatch(octet))) {
      return false;
    }

    final address = octets.map(int.parse).toList();
    if (address.any((octet) => octet > 255)) {
      return false;
    }

    return address[0] == 10 ||
        (address[0] == 172 && address[1] >= 16 && address[1] <= 31) ||
        (address[0] == 192 && address[1] == 168);
  }
}
