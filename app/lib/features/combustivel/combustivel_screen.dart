import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../l10n/strings.dart';
import '../../models/abastecimento.dart';
import '../../models/trecho_excluido.dart';
import '../../services/prefs.dart';
import '../../services/repositories.dart';
import '../../theme/app_colors.dart';
import '../../util/consumo.dart';
import '../../util/custo.dart';
import '../../util/format.dart';
import '../../util/messenger.dart';
import '../../widgets/estado_vazio.dart';
import '../../widgets/grafico_meses.dart';
import '../../widgets/pecas.dart';
import '../abastecimento/abastecimento_form_screen.dart';
import 'media_avulsa.dart';

enum AbaCombustivel { consumo, gasto, preco }

/// Abastecimentos e consumo na mesma tela: gráfico por mês (km/L, gasto ou preço
/// do litro) e, embaixo, os abastecimentos de cada mês com o km/L do trecho.
class CombustivelScreen extends ConsumerStatefulWidget {
  final AbaCombustivel aba;
  const CombustivelScreen({super.key, this.aba = AbaCombustivel.consumo});

  @override
  ConsumerState<CombustivelScreen> createState() => _CombustivelScreenState();
}

class _CombustivelScreenState extends ConsumerState<CombustivelScreen> {
  late AbaCombustivel _aba = widget.aba;
  int? _mes; // mês escolhido no gráfico (null = o mais recente com dado)

  static const _mesesNoGrafico = 6;

  void _form([Abastecimento? a]) =>
      Navigator.of(context).push(MaterialPageRoute(builder: (_) => AbastecimentoFormScreen(original: a)));

  Future<void> _apagar(Abastecimento a) async {
    final n = ref.read(abastecimentosProvider.notifier);
    final t = ref.read(stringsProvider);
    await n.remover(a.id);
    avisarComDesfazer(t.apagado, t.desfazer, () => n.salvar(a));
  }

  Future<void> _limparTudo(List<Abastecimento> todos) async {
    final t = ref.read(stringsProvider);
    final n = ref.read(abastecimentosProvider.notifier);
    final ok = await showDialog<bool>(
      context: context,
      builder: (c) => AlertDialog(
        title: Text(t.limparAbastecimentosTitulo),
        content: Text(t.limparAbastecimentosMsg),
        actions: [
          TextButton(onPressed: () => Navigator.pop(c, false), child: Text(t.cancelar)),
          TextButton(onPressed: () => Navigator.pop(c, true), child: Text(t.limparTudo, style: TextStyle(color: AppColors.danger))),
        ],
      ),
    );
    if (ok != true) return;
    await n.removerVarios(todos.map((a) => a.id));
    avisarComDesfazer(t.nApagados(todos.length), t.desfazer, () async {
      for (final a in todos) {
        await n.salvar(a);
      }
    });
  }

  /// Toque no km/L: mostra o trecho e deixa tirar (ou voltar) da média.
  void _abrirTrecho(TrechoConsumo tr) {
    final t = ref.read(stringsProvider);
    final n = ref.read(trechosExcluidosProvider.notifier);
    abrirFolha(
      context,
      Builder(
        builder: (c) => Folha(titulo: kmL(tr.kmPorLitro), filhos: [
          Text('${t.trechoDe('${n0(tr.distancia)} km', litros(tr.litros))}, ${dataCurta(tr.dataInicio)} → ${dataCurta(tr.dataFim)}',
              style: TextStyle(color: AppColors.text, fontSize: 15.5, height: 1.4)),
          if (tr.temIgnorado) Text('${tr.ignoradosNoMeio} ${t.ignoradoLabel}', style: TextStyle(color: AppColors.dim, fontSize: 14)),
          const SizedBox(height: 18),
          OutlinedButton(
            onPressed: () {
              Navigator.of(c).pop();
              tr.foraDaMedia
                  ? n.remover(tr.id)
                  : n.salvar(TrechoExcluido(id: tr.id, veiculoId: ref.read(veiculoSelecionadoProvider)?.id, criadoEm: DateTime.now()));
            },
            child: Text(tr.foraDaMedia ? t.voltarParaMedia : t.tirarDaMedia),
          ),
          if (!tr.foraDaMedia) ...[
            const SizedBox(height: 8),
            Text(t.foraDaMediaDica, textAlign: TextAlign.center, style: TextStyle(color: AppColors.dim, fontSize: 13.5)),
          ],
        ]),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final t = ref.watch(stringsProvider);
    final todos = ref.watch(abastecimentosDoVeiculoProvider);
    final fora = ref.watch(trechosExcluidosDoVeiculoProvider);
    final resumo = calcularConsumo(todos, excluidos: {for (final e in fora) e.id});
    final meses = abastecimentosPorMes(todos);
    final trechoDe = {for (final tr in resumo.trechos) tr.dataFim: tr};
    final medias = [...ref.watch(mediasDoVeiculoProvider)]..sort((a, b) => b.data.compareTo(a.data));

    return Scaffold(
      appBar: AppBar(
        title: Text(t.combustivelTitulo),
        actions: [
          PopupMenuButton<int>(
            tooltip: t.maisOpcoes,
            icon: Icon(Icons.more_vert, color: AppColors.text),
            onSelected: (i) => i == 0 ? abrirFolha(context, const CalculadoraSheet()) : _limparTudo(todos),
            itemBuilder: (_) => [
              PopupMenuItem(value: 0, child: Text(t.calcularMedia)),
              if (todos.isNotEmpty) PopupMenuItem(value: 1, child: Text(t.limparTudo, style: TextStyle(color: AppColors.danger))),
            ],
          ),
          const SizedBox(width: 6),
        ],
      ),
      bottomNavigationBar: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 8, 20, 14),
          child: FilledButton.icon(onPressed: _form, icon: const Icon(Icons.add, size: 22), label: Text(t.abastecer)),
        ),
      ),
      body: todos.isEmpty && medias.isEmpty
          ? EstadoVazio(icone: Icons.local_gas_station, titulo: t.semAbastecimento, subtitulo: t.semAbastecimentoSub)
          : ListView(padding: const EdgeInsets.fromLTRB(20, 10, 20, 20), children: [
              if (todos.isNotEmpty) _grafico(t, resumo, meses),
              for (final m in meses) ...[
                const SizedBox(height: 20),
                TituloParte(mesAno(DateTime(m.ano, m.mes)), direita: m.gasto > 0 ? t.emLitros(moeda(m.gasto), litros(m.litros)) : null),
                const SizedBox(height: 8),
                Cartao(
                  padding: EdgeInsets.zero,
                  child: Column(children: [
                    for (var i = 0; i < m.itens.length; i++) ...[
                      if (i > 0) Divider(height: 1, indent: 16, endIndent: 16, color: AppColors.line),
                      _linha(t, m.itens[i], trechoDe[m.itens[i].data]),
                    ],
                  ]),
                ),
              ],
              if (medias.isNotEmpty) ...[
                const SizedBox(height: 24),
                TituloParte(t.mediaAvulsa),
                const SizedBox(height: 8),
                ResumoMedias(medias: medias),
                const SizedBox(height: 10),
                for (final m in medias)
                  CartaoMedia(
                    m: m,
                    onExcluir: () async {
                      final n = ref.read(mediasProvider.notifier);
                      await n.remover(m.id);
                      avisarComDesfazer(t.apagado, t.desfazer, () => n.salvar(m));
                    },
                  ),
              ],
            ]),
    );
  }

  Widget _grafico(AppStrings t, ResumoConsumo resumo, List<MesCombustivel> meses) {
    // janela de 6 meses que termina no mês mais recente com abastecimento
    final fim = DateTime(meses.first.ano, meses.first.mes);
    final janela = [for (var i = _mesesNoGrafico - 1; i >= 0; i--) DateTime(fim.year, fim.month - i)];
    final porMes = {for (final m in meses) DateTime(m.ano, m.mes): m};
    final medias = {for (final m in agruparTrechosPorMes(resumo.trechos)) DateTime(m.ano, m.mes): m.media};
    final valores = [
      for (final d in janela)
        switch (_aba) {
          AbaCombustivel.consumo => medias[d],
          AbaCombustivel.gasto => porMes[d]?.gasto,
          AbaCombustivel.preco => porMes[d]?.preco,
        },
    ];
    final ultimo = valores.lastIndexWhere((v) => v != null);
    final sel = _mes ?? (ultimo < 0 ? janela.length - 1 : ultimo);
    final v = valores[sel];
    final media = resumo.mediaGeral;

    final (numero, unidade) = v == null
        ? ('—', '')
        : switch (_aba) {
            AbaCombustivel.consumo => (n1(v), 'km/L '),
            AbaCombustivel.gasto => (moeda(v), ''),
            AbaCombustivel.preco => (moeda(v), '${t.porLitroUnidade} '),
          };
    String? nota;
    var corNota = AppColors.dim;
    if (_aba == AbaCombustivel.consumo) {
      if (media == null) {
        nota = t.semMediaAinda;
      } else if (v != null) {
        final a = double.parse(v.toStringAsFixed(1)), b = double.parse(media.toStringAsFixed(1));
        nota = a > b ? t.melhorQueMedia(n1(media)) : a < b ? t.piorQueMedia(n1(media)) : t.naMedia(n1(media));
        if (a > b) corNota = AppColors.ok;
        if (a < b) corNota = AppColors.warn;
      } else {
        nota = '${t.mediaGeral}: ${kmL(media)}';
      }
    } else {
      final m = porMes[janela[sel]];
      if (m != null && m.litros > 0) nota = _aba == AbaCombustivel.gasto ? litros(m.litros) : t.emLitros(moeda(m.gasto), litros(m.litros));
    }

    return Cartao(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 14),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Segmentos(
          opcoes: [t.consumo, t.gasto, t.preco],
          atual: _aba.index,
          onMudar: (i) => setState(() {
            _aba = AbaCombustivel.values[i];
            _mes = null;
          }),
        ),
        const SizedBox(height: 16),
        Row(crossAxisAlignment: CrossAxisAlignment.baseline, textBaseline: TextBaseline.alphabetic, children: [
          Text(numero, style: TextStyle(color: AppColors.text, fontSize: 34, height: 1.1, fontWeight: FontWeight.w600, fontFeatures: const [FontFeature.tabularFigures()])),
          const SizedBox(width: 7),
          Expanded(
            child: Text('$unidade${v == null ? t.semDadoNoMes : t.emMes(nomeMes(janela[sel]))}',
                maxLines: 1, overflow: TextOverflow.ellipsis, style: TextStyle(color: AppColors.dim, fontSize: 15)),
          ),
        ]),
        if (nota != null) Padding(padding: const EdgeInsets.only(top: 3), child: Text(nota, style: TextStyle(color: corNota, fontSize: 14, fontWeight: FontWeight.w500))),
        if (ultimo >= 0) ...[
          const SizedBox(height: 12),
          GraficoMeses(
            rotulos: [for (final d in janela) mesCurto(d)],
            valores: valores,
            barras: _aba == AbaCombustivel.gasto,
            texto: switch (_aba) { AbaCombustivel.consumo => n1, AbaCombustivel.gasto => n0, AbaCombustivel.preco => n2 },
            atual: sel,
            onEscolher: (i) => setState(() => _mes = i),
          ),
        ],
        if (_aba == AbaCombustivel.consumo && resumo.melhor != null && resumo.trechos.length > 1)
          Padding(
            padding: const EdgeInsets.only(top: 10),
            child: Text(t.melhorPior(n1(resumo.melhor!), n1(resumo.pior!)), style: TextStyle(color: AppColors.dim, fontSize: 13.5)),
          ),
      ]),
    );
  }

  Widget _linha(AppStrings t, Abastecimento a, TrechoConsumo? tr) {
    final apagado = a.ignorado ? AppColors.dim : AppColors.text;
    final numeros = TextStyle(color: AppColors.dim, fontSize: 13.5, fontFeatures: const [FontFeature.tabularFigures()]);
    return Dismissible(
      key: ValueKey(a.id),
      direction: DismissDirection.endToStart,
      background: Container(
        alignment: Alignment.centerRight,
        padding: const EdgeInsets.only(right: 22),
        decoration: BoxDecoration(color: AppColors.fundoDanger, borderRadius: Cartao.raio),
        child: Icon(Icons.delete_outline, color: AppColors.danger),
      ),
      onDismissed: (_) => _apagar(a),
      child: InkWell(
        borderRadius: Cartao.raio,
        onTap: () => _form(a),
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 12, 14, 12),
          child: Row(children: [
            Expanded(
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Text.rich(
                  TextSpan(text: t.dia(a.data.day), children: [
                    if (a.posto.trim().isNotEmpty) TextSpan(text: '  ${a.posto.trim()}', style: TextStyle(color: AppColors.dim, fontSize: 13.5, fontWeight: FontWeight.w400)),
                  ]),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(color: apagado, fontSize: 15.5, fontWeight: FontWeight.w600),
                ),
                const SizedBox(height: 2),
                Text(
                    [if (a.odometro != null) km(a.odometro!), if (a.litros != null) litros(a.litros!), if (a.ignorado) t.ignoradoLabel].join(', '),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: numeros),
              ]),
            ),
            const SizedBox(width: 10),
            Column(crossAxisAlignment: CrossAxisAlignment.end, children: [
              if (a.total > 0)
                Text(moeda(a.total), style: TextStyle(color: apagado, fontSize: 15.5, fontWeight: FontWeight.w600, fontFeatures: const [FontFeature.tabularFigures()])),
              if (tr != null)
                InkWell(
                  borderRadius: BorderRadius.circular(8),
                  onTap: () => _abrirTrecho(tr),
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(8, 3, 0, 3),
                    child: Text(kmL(tr.kmPorLitro),
                        style: TextStyle(
                            color: tr.foraDaMedia ? AppColors.dim : AppColors.ok,
                            decoration: tr.foraDaMedia ? TextDecoration.lineThrough : null,
                            fontSize: 13.5,
                            fontWeight: FontWeight.w600)),
                  ),
                ),
            ]),
          ]),
        ),
      ),
    );
  }
}
