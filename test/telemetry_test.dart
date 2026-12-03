import 'dart:math';

import 'package:flutter_test/flutter_test.dart';
import 'package:monitoring_daya/data/mqtt_service.dart';

void main() {
  test('membaca telemetry JSON dari ESP8266', () {
    const json =
        '{\n  "type": "telemetry",\n  "device": "NodeMCU-1A2B3C",\n'
        '  "voltage": 12.9,\n  "current": 1.25,\n  "power": 16.1,\n'
        '  "relay1": "OFF",\n  "relay2": "OFF"\n}';

    final t = Telemetry.tryParse(json)!;

    expect(t.voltage, 12.9);
    expect(t.current, 1.25);
    expect(t.power, 16.1);
    expect(t.device, 'NodeMCU-1A2B3C');
    expect(t.isFallback, isFalse);
  });

  test('mengabaikan command, JSON rusak, dan nilai bukan angka', () {
    expect(Telemetry.tryParse('{"type":"command","relay1":"ON"}'), isNull);
    expect(Telemetry.tryParse('bukan json'), isNull);
    expect(
      Telemetry.tryParse('{"type":"telemetry","voltage":"x","current":1,"power":1}'),
      isNull,
    );
  });

  test('fallback tegangan selalu 0 V dan daya 0 W', () {
    final random = Random(42);
    for (var i = 0; i < 1000; i++) {
      final t = Telemetry.fallback(random);
      expect(t.voltage, 0);
      expect(t.power, 0);
      expect(t.isFallback, isTrue);
    }
  });

  test('fallback aktif setelah 60 detik tanpa telemetry', () {
    final since = DateTime(2030, 1, 1, 12);

    expect(needsFallback(since: since, now: since.add(const Duration(seconds: 59))), isFalse);
    expect(needsFallback(since: since, now: since.add(const Duration(seconds: 61))), isTrue);
  });
}
