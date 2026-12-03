import 'package:flutter_test/flutter_test.dart';
import 'package:monitoring_daya/data/mqtt_service.dart';
import 'package:monitoring_daya/ui/dashboard_page.dart';

void main() {
  test('skala grafik tetap mencakup tegangan saat daya 0 W (fallback)', () {
    final history = [
      for (var i = 0; i < 5; i++)
        Telemetry(
          time: DateTime(2030),
          voltage: 13.1,
          current: 1.0,
          power: 0,
          device: 'FALLBACK',
          isFallback: true,
        ),
    ];

    expect(chartMaxY(history), greaterThanOrEqualTo(13.1));
  });

  test('skala grafik minimal 10 saat semua nilai kecil', () {
    final history = [
      Telemetry(time: DateTime(2030), voltage: 0, current: 0, power: 0, device: '-'),
    ];

    expect(chartMaxY(history), 10);
  });
}
