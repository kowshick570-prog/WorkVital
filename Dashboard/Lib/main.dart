import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:mqtt_client/mqtt_client.dart';
import 'package:mqtt_client/mqtt_server_client.dart';

void main() => runApp(const WorkvitalApp());

class WorkvitalApp extends StatelessWidget {
  const WorkvitalApp({super.key});
  @override
  Widget build(BuildContext context) => MaterialApp(
    title: 'WORKVITAL',
    theme: ThemeData(colorScheme: ColorScheme.fromSeed(seedColor: Colors.teal),
      useMaterial3: true),
    home: const MonitorPage(),
  );
}

class MonitorPage extends StatefulWidget {
  const MonitorPage({super.key});
  @override
  State<MonitorPage> createState() => _MonitorPageState();
}

class _MonitorPageState extends State<MonitorPage> {
  // Replace with your broker. Never hard-code production credentials in an app.
  final String broker = 'test.mosquitto.org';
  final int port = 1883;
  final String topic = 'workvital/devices/wv-001/telemetry';
  MqttServerClient? client;
  Map<String, dynamic>? latest;
  String status = 'Not connected';
  final List<String> alerts = [];

  Future<void> connect() async {
    setState(() => status = 'Connecting…');
    final c = MqttServerClient.withPort(broker, 'wv-dashboard-${DateTime.now().millisecondsSinceEpoch}', port);
    c.logging(on: false);
    c.keepAlivePeriod = 30;
    c.onConnected = () => setState(() => status = 'Connected (public test broker)');
    c.onDisconnected = () => setState(() => status = 'Disconnected');
    c.onSubscribed = (_) {};
    c.connectionMessage = MqttConnectMessage().withClientIdentifier(
      'wv-dashboard-${DateTime.now().millisecondsSinceEpoch}').startClean();
    try {
      await c.connect();
      if (c.connectionStatus?.state != MqttConnectionState.connected) {
        setState(() => status = 'Connection failed');
        c.disconnect();
        return;
      }
      c.subscribe(topic, MqttQos.atLeastOnce);
      c.updates?.listen((events) {
        for (final event in events) {
          final msg = event.payload as MqttPublishMessage;
          final raw = MqttPublishPayload.bytesToStringAsString(msg.payload.message);
          try {
            final data = jsonDecode(raw) as Map<String, dynamic>;
            if (!mounted) return;
            setState(() {
              latest = data;
              if (data['alert'] == true) {
                alerts.insert(0, '${data['alert_reason']} • ${data['timestamp_ms']}');
                if (alerts.length > 20) alerts.removeLast();
              }
            });
          } catch (_) {
            // Ignore malformed messages; production should log safely.
          }
        }
      });
      client = c;
    } catch (e) {
      setState(() => status = 'Broker unavailable: $e');
      c.disconnect();
    }
  }

  @override
  void dispose() { client?.disconnect(); super.dispose(); }

  Widget metric(String title, String value, String unit) => Card(
    child: Padding(padding: const EdgeInsets.all(16), child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [Text(title, style: Theme.of(context).textTheme.titleSmall),
        const SizedBox(height: 8), Text(value, style: Theme.of(context).textTheme.headlineMedium),
        Text(unit)]
    )),
  );

  @override
  Widget build(BuildContext context) {
    final d = latest ?? {};
    final hr = d['heart_rate_bpm']?.toStringAsFixedSafe() ?? '--';
    final temp = d['object_temp_c']?.toStringAsFixedSafe() ?? '--';
    return Scaffold(
      appBar: AppBar(title: const Text('WORKVITAL Monitor')),
      body: ListView(padding: const EdgeInsets.all(16), children: [
        Text('Connection: $status'),
        const SizedBox(height: 8),
        FilledButton(onPressed: connect, child: const Text('Connect to MQTT')),
        const SizedBox(height: 12),
        Text('Device: ${d['device_id'] ?? 'Waiting for data'}'),
        Text('Signal quality: ${d['signal_quality'] ?? '--'}'),
        GridView.count(shrinkWrap: true, physics: const NeverScrollableScrollPhysics(),
          crossAxisCount: 2, childAspectRatio: 1.4, children: [
            metric('Heart rate', hr, 'BPM • estimate'),
            metric('Object temperature', temp, '°C • not core temperature'),
          ]),
        Card(child: ListTile(
          leading: Icon(d['alert'] == true ? Icons.warning : Icons.check_circle),
          title: Text(d['alert'] == true ? 'Alert: ${d['alert_reason']}' : 'No active alert'),
          subtitle: Text('Source: ${d['source'] ?? '--'}'),
        )),
        const SizedBox(height: 12),
        Text('Recent alerts', style: Theme.of(context).textTheme.titleLarge),
        ...alerts.map((a) => ListTile(leading: const Icon(Icons.notifications), title: Text(a))),
        const SizedBox(height: 16),
        const Text('Prototype dashboard only. Do not use readings for medical or employment decisions.')
      ]),
    );
  }
}

extension SafeNumber on Object {
  String toStringAsFixedSafe() {
    final n = this is num ? this as num : num.tryParse(toString());
    return n == null ? '--' : n.toStringAsFixed(1);
  }
}
