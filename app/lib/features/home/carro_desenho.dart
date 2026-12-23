import 'package:flutter/material.dart';

import '../../theme/app_colors.dart';

/// Desenho do carro no cartão da quilometragem (na cor do tema).
class CarroDesenho extends StatelessWidget {
  const CarroDesenho({super.key});

  @override
  Widget build(BuildContext context) =>
      ExcludeSemantics(child: AspectRatio(aspectRatio: 330 / 106, child: CustomPaint(painter: _CarroPainter(AppColors.brilho))));
}

class _CarroPainter extends CustomPainter {
  _CarroPainter(this.brilho);
  final Brightness brilho; // só para redesenhar ao trocar o tema

  @override
  void paint(Canvas canvas, Size size) {
    canvas.scale(size.width / 330);
    final lata = Paint()..color = AppColors.accent;
    final vidro = Paint()..color = AppColors.brilho == Brightness.light ? AppColors.bg : AppColors.bg;
    final escuro = Paint()..color = AppColors.brilho == Brightness.light ? AppColors.text : const Color(0xFF0B1F1A);
    final calota = Paint()..color = AppColors.brilho == Brightness.light ? AppColors.surface : AppColors.text;
    canvas.drawPath(
      Path()
        ..moveTo(12, 82)
        ..relativeCubicTo(-3, -18, 4, -27, 24, -31)
        ..relativeLineTo(44, -7)
        ..relativeCubicTo(22, -18, 44, -27, 78, -27)
        ..relativeCubicTo(38, 0, 62, 9, 86, 29)
        ..relativeLineTo(44, 7)
        ..relativeCubicTo(22, 4, 30, 13, 29, 29)
        ..close(),
      lata,
    );
    canvas.drawPath(
      Path()
        ..moveTo(96, 45)
        ..relativeCubicTo(18, -14, 34, -19, 56, -19)
        ..relativeLineTo(0, 20)
        ..close()
        ..moveTo(164, 26)
        ..relativeCubicTo(28, 0, 46, 6, 62, 21)
        ..relativeLineTo(-62, -1)
        ..close(),
      vidro,
    );
    canvas.drawRRect(RRect.fromLTRBR(172, 54, 188, 58, const Radius.circular(2)), vidro);
    canvas.drawRRect(RRect.fromLTRBR(13, 63, 27, 71, const Radius.circular(3)), vidro);
    canvas.drawRRect(RRect.fromLTRBR(302, 62, 315, 69, const Radius.circular(3)), vidro);
    for (final x in const [76.0, 252.0]) {
      canvas.drawCircle(Offset(x, 82), 21, escuro);
      canvas.drawCircle(Offset(x, 82), 9, calota);
    }
  }

  @override
  bool shouldRepaint(covariant _CarroPainter old) => old.brilho != brilho;
}
