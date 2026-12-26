import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:wireguard_flutter/wireguard_flutter.dart';

import 'wireguard_profile.dart';

void main() => runApp(const MazVpnApp());

class MazVpnApp extends StatelessWidget {
  const MazVpnApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: const Color(0xFF176B58)),
        useMaterial3: true,
      ),
      home: const VpnPage(),
    );
  }
}

class VpnPage extends StatefulWidget {
  const VpnPage({super.key});

  @override
  State<VpnPage> createState() => _VpnPageState();
}

class _VpnPageState extends State<VpnPage> {
  final _wireGuard = WireGuardFlutter.instance;
  StreamSubscription<VpnStage>? _stageSubscription;
  WireGuardProfile? _profile;
  String? _profileName;
  String? _error;
  VpnStage _stage = VpnStage.disconnected;
  bool _busy = false;

  @override
  void initState() {
    super.initState();
    _stageSubscription = _wireGuard.vpnStageSnapshot.listen((stage) {
      if (mounted) {
        setState(() => _stage = stage);
      }
    });
  }

  @override
  void dispose() {
    _stageSubscription?.cancel();
    super.dispose();
  }

  bool get _connected => _stage == VpnStage.connected;

  bool get _transitioning =>
      _busy ||
      _stage == VpnStage.connecting ||
      _stage == VpnStage.disconnecting ||
      _stage == VpnStage.preparing ||
      _stage == VpnStage.authenticating;

  Future<void> _importProfile() async {
    setState(() => _error = null);

    try {
      final result = await FilePicker.platform.pickFiles(
        type: FileType.any,
        allowMultiple: false,
        withData: true,
      );
      if (result == null || result.files.isEmpty) return;

      final file = result.files.single;
      if (!file.name.toLowerCase().endsWith('.conf')) {
        throw const FormatException('اختر ملف إعداد WireGuard بامتداد .conf.');
      }
      if (file.size > WireGuardProfile.maxBytes) {
        throw const FormatException('حجم ملف الإعداد أكبر من الحد المسموح.');
      }
      final bytes = file.bytes ??
          (file.path == null ? null : await File(file.path!).readAsBytes());
      if (bytes == null) {
        throw const FormatException('لم أتمكن من قراءة الملف المحدد.');
      }
      if (bytes.length > WireGuardProfile.maxBytes) {
        throw const FormatException('حجم ملف الإعداد أكبر من الحد المسموح.');
      }

      final text = utf8.decode(bytes);
      final profile = WireGuardProfile.parse(text);
      if (!mounted) return;
      setState(() {
        _profile = profile;
        _profileName = file.name;
        _error = null;
      });
    } on PlatformException catch (error) {
      _showError(error.message ?? 'تعذر فتح مستعرض الملفات.');
    } on FileSystemException {
      _showError('تعذر قراءة الملف المحدد.');
    } on FormatException catch (error) {
      _showError(error.message.toString());
    } on Exception catch (error) {
      _showError('تعذر استيراد الإعداد: $error');
    }
  }

  Future<void> _toggleVpn() async {
    if (_transitioning) return;
    setState(() {
      _busy = true;
      _error = null;
    });

    try {
      if (_connected) {
        await _wireGuard.stopVpn();
      } else {
        final profile = _profile;
        if (profile == null) {
          _showError('استورد ملف WireGuard أولًا.');
          return;
        }
        await _wireGuard.initialize(interfaceName: 'maz-vpn');
        await _wireGuard.startVpn(
          serverAddress: profile.serverAddress,
          wgQuickConfig: profile.config,
          providerBundleIdentifier: 'com.steamgroustack.mazvpn',
        );
      }
    } on PlatformException catch (error) {
      _showError(error.message ?? 'تعذر تشغيل نفق WireGuard.');
    } on UnsupportedError catch (error) {
      _showError('هذه المنصة غير مدعومة: $error');
    } on Exception catch (error) {
      _showError('تعذر تغيير حالة اتصال VPN: $error');
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  void _showError(String message) {
    if (mounted) setState(() => _error = message);
  }

  String get _statusText => switch (_stage) {
        VpnStage.connected => 'متصل بخادم إسبانيا',
        VpnStage.connecting ||
        VpnStage.preparing ||
        VpnStage.authenticating =>
          'جارٍ الاتصال...',
        VpnStage.disconnecting => 'جارٍ قطع الاتصال...',
        VpnStage.denied => 'تم رفض إذن VPN',
        VpnStage.reconnect => 'إعادة الاتصال...',
        _ => 'غير متصل',
      };

  @override
  Widget build(BuildContext context) {
    final isConnected = _connected;
    final canImport = !_transitioning && !isConnected;

    return Directionality(
      textDirection: TextDirection.rtl,
      child: Scaffold(
        appBar: AppBar(
          title: const Text('Maz VPN'),
          centerTitle: true,
        ),
        body: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 420),
            child: Padding(
              padding: const EdgeInsets.all(24),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(
                    isConnected ? Icons.lock_rounded : Icons.lock_open_rounded,
                    size: 96,
                    color: isConnected
                        ? Theme.of(context).colorScheme.primary
                        : Colors.grey,
                  ),
                  const SizedBox(height: 16),
                  Text(
                    _statusText,
                    style: Theme.of(context).textTheme.titleLarge,
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: 28),
                  OutlinedButton.icon(
                    onPressed: canImport ? _importProfile : null,
                    icon: const Icon(Icons.file_open_outlined),
                    label: Text(_profileName ?? 'استيراد ملف WireGuard (.conf)'),
                  ),
                  const SizedBox(height: 12),
                  SizedBox(
                    width: double.infinity,
                    child: FilledButton(
                      onPressed: _transitioning ? null : _toggleVpn,
                      child: Padding(
                        padding: const EdgeInsets.symmetric(vertical: 12),
                        child: Text(
                          _transitioning
                              ? 'يرجى الانتظار'
                              : isConnected
                                  ? 'قطع الاتصال'
                                  : 'اتصل',
                        ),
                      ),
                    ),
                  ),
                  if (_error != null) ...[
                    const SizedBox(height: 16),
                    Text(
                      _error!,
                      style: TextStyle(
                        color: Theme.of(context).colorScheme.error,
                      ),
                      textAlign: TextAlign.center,
                    ),
                  ],
                  const SizedBox(height: 20),
                  Text(
                    'لا يحفظ التطبيق الإعداد. في ويندوز يُحذف الملف المؤقت بعد بدء النفق.',
                    style: Theme.of(context).textTheme.bodySmall,
                    textAlign: TextAlign.center,
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
