import 'package:flutter/material.dart';

import '../theme/app_colors.dart';

/// Gráfico de poucos períodos (meses/anos), com o número em cima de cada um.
/// Linha para taxas (km/L, preço); barras, que saem do zero, para dinheiro.
/// Tocar num período o escolhe. Valor nulo = sem dado (a linha pula).
class GraficoMeses extends StatelessWidget {
  final List<String> rotulos;
  final List<double?> valores;
  final String Function(double) texto;
  final int atual;
  final ValueChanged<int> onEscolher;
  final bool barras;
  const GraficoMeses({
    super.key,
    required this.rotulos,
    required this.valores,
    required this.texto,
    required this.atual,
    required this.onEscolher,
    this.barras = false,
  });

  @override
  Widget build(BuildContext context) => LayoutBuilder(
        builder: (context, c) => Semantics(
          label: [for (var i = 0; i < rotulos.length; i++) if (valores[i] != null) '${rotulos[i]} ${texto(valores[i]!)}'].join(', '),
          child: GestureDetector(
            behavior: HitTestBehavior.opaque,
            onTapUp: (e) => onEscolher((e.localPosition.dx / (c.maxWidth / rotulos.length)).floor().clamp(0, rotulos.length - 1)),
            child: SizedBox(
              height: 150,
              width: double.infinity,
              child: CustomPaint(painter: _Pintor(rotulos, valores, texto, atual, barras, AppColors.brilho)),
            ),
          ),
        ),
      );
}

class _Pintor extends CustomPainter {
  _Pintor(this.rotulos, this.valores, this.texto, this.atual, this.barras, this.brilho);
  final List<String> rotulos;
  final List<double?> valores;
  final String Function(double) texto;
  final int atual;
  final bool barras;
  final Brightness brilho;

  void _escreve(Canvas canvas, String s, Offset centroBase, double larguraMax, {bool forte = false, bool rotulo = false}) {
    final tp = TextPainter(
      text: TextSpan(
          text: s,
          style: TextStyle(
              fontFamily: 'Inter',
              fontSize: forte && !rotulo ? 14 : 12.5,
              fontWeight: forte ? FontWeight.w600 : FontWeight.w500,
              color: forte ? AppColors.text : AppColors.dim,
              fontFeatures: const [FontFeature.tabularFigures()])),
      textDirection: TextDirection.ltr,
      maxLines: 1,
    )..layout();
    final k = tp.width > larguraMax ? larguraMax / tp.width : 1.0; // número largo encolhe em vez de invadir o vizinho
    canvas.save();
    canvas.translate(centroBase.dx - tp.width * k / 2, centroBase.dy - tp.height * k);
    canvas.scale(k);
    tp.paint(canvas, Offset.zero);
    canvas.restore();
  }

  @override
  void paint(Canvas canvas, Size size) {
    final n = rotulos.length;
    if (n == 0) return;
    final passo = size.width / n;
    const topo = 24.0;
    final base = size.height - 24;
    for (var i = 0; i < n; i++) {
      _escreve(canvas, rotulos[i], Offset(passo * (i + .5), size.height), passo, forte: i == atual, rotulo: true);
    }
    final tem = [for (final v in valores) ?v];
    if (tem.isEmpty) return;
    final maior = tem.reduce((a, b) => a > b ? a : b), menor = tem.reduce((a, b) => a < b ? a : b);

    if (barras) {
      if (maior <= 0) return;
      for (var i = 0; i < n; i++) {
        final v = valores[i];
        if (v == null || v <= 0) continue;
        final h = (v / maior * (base - topo)).clamp(4.0, base - topo);
        final larg = passo * .62 > 46 ? 46.0 : passo * .62;
        final x = passo * (i + .5);
        canvas.drawRRect(RRect.fromRectAndCorners(Rect.fromLTWH(x - larg / 2, base - h, larg, h), topLeft: const Radius.circular(8), topRight: const Radius.circular(8), bottomLeft: const Radius.circular(3), bottomRight: const Radius.circular(3)),
            Paint()..color = i == atual ? AppColors.accent : AppColors.lineStrong);
        _escreve(canvas, texto(v), Offset(x, base - h - 4), passo - 3, forte: i == atual);
      }
      return;
    }

    final folga = maior == menor ? 1.0 : (maior - menor) * .25;
    double y(double v) => topo + (maior + folga * .2 - v) / (maior - menor + folga * 1.2) * (base - 22 - topo);
    final pontos = [for (var i = 0; i < n; i++) if (valores[i] != null) (i, Offset(passo * (i + .5), y(valores[i]!)))];
    final linha = Path()..moveTo(pontos.first.$2.dx, pontos.first.$2.dy);
    for (final p in pontos.skip(1)) {
      linha.lineTo(p.$2.dx, p.$2.dy);
    }
    if (pontos.length > 1) {
      canvas.drawPath(
          Path.from(linha)
            ..lineTo(pontos.last.$2.dx, base)
            ..lineTo(pontos.first.$2.dx, base)
            ..close(),
          Paint()..color = AppColors.accent.withValues(alpha: .10));
      canvas.drawPath(
          linha,
          Paint()
            ..color = AppColors.accent
            ..style = PaintingStyle.stroke
            ..strokeWidth = 3
            ..strokeJoin = StrokeJoin.round
            ..strokeCap = StrokeCap.round);
    }
    for (var k = 0; k < pontos.length; k++) {
      final (i, p) = pontos[k];
      // num vale, o número vai para baixo do ponto (em cima ele bateria na linha)
      final vizinhos = [if (k > 0) pontos[k - 1].$2.dy, if (k < pontos.length - 1) pontos[k + 1].$2.dy];
      final vale = vizinhos.isNotEmpty && vizinhos.every((y) => y < p.dy - 1);
      canvas.drawCircle(p, i == atual ? 7 : 5.5, Paint()..color = AppColors.accent);
      if (i != atual) canvas.drawCircle(p, 3, Paint()..color = AppColors.surface);
      _escreve(canvas, texto(valores[i]!), Offset(p.dx, vale ? p.dy + 25 : p.dy - 9), passo - 2, forte: i == atual);
    }
  }

  @override
  bool shouldRepaint(covariant _Pintor old) => true;
}
