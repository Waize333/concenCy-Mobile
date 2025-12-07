import 'dart:math';
import 'package:flutter/material.dart';
import '../../../common/theme/app_theme.dart';

class CircularTimerInput extends StatefulWidget {
  final int totalSeconds;
  final int maxMinutes;
  final bool isRunning;
  final Function(int minutes) onDurationChanged;

  const CircularTimerInput({
    super.key,
    required this.totalSeconds,
    required this.maxMinutes,
    required this.isRunning,
    required this.onDurationChanged,
  });

  @override
  State<CircularTimerInput> createState() => _CircularTimerInputState();
}

class _CircularTimerInputState extends State<CircularTimerInput> {
  void _handlePanUpdate(DragUpdateDetails details, Size size) {
    if (widget.isRunning) return;

    final center = Offset(size.width / 2, size.height / 2);
    final touchPosition = details.localPosition;
    final vector = touchPosition - center;
    
    // Calculate angle in radians (0 is at 3 o'clock, positive clockwise)
    double angle = atan2(vector.dy, vector.dx);
    
    // Convert to 0-2PI range starting from top (12 o'clock)
    // atan2 returns -PI to PI. 
    // -PI/2 is top.
    
    // Adjust so 0 is at top
    angle += pi / 2;
    if (angle < 0) angle += 2 * pi;

    // Calculate percentage (0.0 to 1.0)
    double percentage = angle / (2 * pi);
    
    // Map to minutes (0 to 60)
    int minutes = (percentage * 60).round();
    if (minutes == 0) minutes = 60; // Handle the 12 o'clock case
    
    // Snap to 1 minute increments
    if (minutes == 0) minutes = 1; // Minimum 1 minute

    widget.onDurationChanged(minutes);
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onPanUpdate: (details) => _handlePanUpdate(details, const Size(280, 280)),
      child: CustomPaint(
        size: const Size(280, 280),
        painter: _TimerPainter(
          totalSeconds: widget.totalSeconds,
          maxMinutes: widget.maxMinutes,
          color: Theme.of(context).primaryColor,
          backgroundColor: Theme.of(context).brightness == Brightness.dark 
              ? Colors.white.withOpacity(0.1) 
              : Colors.white.withOpacity(0.3),
        ),
        child: SizedBox(
          width: 280,
          height: 280,
          child: Center(
            child: Text(
              '${(widget.totalSeconds / 60).floor().toString().padLeft(2, '0')}:${(widget.totalSeconds % 60).toString().padLeft(2, '0')}',
              style: Theme.of(context).textTheme.displayLarge?.copyWith(
                fontSize: 64,
                fontWeight: FontWeight.w300,
                fontFeatures: [const FontFeature.tabularFigures()],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _TimerPainter extends CustomPainter {
  final int totalSeconds;
  final int maxMinutes;
  final Color color;
  final Color backgroundColor;

  _TimerPainter({
    required this.totalSeconds,
    required this.maxMinutes,
    required this.color,
    required this.backgroundColor,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final radius = size.width / 2;
    final strokeWidth = 12.0;

    // Draw background circle
    final bgPaint = Paint()
      ..color = backgroundColor
      ..style = PaintingStyle.stroke
      ..strokeWidth = strokeWidth;

    canvas.drawCircle(center, radius - strokeWidth / 2, bgPaint);

    // Draw progress arc
    final progressPaint = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round
      ..strokeWidth = strokeWidth;

    // Calculate sweep angle based on minutes (assuming 60 min max for full circle visual)
    // If totalSeconds > 3600, it wraps around, but let's just cap visual at 100%
    double percentage = totalSeconds / (60 * 60);
    if (percentage > 1.0) percentage = 1.0;
    
    final sweepAngle = 2 * pi * percentage;

    canvas.drawArc(
      Rect.fromCircle(center: center, radius: radius - strokeWidth / 2),
      -pi / 2, // Start from top
      sweepAngle,
      false,
      progressPaint,
    );

    // Draw handle (knob)
    final handleAngle = -pi / 2 + sweepAngle;
    final handleRadius = radius - strokeWidth / 2;
    final handleCenter = Offset(
      center.dx + handleRadius * cos(handleAngle),
      center.dy + handleRadius * sin(handleAngle),
    );

    final handlePaint = Paint()
      ..color = Colors.white
      ..style = PaintingStyle.fill;
      
    final handleBorderPaint = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2;

    canvas.drawCircle(handleCenter, strokeWidth, handlePaint);
    canvas.drawCircle(handleCenter, strokeWidth, handleBorderPaint);
  }

  @override
  bool shouldRepaint(covariant _TimerPainter oldDelegate) {
    return oldDelegate.totalSeconds != totalSeconds ||
           oldDelegate.color != color;
  }
}
