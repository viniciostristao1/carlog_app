import 'package:flutter/material.dart';

import '../theme/app_colors.dart';

/// Peças do layout de dez/2026, usadas em mais de uma tela.

/// Cartão branco com sombra leve; com [onTap], vira botão.
class Cartao extends StatelessWidget {
  final Widget child;
  final EdgeInsetsGeometry padding;
  final VoidCallback? onTap;
  final Color? cor;
  final bool marcado; // contorno do destaque
  const Cartao({
    super.key,
    required this.child,
    this.padding = const EdgeInsets.all(16),
    this.onTap,
    this.cor,
    this.marcado = false,
  });

  static final raio = BorderRadius.circular(18);

  @override
  Widget build(BuildContext context) => DecoratedBox(
        decoration: BoxDecoration(
          color: cor ?? AppColors.surface,
          borderRadius: raio,
          boxShadow: [BoxShadow(color: AppColors.sombra, blurRadius: 18, offset: const Offset(2, 5))],
          border: marcado ? Border.all(color: AppColors.accent, width: 2.5, strokeAlign: BorderSide.strokeAlignInside) : null,
        ),
        child: Material(
          type: MaterialType.transparency,
          child: InkWell(
            onTap: onTap,
            borderRadius: raio,
            child: Padding(padding: padding, child: child),
          ),
        ),
      );
}

/// Escolha entre poucas opções (Grade | Atenção; Consumo | Gasto | Preço).
class Segmentos extends StatelessWidget {
  final List<String> opcoes;
  final int atual;
  final ValueChanged<int> onMudar;
  const Segmentos({super.key, required this.opcoes, required this.atual, required this.onMudar});

  @override
  Widget build(BuildContext context) => Container(
        padding: const EdgeInsets.all(4),
        decoration: BoxDecoration(color: AppColors.surface2, borderRadius: BorderRadius.circular(30)),
        child: Row(children: [
          for (var i = 0; i < opcoes.length; i++)
            Expanded(
              child: Semantics(
                button: true,
                selected: i == atual,
                child: GestureDetector(
                  behavior: HitTestBehavior.opaque,
                  onTap: () => onMudar(i),
                  child: AnimatedContainer(
                    duration: const Duration(milliseconds: 160),
                    padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 6),
                    decoration: BoxDecoration(
                        color: i == atual ? AppColors.ink : AppColors.ink.withValues(alpha: 0), borderRadius: BorderRadius.circular(26)),
                    child: FittedBox(
                      fit: BoxFit.scaleDown,
                      child: Text(opcoes[i],
                          maxLines: 1,
                          style: TextStyle(
                              fontSize: 14.5,
                              fontWeight: i == atual ? FontWeight.w600 : FontWeight.w500,
                              color: i == atual ? AppColors.onInk : AppColors.text)),
                    ),
                  ),
                ),
              ),
            ),
        ]),
      );
}

/// Pílula de escolha rápida (Hoje, Posto, Enchi o tanque). Marcada = preta.
class Pilula extends StatelessWidget {
  final String texto;
  final bool marcada;
  final IconData? icone;
  final VoidCallback onTap;
  const Pilula({super.key, required this.texto, required this.onTap, this.marcada = false, this.icone});

  @override
  Widget build(BuildContext context) {
    final cor = marcada ? AppColors.onInk : AppColors.text;
    return Semantics(
      button: true,
      selected: marcada,
      child: Material(
        color: marcada ? AppColors.ink : AppColors.surface2,
        shape: const StadiumBorder(),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
            child: Row(mainAxisSize: MainAxisSize.min, children: [
              if (icone != null) ...[Icon(icone, size: 18, color: cor), const SizedBox(width: 6)],
              ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 170),
                child: Text(texto,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(fontSize: 14, fontWeight: marcada ? FontWeight.w600 : FontWeight.w500, color: cor)),
              ),
            ]),
          ),
        ),
      ),
    );
  }
}

/// Título de uma parte da tela.
class TituloParte extends StatelessWidget {
  final String texto;
  final String? direita;
  const TituloParte(this.texto, {super.key, this.direita});

  @override
  Widget build(BuildContext context) => Row(crossAxisAlignment: CrossAxisAlignment.baseline, textBaseline: TextBaseline.alphabetic, children: [
        Expanded(child: Text(texto, style: TextStyle(color: AppColors.text, fontSize: 16, fontWeight: FontWeight.w600))),
        if (direita != null) Text(direita!, style: TextStyle(color: AppColors.dim, fontSize: 14, fontFeatures: const [FontFeature.tabularFigures()])),
      ]);
}

/// Abre uma folha de baixo que cresce com o conteúdo e sobe com o teclado.
Future<T?> abrirFolha<T>(BuildContext context, Widget filho) => showModalBottomSheet<T>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      builder: (_) => filho,
    );

/// Miolo padrão das folhas.
class Folha extends StatelessWidget {
  final String titulo_;
  final List<Widget> filhos;
  const Folha({super.key, required String titulo, required this.filhos}) : titulo_ = titulo;

  @override
  Widget build(BuildContext context) => SingleChildScrollView(
        padding: EdgeInsets.fromLTRB(20, 24, 20, MediaQuery.viewInsetsOf(context).bottom + MediaQuery.paddingOf(context).bottom + 22),
        child: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.stretch, children: [
          Text(titulo_, style: titulo(23)),
          const SizedBox(height: 16),
          ...filhos,
        ]),
      );
}
