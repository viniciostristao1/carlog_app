import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../l10n/strings.dart';
import '../../models/lembrete.dart';
import '../../models/programacao.dart';
import '../../services/alertas.dart';
import '../../services/prefs.dart';
import '../../services/repositories.dart';
import '../../theme/app_colors.dart';
import '../../util/consumo.dart';
import '../../util/format.dart';
import '../../util/ids.dart';
import '../../util/messenger.dart';
import '../../widgets/pecas.dart';
import 'grade_pecas.dart';
import 'itens_sugeridos.dart';

/// Programar uma troca (ou mudar uma já programada).
Future<void> abrirProgramar(BuildContext context, {ItemProgramado? original}) => abrirFolha(context, _FolhaProgramar(original: original));

/// Apaga o item e o lembrete ligado a ele, com Desfazer.
Future<void> excluirProgramado(WidgetRef ref, ItemProgramado it) async {
  final t = ref.read(stringsProvider);
  final itens = ref.read(programacaoProvider.notifier);
  final avisos = ref.read(lembretesProvider.notifier);
  final ligados = (await ref.read(lembretesProvider.future)).where((l) => l.programacaoId == it.id).toList();
  await itens.remover(it.id);
  await avisos.removerVarios(ligados.map((l) => l.id));
  avisarComDesfazer(t.apagado, t.desfazer, () async {
    await itens.salvar(it);
    for (final l in ligados) {
      await avisos.salvar(l);
    }
  });
}

/// Cria, atualiza ou apaga o lembrete ligado a um item (regra: [lembreteDoItem]).
Future<void> sincronizarLembrete(WidgetRef ref, ItemProgramado item, {required bool criar}) async {
  // tudo lido antes do primeiro await: a folha pode fechar no meio
  final avisos = ref.read(lembretesProvider.notifier);
  final ab = ref.read(abastecimentosDoVeiculoProvider);
  final meses = ref.read(veiculoSelecionadoProvider)?.revisaoIntervaloMeses ?? 6;
  final ligados = (await ref.read(lembretesProvider.future)).where((l) => l.programacaoId == item.id).toList();
  final novo = lembreteDoItem(item, ligados.firstOrNull, ab, meses, avisar: criar);
  await avisos.removerVarios([for (final l in ligados) if (l.id != novo?.id) l.id]);
  if (novo != null) await avisos.salvar(novo);
}

class _FolhaProgramar extends ConsumerStatefulWidget {
  final ItemProgramado? original;
  const _FolhaProgramar({this.original});

  @override
  ConsumerState<_FolhaProgramar> createState() => _FolhaProgramarState();
}

class _FolhaProgramarState extends ConsumerState<_FolhaProgramar> {
  static const _distancias = [1000, 5000, 10000, 20000];
  static const _frequencias = [5000, 10000, 20000, 40000];

  String _peca = '';
  final _km = TextEditingController(); // km-alvo, com ponto de milhar
  bool _mexeuNoKm = false;
  int? _intervalo;
  bool _avisar = true;

  ItemProgramado? get _original => widget.original;
  double? get _odo => ultimoOdometro(ref.read(abastecimentosDoVeiculoProvider));
  int? get _alvo => digitos(_km.text);

  @override
  void initState() {
    super.initState();
    final o = _original;
    if (o == null) return;
    _peca = o.descricao;
    _km.text = o.kmAlvo == null ? '' : n0(o.kmAlvo!);
    _mexeuNoKm = true;
    _intervalo = o.intervaloKm;
    // Aberto para mudar: o sino mostra se existe mesmo um aviso ligado ao item.
    final avisos = ref.read(lembretesProvider).value ?? const <Lembrete>[];
    _avisar = avisos.any((l) => l.programacaoId == o.id) || (o.kmAlvo == null && o.intervaloKm == null);
  }

  @override
  void dispose() {
    _km.dispose();
    super.dispose();
  }

  void _poeKm(num? v) => setState(() {
        _km.text = v == null ? '' : n0(v);
        _mexeuNoKm = true;
      });

  /// Escolher a peça já sugere o km, enquanto a pessoa não mexeu nele.
  void _escolher(String nome) => setState(() {
        _peca = nome;
        final odo = _odo, sug = intervaloSugerido(nome);
        if (!_mexeuNoKm && odo != null) _km.text = sug > 0 ? n0(odo + sug) : '';
      });

  Future<void> _salvar() async {
    final alvo = _alvo?.toDouble();
    final base = _original ??
        ItemProgramado(id: novoId(), veiculoId: ref.read(veiculoSelecionadoProvider)?.id, criadoEm: DateTime.now(), descricao: _peca);
    final item = base.copyWith(
      descricao: _peca,
      kmAlvo: alvo,
      intervaloKm: _intervalo,
      limparKmAlvo: alvo == null,
      limparIntervalo: _intervalo == null,
    );
    await ref.read(programacaoProvider.notifier).salvar(item);
    if (!mounted) return;
    await sincronizarLembrete(ref, item, criar: _avisar);
    if (mounted) Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    final t = ref.watch(stringsProvider);
    final naGrade = atalhos.any((a) => a.$2 == _peca);
    return Folha(titulo: t.oQueProgramar, filhos: [
      GradePecas(marcada: (n) => n == _peca, onTocar: _escolher),
      if (_peca.isNotEmpty && !naGrade) ...[
        const SizedBox(height: 10),
        Align(alignment: Alignment.centerLeft, child: Pilula(texto: _peca, icone: areaDe(_peca).icone, marcada: true, onTap: () {})),
      ],
      const SizedBox(height: 20),
      TituloParte(t.quando),
      const SizedBox(height: 10),
      _alvoKm(t),
      const SizedBox(height: 10),
      _pilulasKm(t),
      const SizedBox(height: 16),
      Wrap(spacing: 8, runSpacing: 8, children: [
        Pilula(
            texto: t.avisar,
            icone: _avisar ? Icons.notifications_active : Icons.notifications_off_outlined,
            marcada: _avisar,
            onTap: () => setState(() => _avisar = !_avisar)),
        Pilula(
            texto: _intervalo == null ? t.repetir : t.aCadaKmValor(km(_intervalo!)),
            icone: Icons.repeat,
            marcada: _intervalo != null,
            onTap: () => setState(() {
                  final sug = intervaloSugerido(_peca);
                  _intervalo = _intervalo != null ? null : (sug > 0 ? sug : 10000);
                })),
      ]),
      if (_intervalo != null) ...[
        const SizedBox(height: 8),
        Wrap(spacing: 8, runSpacing: 8, children: [
          for (final f in {..._frequencias, _intervalo!}.toList()..sort())
            Pilula(texto: km(f), marcada: f == _intervalo, onTap: () => setState(() => _intervalo = f)),
        ]),
      ],
      const SizedBox(height: 22),
      Row(children: [
        if (_original != null) ...[
          IconButton(
            tooltip: t.excluir,
            style: IconButton.styleFrom(backgroundColor: AppColors.surface2, fixedSize: const Size(52, 52)),
            icon: Icon(Icons.delete_outline, color: AppColors.danger),
            onPressed: () {
              final o = _original!;
              excluirProgramado(ref, o);
              Navigator.of(context).pop();
            },
          ),
          const SizedBox(width: 10),
        ],
        Expanded(child: FilledButton(onPressed: _peca.isEmpty ? null : _salvar, child: Text(t.salvar))),
      ]),
    ]);
  }

  /// Número grande com − e +, que também aceita digitar.
  Widget _alvoKm(AppStrings t) {
    final odo = _odo, alvo = _alvo;
    final falta = odo == null || alvo == null ? null : alvo - odo;
    final data = falta == null ? null : previsaoData(falta, ritmoKmPorDia(ref.read(abastecimentosDoVeiculoProvider)));
    void soma(int d) => _poeKm(((alvo ?? odo?.round() ?? 0) + d).clamp(0, 9999999));
    Widget passo(IconData i, String nome, int d) => IconButton(
          tooltip: nome,
          style: IconButton.styleFrom(backgroundColor: AppColors.surface2, fixedSize: const Size(48, 48)),
          icon: Icon(i, color: AppColors.text),
          onPressed: () => soma(d),
        );
    return Cartao(
      padding: const EdgeInsets.fromLTRB(10, 12, 10, 12),
      child: Row(children: [
        passo(Icons.remove, '- 1.000 km', -1000),
        Expanded(
          child: Column(children: [
            TextField(
              key: const ValueKey('kmAlvo'),
              controller: _km,
              keyboardType: TextInputType.number,
              inputFormatters: [FormatoKm()],
              textAlign: TextAlign.center,
              onChanged: (_) => setState(() => _mexeuNoKm = true),
              style: TextStyle(color: AppColors.text, fontSize: 28, fontWeight: FontWeight.w600, fontFeatures: const [FontFeature.tabularFigures()]),
              decoration: InputDecoration(
                filled: false,
                isDense: true,
                contentPadding: EdgeInsets.zero,
                border: InputBorder.none,
                enabledBorder: InputBorder.none,
                focusedBorder: InputBorder.none,
                hintText: t.semKmAlvo,
                hintStyle: TextStyle(color: AppColors.dim2, fontSize: 24, fontWeight: FontWeight.w500),
              ),
            ),
            if (falta != null)
              Text(
                falta <= 0 ? t.passouKm(km(-falta)) : [t.faltamKm(km(falta)), if (data != null) diaMes(data)].join(', '),
                textAlign: TextAlign.center,
                style: TextStyle(color: falta <= 0 ? AppColors.danger : AppColors.dim, fontSize: 13.5),
              ),
          ]),
        ),
        passo(Icons.add, '+ 1.000 km', 1000),
      ]),
    );
  }

  Widget _pilulasKm(AppStrings t) {
    final odo = _odo;
    if (odo == null) return const SizedBox.shrink(); // sem km atual não há "daqui a"
    return Wrap(spacing: 8, runSpacing: 8, children: [
      for (final d in _distancias)
        Pilula(texto: t.daquiA(n0(d)), marcada: _alvo == (odo + d).round(), onTap: () => _poeKm(odo + d)),
      Pilula(texto: t.semKmAlvo, marcada: _km.text.isEmpty, onTap: () => _poeKm(null)),
    ]);
  }
}
