import 'package:flutter/material.dart';

/// Vector brand mark for Gastos: a Peso sign (₱) cracked in half like the heartbreak emoji (💔).
class BrokenPesoIcon extends StatelessWidget {
  const BrokenPesoIcon({super.key, this.size = 28, this.color});

  final double size;
  final Color? color;

  @override
  Widget build(BuildContext context) {
    final resolvedColor = color ?? Theme.of(context).colorScheme.primary;
    return SizedBox(
      width: size,
      height: size,
      child: CustomPaint(painter: _BrokenPesoPainter(color: resolvedColor)),
    );
  }
}

class _BrokenPesoPainter extends CustomPainter {
  const _BrokenPesoPainter({required this.color});

  final Color color;

  Path _buildPesoPath(Size size) {
    final w = size.width;
    final h = size.height;
    final stemLeft = w * 0.28;
    final stemRight = w * 0.43;
    final top = h * 0.10;
    final bottom = h * 0.90;
    final bowlBottom = h * 0.56;
    final bowlOuterRight = w * 0.78;
    final bowlInnerRight = w * 0.62;
    final bowlTopInner = h * 0.23;
    final bowlBottomInner = h * 0.43;

    // Outer P silhouette
    final outerP = Path()
      ..moveTo(stemLeft, top)
      ..lineTo(w * 0.54, top)
      ..cubicTo(
        bowlOuterRight + w * 0.05,
        top,
        bowlOuterRight + w * 0.05,
        bowlBottom,
        w * 0.54,
        bowlBottom,
      )
      ..lineTo(stemRight, bowlBottom)
      ..lineTo(stemRight, bottom)
      ..lineTo(stemLeft, bottom)
      ..close();

    // Inner counter cutout of the P bowl
    final innerHole = Path()
      ..moveTo(stemRight, bowlTopInner)
      ..lineTo(w * 0.52, bowlTopInner)
      ..cubicTo(
        bowlInnerRight + w * 0.03,
        bowlTopInner,
        bowlInnerRight + w * 0.03,
        bowlBottomInner,
        w * 0.52,
        bowlBottomInner,
      )
      ..lineTo(stemRight, bowlBottomInner)
      ..close();

    var peso = Path.combine(PathOperation.difference, outerP, innerHole);

    // Double horizontal Peso bars across the bowl
    final bar1 = Path()
      ..addRRect(
        RRect.fromRectAndRadius(
          Rect.fromLTWH(w * 0.14, h * 0.25, w * 0.72, h * 0.085),
          Radius.circular(h * 0.04),
        ),
      );
    final bar2 = Path()
      ..addRRect(
        RRect.fromRectAndRadius(
          Rect.fromLTWH(w * 0.14, h * 0.39, w * 0.72, h * 0.085),
          Radius.circular(h * 0.04),
        ),
      );

    peso = Path.combine(PathOperation.union, peso, bar1);
    peso = Path.combine(PathOperation.union, peso, bar2);
    return peso;
  }

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;
    final peso = _buildPesoPath(size);

    // Jagged lightning-bolt split path running vertically through the Peso sign
    final leftMask = Path()
      ..moveTo(0, 0)
      ..lineTo(w * 0.50, 0)
      ..lineTo(w * 0.42, h * 0.26)
      ..lineTo(w * 0.55, h * 0.42)
      ..lineTo(w * 0.40, h * 0.62)
      ..lineTo(w * 0.50, h * 0.78)
      ..lineTo(w * 0.44, h)
      ..lineTo(0, h)
      ..close();

    final rightMask = Path()
      ..moveTo(w, 0)
      ..lineTo(w * 0.50, 0)
      ..lineTo(w * 0.42, h * 0.26)
      ..lineTo(w * 0.55, h * 0.42)
      ..lineTo(w * 0.40, h * 0.62)
      ..lineTo(w * 0.50, h * 0.78)
      ..lineTo(w * 0.44, h)
      ..lineTo(w, h)
      ..close();

    final leftHalf = Path.combine(PathOperation.intersect, peso, leftMask);
    final rightHalf = Path.combine(PathOperation.intersect, peso, rightMask);

    final paint = Paint()
      ..color = color
      ..style = PaintingStyle.fill
      ..isAntiAlias = true;

    // Slight heartbreak separation & outward tilt
    canvas.save();
    canvas.translate(-w * 0.035, 0);
    canvas.translate(w * 0.45, h * 0.50);
    canvas.rotate(-0.07);
    canvas.translate(-w * 0.45, -h * 0.50);
    canvas.drawPath(leftHalf, paint);
    canvas.restore();

    canvas.save();
    canvas.translate(w * 0.04, h * 0.015);
    canvas.translate(w * 0.55, h * 0.50);
    canvas.rotate(0.08);
    canvas.translate(-w * 0.55, -h * 0.50);
    canvas.drawPath(rightHalf, paint);
    canvas.restore();
  }

  @override
  bool shouldRepaint(covariant _BrokenPesoPainter oldDelegate) {
    return oldDelegate.color != color;
  }
}
