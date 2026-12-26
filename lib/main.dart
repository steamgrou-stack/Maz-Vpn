import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:share_plus/share_plus.dart';
void main() => runApp(MyApp());
class MyApp extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return MaterialApp(debugShowCheckedModeBanner: false, home: VpnScreen());
  }
}
class VpnScreen extends StatefulWidget {
  @override
  _VpnScreenState createState() => _VpnScreenState();
}
class _VpnScreenState extends State<VpnScreen> {
  bool connected = false;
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
    if (!connected) {
      try {
        await launchUrl(Uri.parse("wireguard://"), mode: LaunchMode.externalApplication);
      } catch (e) {
        await Share.share(config);
      }
      setState(() { connected = true; });
    } else {
      setState(() { connected = false; });
    }
  }
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text("MAZ VPN", style: TextStyle(color: Colors.white, fontSize: 32, fontWeight: FontWeight.bold)),
            SizedBox(height: 10),
            Text(connected ? "Connected - Spain" : "Disconnected", style: TextStyle(color: connected ? Colors.green : Colors.red, fontSize: 18)),
            SizedBox(height: 40),
            GestureDetector(
              onTap: toggle,
              child: Container(
                width: 160, height: 160,
                decoration: BoxDecoration(color: connected ? Colors.red : Colors.green, shape: BoxShape.circle),
                child: Center(child: Text(connected ? "STOP" : "CONNECT", style: TextStyle(color: Colors.white, fontSize: 22, fontWeight: FontWeight.bold))),
              ),
            ),
            SizedBox(height: 20),
            Text("IP: 51.48.89.148 - Spain", style: TextStyle(color: Colors.grey)),
          ],
        ),
      ),
    );
  }
}
