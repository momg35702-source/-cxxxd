import 'package:flutter/material.dart';
import '../services/device_registry.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});
  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  String status = 'Not registered';
  bool busy = false;

  Future<void> register() async {
    setState(() { busy = true; status = 'Registering device…'; });
    try {
      final id = await DeviceRegistry().registerThisDevice();
      if (mounted) setState(() => status = 'Registered device: $id');
    } catch (e) {
      if (mounted) setState(() => status = 'Firebase setup required: $e');
    } finally {
      if (mounted) setState(() => busy = false);
    }
  }

  @override
  Widget build(BuildContext context) => Scaffold(
        appBar: AppBar(title: const Text('Remote Two')),
        body: Center(child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(mainAxisSize: MainAxisSize.min, children: [
            const Icon(Icons.devices_other, size: 72),
            const SizedBox(height: 16),
            const Text('Remote support', style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold)),
            const SizedBox(height: 12),
            Text(status, textAlign: TextAlign.center),
            const SizedBox(height: 20),
            FilledButton(onPressed: busy ? null : register, child: Text(busy ? 'Please wait…' : 'Register this device')),
            const SizedBox(height: 16),
            const Text('Native consent, input and clipboard bridges are included as prototypes. WebRTC media, audio transport and verified session approval still require integration and testing.', textAlign: TextAlign.center),
          ]),
        )),
      );
}
