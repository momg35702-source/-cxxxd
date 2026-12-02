import 'dart:typed_data';
import 'package:flutter/material.dart';
import '../services/device_registry.dart';
import '../services/native_bridge.dart';
import '../services/session_coordinator.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});
  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  String status = 'Not registered';
  bool busy = false;
  String? deviceId;
  final hostUidController = TextEditingController();
  final sessions = SessionCoordinator();

  Future<void> _run(String label, Future<Object?> Function() action) async {
    setState(() { busy = true; status = '$label…'; });
    try {
      final result = await action();
      if (mounted) setState(() => status = '$label: $result');
    } catch (e) {
      if (mounted) setState(() => status = '$label failed: $e');
    } finally {
      if (mounted) setState(() => busy = false);
    }
  }

  Future<void> register() async {
    await _run('Register device', () async {
      deviceId = await DeviceRegistry().registerThisDevice();
      return deviceId!;
    });
  }

  Future<void> requestSession() => _run('Request support session', () async {
    if (deviceId == null) throw StateError('Register this device first');
    return sessions.requestSession(hostUid: hostUidController.text, requesterDeviceId: deviceId!);
  });

  @override
  void dispose() {
    hostUidController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: const Text('Remote Two')),
    body: ListView(padding: const EdgeInsets.all(20), children: [
      const Icon(Icons.devices_other, size: 64),
      const SizedBox(height: 12),
      const Text('Remote support', textAlign: TextAlign.center,
        style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold)),
      const SizedBox(height: 12),
      Text(status, textAlign: TextAlign.center),
      const SizedBox(height: 20),
      FilledButton(onPressed: busy ? null : register, child: const Text('Register this device')),
      TextField(controller: hostUidController, decoration: const InputDecoration(labelText: 'Host Firebase user UID', hintText: 'Enter the other device owner UID')),
      OutlinedButton(onPressed: busy ? null : requestSession, child: const Text('Request an approved support session')),
      const SizedBox(height: 12),
      const Text('Incoming support requests', style: TextStyle(fontWeight: FontWeight.bold)),
      StreamBuilder<List<Map<String, dynamic>>>(
        stream: sessions.watchIncoming(),
        builder: (context, snapshot) {
          final requests = snapshot.data ?? const <Map<String, dynamic>>[];
          if (requests.isEmpty) return const Text('No pending requests.');
          return Column(children: requests.map((request) {
            final id = request['sessionId'] as String;
            final requester = request['requesterUid'] as String? ?? 'Unknown requester';
            return Card(child: ListTile(
              title: Text('Request from $requester'),
              subtitle: Text('Session $id'),
              trailing: Wrap(spacing: 4, children: [
                IconButton(tooltip: 'Approve', icon: const Icon(Icons.check_circle_outline), onPressed: () => _run('Approve request', () async {
                  await sessions.approve(id);
                  final expiry = DateTime.now().add(const Duration(minutes: 10)).millisecondsSinceEpoch;
                  await NativeBridge.authorizeInputSession(id, expiry);
                  return 'Approved; local input lease issued';
                })),
                IconButton(tooltip: 'Deny', icon: const Icon(Icons.cancel_outlined), onPressed: () => _run('Deny request', () => sessions.deny(id))),
              ]),
            ));
          }).toList());
        },
      ),
      OutlinedButton(onPressed: busy ? null : () => _run('Accessibility settings', NativeBridge.openAccessibilitySettings),
        child: const Text('Enable remote input accessibility')),
      OutlinedButton(onPressed: busy ? null : () => _run('Screen capture consent', NativeBridge.requestScreenCapture),
        child: const Text('Start screen capture (consent required)')),
      OutlinedButton(onPressed: busy ? null : () => _run('Stop screen capture', NativeBridge.stopScreenCapture),
        child: const Text('Stop screen capture')),
      const Divider(height: 28),
      const Text('Live local capture preview', style: TextStyle(fontWeight: FontWeight.bold)),
      StreamBuilder<dynamic>(
        stream: NativeBridge.screenFrames,
        builder: (context, snapshot) {
          final data = snapshot.data;
          final bytes = data is Map ? data['jpeg'] : null;
          if (bytes is Uint8List) {
            return Padding(
              padding: const EdgeInsets.symmetric(vertical: 12),
              child: Image.memory(bytes, gaplessPlayback: true, fit: BoxFit.contain),
            );
          }
          return const Padding(
            padding: EdgeInsets.symmetric(vertical: 12),
            child: Text('Grant screen-capture consent to see frames here.'),
          );
        },
      ),
      const Divider(height: 28),
      const Text('Remote input status', style: TextStyle(fontWeight: FontWeight.bold)),
      const Text('Input actions are session-gated and remain disabled until a trusted Firebase approval flow issues a short-lived session authorization. Firebase session requests, host approval/denial, expiry checks and SDP/ICE signaling storage are included. WebRTC peer creation, media-track transport and remote viewer rendering still require integration.'),
    ]),
  );
}
