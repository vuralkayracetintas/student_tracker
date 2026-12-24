import 'package:material_ui/material_ui.dart';

import 'theme.dart';

/// The rising line of the finance and report cards.
class TrendArt extends StatelessWidget {
  const TrendArt({super.key});
  @override
  Widget build(BuildContext context) => CustomPaint(
    size: const Size(104, 88),
    painter: _TrendPainter(AppColors.of(context).cardInk),
  );
}

class _TrendPainter extends CustomPainter {
  const _TrendPainter(this.color);
  final Color color;
  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width, h = size.height;
    canvas.drawPath(
      Path()
        ..moveTo(w * .12, h * .95)
        ..lineTo(w * .42, h * .56)
        ..lineTo(w * .6, h * .74)
        ..lineTo(w * .97, h * .06)
        ..moveTo(w * .68, h * .12)
        ..lineTo(w * .97, h * .06)
        ..lineTo(w * .97, h * .4),
      Paint()
        ..color = color
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2.6
        ..strokeCap = StrokeCap.round
        ..strokeJoin = StrokeJoin.round,
    );
  }

  @override
  bool shouldRepaint(_TrendPainter old) => old.color != color;
}
