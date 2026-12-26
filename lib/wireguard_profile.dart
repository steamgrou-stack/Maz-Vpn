import 'dart:convert';

class WireGuardProfile {
  const WireGuardProfile({
    required this.config,
    required this.serverAddress,
  });

  static const int maxBytes = 64 * 1024;

  final String config;
  final String serverAddress;

  factory WireGuardProfile.parse(String config) {
    if (config.length > maxBytes || utf8.encode(config).length > maxBytes) {
      throw const FormatException('حجم ملف الإعداد أكبر من الحد المسموح.');
    }

    final normalizedConfig = config.replaceFirst('\uFEFF', '');
    final sections = <String, List<Map<String, String>>>{};
    Map<String, String>? currentSection;
    for (final rawLine in normalizedConfig.split('\n')) {
      final line = rawLine.trim();
      if (line.isEmpty || line.startsWith('#') || line.startsWith(';')) {
        continue;
      }
      if (line.startsWith('[') && line.endsWith(']')) {
        final sectionName =
            line.substring(1, line.length - 1).trim().toLowerCase();
        currentSection = <String, String>{};
        sections.putIfAbsent(sectionName, () => []).add(currentSection);
        continue;
      }
      final equalsIndex = line.indexOf('=');
      if (currentSection == null || equalsIndex <= 0) continue;

      final key = line.substring(0, equalsIndex).trim().toLowerCase();
      final value = line.substring(equalsIndex + 1).trim();
      currentSection[key] = value;
    }

    final interfaces = sections['interface'];
    final peers = sections['peer'];
    if (interfaces == null || interfaces.length != 1 || peers == null || peers.isEmpty) {
      throw const FormatException(
        'ملف WireGuard يجب أن يحتوي قسم [Interface] وقسم [Peer].',
      );
    }

    final interface = interfaces.single;
    if (_value(interface, 'privatekey') == null ||
        _value(interface, 'address') == null) {
      throw const FormatException(
        'قسم [Interface] لا يحتوي PrivateKey أو Address.',
      );
    }

    String? endpoint;
    for (final peer in peers) {
      if (_value(peer, 'publickey') == null ||
          _value(peer, 'allowedips') == null) {
        throw const FormatException(
          'أحد أقسام [Peer] لا يحتوي PublicKey أو AllowedIPs.',
        );
      }
      endpoint ??= _value(peer, 'endpoint');
    }
    if (endpoint == null || !_isEndpoint(endpoint)) {
      throw const FormatException(
        'عنوان Endpoint غير موجود أو غير صالح في قسم [Peer].',
      );
    }

    return WireGuardProfile(
      config: normalizedConfig.trim(),
      serverAddress: endpoint,
    );
  }

  static String? _value(Map<String, String> section, String key) {
    final value = section[key]?.trim();
    return value == null || value.isEmpty ? null : value;
  }

  static bool _isEndpoint(String value) {
    final match = RegExp(
      r'^(?:[^\s:\[\]]+|\[[0-9a-fA-F:.%]+\]):(\d{1,5})$',
    ).firstMatch(value);
    if (match == null) return false;
    final port = int.tryParse(match.group(1)!);
    return port != null && port > 0 && port <= 65535;
  }
}
