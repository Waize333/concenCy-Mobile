import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:intl/intl.dart';

import '../../../common/theme/app_theme.dart';
import '../../../providers.dart';
import '../../timer/models/session.dart';

enum ChartPeriod { daily, weekly, monthly }

class StatsScreen extends ConsumerWidget {
  static const routeName = '/stats';
  const StatsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final sessionAsync = ref.watch(sessionsProvider);
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final textColor = isDark ? Colors.white : AppColors.textDark;
    final cardColor = isDark ? Colors.black : AppColors.cream;
    final headingColor = isDark ? Colors.white : Theme.of(context).primaryColor;
    final subheadingColor =
        isDark ? Colors.white70 : textColor.withOpacity(0.8);

    return sessionAsync.when(
      data: (sessions) {
        final sortedSessions = [...sessions];
        sortedSessions.sort((a, b) => b.timestamp.compareTo(a.timestamp));

        final now = DateTime.now();
        final today = DateTime(now.year, now.month, now.day);
        final weekStart = now.subtract(Duration(days: now.weekday - 1));
        final monthStart = DateTime(now.year, now.month, 1);

        int todayMin = 0;
        int weekMin = 0;
        int monthMin = 0;
        int breakMin = 0;

        for (var s in sortedSessions) {
          if (s.type == SessionType.work) {
            if (s.timestamp.isAfter(today)) todayMin += s.durationMinutes;
            if (s.timestamp.isAfter(weekStart)) weekMin += s.durationMinutes;
            if (s.timestamp.isAfter(monthStart)) monthMin += s.durationMinutes;
          }
          if (s.type == SessionType.breakTime) {
            breakMin += s.durationMinutes;
          }
        }

        return Scaffold(
          backgroundColor: Colors.transparent,
          appBar: AppBar(
            title: const Text('Productivity Stats'),
          ),
          body: Container(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: isDark
                    ? [Colors.black, Colors.grey.shade900]
                    : [
                        Colors.white,
                        Colors.grey.shade100,
                        Theme.of(context).primaryColor.withOpacity(0.1)
                      ],
              ),
            ),
            child: SafeArea(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Padding(
                    padding: const EdgeInsets.symmetric(
                        horizontal: 24.0, vertical: 20.0),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Stay in flow',
                          style: GoogleFonts.outfit(
                            fontSize: 22,
                            fontWeight: FontWeight.w700,
                            color: headingColor,
                          ),
                        ),
                        const SizedBox(height: 8),
                        Text(
                          'Overview of your focus streak and recent sessions.',
                          style: GoogleFonts.outfit(
                            fontSize: 14,
                            color: subheadingColor,
                          ),
                        ),
                      ],
                    ),
                  ),
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 16.0),
                    child: Row(
                      children: [
                        Expanded(
                          child: GestureDetector(
                            onTap: () => _showChartModal(
                                context, ChartPeriod.daily, sortedSessions),
                            child: _StatCard(
                                label: 'Today',
                                value: '$todayMin min',
                                backgroundColor: cardColor,
                                textColor: textColor),
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: GestureDetector(
                            onTap: () => _showChartModal(
                                context, ChartPeriod.weekly, sortedSessions),
                            child: _StatCard(
                                label: 'Week',
                                value: '$weekMin min',
                                backgroundColor: cardColor,
                                textColor: textColor),
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: GestureDetector(
                            onTap: () => _showChartModal(
                                context, ChartPeriod.monthly, sortedSessions),
                            child: _StatCard(
                                label: 'Month',
                                value: '$monthMin min',
                                backgroundColor: cardColor,
                                textColor: textColor),
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 16),
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 16.0),
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                          vertical: 16.0, horizontal: 20.0),
                      decoration: BoxDecoration(
                        color: isDark
                            ? Colors.black.withOpacity(0.6)
                            : Colors.white,
                        borderRadius: BorderRadius.circular(20),
                        border: Border.all(
                            color: Theme.of(context)
                                .primaryColor
                                .withOpacity(0.2)),
                      ),
                      child: Row(
                        children: [
                          Icon(Icons.bedtime,
                              color: Theme.of(context).primaryColor),
                          const SizedBox(width: 16),
                          Expanded(
                            child: Text(
                              'Break minutes logged: $breakMin min',
                              style: GoogleFonts.outfit(
                                  fontSize: 14, color: textColor),
                            ),
                          ),
                          Chip(
                            label: Text('Track',
                                style: GoogleFonts.outfit(color: Colors.white)),
                            backgroundColor: Theme.of(context).primaryColor,
                          ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 20),
                  Expanded(
                    child: Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 16.0),
                      child: Container(
                        decoration: BoxDecoration(
                          color: isDark
                              ? Colors.black.withOpacity(0.4)
                              : Colors.white.withOpacity(0.8),
                          borderRadius: BorderRadius.circular(24),
                          boxShadow: [
                            BoxShadow(
                              color:
                                  Colors.black.withOpacity(isDark ? 0.3 : 0.12),
                              blurRadius: 16,
                              offset: const Offset(0, 8),
                            ),
                          ],
                        ),
                        child: ListView.builder(
                          padding: const EdgeInsets.symmetric(
                              vertical: 14.0, horizontal: 12.0),
                          itemCount: sortedSessions.length,
                          itemBuilder: (context, index) {
                            final session = sortedSessions[index];
                            final isWork = session.type == SessionType.work;
                            return Container(
                              margin: const EdgeInsets.only(bottom: 12),
                              padding: const EdgeInsets.all(16),
                              decoration: BoxDecoration(
                                color: isDark
                                    ? Colors.grey.shade900
                                    : Colors.white,
                                borderRadius: BorderRadius.circular(16),
                                border: Border.all(
                                  color: isWork
                                      ? Theme.of(context)
                                          .primaryColor
                                          .withOpacity(0.2)
                                      : Colors.greenAccent.withOpacity(0.4),
                                  width: 1,
                                ),
                                boxShadow: [
                                  BoxShadow(
                                    color: Colors.black.withOpacity(0.04),
                                    blurRadius: 10,
                                    offset: const Offset(0, 3),
                                  ),
                                ],
                              ),
                              child: Row(
                                children: [
                                  Container(
                                    padding: const EdgeInsets.all(10),
                                    decoration: BoxDecoration(
                                      color: isWork
                                          ? AppColors.pastelRed.withOpacity(0.2)
                                          : AppColors.pastelGreen
                                              .withOpacity(0.2),
                                      shape: BoxShape.circle,
                                    ),
                                    child: Icon(
                                      isWork ? Icons.work : Icons.coffee,
                                      color: isWork
                                          ? AppColors.pastelRed
                                          : AppColors.pastelGreen,
                                      size: 20,
                                    ),
                                  ),
                                  const SizedBox(width: 16),
                                  Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        '${session.durationMinutes} min',
                                        style: GoogleFonts.outfit(
                                          fontSize: 16,
                                          fontWeight: FontWeight.w600,
                                          color: isDark
                                              ? Colors.white
                                              : AppColors.textDark,
                                        ),
                                      ),
                                      Text(
                                        isWork ? 'Work Session' : 'Break',
                                        style: GoogleFonts.outfit(
                                          fontSize: 12,
                                          color: Colors.grey,
                                        ),
                                      ),
                                    ],
                                  ),
                                  const Spacer(),
                                  Text(
                                    DateFormat('h:mm a')
                                        .format(session.timestamp),
                                    style: GoogleFonts.outfit(
                                      fontSize: 14,
                                      color: Colors.grey,
                                      fontWeight: FontWeight.w500,
                                    ),
                                  ),
                                ],
                              ),
                            );
                          },
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        );
      },
      loading: () => Scaffold(
        appBar: AppBar(
          title: const Text('Productivity Stats'),
        ),
        body: const Center(child: CircularProgressIndicator()),
      ),
      error: (error, stack) => Scaffold(
        appBar: AppBar(
          title: const Text('Productivity Stats'),
        ),
        body: Center(
          child: Text(
            'Failed to load sessions',
            style: GoogleFonts.outfit(color: Colors.red),
          ),
        ),
      ),
    );
  }
}

class _StatCard extends StatelessWidget {
  const _StatCard({
    required this.label,
    required this.value,
    required this.backgroundColor,
    required this.textColor,
  });

  final String label;
  final String value;
  final Color backgroundColor;
  final Color textColor;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 8),
      decoration: BoxDecoration(
        color: backgroundColor,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        children: [
          Text(
            label,
            style: GoogleFonts.outfit(
              fontSize: 12,
              color: Colors.grey,
              fontWeight: FontWeight.w500,
            ),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 8),
          Text(
            value,
            style: GoogleFonts.outfit(
              fontSize: 16,
              fontWeight: FontWeight.bold,
              color: textColor,
            ),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }
}

class _ChartPoint {
  const _ChartPoint(this.label, this.value);

  final String label;
  final double value;
}

class _SimpleLineChart extends StatelessWidget {
  const _SimpleLineChart({
    super.key,
    required this.points,
    required this.accentColor,
  });

  final List<_ChartPoint> points;
  final Color accentColor;

  @override
  Widget build(BuildContext context) {
    return CustomPaint(
      size: const Size(double.infinity, 200),
      painter: _LineChartPainter(points: points, strokeColor: accentColor),
    );
  }
}

class _LineChartPainter extends CustomPainter {
  const _LineChartPainter({
    required this.points,
    required this.strokeColor,
  });

  final List<_ChartPoint> points;
  final Color strokeColor;

  @override
  void paint(Canvas canvas, Size size) {
    if (points.isEmpty) return;

    final paint = Paint()
      ..color = strokeColor
      ..style = PaintingStyle.stroke
      ..strokeWidth = 3
      ..strokeCap = StrokeCap.round;

    final fillPaint = Paint()
      ..color = strokeColor.withOpacity(0.15)
      ..style = PaintingStyle.fill;

    final maxValue = math.max(1, points.map((p) => p.value).reduce(math.max));
    final stepX = size.width / (points.length - 1).clamp(1, double.infinity);

    final path = Path();
    final fillPath = Path();
    for (var i = 0; i < points.length; i++) {
      final x = i * stepX;
      final normalized = points[i].value / maxValue;
      final y = size.height - (normalized * size.height);
      final point = Offset(x, y);

      if (i == 0) {
        path.moveTo(point.dx, point.dy);
        fillPath.moveTo(point.dx, size.height);
        fillPath.lineTo(point.dx, point.dy);
      } else {
        path.lineTo(point.dx, point.dy);
        fillPath.lineTo(point.dx, point.dy);
      }

      if (i == points.length - 1) {
        fillPath.lineTo(point.dx, size.height);
        fillPath.close();
      }
    }

    canvas.drawPath(fillPath, fillPaint);
    canvas.drawPath(path, paint);
  }

  @override
  bool shouldRepaint(covariant _LineChartPainter oldDelegate) {
    return oldDelegate.points != points ||
        oldDelegate.strokeColor != strokeColor;
  }
}

extension on StatsScreen {
  void _showChartModal(
      BuildContext context, ChartPeriod period, List<Session> sessions) {
    final data = _chartDataForPeriod(period, sessions);
    final title = _chartTitle(period);
    final accent = Theme.of(context).primaryColor;
    final chartLabelColor = Theme.of(context).brightness == Brightness.dark
        ? Colors.grey.shade300
        : Colors.grey.shade600;

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 24.0),
        child: Container(
          decoration: BoxDecoration(
            color: Theme.of(context).cardColor,
            borderRadius: BorderRadius.circular(24),
          ),
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                title,
                style: GoogleFonts.outfit(
                  fontSize: 20,
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(height: 20),
              _SimpleLineChart(points: data, accentColor: accent),
              const SizedBox(height: 12),
              Row(
                children: data
                    .map(
                      (point) => Expanded(
                        child: Text(
                          point.label,
                          textAlign: TextAlign.center,
                          style: GoogleFonts.outfit(
                              fontSize: 12, color: chartLabelColor),
                        ),
                      ),
                    )
                    .toList(),
              ),
              const SizedBox(height: 16),
              Text(
                'Scroll through your focus streak to stay motivated.',
                style: GoogleFonts.outfit(fontSize: 12, color: Colors.grey),
              ),
            ],
          ),
        ),
      ),
    );
  }

  String _chartTitle(ChartPeriod period) {
    switch (period) {
      case ChartPeriod.daily:
        return 'Today’s Focus Rhythm';
      case ChartPeriod.weekly:
        return 'Last 7 Days';
      case ChartPeriod.monthly:
        return 'Last 4 Weeks';
    }
  }

  List<_ChartPoint> _chartDataForPeriod(
      ChartPeriod period, List<Session> sessions) {
    final now = DateTime.now();
    switch (period) {
      case ChartPeriod.daily:
        final start = now.subtract(const Duration(hours: 24));
        const bucketCount = 6;
        final buckets = List<double>.filled(bucketCount, 0);
        final labels = List.generate(
            bucketCount, (index) => '${index * 4}-${index * 4 + 3}h');
        for (var session in sessions) {
          if (session.timestamp.isBefore(start) ||
              session.timestamp.isAfter(now)) continue;
          final bucket =
              (session.timestamp.hour / 4).floor().clamp(0, bucketCount - 1);
          buckets[bucket] += session.durationMinutes;
        }
        return List.generate(
            bucketCount, (index) => _ChartPoint(labels[index], buckets[index]));
      case ChartPeriod.weekly:
        final start = now.subtract(const Duration(days: 6));
        final buckets = List<double>.filled(7, 0);
        final labels = List.generate(7,
            (index) => DateFormat.E().format(start.add(Duration(days: index))));
        for (var session in sessions) {
          if (session.timestamp.isBefore(start) ||
              session.timestamp.isAfter(now)) continue;
          final bucket = session.timestamp.difference(start).inDays.clamp(0, 6);
          buckets[bucket] += session.durationMinutes;
        }
        return List.generate(
            7, (index) => _ChartPoint(labels[index], buckets[index]));
      case ChartPeriod.monthly:
        final start = now.subtract(const Duration(days: 27));
        const weekCount = 4;
        final buckets = List<double>.filled(weekCount, 0);
        final labels = List.generate(weekCount, (index) => 'W${index + 1}');
        for (var session in sessions) {
          if (session.timestamp.isBefore(start) ||
              session.timestamp.isAfter(now)) continue;
          final bucket = (session.timestamp.difference(start).inDays / 7)
              .floor()
              .clamp(0, weekCount - 1);
          buckets[bucket] += session.durationMinutes;
        }
        return List.generate(
            weekCount, (index) => _ChartPoint(labels[index], buckets[index]));
    }
  }
}
