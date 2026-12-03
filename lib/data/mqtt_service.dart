import 'dart:async';
import 'dart:convert';
import 'dart:math';

import 'package:flutter/foundation.dart';
import 'package:mqtt_client/mqtt_client.dart';
import 'package:mqtt_client/mqtt_server_client.dart';

// Sama dengan konfigurasi di firmware NodeMCU ESP8266.
const mqttBroker = 'broker.emqx.io';
const mqttPort = 1883;
const mqttTopic = 'esp32/monitoring';

// Fallback dipakai bila MQTT tidak mengirim telemetry selama fallbackAfter.
const fallbackAfter = Duration(seconds: 60);

const _historyLength = 60;
const _tick = Duration(seconds: 2);
const _retryAfter = Duration(seconds: 5);

bool needsFallback({required DateTime since, required DateTime now}) =>
    now.difference(since) > fallbackAfter;

enum MqttStatus { connecting, connected, disconnected }

extension MqttStatusLabel on MqttStatus {
  String get label => switch (this) {
    MqttStatus.connected => 'Terhubung',
    MqttStatus.connecting => 'Menghubungkan...',
    MqttStatus.disconnected => 'Terputus',
  };
}

class Telemetry {
  const Telemetry({
    required this.time,
    required this.voltage,
    required this.current,
    required this.power,
    required this.device,
    this.isFallback = false,
  });

  final DateTime time;
  final double voltage; // V
  final double current; // A
  final double power; // W
  final String device;
  final bool isFallback;

  /// Parse JSON `type: telemetry` dari ESP8266. Null jika bukan telemetry / format salah.
  static Telemetry? tryParse(String text) {
    final Object? data;
    try {
      data = jsonDecode(text);
    } on FormatException {
      return null;
    }
    if (data is! Map<String, dynamic> || data['type'] != 'telemetry') {
      return null;
    }
    final v = data['voltage'];
    final i = data['current'];
    final p = data['power'];
    if (v is! num || i is! num || p is! num) return null;
    return Telemetry(
      time: DateTime.now(),
      voltage: v.toDouble(),
      current: i.toDouble(),
      power: p.toDouble(),
      device: data['device'] is String ? data['device'] as String : '-',
    );
  }

  factory Telemetry.fallback(Random random) => Telemetry(
    time: DateTime.now(),
    voltage: 0,
    current: 0.5 + random.nextDouble() * 1.5, // 0.5-2.0 A
    power: 0, // PLTS di dalam ruangan: daya fallback selalu 0 W
    device: 'FALLBACK',
    isFallback: true,
  );
}

class MqttService extends ChangeNotifier {
  final _random = Random();
  final _startedAt = DateTime.now();
  final _clientId = 'flutter-${Random().nextInt(0xFFFFFF).toRadixString(16)}';

  MqttServerClient? _client;
  StreamSubscription<List<MqttReceivedMessage<MqttMessage>>>? _sub;
  Timer? _timer;
  DateTime? _lastAttempt;
  DateTime? _lastRealAt;
  MqttStatus _status = MqttStatus.disconnected;
  Telemetry? _latest;
  final List<Telemetry> _history = [];
  bool _disposed = false;

  String get clientId => _clientId;
  MqttStatus get status => _status;
  Telemetry? get latest => _latest;
  List<Telemetry> get history => List.unmodifiable(_history);

  void start() {
    _timer ??= Timer.periodic(_tick, (_) => _onTick());
    _onTick();
  }

  void _onTick() {
    if (_disposed) return;
    final now = DateTime.now();
    if (needsFallback(since: _lastRealAt ?? _startedAt, now: now)) {
      _push(Telemetry.fallback(_random));
    }
    final attempt = _lastAttempt;
    if (_status == MqttStatus.disconnected &&
        (attempt == null || now.difference(attempt) > _retryAfter)) {
      _connect();
    }
  }

  Future<void> _connect() async {
    if (_disposed) return;
    _lastAttempt = DateTime.now();

    _sub?.cancel();
    _sub = null;
    _client?.disconnect();
    _client = null;
    _setStatus(MqttStatus.connecting);

    final client = MqttServerClient.withPort(mqttBroker, _clientId, mqttPort)
      ..keepAlivePeriod = 30
      ..logging(on: false)
      ..connectionMessage = MqttConnectMessage()
          .withClientIdentifier(_clientId)
          .startClean();
    client.onDisconnected = () {
      if (identical(_client, client)) _setStatus(MqttStatus.disconnected);
    };
    _client = client;

    try {
      await client.connect();
    } on Exception catch (e) {
      debugPrint('[MQTT] connect gagal: $e');
    }
    if (client.connectionStatus?.state != MqttConnectionState.connected) {
      client.disconnect();
      _setStatus(MqttStatus.disconnected);
      return;
    }

    _setStatus(MqttStatus.connected);
    client.subscribe(mqttTopic, MqttQos.atMostOnce);
    _sub = client.updates?.listen(_onMessages);
  }

  void _onMessages(List<MqttReceivedMessage<MqttMessage>> events) {
    for (final event in events) {
      final msg = event.payload;
      if (msg is! MqttPublishMessage) continue;
      final text = MqttPublishPayload.bytesToStringAsString(msg.payload.message);
      final telemetry = Telemetry.tryParse(text);
      if (telemetry == null) continue;
      _lastRealAt = telemetry.time;
      _push(telemetry);
    }
  }

  void _push(Telemetry t) {
    if (_disposed) return;
    _latest = t;
    _history.add(t);
    if (_history.length > _historyLength) _history.removeAt(0);
    notifyListeners();
  }

  void _setStatus(MqttStatus s) {
    if (_disposed || _status == s) return;
    _status = s;
    notifyListeners();
  }

  @override
  void dispose() {
    _disposed = true;
    _timer?.cancel();
    _sub?.cancel();
    _client?.disconnect();
    _client = null;
    super.dispose();
  }
}
