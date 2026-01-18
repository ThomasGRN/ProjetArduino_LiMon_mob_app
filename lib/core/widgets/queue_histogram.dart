import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'package:projet_arduino/features/home_page/domain/entity/queue_snapshot.dart';
import 'package:projet_arduino/features/home_page/domain/service/time_estimator.dart';

class QueueHistogramLast2h extends StatelessWidget {
  final List<QueueSnapshot> snapshots;

  final double height;
  final double barWidth;

  const QueueHistogramLast2h({
    super.key,
    required this.snapshots,
    this.height = 220,
    this.barWidth = 12,
  });

  @override
  Widget build(BuildContext context) {
    if (snapshots.isEmpty) return const SizedBox.shrink();

    const estimator = TimeEstimator();

    final lastLocal = snapshots.last.receivedAt.toLocal();
    final end = _ceilTo10(lastLocal);
    final start = end.subtract(const Duration(hours: 2));

    final values = _bucketAverages(
      snapshots: snapshots,
      estimator: estimator,
      start: start,
      end: end,
    );

    final currentBucket =
        _floorTo10(lastLocal).difference(start).inMinutes ~/ 10;

    int boundaryX(int boundaryIndex) => boundaryIndex * 2;
    int barX(int bucketIndex) => bucketIndex * 2 + 1;

    final groups = <BarChartGroupData>[];

    // Bornes
    for (int i = 0; i <= 12; i++) {
      groups.add(
        BarChartGroupData(
          x: boundaryX(i),
          barRods: [
            BarChartRodData(toY: 0, width: 0.01, color: Colors.transparent),
          ],
        ),
      );
    }

    // Barres (centres)
    for (int i = 0; i < values.length; i++) {
      final y = values[i];
      final isCurrent = i == currentBucket;

      groups.add(
        BarChartGroupData(
          x: barX(i),
          barRods: [
            BarChartRodData(
              toY: y,
              width: isCurrent ? barWidth + 5 : barWidth,
              borderRadius: BorderRadius.circular(4),
              color: isCurrent
                  ? _colorForMinutes(y).withOpacity(1.0)
                  : _colorForMinutes(y).withOpacity(0.55),
              borderSide: isCurrent
                  ? const BorderSide(width: 2, color: Colors.black87)
                  : BorderSide.none,
            ),
          ],
        ),
      );
    }

    // Important: ordre croissant en x
    groups.sort((a, b) => a.x.compareTo(b.x));

    final tooltipTextColor = Theme.of(context).scaffoldBackgroundColor;

    return SizedBox(
      height: height,
      child: BarChart(
        BarChartData(
          maxY: 40,
          barGroups: groups,

          // Pour éviter que tout se stoque à gauche
          alignment: BarChartAlignment.spaceBetween,

          gridData: FlGridData(show: true, horizontalInterval: 5),
          borderData: FlBorderData(show: false),

          barTouchData: BarTouchData(
            enabled: true,
            handleBuiltInTouches: true,
            touchTooltipData: BarTouchTooltipData(
              tooltipRoundedRadius: 10,
              tooltipPadding: const EdgeInsets.symmetric(
                horizontal: 10,
                vertical: 6,
              ),
              getTooltipItem: (group, groupIndex, rod, rodIndex) {
                if (group.x.isEven) return null;

                final bucket = (group.x - 1) ~/ 2;
                final t = start.add(Duration(minutes: bucket * 10));
                final hh = t.hour.toString().padLeft(2, '0');
                final mm = t.minute.toString().padLeft(2, '0');

                return BarTooltipItem(
                  '$hh:$mm\n${rod.toY.round()} min',
                  TextStyle(
                    color: tooltipTextColor,
                    fontWeight: FontWeight.bold,
                    fontSize: 12,
                  ),
                );
              },
            ),
          ),

          titlesData: FlTitlesData(
            topTitles: AxisTitles(sideTitles: SideTitles(showTitles: false)),
            rightTitles: AxisTitles(sideTitles: SideTitles(showTitles: false)),

            // Y
            leftTitles: AxisTitles(
              sideTitles: SideTitles(
                showTitles: true,
                interval: 5,
                reservedSize: 50,
                getTitlesWidget: (value, meta) {
                  final v = value.toInt();
                  if (v == 40) {
                    return const Text(
                      '40+',
                      style: TextStyle(fontWeight: FontWeight.bold),
                    );
                  }
                  final is10 = v % 10 == 0;
                  return Text(
                    '$v',
                    style: TextStyle(
                      fontSize: is10 ? 12 : 9,
                      fontWeight: is10 ? FontWeight.w600 : FontWeight.w400,
                    ),
                  );
                },
              ),
            ),

            // X
            bottomTitles: AxisTitles(
              sideTitles: SideTitles(
                showTitles: true,
                interval: 2,
                reservedSize: 36,
                getTitlesWidget: (value, meta) {
                  final x = value.toInt();
                  if (x.isOdd) return const SizedBox.shrink();

                  final boundaryIndex = x ~/ 2;
                  final t = start.add(Duration(minutes: boundaryIndex * 10));

                  if (t.minute == 0) {
                    return Padding(
                      padding: const EdgeInsets.only(top: 10),
                      child: Text(
                        '${t.hour.toString().padLeft(2, '0')}:00',
                        style: const TextStyle(
                          fontWeight: FontWeight.bold,
                          fontSize: 13,
                        ),
                      ),
                    );
                  }

                  return Padding(
                    padding: const EdgeInsets.only(top: 4),
                    child: Text(
                      t.minute.toString().padLeft(2, '0'),
                      style: const TextStyle(fontSize: 10),
                    ),
                  );
                },
              ),
            ),
          ),
        ),
      ),
    );
  }

  static DateTime _floorTo10(DateTime t) =>
      DateTime(t.year, t.month, t.day, t.hour, (t.minute ~/ 10) * 10);

  static DateTime _ceilTo10(DateTime t) {
    final mod = t.minute % 10;
    if (mod == 0) return DateTime(t.year, t.month, t.day, t.hour, t.minute);
    return DateTime(t.year, t.month, t.day, t.hour, t.minute + (10 - mod));
  }

  static Color _colorForMinutes(double m) {
    if (m <= 10) return Colors.green;
    if (m <= 20) return Colors.yellow;
    if (m <= 30) return Colors.orange;
    return Colors.red;
  }

  static List<double> _bucketAverages({
    required List<QueueSnapshot> snapshots,
    required TimeEstimator estimator,
    required DateTime start,
    required DateTime end,
  }) {
    final sums = List<double>.filled(12, 0);
    final counts = List<int>.filled(12, 0);

    for (final s in snapshots) {
      final t = s.receivedAt.toLocal();
      if (t.isBefore(start) || t.isAfter(end)) continue;

      final idx = t.difference(start).inMinutes ~/ 10;
      if (idx < 0 || idx >= 12) continue;

      sums[idx] += estimator
          .estimatedMinutes(peopleNbr: s.peopleNbr)
          .toDouble();
      counts[idx]++;
    }

    return List.generate(12, (i) => counts[i] == 0 ? 0 : sums[i] / counts[i]);
  }
}
