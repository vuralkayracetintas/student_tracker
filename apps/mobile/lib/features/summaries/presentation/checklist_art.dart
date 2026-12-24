import 'package:material_ui/material_ui.dart';

import '../../../design_system/theme.dart';

/// The notepad with two finished rows and a pencil on the D77 card.
class ChecklistArt extends StatelessWidget {
  const ChecklistArt({super.key});
  @override
  Widget build(BuildContext context) =>
      const CustomPaint(size: Size(92, 96), painter: _ChecklistPainter());
}

class _ChecklistPainter extends CustomPainter {
  const _ChecklistPainter();

  @override
  void paint(Canvas canvas, Size size) {
    canvas.scale(size.width / 92, size.height / 96);
    // The card is pastel in both themes, so the drawing keeps its colors.
    const colors = AppColors.light;
    final pen = Paint()
      ..color = colors.cardInk
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2.6
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;
    void shape(Path path, Color fill) {
      canvas.drawPath(path, Paint()..color = fill);
      canvas.drawPath(path, pen);
    }

    canvas.save();
    canvas.translate(4, 16);
    canvas.rotate(-.17);
    shape(
      Path()..addRRect(RRect.fromLTRBR(0, 4, 58, 76, const Radius.circular(5))),
      colors.paper,
    );
    for (var x = 8.0; x <= 50; x += 8.4) {
      canvas.drawArc(Rect.fromLTWH(x - 3, -2, 6, 11), 2.4, 4.6, false, pen);
    }
    for (final (row, done) in const [
      (18.0, true),
      (37.0, true),
      (56.0, false),
    ]) {
      canvas.drawRect(Rect.fromLTWH(8, row, 11, 11), pen);
      if (done) {
        canvas.drawPath(
          Path()
            ..moveTo(10, row + 5)
            ..lineTo(13, row + 9)
            ..lineTo(20, row - 1),
          pen,
        );
      }
      canvas.drawLine(Offset(27, row + 3), Offset(49, row + 3), pen);
      canvas.drawLine(
        Offset(27, row + 9),
        Offset(41, row + 9),
        Paint()
          ..color = colors.edge
          ..strokeWidth = 2.2
          ..strokeCap = StrokeCap.round,
      );
    }
    canvas.restore();

    canvas.save();
    canvas.translate(84, 24);
    canvas.rotate(.32);
    shape(Path()..addRect(const Rect.fromLTWH(-5, 0, 10, 46)), colors.pink);
    shape(
      Path()
        ..moveTo(-5, 46)
        ..lineTo(0, 59)
        ..lineTo(5, 46)
        ..close(),
      colors.paper,
    );
    canvas.drawLine(const Offset(-5, 7), const Offset(5, 7), pen);
    canvas.restore();
  }

  @override
  bool shouldRepaint(_ChecklistPainter old) => false;
}
