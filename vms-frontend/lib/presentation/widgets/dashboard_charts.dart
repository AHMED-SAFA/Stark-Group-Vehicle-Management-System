import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../../core/constants/app_colors.dart';
import '../../domain/entities/dashboard_summary.dart';

class DashboardChartsSection extends StatelessWidget {
  final DashboardSummary summary;

  const DashboardChartsSection({super.key, required this.summary});

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final w = constraints.maxWidth;
        if (w >= 960) {
          return Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(child: _FleetStatusDonutCard(summary: summary)),
              const SizedBox(width: 16),
              Expanded(child: _DocumentComplianceChartCard(summary: summary)),
              const SizedBox(width: 16),
              Expanded(child: _MaintenanceCostChartCard(summary: summary)),
            ],
          );
        }
        return Column(
          children: [
            _FleetStatusDonutCard(summary: summary),
            const SizedBox(height: 16),
            _DocumentComplianceChartCard(summary: summary),
            const SizedBox(height: 16),
            _MaintenanceCostChartCard(summary: summary),
          ],
        );
      },
    );
  }
}

class _FleetStatusDonutCard extends StatelessWidget {
  final DashboardSummary summary;

  const _FleetStatusDonutCard({required this.summary});

  @override
  Widget build(BuildContext context) {
    final total = summary.totalVehicles;
    final segments = [
      _ChartSegment('Active', summary.activeVehicles, AppColors.statusActive),
      _ChartSegment(
          'Maintenance', summary.maintenanceVehicles, AppColors.statusMaintenance),
      _ChartSegment(
          'Inactive', summary.inactiveVehicles, AppColors.statusInactive),
    ];

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(18),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Fleet Status Distribution',
              style: Theme.of(context)
                  .textTheme
                  .titleMedium
                  ?.copyWith(fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 16),
            Center(
              child: SizedBox(
                width: 150,
                height: 150,
                child: CustomPaint(
                  painter: _DonutPainter(segments: segments, total: total),
                  child: Center(
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          '$total',
                          style: Theme.of(context)
                              .textTheme
                              .headlineSmall
                              ?.copyWith(fontWeight: FontWeight.bold),
                        ),
                        Text('Vehicles',
                            style: Theme.of(context).textTheme.bodySmall),
                      ],
                    ),
                  ),
                ),
              ),
            ),
            const SizedBox(height: 16),
            ...segments.map((s) {
              final pct = total > 0 ? (s.value * 100 / total).round() : 0;
              return Padding(
                padding: const EdgeInsets.symmetric(vertical: 4),
                child: Row(
                  children: [
                    Container(
                      width: 10,
                      height: 10,
                      decoration: BoxDecoration(
                        color: s.color,
                        shape: BoxShape.circle,
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(child: Text(s.label)),
                    Text(
                      '${s.value} ($pct%)',
                      style: const TextStyle(fontWeight: FontWeight.w600),
                    ),
                  ],
                ),
              );
            }),
          ],
        ),
      ),
    );
  }
}

class _DocumentComplianceChartCard extends StatelessWidget {
  final DashboardSummary summary;

  const _DocumentComplianceChartCard({required this.summary});

  @override
  Widget build(BuildContext context) {
    final total = summary.totalDocuments;
    final items = [
      _ChartSegment('Valid', summary.validDocuments, AppColors.success),
      _ChartSegment(
          'Expiring Soon', summary.expiringSoonDocuments, AppColors.warning),
      _ChartSegment('Expired', summary.expiredDocuments, AppColors.error),
    ];

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(18),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Document Compliance',
              style: Theme.of(context)
                  .textTheme
                  .titleMedium
                  ?.copyWith(fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 6),
            Text(
              '$total total uploaded documents',
              style: Theme.of(context).textTheme.bodySmall,
            ),
            const SizedBox(height: 16),
            ClipRRect(
              borderRadius: BorderRadius.circular(8),
              child: SizedBox(
                height: 18,
                child: total == 0
                    ? Container(color: Colors.grey.withValues(alpha: 0.2))
                    : Row(
                        children: items
                            .where((e) => e.value > 0)
                            .map((e) => Expanded(
                                  flex: e.value,
                                  child: Container(color: e.color),
                                ))
                            .toList(),
                      ),
              ),
            ),
            const SizedBox(height: 18),
            ...items.map((item) {
              final ratio = total > 0 ? item.value / total : 0.0;
              return Padding(
                padding: const EdgeInsets.symmetric(vertical: 6),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(item.label),
                        Text(
                          '${item.value} (${(ratio * 100).round()}%)',
                          style: TextStyle(
                            fontWeight: FontWeight.w600,
                            color: item.color,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 4),
                    LinearProgressIndicator(
                      value: ratio,
                      minHeight: 6,
                      borderRadius: BorderRadius.circular(4),
                      color: item.color,
                      backgroundColor: item.color.withValues(alpha: 0.15),
                    ),
                  ],
                ),
              );
            }),
          ],
        ),
      ),
    );
  }
}

class _MaintenanceCostChartCard extends StatelessWidget {
  final DashboardSummary summary;

  const _MaintenanceCostChartCard({required this.summary});

  @override
  Widget build(BuildContext context) {
    final currency = NumberFormat.currency(symbol: '\$', decimalDigits: 0);
    final total = summary.totalMaintenanceCost;
    final month = summary.currentMonthMaintenanceCost;
    final avg = summary.totalMaintenanceRecords > 0
        ? total / summary.totalMaintenanceRecords
        : 0.0;
    final maxVal = math.max(total, math.max(month, 1.0));

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(18),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Maintenance Spend',
              style: Theme.of(context)
                  .textTheme
                  .titleMedium
                  ?.copyWith(fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 6),
            Text(
              '${summary.totalMaintenanceRecords} service records logged',
              style: Theme.of(context).textTheme.bodySmall,
            ),
            const SizedBox(height: 16),
            _barRow(context, 'All-Time Total', total, maxVal,
                AppColors.primary, currency),
            const SizedBox(height: 12),
            _barRow(context, 'This Month', month, maxVal,
                AppColors.statusMaintenance, currency),
            const SizedBox(height: 12),
            _barRow(context, 'Avg / Service', avg, maxVal, AppColors.info,
                currency),
          ],
        ),
      ),
    );
  }

  Widget _barRow(
    BuildContext context,
    String label,
    double value,
    double maxVal,
    Color color,
    NumberFormat currency,
  ) {
    final ratio = (value / maxVal).clamp(0.0, 1.0);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(label),
            Text(
              currency.format(value),
              style: const TextStyle(fontWeight: FontWeight.bold),
            ),
          ],
        ),
        const SizedBox(height: 6),
        LinearProgressIndicator(
          value: ratio,
          minHeight: 10,
          borderRadius: BorderRadius.circular(6),
          color: color,
          backgroundColor: color.withValues(alpha: 0.14),
        ),
      ],
    );
  }
}

class _ChartSegment {
  final String label;
  final int value;
  final Color color;

  const _ChartSegment(this.label, this.value, this.color);
}

class _DonutPainter extends CustomPainter {
  final List<_ChartSegment> segments;
  final int total;

  _DonutPainter({required this.segments, required this.total});

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final radius = math.min(size.width, size.height) / 2 - 12;
    const strokeWidth = 20.0;

    final bgPaint = Paint()
      ..color = Colors.grey.withValues(alpha: 0.18)
      ..style = PaintingStyle.stroke
      ..strokeWidth = strokeWidth;
    canvas.drawCircle(center, radius, bgPaint);

    if (total <= 0) return;

    double startAngle = -math.pi / 2;
    for (final seg in segments) {
      if (seg.value <= 0) continue;
      final sweep = (seg.value / total) * 2 * math.pi;
      final paint = Paint()
        ..color = seg.color
        ..style = PaintingStyle.stroke
        ..strokeWidth = strokeWidth
        ..strokeCap = StrokeCap.butt;
      canvas.drawArc(
        Rect.fromCircle(center: center, radius: radius),
        startAngle,
        sweep,
        false,
        paint,
      );
      startAngle += sweep;
    }
  }

  @override
  bool shouldRepaint(covariant _DonutPainter oldDelegate) =>
      oldDelegate.total != total || oldDelegate.segments != segments;
}
