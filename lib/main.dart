import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

void main() => runApp(const MyApp());

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      theme: ThemeData.dark(),
      home: const VpnScreen(),
    );
  }
}

class VpnScreen extends StatefulWidget {
  const VpnScreen({super.key});

  @override
  State<VpnScreen> createState() => _VpnScreenState();
}

class _VpnScreenState extends State<VpnScreen> {
  bool connected = false;
  bool connecting = false;

  static const platform = MethodChannel('mazvpn/wireguard');

  final String config = """[Interface]
PrivateKey = 4Ce1tkzsWr5oY675bGCPrYte8P/oPhTpUcq2qcq/Fko=
Address = 10.8.0.2/24
DNS = 1.1.1.1

[Peer]
PublicKey = 7NgX/HJYjrzQHBeCCiqm/w+yTOcw6cM+/jmJOhpuLkQ=
Endpoint = 51.48.89.148:51820
AllowedIPs = 0.0.0.0/0
PersistentKeepalive = 25
""";

  Future<void> toggle() async {
    if (connecting) return;
    setState(() => connecting = true);

    try {
      if (!connected) {
        await platform.invokeMethod('connect', {"config": config});
        if (!mounted) return;
        setState(() => connected = true);
      } else {
        await platform.invokeMethod('disconnect');
        if (!mounted) return;
        setState(() => connected = false);
      }
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Error: $e')),
      );
    } finally {
      if (mounted) setState(() => connecting = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: connected
                ? const [Color(0xFF0F2027), Color(0xFF2C5364)]
                : const [Color(0xFF0B0B0F), Color(0xFF1A1A2E)],
          ),
        ),
        child: SafeArea(
          child: Padding(
            padding: const EdgeInsets.all(20),
            child: Column(
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Row(children: [
                      Container(
                        padding: const EdgeInsets.all(8),
                        decoration: BoxDecoration(
                          color: Colors.blueAccent,
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: const Icon(Icons.shield, color: Colors.white),
                      ),
                      const SizedBox(width: 10),
                      const Text("MAZ VPN",
                          style: TextStyle(
                              fontSize: 22, fontWeight: FontWeight.w900)),
                    ]),
                    Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 12, vertical: 6),
                      decoration: BoxDecoration(
                        color: Colors.amber.withValues(alpha: 0.15),
                        borderRadius: BorderRadius.circular(20),
                        border: Border.all(color: Colors.amber),
                      ),
                      child: const Row(children: [
                        Icon(Icons.star, color: Colors.amber, size: 14),
                        SizedBox(width: 4),
                        Text("PRO",
                            style: TextStyle(
                                color: Colors.amber,
                                fontWeight: FontWeight.bold,
                                fontSize: 12)),
                      ]),
                    ),
                  ],
                ),
                const SizedBox(height: 30),
                Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: Colors.white.withValues(alpha: 0.08),
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Row(children: [
                    const Text("🇪🇸", style: TextStyle(fontSize: 32)),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text("Spain - Madrid",
                              style: TextStyle(
                                  fontSize: 17, fontWeight: FontWeight.bold)),
                          Text(
                            connected
                                ? "Connected • 12ms • Fast"
                                : "Fastest Server • 12ms",
                            style: TextStyle(
                                color: Colors.grey[400], fontSize: 13),
                          ),
                        ],
                      ),
                    ),
                    const Icon(Icons.check_circle, color: Colors.green),
                  ]),
                ),
                const Spacer(),
                GestureDetector(
                  onTap: toggle,
                  child: Container(
                    width: 170,
                    height: 170,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      gradient: LinearGradient(
                        colors: connected
                            ? const [Colors.redAccent, Colors.red]
                            : const [Color(0xFF00C6FF), Color(0xFF0072FF)],
                      ),
                      boxShadow: [
                        BoxShadow(
                          color: (connected ? Colors.red : Colors.blue)
                              .withValues(alpha: 0.5),
                          blurRadius: 30,
                        )
                      ],
                    ),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        const Icon(Icons.power_settings_new,
                            color: Colors.white, size: 42),
                        const SizedBox(height: 6),
                        Text(
                          connecting
                              ? "CONNECTING..."
                              : (connected
                                  ? "TAP TO STOP"
                                  : "TAP TO CONNECT"),
                          style: const TextStyle(
                              color: Colors.white,
                              fontWeight: FontWeight.bold,
                              fontSize: 13),
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 18),
                Text(
                  connected ? "You are protected 🛡️" : "You are not protected",
                  style: const TextStyle(
                      fontSize: 18, fontWeight: FontWeight.bold),
                ),
                Text(
                  connected
                      ? "IP: 51.48.89.148 • Madrid"
                      : "IP: Your Real IP • Algeria",
                  style: TextStyle(color: Colors.grey[400]),
                ),
                const Spacer(),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
