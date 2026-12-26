import 'package:flutter/material.dart';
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
  String status = "Disconnected";
  void toggle() {
    setState(() {
      connected = !connected;
      status = connected ? "Connected - Spain 51.48.89.148" : "Disconnected";
    });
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
            Text(status, style: TextStyle(color: connected ? Colors.green : Colors.red, fontSize: 18)),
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
