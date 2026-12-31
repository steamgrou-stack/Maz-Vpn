import 'package:flutter_test/flutter_test.dart';
import 'package:maz_vpn/wireguard_profile.dart';

void main() {
  group('WireGuardProfile.parse', () {
    const config = '''
[Interface]
PrivateKey = client-private-key
Address = 10.10.0.2/32

[Peer]
PublicKey = server-public-key
AllowedIPs = 0.0.0.0/0, ::/0
Endpoint = vpn.example.com:51820
''';

    test('extracts the endpoint while retaining the original profile', () {
      final profile = WireGuardProfile.parse(config);

      expect(profile.serverAddress, 'vpn.example.com:51820');
      expect(profile.config, contains('PrivateKey = client-private-key'));
    });

    test('accepts a bracketed IPv6 endpoint', () {
      final profile = WireGuardProfile.parse(config.replaceFirst(
        'vpn.example.com:51820',
        '[2001:db8::1]:51820',
      ));

      expect(profile.serverAddress, '[2001:db8::1]:51820');
    });

    test('removes a UTF-8 byte-order mark before passing the config on', () {
      final profile = WireGuardProfile.parse('\uFEFF$config');

      expect(profile.config, startsWith('[Interface]'));
    });

    test('rejects a profile without a valid endpoint', () {
      expect(
        () => WireGuardProfile.parse(config.replaceFirst(
          'vpn.example.com:51820',
          'vpn.example.com:0',
        )),
        throwsFormatException,
      );
    });

    test('rejects missing required peer settings', () {
      expect(
        () => WireGuardProfile.parse(config.replaceFirst(
          'AllowedIPs = 0.0.0.0/0, ::/0',
          '',
        )),
        throwsFormatException,
      );
    });

    test('rejects profiles larger than the configured size limit', () {
      expect(
        () => WireGuardProfile.parse(
          List.filled(WireGuardProfile.maxBytes + 1, 'x').join(),
        ),
        throwsFormatException,
      );
    });
  });
}
