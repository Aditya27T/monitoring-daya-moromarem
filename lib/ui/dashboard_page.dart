import 'dart:math';

import 'package:fl_chart/fl_chart.dart';
import 'package:material_ui/material_ui.dart';

import '../data/mqtt_service.dart';
import '../data/user_store.dart';
import 'theme.dart';

class DashboardPage extends StatelessWidget {
  const DashboardPage({super.key, required this.user, required this.mqtt});

  final UserAccount user;
  final MqttService mqtt;

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: mqtt,
      builder: (context, _) {
        final latest = mqtt.latest;
        final history = mqtt.history;
        final powers = [for (final t in history) t.power];
        final currents = [for (final t in history) t.current];
        final voltages = [for (final t in history) t.voltage];
        final source = latest == null ? 'menunggu data' : (latest.isFallback ? 'fallback' : 'live');

        return ListView(
          padding: const EdgeInsets.fromLTRB(20, 24, 20, 24),
          children: [
            Text('Selamat Datang, ${user.name}', style: kTitleStyle),
            const SizedBox(height: 4),
            const Text(
              'Monitoring daya listrik',
              style: TextStyle(color: kMuted),
            ),
            const SizedBox(height: 4),
            Text(
              'MQTT ${mqtt.status.label} · $source',
              style: const TextStyle(color: kMuted, fontSize: 12),
            ),
            const SizedBox(height: 20),
            _PowerCard(value: latest?.power ?? 0, history: powers),
            const SizedBox(height: 16),
            Row(
              children: [
                Expanded(
                  child: _MetricCard(
                    label: 'CURRENT',
                    value: latest?.current.toStringAsFixed(2) ?? '--',
                    unit: 'A',
                    color: kCurrentColor,
                    history: currents,
                  ),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: _MetricCard(
                    label: 'VOLTAGE',
                    value: latest?.voltage.toStringAsFixed(1) ?? '--',
                    unit: 'V',
                    color: kVoltageColor,
                    history: voltages,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            _ChartCard(history: history),
          ],
        );
      },
    );
  }
}

class _PowerCard extends StatelessWidget {
  const _PowerCard({required this.value, required this.history});

  final double value;
  final List<double> history;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: cardDecoration(),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'GENERATING POWER',
                  style: TextStyle(
                    color: kMuted,
                    fontWeight: FontWeight.w600,
                    fontSize: 13,
                  ),
                ),
                const SizedBox(height: 12),
                Row(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    Text(
                      value.toStringAsFixed(0),
                      style: const TextStyle(
                        fontSize: 48,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    const SizedBox(width: 6),
                    const Padding(
                      padding: EdgeInsets.only(bottom: 8),
                      child: Text(
                        'W',
                        style: TextStyle(
                          fontSize: 22,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
          SizedBox(
            width: 110,
            height: 70,
            child: _Sparkline(values: history, color: kPowerColor),
          ),
        ],
      ),
    );
  }
}

class _MetricCard extends StatelessWidget {
  const _MetricCard({
    required this.label,
    required this.value,
    required this.unit,
    required this.color,
    required this.history,
  });

  final String label;
  final String value;
  final String unit;
  final Color color;
  final List<double> history;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: cardDecoration(),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            style: const TextStyle(
              color: kMuted,
              fontWeight: FontWeight.w600,
              fontSize: 13,
            ),
          ),
          const SizedBox(height: 8),
          Row(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Text(
                value,
                style: const TextStyle(fontSize: 32, fontWeight: FontWeight.w800),
              ),
              const SizedBox(width: 4),
              Padding(
                padding: const EdgeInsets.only(bottom: 6),
                child: Text(
                  unit,
                  style: const TextStyle(color: kMuted, fontSize: 15),
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          SizedBox(
            height: 48,
            width: double.infinity,
            child: _Sparkline(values: history, color: color),
          ),
        ],
      ),
    );
  }
}

class _ChartCard extends StatelessWidget {
  const _ChartCard({required this.history});

  final List<Telemetry> history;

  @override
  Widget build(BuildContext context) {
    final latest = history.isEmpty ? null : history.last;

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: cardDecoration(),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Monitoring Listrik',
            style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700),
          ),
          const SizedBox(height: 10),
          const Wrap(
            spacing: 14,
            runSpacing: 6,
            children: [
              _Legend(color: kPowerColor, label: 'Power (W)'),
              _Legend(color: kCurrentColor, label: 'Current (A)'),
              _Legend(color: kVoltageColor, label: 'Voltage (V)'),
            ],
          ),
          const SizedBox(height: 12),
          SizedBox(
            height: 200,
            child: history.length < 2
                ? const Center(
                    child: Text(
                      'Menunggu data...',
                      style: TextStyle(color: kMuted),
                    ),
                  )
                : LineChart(_chartData(history)),
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(
                child: _ValueChip(
                  label: 'Power',
                  value: latest == null
                      ? '--'
                      : '${latest.power.toStringAsFixed(1)} W',
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: _ValueChip(
                  label: 'Current',
                  value: latest == null
                      ? '--'
                      : '${latest.current.toStringAsFixed(2)} A',
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: _ValueChip(
                  label: 'Voltage',
                  value: latest == null
                      ? '--'
                      : '${latest.voltage.toStringAsFixed(1)} V',
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

/// Skala Y mencakup semua seri (daya, arus, tegangan), minimal 10.
double chartMaxY(List<Telemetry> history) {
  final peak = history
      .map((t) => max(t.power, max(t.current, t.voltage)))
      .reduce(max);
  return max(10.0, peak * 1.15);
}

LineChartData _chartData(List<Telemetry> history) {
  final maxY = chartMaxY(history);

  List<FlSpot> spots(double Function(Telemetry t) pick) => [
    for (var i = 0; i < history.length; i++)
      FlSpot(i.toDouble(), pick(history[i])),
  ];

  LineChartBarData bar(List<FlSpot> s, Color color) => LineChartBarData(
    spots: s,
    isCurved: true,
    color: color,
    barWidth: 2.5,
    dotData: const FlDotData(show: false),
  );

  return LineChartData(
    minX: 0,
    maxX: (history.length - 1).toDouble(),
    minY: 0,
    maxY: maxY,
    borderData: FlBorderData(show: false),
    gridData: const FlGridData(drawVerticalLine: false),
    titlesData: FlTitlesData(
      topTitles: const AxisTitles(),
      rightTitles: const AxisTitles(),
      bottomTitles: const AxisTitles(),
      leftTitles: AxisTitles(
        sideTitles: SideTitles(
          showTitles: true,
          reservedSize: 36,
          getTitlesWidget: (value, meta) => Text(
            value.toInt().toString(),
            style: const TextStyle(color: kMuted, fontSize: 10),
          ),
        ),
      ),
    ),
    lineBarsData: [
      bar(spots((t) => t.power), kPowerColor),
      bar(spots((t) => t.current), kCurrentColor),
      bar(spots((t) => t.voltage), kVoltageColor),
    ],
  );
}

class _Sparkline extends StatelessWidget {
  const _Sparkline({required this.values, required this.color});

  final List<double> values;
  final Color color;

  @override
  Widget build(BuildContext context) {
    if (values.length < 2) return const SizedBox.shrink();
    return LineChart(
      LineChartData(
        gridData: const FlGridData(show: false),
        borderData: FlBorderData(show: false),
        titlesData: const FlTitlesData(show: false),
        lineTouchData: const LineTouchData(enabled: false),
        lineBarsData: [
          LineChartBarData(
            spots: [
              for (var i = 0; i < values.length; i++)
                FlSpot(i.toDouble(), values[i]),
            ],
            isCurved: true,
            color: color,
            barWidth: 2.5,
            dotData: const FlDotData(show: false),
          ),
        ],
      ),
    );
  }
}

class _Legend extends StatelessWidget {
  const _Legend({required this.color, required this.label});

  final Color color;
  final String label;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: 8,
          height: 8,
          decoration: BoxDecoration(shape: BoxShape.circle, color: color),
        ),
        const SizedBox(width: 6),
        Text(label, style: const TextStyle(color: kMuted, fontSize: 12)),
      ],
    );
  }
}

class _ValueChip extends StatelessWidget {
  const _ValueChip({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 8),
      decoration: BoxDecoration(
        border: Border.all(color: const Color(0xFFBDBDBD)),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Column(
        children: [
          Text(label, style: const TextStyle(color: kMuted, fontSize: 11)),
          Text(
            value,
            style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 13),
          ),
        ],
      ),
    );
  }
}
