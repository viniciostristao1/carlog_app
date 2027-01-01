import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../l10n/strings.dart';
import '../../services/prefs.dart';
import '../../services/repositories.dart';
import '../../theme/app_colors.dart';
import '../../util/format.dart';
import '../../widgets/pecas.dart';
import 'itens_sugeridos.dart';

/// Quadradinho com o ícone da parte do carro.
class IconeArea extends StatelessWidget {
  final IconData icone;
  final Color? cor, fundo;
  final double lado;
  const IconeArea(this.icone, {super.key, this.cor, this.fundo, this.lado = 44});

  @override
  Widget build(BuildContext context) => Container(
        width: lado,
        height: lado,
        decoration: BoxDecoration(color: fundo ?? AppColors.surface2, borderRadius: BorderRadius.circular(lado * .3)),
        child: Icon(icone, size: lado * .52, color: cor ?? AppColors.accent),
      );
}

/// Botão quadrado: ícone em cima, nome curto embaixo. Marcado = preenchido.
class BotaoIcone extends StatelessWidget {
  final IconData icone;
  final String nome;
  final bool marcado;
  final VoidCallback onTap;
  const BotaoIcone({super.key, required this.icone, required this.nome, required this.onTap, this.marcado = false});

  @override
  Widget build(BuildContext context) {
    final cor = marcado ? AppColors.onInk : AppColors.text;
    return Semantics(
      button: true,
      selected: marcado,
      child: Material(
        color: marcado ? AppColors.ink : AppColors.surface,
        borderRadius: BorderRadius.circular(16),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: () {
            HapticFeedback.selectionClick();
            onTap();
          },
          child: Padding(
            padding: const EdgeInsets.fromLTRB(4, 12, 4, 10),
            child: Column(mainAxisSize: MainAxisSize.min, children: [
              Icon(icone, size: 27, color: marcado ? AppColors.onInk : AppColors.accent),
              const SizedBox(height: 6),
              // altura fixa: nome comprido encolhe sem mudar o tamanho do botão
              SizedBox(
                height: MediaQuery.textScalerOf(context).scale(13) * 1.35,
                child: FittedBox(
                  fit: BoxFit.scaleDown,
                  child: Text(nome, maxLines: 1, style: TextStyle(color: cor, fontSize: 13, fontWeight: marcado ? FontWeight.w600 : FontWeight.w500)),
                ),
              ),
            ]),
          ),
        ),
      ),
    );
  }
}

/// Grade de quatro colunas com as trocas comuns e o botão Outro, que abre a
/// busca. [onTocar] recebe o nome salvo da peça (não o nome curto do botão).
class GradePecas extends ConsumerWidget {
  final bool Function(String nome) marcada;
  final ValueChanged<String> onTocar;
  const GradePecas({super.key, required this.marcada, required this.onTocar});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final t = ref.watch(stringsProvider);
    final botoes = <Widget>[
      for (final (area, nome) in atalhos)
        BotaoIcone(key: ValueKey('peca:$nome'), icone: area.icone, nome: t.nomeAtalho(nome), marcado: marcada(nome), onTap: () => onTocar(nome)),
      BotaoIcone(
        key: const ValueKey('peca:outro'),
        icone: Icons.search,
        nome: t.outroItem,
        onTap: () async {
          final nome = await abrirFolha<String>(context, const _FolhaOutraPeca());
          if (nome != null) onTocar(nome);
        },
      ),
    ];
    return Column(children: [
      for (var i = 0; i < botoes.length; i += 4) ...[
        if (i > 0) const SizedBox(height: 8),
        Row(children: [
          for (var j = i; j < i + 4; j++) ...[
            if (j > i) const SizedBox(width: 8),
            Expanded(child: j < botoes.length ? botoes[j] : const SizedBox.shrink()),
          ],
        ]),
      ],
    ]);
  }
}

/// Busca no catálogo e no que a pessoa já usou; o que não existir, ela escreve.
class _FolhaOutraPeca extends ConsumerStatefulWidget {
  const _FolhaOutraPeca();

  @override
  ConsumerState<_FolhaOutraPeca> createState() => _FolhaOutraPecaState();
}

class _FolhaOutraPecaState extends ConsumerState<_FolhaOutraPeca> {
  final _busca = TextEditingController();

  @override
  void initState() {
    super.initState();
    _busca.addListener(() => setState(() {}));
  }

  @override
  void dispose() {
    _busca.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final AppStrings t = ref.watch(stringsProvider);
    final digitado = _busca.text.trim();
    final termo = semAcento(digitado);
    final nomes = <String>{
      for (final s in itensSugeridos) s.nome,
      for (final r in ref.watch(revisoesDoVeiculoProvider))
        for (final it in r.itens) separaPreco(it).$1.trim(),
    }.where((n) => n.isNotEmpty && semAcento(n).contains(termo)).toList();
    final existe = nomes.any((n) => semAcento(n) == termo);

    Widget linha(IconData i, String texto, String valor) => ListTile(
          contentPadding: const EdgeInsets.symmetric(horizontal: 20),
          leading: IconeArea(i, lado: 38),
          title: Text(texto, style: TextStyle(color: AppColors.text, fontSize: 15.5, fontWeight: FontWeight.w500)),
          onTap: () => Navigator.of(context).pop(valor),
        );

    return Padding(
      padding: EdgeInsets.only(bottom: MediaQuery.viewInsetsOf(context).bottom),
      child: SizedBox(
        height: MediaQuery.sizeOf(context).height * .72,
        child: Column(children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 24, 20, 8),
            child: TextField(
              controller: _busca,
              autofocus: true,
              textCapitalization: TextCapitalization.sentences,
              onSubmitted: (_) => digitado.isEmpty ? null : Navigator.of(context).pop(digitado),
              decoration: InputDecoration(hintText: t.buscarOuEscrever, prefixIcon: Icon(Icons.search, color: AppColors.dim)),
            ),
          ),
          Expanded(
            child: ListView(children: [
              if (digitado.isNotEmpty && !existe) linha(Icons.add, t.usarTexto(digitado), digitado),
              for (final n in nomes) linha(areaDe(n).icone, n, n),
            ]),
          ),
        ]),
      ),
    );
  }
}
