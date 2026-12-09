import 'package:flutter_test/flutter_test.dart';
import 'package:hotel_manager/data/backend_config.dart';

void main() {
  group('BackendConfig.isLocalDevelopmentHost', () {
    test('allows existing local development hosts', () {
      for (final host in ['localhost', '127.0.0.1', '::1', '10.0.2.2']) {
        expect(BackendConfig.isLocalDevelopmentHost(host), isTrue);
      }
    });

    test('allows RFC 1918 private IPv4 ranges', () {
      for (final host in [
        '10.20.30.40',
        '172.16.0.1',
        '172.31.255.254',
        '192.168.1.4',
      ]) {
        expect(BackendConfig.isLocalDevelopmentHost(host), isTrue);
      }
    });

    test('rejects public and malformed IPv4 addresses', () {
      for (final host in [
        '8.8.8.8',
        '172.15.0.1',
        '172.32.0.1',
        '192.167.1.4',
        '192.168.1.256',
        '192.168.1',
        'example.com',
      ]) {
        expect(BackendConfig.isLocalDevelopmentHost(host), isFalse);
      }
    });
  });
}
