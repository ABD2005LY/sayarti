import 'package:material_ui/material_ui.dart';

/// A camera-style frame with corner brackets.
///
/// It stands in for the live camera until mobile_scanner is added with the
/// real scan flow (T-024), so the screen already has its final layout.
class Viewfinder extends StatelessWidget {
  /// Creates the frame; it fills the space it is given.
  const new({super.key});

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return DecoratedBox(
      decoration: BoxDecoration(
        color: scheme.inverseSurface,
        borderRadius: BorderRadius.circular(28),
      ),
      child: CustomPaint(
        painter: _CornersPainter(color: scheme.tertiary),
        child: Center(
          child: Icon(
            Icons.qr_code_2,
            size: 96,
            color: scheme.onInverseSurface.withValues(alpha: 0.6),
          ),
        ),
      ),
    );
  }
}

/// Draws an L-shaped bracket in each corner.
class _CornersPainter extends CustomPainter {
  const new({required this.color});

  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color
      ..strokeWidth = 5
      ..strokeCap = StrokeCap.round
      ..style = PaintingStyle.stroke;
    final inset = size.shortestSide * 0.12;
    final arm = size.shortestSide * 0.16;
    final left = inset;
    final top = inset;
    final right = size.width - inset;
    final bottom = size.height - inset;
    final path = Path()
      ..moveTo(left, top + arm)
      ..lineTo(left, top)
      ..lineTo(left + arm, top)
      ..moveTo(right - arm, top)
      ..lineTo(right, top)
      ..lineTo(right, top + arm)
      ..moveTo(right, bottom - arm)
      ..lineTo(right, bottom)
      ..lineTo(right - arm, bottom)
      ..moveTo(left + arm, bottom)
      ..lineTo(left, bottom)
      ..lineTo(left, bottom - arm);
    canvas.drawPath(path, paint);
  }

  @override
  bool shouldRepaint(_CornersPainter oldDelegate) => oldDelegate.color != color;
}
