import 'package:material_ui/material_ui.dart';

import '../../../design_system/theme.dart';

enum Mark { underline, rays, arrow }

class InkMark extends StatelessWidget {
  const InkMark(this.mark, this.color, this.width, this.height, {super.key});

  final Mark mark;
  final Color color;
  final double width, height;

  @override
  Widget build(BuildContext context) =>
      CustomPaint(painter: _InkPainter(mark, color), size: Size(width, height));
}

class _InkPainter extends CustomPainter {
  const _InkPainter(this.mark, this.color);

  final Mark mark;
  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = mark == Mark.arrow ? 2 : 2.6
      ..strokeCap = StrokeCap.round;
    final w = size.width, h = size.height;
    final path = Path();
    switch (mark) {
      case Mark.underline:
        path
          ..moveTo(2, h * .6)
          ..quadraticBezierTo(w * .5, -1, w - 2, h * .4)
          ..quadraticBezierTo(w * .45, h * .25, w * .16, h - 1);
      case Mark.rays:
        path
          ..moveTo(3, h * .65)
          ..lineTo(1, 2)
          ..moveTo(w * .42, h * .65)
          ..lineTo(w * .61, 2)
          ..moveTo(w * .62, h - 1)
          ..lineTo(w - 1, h * .7);
      case Mark.arrow:
        path
          ..moveTo(1, 4)
          ..quadraticBezierTo(w * .54, -8, w * .77, h - 2)
          ..moveTo(w * .55, h * .68)
          ..lineTo(w * .77, h - 2)
          ..lineTo(w - 1, h * .61);
    }
    canvas.drawPath(path, paint);
  }

  @override
  bool shouldRepaint(_InkPainter old) => old.color != color || old.mark != mark;
}

class ProgramBackground extends CustomPainter {
  const ProgramBackground(this.color);
  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    canvas.scale(size.width / 358, size.height / 185);
    final path = Path()
      ..moveTo(35, 7)
      ..cubicTo(96, -2, 166, 29, 248, 10)
      ..cubicTo(308, -5, 355, -8, 356, 42)
      ..lineTo(358, 143)
      ..quadraticBezierTo(358, 181, 319, 183)
      ..cubicTo(238, 191, 202, 173, 134, 178)
      ..cubicTo(79, 182, 3, 198, 2, 151)
      ..lineTo(1, 45)
      ..quadraticBezierTo(0, 7, 35, 7)
      ..close();
    canvas.drawPath(path, Paint()..color = color);
  }

  @override
  bool shouldRepaint(ProgramBackground old) => old.color != color;
}

// Draw the three covers, page edges and ribbon independently of the card size.
class BookStack extends CustomPainter {
  const BookStack();

  @override
  void paint(Canvas canvas, Size size) {
    canvas.scale(size.width / 132, size.height / 134);
    const colors = AppColors.light;
    final pen = Paint()
      ..color = colors.cardInk
      ..style = PaintingStyle.stroke
      ..strokeWidth = 3
      ..strokeJoin = StrokeJoin.round
      ..strokeCap = StrokeCap.round;
    void shape(Path path, Color fill) {
      canvas.drawPath(path, Paint()..color = fill);
      canvas.drawPath(path, pen);
    }

    void book(double x, double y, Color cover) {
      canvas.save();
      canvas.translate(x, y);
      shape(
        Path()
          ..moveTo(1, 15)
          ..lineTo(77, 1)
          ..lineTo(116, 19)
          ..lineTo(115, 43)
          ..lineTo(38, 58)
          ..lineTo(1, 40)
          ..close(),
        cover,
      );
      shape(
        Path()
          ..moveTo(39, 34)
          ..lineTo(114, 20)
          ..quadraticBezierTo(111, 29, 114, 39)
          ..lineTo(39, 54)
          ..quadraticBezierTo(35, 44, 39, 34)
          ..close(),
        colors.paper,
      );
      final pages = Paint()
        ..color = colors.edge
        ..strokeWidth = 1.5;
      for (final dy in [0.0, 5.0]) {
        canvas.drawLine(Offset(44, 41 + dy), Offset(109, 28 + dy), pages);
      }
      shape(
        Path()
          ..moveTo(1, 15)
          ..lineTo(77, 1)
          ..lineTo(118, 19)
          ..lineTo(39, 35)
          ..close(),
        cover,
      );
      canvas.drawLine(
        const Offset(12, 17),
        const Offset(76, 5),
        Paint()
          ..color = colors.paper.withValues(alpha: .65)
          ..strokeWidth = 2,
      );
      canvas.restore();
    }

    book(6, 73, colors.mint);
    book(3, 47, colors.pink);
    book(8, 21, colors.sun);
    shape(
      Path()
        ..moveTo(84, 57)
        ..quadraticBezierTo(95, 51, 95, 58)
        ..lineTo(93, 81)
        ..lineTo(87, 75)
        ..lineTo(81, 81)
        ..close(),
      colors.pink,
    );
    canvas.drawPath(
      Path()
        ..moveTo(47, 20)
        ..lineTo(41, 12)
        ..moveTo(62, 16)
        ..lineTo(63, 4)
        ..moveTo(76, 16)
        ..lineTo(82, 8),
      pen,
    );
  }

  @override
  bool shouldRepaint(BookStack old) => false;
}
