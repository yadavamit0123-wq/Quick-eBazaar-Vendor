import 'package:flutter/material.dart';
import 'package:sixvalley_vendor_app/helper/color_helper.dart';

class SplashPainterWidget extends CustomPainter {
  final Color color;
  SplashPainterWidget({required this.color});

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = ColorHelper.blendColors(Colors.white, color, 0.4).withValues(alpha: .15)
      ..style = PaintingStyle.fill
      ..strokeWidth = 2.0;
    final path = Path();

    path.moveTo(0, size.height * 0.375);
    path.quadraticBezierTo(size.width * 0.25, size.height * 0.25, size.width * 0.65, size.height * 0.6);
    path.quadraticBezierTo(size.width * 0.75, size.height * 0.65, size.width * 1.0, size.height * 0.60);
    path.lineTo(size.width, size.height);
    path.lineTo(0, size.height);

    canvas.drawPath(path, paint);
  }

  @override
  bool shouldRepaint(covariant SplashPainterWidget oldDelegate) {
    return oldDelegate.color != color;
  }
}
