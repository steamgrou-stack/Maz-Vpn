import 'package:flutter/material.dart';
import 'package:wireguard_flutter/wireguard_flutter.dart';
void main() => runApp(MyApp());
class MyApp extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return MaterialApp(debugShowCheckedModeBanner: false, theme: ThemeData.dark(), home: VpnScreen());
  }
}
class VpnScreen extends StatefulWidget {
  @override
  _VpnScreenState createState() => _VpnScreenState();
}
class _VpnScreenState extends State<VpnScreen> with SingleTickerProviderStateMixin {
  bool connected = false;
  bool connecting = false;
  final wg = WireGuardFlutter.instance;
  late AnimationController _anim;
  @override
  void initState() { super.initState(); _anim = AnimationController(vsync: this, duration: Duration(seconds: 2))..repeat(); }
  String config = """[Interface]
PrivateKey = 4Ce1tkzsWr5oY675bGCPrYte8P/oPhTpUcq2qcq/Fko=
Address = 10.8.0.2/24
DNS = 1.1.1.1
[Peer]
PublicKey = 7NgX/HJYjrzQHBeCCiqm/w+yTOcw6cM+/jmJOhpuLkQ=
Endpoint = 51.48.89.148:51820
AllowedIPs = 0.0.0.0/0
PersistentKeepalive = 25""";
  Future<void> toggle() async {
    if (connecting) return;
    setState(() { connecting = true; });
    if (!connected) {
      try {
        await wg.initialize(interfaceName: 'wg0');
        await wg.startVpn(serverAddress: '51.48.89.148:51820', wgQuickConfig: config, providerBundleIdentifier: 'com.mazvpn.spain_vpn');
        setState(() { connected = true; connecting = false; });
      } catch (e) { setState(() { connecting = false; }); ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Error: $e'))); }
    } else {
      await wg.stopVpn();
      setState(() { connected = false; connecting = false; });
    }
  }
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        decoration: BoxDecoration(gradient: LinearGradient(begin: Alignment.topCenter, end: Alignment.bottomCenter, colors: connected ? [Color(0xFF0F2027), Color(0xFF2C5364)] : [Color(0xFF0B0B0F), Color(0xFF1A1A2E)])),
        child: SafeArea(
          child: Padding(
            padding: EdgeInsets.all(20),
            child: Column(
              children: [
                Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
                  Row(children: [Container(padding: EdgeInsets.all(8), decoration: BoxDecoration(color: Colors.blueAccent, borderRadius: BorderRadius.circular(12)), child: Icon(Icons.shield, color: Colors.white)), SizedBox(width: 10), Text("MAZ VPN", style: TextStyle(fontSize: 22, fontWeight: FontWeight.w900, letterSpacing: 1))]),
                  Container(padding: EdgeInsets.symmetric(horizontal: 12, vertical: 6), decoration: BoxDecoration(color: Colors.amber.withOpacity(0.15), borderRadius: BorderRadius.circular(20), border: Border.all(color: Colors.amber)), child: Row(children: [Icon(Icons.star, color: Colors.amber, size: 14), SizedBox(width: 4), Text("PRO", style: TextStyle(color: Colors.amber, fontWeight: FontWeight.bold, fontSize: 12))])),
                ]),
                SizedBox(height: 30),
                Container(padding: EdgeInsets.all(16), decoration: BoxDecoration(color: Colors.white.withOpacity(0.08), borderRadius: BorderRadius.circular(20), border: Border.all(color: Colors.white.withOpacity(0.1))), child: Row(children: [
                  Text("🇪🇸", style: TextStyle(fontSize: 32)),
                  SizedBox(width: 12),
                  Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [Text("Spain - Madrid", style: TextStyle(fontSize: 17, fontWeight: FontWeight.bold)), Text(connected ? "Connected • 12ms • Fast" : "Fastest Server • 12ms", style: TextStyle(color: Colors.grey[400], fontSize: 13))])),
                  Icon(Icons.check_circle, color: Colors.green),
                ])),
                SizedBox(height: 20),
                Row(children: [
                  Expanded(child: _stat("DOWNLOAD", connected ? "48.2 Mbps" : "--")),
                  SizedBox(width: 12),
                  Expanded(child: _stat("UPLOAD", connected ? "32.5 Mbps" : "--")),
                  SizedBox(width: 12),
                  Expanded(child: _stat("PING", connected ? "12 ms" : "--")),
                ]),
                Spacer(),
                Stack(alignment: Alignment.center, children: [
                  if (connected) Container(width: 240, height: 240, decoration: BoxDecoration(shape: BoxShape.circle, color: Colors.green.withOpacity(0.1))),
                  if (connected) Container(width: 200, height: 200, decoration: BoxDecoration(shape: BoxShape.circle, color: Colors.green.withOpacity(0.15))),
                  GestureDetector(onTap: toggle, child: AnimatedContainer(duration: Duration(milliseconds: 300), width: 170, height: 170, decoration: BoxDecoration(shape: BoxShape.circle, gradient: LinearGradient(colors: connected ? [Colors.redAccent, Colors.red] : [Color(0xFF00C6FF), Color(0xFF0072FF)]), boxShadow: [BoxShadow(color: (connected ? Colors.red : Colors.blue).withOpacity(0.5), blurRadius: 30, spreadRadius: 5)]), child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [Icon(connecting ? Icons.sync : (connected ? Icons.power_settings_new : Icons.power_settings_new), color: Colors.white, size: 42), SizedBox(height: 6), Text(connecting ? "CONNECTING..." : (connected ? "TAP TO STOP" : "TAP TO CONNECT"), style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 13))])),
                ]),
                SizedBox(height: 18),
                Text(connected ? "You are protected 🛡️" : "You are not protected", style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                Text(connected ? "IP: 51.48.89.148 • Madrid, Spain" : "IP: Your Real IP • Algeria", style: TextStyle(color: Colors.grey[400])),
                Spacer(),
                Container(padding: EdgeInsets.all(14), decoration: BoxDecoration(color: Colors.white.withOpacity(0.06), borderRadius: BorderRadius.circular(16)), child: Row(mainAxisAlignment: MainAxisAlignment.spaceAround, children: [
                  _bottom(Icons.speed, "Speed"),
                  _bottom(Icons.shield_outlined, "Secure"),
                  _bottom(Icons.public, "Spain"),
                  _bottom(Icons.settings, "Settings"),
                ])),
              ],
            ),
          ),
        ),
      ),
    );
  }
  Widget _stat(String label, String val) => Container(padding: EdgeInsets.symmetric(vertical: 12), decoration: BoxDecoration(color: Colors.white.withOpacity(0.07), borderRadius: BorderRadius.circular(14)), child: Column(children: [Text(val, style: TextStyle(fontWeight: FontWeight.bold, fontSize: 14)), SizedBox(height: 4), Text(label, style: TextStyle(color: Colors.grey[400], fontSize: 10, letterSpacing: 1))])); 
  Widget _bottom(IconData i, String t) => Column(children: [Icon(i, color: Colors.white70, size: 22), SizedBox(height: 4), Text(t, style: TextStyle(color: Colors.grey
