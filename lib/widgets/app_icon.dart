import 'dart:math' as math;
import 'dart:typed_data';
import 'package:flutter/material.dart';

/// Squircle (superellipse) clipper matching Samsung One UI style.
class SquircleClipper extends CustomClipper<Path> {
  final double n;
  const SquircleClipper({this.n = 4.0});

  @override
  Path getClip(Size size) {
    final path = Path();
    final a = size.width / 2;
    final b = size.height / 2;
    final cx = a;
    final cy = b;
    const int steps = 80;
    const double twoPi = math.pi * 2;

    for (int i = 0; i <= steps; i++) {
      final double t = (i / steps) * twoPi;
      final double c = math.cos(t);
      final double s = math.sin(t);

      // math.pow returns num -> convert explicitly to double
      final double powC =
          math.pow(c.abs(), 2.0 / n).toDouble();
      final double powS =
          math.pow(s.abs(), 2.0 / n).toDouble();

      final double x = cx + a * (c < 0 ? -1.0 : 1.0) * powC;
      final double y = cy + b * (s < 0 ? -1.0 : 1.0) * powS;

      if (i == 0) {
        path.moveTo(x, y);
      } else {
        path.lineTo(x, y);
      }
    }
    path.close();
    return path;
  }

  @override
  bool shouldReclip(covariant SquircleClipper old) => old.n != n;
}

class AppIconWidget extends StatelessWidget {
  final Uint8List iconBytes;
  final double size;
  final double n;

  const AppIconWidget({
    super.key,
    required this.iconBytes,
    this.size = 56,
    this.n = 4.0,
  });

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: size,
      height: size,
      child: Stack(
        children: [
          Positioned.fill(
            child: Container(
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(size * 0.28),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.10),
                    blurRadius: size * 0.10,
                    offset: Offset(0, size * 0.03),
                  ),
                ],
              ),
            ),
          ),
          ClipPath(
            clipper: SquircleClipper(n: n),
            child: Container(
              color: Colors.white,
              child: Image.memory(
                iconBytes,
                width: size,
                height: size,
                fit: BoxFit.cover,
                filterQuality: FilterQuality.high,
                gaplessPlayback: true,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
