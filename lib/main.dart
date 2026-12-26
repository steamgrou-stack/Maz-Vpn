import 'package:flutter/material.dart';

void main() => runApp(const MazVpnApp());

class MazVpnApp extends StatelessWidget {
  const MazVpnApp({super.key});

  @override
  Widget build(BuildContext context) {
    return const MaterialApp(
      debugShowCheckedModeBanner: false,
      home: VpnPage(),
    );
  }
}

class VpnPage extends StatefulWidget {
  const VpnPage({super.key});

  @override
  State<VpnPage> createState() => _VpnPageState();
}

class _VpnPageState extends State<VpnPage> {
  bool _connected = false;

  void _toggle() {
    // مكان الاتصال الحقيقي بالنفق، غادي نزيدوه في المرحلة الجاية
    setState(() => _connected = !_connected);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Maz VPN')),
      body: Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              _connected ? Icons.lock : Icons.lock_open,
              size: 96,
              color: _connected ? Colors.green : Colors.grey,
            ),
            const SizedBox(height: 16),
            Text(
              _connected ? 'متصل' : 'غير متصل',
              style: const TextStyle(fontSize: 22),
            ),
            const SizedBox(height: 32),
            ElevatedButton(
              onPressed: _toggle,
              child: Text(_connected ? 'افصل' : 'اتصل'),
            ),
          ],
        ),
      ),
    );
  }
}
