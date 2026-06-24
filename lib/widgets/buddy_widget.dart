import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/app_provider.dart';
import '../utils/constants.dart';

class BuddyWidget extends StatefulWidget {
  const BuddyWidget({super.key});

  @override
  State<BuddyWidget> createState() => _BuddyWidgetState();
}

class _BuddyWidgetState extends State<BuddyWidget> with TickerProviderStateMixin {
  late AnimationController _bounceController;
  late AnimationController _blinkController;
  late AnimationController _speakController;

  late Animation<double> _bounceAnimation;
  late Animation<double> _blinkAnimation;
  late Animation<double> _speakAnimation;

  @override
  void initState() {
    super.initState();

    // Floating bounce animation to make the robot feel alive and lightweight
    _bounceController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 3),
    )..repeat(reverse: true);

    _bounceAnimation = Tween<double>(begin: 0.0, end: -10.0).animate(
      CurvedAnimation(parent: _bounceController, curve: Curves.easeInOut),
    );

    // Blinking eye animation loops every 4 seconds
    _blinkController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 150),
    );

    _blinkAnimation = Tween<double>(begin: 1.0, end: 0.0).animate(
      CurvedAnimation(parent: _blinkController, curve: Curves.easeInOut),
    );

    _startBlinkTimer();

    // Speaking mouth animation triggers during reading state
    _speakController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 250),
    );

    _speakAnimation = Tween<double>(begin: 0.15, end: 1.0).animate(
      CurvedAnimation(parent: _speakController, curve: Curves.easeInOut),
    );
  }

  void _startBlinkTimer() async {
    while (mounted) {
      await Future.delayed(const Duration(seconds: 4));
      if (mounted) {
        await _blinkController.forward();
        await _blinkController.reverse();
      }
    }
  }

  @override
  void dispose() {
    _bounceController.dispose();
    _blinkController.dispose();
    _speakController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final appProvider = Provider.of<AppProvider>(context);
    final mood = appProvider.buddyMood;

    // Control speak animation based on state
    if (mood == BuddyMood.reading) {
      if (!_speakController.isAnimating) {
        _speakController.repeat(reverse: true);
      }
    } else {
      if (_speakController.isAnimating) {
        _speakController.stop();
        _speakController.reset();
      }
    }

    return AnimatedBuilder(
      animation: Listenable.merge([_bounceController, _blinkController, _speakController]),
      builder: (context, child) {
        return Transform.translate(
          offset: Offset(0, _bounceAnimation.value),
          child: CustomPaint(
            size: const Size(180, 200),
            painter: RobotPainter(
              mood: mood,
              blinkVal: _blinkAnimation.value,
              speakVal: _speakAnimation.value,
            ),
          ),
        );
      },
    );
  }
}

class RobotPainter extends CustomPainter {
  final BuddyMood mood;
  final double blinkVal;
  final double speakVal;

  RobotPainter({
    required this.mood,
    required this.blinkVal,
    required this.speakVal,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final double w = size.width;
    final double h = size.height;

    // Paints
    final Paint metalPaint = Paint()
      ..shader = AppConstants.buddyGradient.createShader(
        Rect.fromLTWH(0, 0, w, h),
      )
      ..style = PaintingStyle.fill;

    final Paint darkMetalPaint = Paint()
      ..color = const Color(0xFF1E5FBF)
      ..style = PaintingStyle.fill;

    final Paint eyeGlowPaint = Paint()
      ..color = Colors.white
      ..style = PaintingStyle.fill;

    final Paint yellowPaint = Paint()
      ..color = AppConstants.accentColor
      ..style = PaintingStyle.fill;

    final Paint whiteStrokePaint = Paint()
      ..color = Colors.white
      ..strokeWidth = 5.0
      ..strokeCap = StrokeCap.round
      ..style = PaintingStyle.stroke;

    final Paint mouthPaint = Paint()
      ..color = Colors.white
      ..strokeWidth = 4.0
      ..strokeCap = StrokeCap.round
      ..style = PaintingStyle.stroke;

    final Paint gearPaint = Paint()
      ..color = mood == BuddyMood.happy 
          ? AppConstants.accentColor 
          : const Color(0xFFE8F1F5).withOpacity(0.3)
      ..strokeWidth = 3.5
      ..style = PaintingStyle.stroke;

    // 1. Draw Antenna
    final double antX = w / 2;
    final double antY = h * 0.15;
    canvas.drawLine(
      Offset(antX, antY),
      Offset(antX, antY + 20),
      Paint()
        ..color = const Color(0xFF90A4AE)
        ..strokeWidth = 6.0
        ..strokeCap = StrokeCap.round,
    );
    canvas.drawCircle(Offset(antX, antY - 2), 12.0, yellowPaint);
    
    // Draw glowing ring around antenna tip if reading or happy
    if (mood == BuddyMood.reading || mood == BuddyMood.happy) {
      canvas.drawCircle(
        Offset(antX, antY - 2), 
        20.0, 
        Paint()
          ..color = AppConstants.accentColor.withOpacity(0.3)
          ..style = PaintingStyle.fill,
      );
    }

    // 2. Draw Ears
    final double earW = 12.0;
    final double earH = 24.0;
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromLTWH(w * 0.15 - earW, h * 0.35 - earH / 2, earW, earH),
        const Radius.circular(4.0),
      ),
      darkMetalPaint,
    );
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromLTWH(w * 0.85, h * 0.35 - earH / 2, earW, earH),
        const Radius.circular(4.0),
      ),
      darkMetalPaint,
    );

    // 3. Draw Head (Rounded Rect)
    final double headW = w * 0.7;
    final double headH = h * 0.35;
    final double headX = (w - headW) / 2;
    final double headY = h * 0.2;
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromLTWH(headX, headY, headW, headH),
        const Radius.circular(24.0),
      ),
      metalPaint,
    );

    // Screen Border on head
    final double screenW = headW * 0.85;
    final double screenH = headH * 0.8;
    final double screenX = (w - screenW) / 2;
    final double screenY = headY + (headH - screenH) / 2;
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromLTWH(screenX, screenY, screenW, screenH),
        const Radius.circular(16.0),
      ),
      Paint()..color = const Color(0xFF0F3E8B)..style = PaintingStyle.fill,
    );

    // 4. Draw Eyes
    final double eyeRadius = 14.0;
    final double eyeOffsetY = headY + headH * 0.4;
    final double leftEyeX = w / 2 - headW * 0.24;
    final double rightEyeX = w / 2 + headW * 0.24;

    if (mood == BuddyMood.happy) {
      // Happy Eyes (^ ^)
      final Path leftEyePath = Path()
        ..moveTo(leftEyeX - eyeRadius, eyeOffsetY + 4)
        ..quadraticBezierTo(leftEyeX, eyeOffsetY - eyeRadius + 4, leftEyeX + eyeRadius, eyeOffsetY + 4);
      final Path rightEyePath = Path()
        ..moveTo(rightEyeX - eyeRadius, eyeOffsetY + 4)
        ..quadraticBezierTo(rightEyeX, eyeOffsetY - eyeRadius + 4, rightEyeX + eyeRadius, eyeOffsetY + 4);
      
      canvas.drawPath(leftEyePath, whiteStrokePaint);
      canvas.drawPath(rightEyePath, whiteStrokePaint);
    } else if (mood == BuddyMood.sad) {
      // Sad Eyes (\ /)
      canvas.drawLine(
        Offset(leftEyeX - eyeRadius + 3, eyeOffsetY - 5),
        Offset(leftEyeX + eyeRadius - 3, eyeOffsetY + 5),
        whiteStrokePaint,
      );
      canvas.drawLine(
        Offset(rightEyeX - eyeRadius + 3, eyeOffsetY + 5),
        Offset(rightEyeX + eyeRadius - 3, eyeOffsetY - 5),
        whiteStrokePaint,
      );
    } else {
      // Normal blinking eyes
      canvas.save();
      canvas.scale(1.0, blinkVal);
      final double dy = eyeOffsetY * (1.0 - blinkVal);
      canvas.translate(0, dy);

      canvas.drawCircle(Offset(leftEyeX, eyeOffsetY), eyeRadius, eyeGlowPaint);
      canvas.drawCircle(Offset(rightEyeX, eyeOffsetY), eyeRadius, eyeGlowPaint);
      
      // Pupils (center-focused)
      canvas.drawCircle(Offset(leftEyeX, eyeOffsetY), 5.0, darkMetalPaint);
      canvas.drawCircle(Offset(rightEyeX, eyeOffsetY), 5.0, darkMetalPaint);
      
      canvas.restore();
    }

    // 5. Draw Mouth
    final double mouthY = headY + headH * 0.75;
    final double mouthX = w / 2;

    if (mood == BuddyMood.happy) {
      // Happy open smile
      final Path mouthPath = Path()
        ..moveTo(mouthX - 16, mouthY - 4)
        ..quadraticBezierTo(mouthX, mouthY + 12, mouthX + 16, mouthY - 4)
        ..close();
      canvas.drawPath(mouthPath, Paint()..color = AppConstants.accentColor..style = PaintingStyle.fill);
    } else if (mood == BuddyMood.sad) {
      // Frown
      final Path mouthPath = Path()
        ..moveTo(mouthX - 12, mouthY + 4)
        ..quadraticBezierTo(mouthX, mouthY - 4, mouthX + 12, mouthY + 4);
      canvas.drawPath(mouthPath, mouthPaint);
    } else if (mood == BuddyMood.reading) {
      // Speaking waveform ellipse
      final double mouthHeight = 8.0 * speakVal;
      canvas.drawOval(
        Rect.fromCenter(center: Offset(mouthX, mouthY), width: 24, height: mouthHeight + 2),
        Paint()..color = AppConstants.accentColor..style = PaintingStyle.fill,
      );
    } else {
      // Neutral friendly curve
      final Path mouthPath = Path()
        ..moveTo(mouthX - 12, mouthY - 2)
        ..quadraticBezierTo(mouthX, mouthY + 6, mouthX + 12, mouthY - 2);
      canvas.drawPath(mouthPath, mouthPaint);
    }

    // 6. Draw Neck & Body
    final double neckW = 20.0;
    final double neckH = 10.0;
    canvas.drawRect(
      Rect.fromLTWH((w - neckW) / 2, headY + headH, neckW, neckH),
      darkMetalPaint,
    );

    // Chest / Body
    final double bodyW = w * 0.55;
    final double bodyH = h * 0.35;
    final double bodyX = (w - bodyW) / 2;
    final double bodyY = headY + headH + neckH;

    canvas.drawRRect(
      RRect.fromRectAndCorners(
        Rect.fromLTWH(bodyX, bodyY, bodyW, bodyH),
        topLeft: const Radius.circular(16.0),
        topRight: const Radius.circular(16.0),
        bottomLeft: const Radius.circular(8.0),
        bottomRight: const Radius.circular(8.0),
      ),
      metalPaint,
    );

    // Glowing Chest Panel / Gear Slot
    final double panelSize = bodyH * 0.6;
    final double panelX = (w - panelSize) / 2;
    final double panelY = bodyY + (bodyH - panelSize) / 2;
    canvas.drawCircle(
      Offset(w / 2, bodyY + bodyH / 2),
      panelSize / 2,
      Paint()..color = const Color(0xFF0F3E8B)..style = PaintingStyle.fill,
    );

    // Draw the Gear (representing Pip's lost gear)
    final double gearCX = w / 2;
    final double gearCY = bodyY + bodyH / 2;
    final double outerR = panelSize * 0.35;
    final double innerR = panelSize * 0.18;

    canvas.drawCircle(Offset(gearCX, gearCY), outerR, gearPaint);
    canvas.drawCircle(Offset(gearCX, gearCY), innerR, gearPaint);

    // Draw Gear teeth
    final int toothCount = 8;
    for (int i = 0; i < toothCount; i++) {
      final double angle = (i * 2 * math.pi) / toothCount;
      final double toothX1 = gearCX + math.cos(angle) * (outerR - 2);
      final double toothY1 = gearCY + math.sin(angle) * (outerR - 2);
      final double toothX2 = gearCX + math.cos(angle) * (outerR + 5);
      final double toothY2 = gearCY + math.sin(angle) * (outerR + 5);

      canvas.drawLine(
        Offset(toothX1, toothY1),
        Offset(toothX2, toothY2),
        gearPaint..strokeWidth = 4.0,
      );
    }
  }

  @override
  bool shouldRepaint(covariant RobotPainter oldDelegate) {
    return oldDelegate.mood != mood ||
        oldDelegate.blinkVal != blinkVal ||
        oldDelegate.speakVal != speakVal;
  }
}
