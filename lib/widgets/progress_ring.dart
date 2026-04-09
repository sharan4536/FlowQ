import 'dart:math' as math;
import 'package:flutter/material.dart';
import '../theme.dart';

class ProgressRing extends StatefulWidget {
  final double progress; // 0.0 to 1.0
  final int consumed;
  final int goal;

  const ProgressRing({
    super.key,
    required this.progress,
    required this.consumed,
    required this.goal,
  });

  @override
  State<ProgressRing> createState() => _ProgressRingState();
}

class _ProgressRingState extends State<ProgressRing> with SingleTickerProviderStateMixin {
  late AnimationController _waveController;

  @override
  void initState() {
    super.initState();
    _waveController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 2),
    )..repeat();
  }

  @override
  void dispose() {
    _waveController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Container(
        width: 320,
        height: 320,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          color: Colors.white.withOpacity(0.5),
          boxShadow: [
            BoxShadow(
              color: AppTheme.primaryBlue.withOpacity(0.1),
              blurRadius: 30,
              spreadRadius: 10,
            )
          ],
        ),
        child: Padding(
          padding: const EdgeInsets.all(20.0),
          child: Stack(
            alignment: Alignment.center,
            children: [
              // Liquid Background
              ClipOval(
                child: TweenAnimationBuilder<double>(
                  tween: Tween<double>(begin: 0, end: widget.progress),
                  duration: const Duration(milliseconds: 1500),
                  curve: Curves.easeOutCubic,
                  builder: (context, fillValue, _) {
                    return AnimatedBuilder(
                      animation: _waveController,
                      builder: (context, _) {
                        return CustomPaint(
                          size: const Size(280, 280),
                          painter: _LiquidPainter(
                            fillValue,
                            _waveController.value,
                            AppTheme.primaryAqua.withOpacity(0.2),
                          ),
                        );
                      },
                    );
                  },
                ),
              ),
              // Outer Ring
              TweenAnimationBuilder<double>(
                tween: Tween<double>(begin: 0, end: widget.progress),
                duration: const Duration(milliseconds: 1500),
                curve: Curves.easeOutCubic,
                builder: (context, value, child) {
                  return SizedBox(
                    width: 280,
                    height: 280,
                    child: CircularProgressIndicator(
                      value: value,
                      strokeWidth: 20,
                      backgroundColor: AppTheme.glassWhite,
                      valueColor: const AlwaysStoppedAnimation<Color>(AppTheme.primaryAqua),
                      strokeCap: StrokeCap.round,
                    ),
                  );
                },
              ),
              // Text Content
              Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  TweenAnimationBuilder<double>(
                    tween: Tween<double>(begin: 0, end: widget.progress),
                    duration: const Duration(milliseconds: 1500),
                    curve: Curves.easeOutCubic,
                    builder: (context, value, child) {
                      final animatedConsumed = (value * widget.goal).toInt();
                      return Text(
                        '$animatedConsumed',
                        style: const TextStyle(
                          fontSize: 64,
                          fontWeight: FontWeight.w800,
                          color: AppTheme.backgroundDark,
                          letterSpacing: -1.5,
                        ),
                      );
                    },
                  ),
                  Text(
                    '/ ${widget.goal} ml',
                    style: TextStyle(
                      fontSize: 18,
                      color: AppTheme.backgroundDark.withOpacity(0.5),
                      fontWeight: FontWeight.w600,
                      letterSpacing: 1.2,
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _LiquidPainter extends CustomPainter {
  final double fillLevel;
  final double waveValue;
  final Color color;

  _LiquidPainter(this.fillLevel, this.waveValue, this.color);

  @override
  void paint(Canvas canvas, Size size) {
    if (fillLevel <= 0.0) return;

    final paint = Paint()
      ..color = color
      ..style = PaintingStyle.fill;

    final path = Path();
    final waterHeight = size.height * (1.0 - (fillLevel.clamp(0.0, 1.0)));
    
    path.moveTo(0, size.height);
    path.lineTo(0, waterHeight);
    
    // Draw the sine wave
    for (double i = 0; i <= size.width; i++) {
        // Amplitude decreases as it gets fuller
        final amplitude = (fillLevel > 0.95 || fillLevel < 0.05) ? 2.0 : 8.0;
        final dy = math.sin((i / size.width * 2 * math.pi) + (waveValue * 2 * math.pi)) * amplitude;
        path.lineTo(i, waterHeight + dy);
    }
    
    path.lineTo(size.width, size.height);
    path.close();

    canvas.drawPath(path, paint);
  }

  @override
  bool shouldRepaint(covariant _LiquidPainter oldDelegate) {
    return oldDelegate.fillLevel != fillLevel || oldDelegate.waveValue != waveValue;
  }
}
