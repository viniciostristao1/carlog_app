import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../l10n/strings.dart';
import '../../models/programacao.dart';
import '../../models/revisao.dart';
import '../../services/prefs.dart';
import '../../services/repositories.dart';
import '../../theme/app_colors.dart';
import '../../util/consumo.dart';
import '../../util/format.dart';
import '../../util/messenger.dart';
import '../../widgets/estado_vazio.dart';
import '../../widgets/pecas.dart';
import 'grade_pecas.dart';
import 'itens_sugeridos.dart';
import 'programar_folha.dart';
import 'revisao_form_screen.dart';

class RevisoesScreen extends ConsumerStatefulWidget {
  const RevisoesScreen({super.key});

  @override
  ConsumerState<RevisoesScreen> createState() => _RevisoesScreenState();
}

class _RevisoesScreenState extends ConsumerState<RevisoesScreen>
    with SingleTickerProviderStateMixin {
  late final TabController _tab;
  final _busca = TextEditingController();
  Area? _area; // filtro do Histórico

  @override
  void initState() {
    super.initState();
    _tab = TabController(length: 2, vsync: this);
    _tab.addListener(() => setState(() {}));
    _busca.addListener(() => setState(() {}));
  }

  @override
  void dispose() {
    _tab.dispose();
    _busca.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final t = ref.watch(stringsProvider);
    // "Limpar histórico" só aparece na aba Histórico e quando há revisões.
    final revisoes = ref.watch(revisoesDoVeiculoProvider);
    return Scaffold(
      appBar: AppBar(
        title: Text(t.revisoes),
        actions: [
          if (_tab.index == 1 && revisoes.isNotEmpty)
            IconButton(
              tooltip: t.limparTudo,
              icon: const Icon(Icons.delete_sweep_outlined),
              onPressed: () =>
                  _limparHistorico(revisoes.map((r) => r.id).toList()),
            ),
        ],
        bottom: TabBar(
          controller: _tab,
          indicatorColor: AppColors.accent,
          labelColor: AppColors.text,
          unselectedLabelColor: AppColors.dim,
          tabs: [Tab(text: t.programar), Tab(text: t.historico)],
        ),
      ),
      floatingActionButton: _tab.index == 0
          ? FloatingActionButton.extended(
              onPressed: () => abrirProgramar(context),
              icon: const Icon(Icons.add),
              label: Text(t.adicionar),
            )
          : FloatingActionButton.extended(
              onPressed: () => Navigator.of(context).push(MaterialPageRoute(
                  builder: (_) => const RevisaoFormScreen())),
              icon: const Icon(Icons.add),
              label: Text(t.registrar),
            ),
      body: TabBarView(
        controller: _tab,
        children: [_programar(), _historico()],
      ),
    );
  }

  Future<void> _limparHistorico(List<String> ids) async {
    final t = ref.read(stringsProvider);
    final ok = await showDialog<bool>(
      context: context,
      builder: (_) => AlertDialog(
        backgroundColor: AppColors.surface,
        title: Text(t.limparHistoricoTitulo),
        content: Text(t.limparHistoricoMsg),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(context, false),
              child: Text(t.cancelar)),
          TextButton(
              onPressed: () => Navigator.pop(context, true),
              child: Text(t.limparTudo,
                  style: TextStyle(color: AppColors.danger))),
        ],
      ),
    );
    if (ok != true) return;
    final n = ref.read(revisoesProvider.notifier);
    final antes = [...(ref.read(revisoesProvider).value ?? const <Revisao>[])].where((r) => ids.contains(r.id)).toList();
    await n.removerVarios(ids);
    avisarComDesfazer(t.nApagados(antes.length), t.desfazer, () async {
      for (final r in antes) {
        await n.salvar(r);
      }
    });
  }

  Future<void> _apagarRevisao(Revisao r) async {
    final n = ref.read(revisoesProvider.notifier);
    final t = ref.read(stringsProvider);
    await n.remover(r.id);
    avisarComDesfazer(t.apagado, t.desfazer, () => n.salvar(r));
  }

  // ─────────────────────────── Programar ───────────────────────────

  Widget _programar() {
    final t = ref.watch(stringsProvider);
    final abastecimentos = ref.watch(abastecimentosDoVeiculoProvider);
    final odo = ultimoOdometro(abastecimentos);
    final ritmo = ritmoKmPorDia(abastecimentos);
    double? faltam(ItemProgramado it) => it.kmAlvo == null || odo == null ? null : it.kmAlvo! - odo;

    final itens = [...(ref.watch(programacaoDoVeiculoProvider))]
      ..sort((a, b) {
        if (a.feito != b.feito) return a.feito ? 1 : -1;
        final fa = faltam(a), fb = faltam(b);
        if (fa != null && fb != null) return fa.compareTo(fb);
        if (fa != null) return -1;
        if (fb != null) return 1;
        return b.criadoEm.compareTo(a.criadoEm);
      });

    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 14, 16, 96),
      children: [
        const _ProximaRevisao(),
        const SizedBox(height: 12),
        if (itens.isEmpty)
          Padding(
            padding: const EdgeInsets.only(top: 24),
            child: EstadoVazio(icone: Icons.event_repeat, titulo: t.nadaProgramado, subtitulo: t.nadaProgramadoSub),
          )
        else
          for (final it in itens)
            _CartaoProgramado(
              key: ValueKey(it.id),
              item: it,
              faltam: faltam(it),
              data: faltam(it) == null ? null : previsaoData(faltam(it)!, ritmo),
              progresso: progressoProgramado(it, abastecimentos),
              odometro: odo,
              onFeito: () => _alternarFeito(it),
              onHistorico: () => Navigator.of(context).push(MaterialPageRoute(builder: (_) => RevisaoFormScreen(itensIniciais: [it.descricao]))),
              onDeNovo: odo == null ? null : () => _deNovo(it, odo),
            ),
      ],
    );
  }

  /// O check só marca/desmarca — o km não muda. O aviso ligado ao item
  /// acompanha: item feito não continua pedindo atenção na tela inicial.
  Future<void> _alternarFeito(ItemProgramado it) async {
    final avisos = ref.read(lembretesProvider.notifier);
    final itens = ref.read(programacaoProvider.notifier);
    final ligados = (await ref.read(lembretesProvider.future)).where((l) => l.programacaoId == it.id).toList();
    await itens.salvar(it.copyWith(feito: !it.feito));
    for (final l in ligados) {
      await avisos.salvar(l.copyWith(pago: !it.feito));
    }
  }

  /// Item feito que se repete: volta para a lista, um intervalo à frente.
  Future<void> _deNovo(ItemProgramado it, double odo) async {
    final t = ref.read(stringsProvider);
    final novo = it.copyWith(feito: false, kmAlvo: odo + it.intervaloKm!);
    final avisa = (await ref.read(lembretesProvider.future)).any((l) => l.programacaoId == it.id);
    await ref.read(programacaoProvider.notifier).salvar(novo);
    if (!mounted) return;
    await sincronizarLembrete(ref, novo, criar: avisa);
    avisar(t.programadoAos(km(novo.kmAlvo!)));
  }

  // ─────────────────────────── Histórico ───────────────────────────

  Widget _historico() {
    final t = ref.watch(stringsProvider);
    final todas = [...(ref.watch(revisoesDoVeiculoProvider))]..sort((a, b) => b.data.compareTo(a.data));
    final areas = {for (final r in todas) ..._areasDe(r)};
    final area = areas.contains(_area) ? _area : null; // o último item da área pode ter sido apagado
    final termoExibido = _busca.text.trim();
    final termo = semAcento(termoExibido); // busca ignora acento e caixa
    final lista = [
      for (final r in todas)
        if ((termo.isEmpty || semAcento(r.indiceBusca).contains(termo)) && (area == null || _areasDe(r).contains(area))) r,
    ];

    final filhos = <Widget>[];
    int? ano;
    for (final r in lista) {
      if (r.data.year != ano) {
        ano = r.data.year;
        final total = lista.where((x) => x.data.year == ano).fold<double>(0, (s, x) => s + (x.custo ?? 0));
        filhos.add(Padding(
          padding: EdgeInsets.fromLTRB(4, filhos.isEmpty ? 4 : 14, 4, 10),
          child: TituloParte('$ano', direita: total > 0 ? moeda(total) : null),
        ));
      }
      filhos.add(_CartaoRevisao(
        key: ValueKey(r.id),
        r: r,
        termo: termo,
        area: area,
        onEditar: () => Navigator.of(context).push(MaterialPageRoute(builder: (_) => RevisaoFormScreen(original: r))),
        onExcluir: () => _apagarRevisao(r),
      ));
    }

    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 14, 16, 96),
      children: [
        if (todas.isNotEmpty) ...[
          TextField(
            controller: _busca,
            decoration: InputDecoration(
              hintText: t.buscarPecaServico,
              prefixIcon: Icon(Icons.search, color: AppColors.dim),
              suffixIcon: termo.isEmpty ? null : IconButton(icon: Icon(Icons.close, color: AppColors.dim), onPressed: _busca.clear),
            ),
          ),
          if (areas.length > 1) ...[const SizedBox(height: 10), _filtroAreas(t, areas, area)],
          if (area != null && lista.isNotEmpty) ...[const SizedBox(height: 12), _ultimaVez(t, area, lista.first)],
          const SizedBox(height: 10),
        ],
        if (todas.isEmpty)
          Padding(
            padding: const EdgeInsets.only(top: 40),
            child: EstadoVazio(icone: Icons.build_circle_outlined, titulo: t.semRevisoes, subtitulo: t.semRevisoesSub),
          )
        else if (lista.isEmpty)
          Padding(
            padding: const EdgeInsets.only(top: 30),
            child: Text(termo.isEmpty ? t.nadaEncontrado : t.nadaEncontradoPara(termoExibido),
                textAlign: TextAlign.center, style: TextStyle(color: AppColors.dim)),
          ),
        ...filhos,
      ],
    );
  }

  /// Fileira de ícones: só as partes do carro que já aparecem no histórico.
  Widget _filtroAreas(AppStrings t, Set<Area> areas, Area? atual) => SizedBox(
        height: MediaQuery.textScalerOf(context).scale(18) + 55,
        child: ListView(
          scrollDirection: Axis.horizontal,
          children: [
            for (final a in Area.values)
              if (areas.contains(a))
                Padding(
                  padding: const EdgeInsets.only(right: 8),
                  child: SizedBox(
                    width: 78,
                    child: BotaoIcone(
                      key: ValueKey('area:${a.name}'),
                      icone: a.icone,
                      nome: t.nomeArea(a),
                      marcado: a == atual,
                      onTap: () => setState(() => _area = a == atual ? null : a),
                    ),
                  ),
                ),
          ],
        ),
      );

  /// Responde "quando foi a última troca de óleo?" num toque.
  Widget _ultimaVez(AppStrings t, Area area, Revisao r) {
    final odo = ultimoOdometro(ref.watch(abastecimentosDoVeiculoProvider));
    final rodou = odo != null && r.odometro != null && odo > r.odometro! ? odo - r.odometro! : null;
    return Cartao(
      child: Row(children: [
        IconeArea(area.icone),
        const SizedBox(width: 12),
        Expanded(
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text(t.ultimaVez(t.desdeAte(r.data)), style: TextStyle(color: AppColors.text, fontSize: 16, fontWeight: FontWeight.w600)),
            if (rodou != null) Text(t.rodouDepois(km(rodou)), style: TextStyle(color: AppColors.dim, fontSize: 13.5)),
          ]),
        ),
      ]),
    );
  }
}

/// Partes do carro mexidas num serviço (pelas peças; sem peças, pelo título).
Set<Area> _areasDe(Revisao r) => r.itens.isEmpty ? {areaDe(r.titulo)} : {for (final it in r.itens) areaDe(separaPreco(it).$1)};

/// Barra de "quanto já rodou" até o km combinado.
class _Barra extends StatelessWidget {
  final double valor;
  final Color cor;
  const _Barra(this.valor, this.cor);

  @override
  Widget build(BuildContext context) => ClipRRect(
        borderRadius: BorderRadius.circular(6),
        child: LinearProgressIndicator(value: valor, minHeight: 9, color: cor, backgroundColor: AppColors.surface2),
      );
}

class _ProximaRevisao extends ConsumerWidget {
  const _ProximaRevisao();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final t = ref.watch(stringsProvider);
    final v = ref.watch(veiculoSelecionadoProvider);
    final ab = ref.watch(abastecimentosDoVeiculoProvider);
    final revs = ref.watch(revisoesDoVeiculoProvider);
    final p = v == null ? PrevisaoRevisao.vazio : preverRevisao(v, ab, revs);
    if (v == null || p.alvoKm == null) {
      return Cartao(
        child: Row(children: [
          const IconeArea(Icons.event_repeat),
          const SizedBox(width: 12),
          Expanded(child: Text(t.registreParaEstimar, style: TextStyle(color: AppColors.dim, fontSize: 13.5))),
        ]),
      );
    }
    final falta = p.faltamKm;
    final cor = p.vencida ? AppColors.danger : AppColors.accent;
    final numero = falta == null
        ? km(p.alvoKm!)
        : falta > 0
            ? t.faltamKm(km(falta))
            : t.passouKm(km(-falta));
    final apoio = TextStyle(color: AppColors.dim, fontSize: 13.5);
    return Cartao(
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Row(children: [
          IconeArea(p.vencida ? Icons.warning_amber_rounded : Icons.event_repeat, cor: cor, fundo: p.vencida ? AppColors.fundoDanger : null),
          const SizedBox(width: 12),
          Expanded(
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text(p.vencida ? t.revisaoPodeVencida : t.proximaRevisao, style: apoio),
              Text(numero, style: TextStyle(color: AppColors.text, fontSize: 20, fontWeight: FontWeight.w600)),
            ]),
          ),
        ]),
        const SizedBox(height: 14),
        _Barra(p.vencida ? 1 : progressoRevisao(v, ab, revs).fracao ?? 0, cor),
        const SizedBox(height: 8),
        Wrap(spacing: 14, runSpacing: 4, children: [
          _dado(Icons.flag_outlined, km(p.alvoKm!)),
          if (p.data != null) _dado(Icons.event, diaMes(p.data!)),
          if (p.mediaKmMes12 != null) _dado(Icons.trending_up, t.porMes(km(p.mediaKmMes12!))),
        ]),
      ]),
    );
  }
}

/// Ícone pequeno + valor: troca o rótulo escrito ("Alvo", "Previsão").
Widget _dado(IconData i, String texto, {Color? cor}) => Row(mainAxisSize: MainAxisSize.min, children: [
      Icon(i, size: 16, color: cor ?? AppColors.dim),
      const SizedBox(width: 4),
      Flexible(child: Text(texto, maxLines: 1, overflow: TextOverflow.ellipsis, style: TextStyle(color: cor ?? AppColors.dim, fontSize: 13.5))),
    ]);

class _DeslizaParaApagar extends StatelessWidget {
  final String id;
  final VoidCallback onExcluir;
  final Widget child;
  const _DeslizaParaApagar({required this.id, required this.onExcluir, required this.child});

  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.only(bottom: 10),
        child: Dismissible(
          key: ValueKey('desliza:$id'),
          direction: DismissDirection.endToStart,
          background: Container(
            alignment: Alignment.centerRight,
            padding: const EdgeInsets.only(right: 20),
            decoration: BoxDecoration(color: AppColors.fundoDanger, borderRadius: Cartao.raio),
            child: Icon(Icons.delete_outline, color: AppColors.danger),
          ),
          onDismissed: (_) => onExcluir(),
          child: child,
        ),
      );
}

class _CartaoProgramado extends ConsumerWidget {
  final ItemProgramado item;
  final double? faltam, progresso, odometro;
  final DateTime? data;
  final VoidCallback onFeito, onHistorico;
  final VoidCallback? onDeNovo;
  const _CartaoProgramado({
    super.key,
    required this.item,
    required this.faltam,
    required this.data,
    required this.progresso,
    required this.odometro,
    required this.onFeito,
    required this.onHistorico,
    required this.onDeNovo,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final t = ref.watch(stringsProvider);
    final f = faltam;
    final passou = !item.feito && f != null && f <= 0;
    final perto = !item.feito && f != null && f > 0 && f <= 500;
    final cor = passou ? AppColors.danger : (perto ? AppColors.warn : AppColors.accent);
    final linha = f != null
        ? (f > 0 ? t.faltamKm(km(f)) : t.passouKm(km(-f)))
        : item.kmAlvo != null
            ? t.paraKm(km(item.kmAlvo!))
            : null;

    return _DeslizaParaApagar(
      id: item.id,
      onExcluir: () => excluirProgramado(ref, item),
      child: Cartao(
        padding: const EdgeInsets.fromLTRB(14, 12, 6, 14),
        onTap: () => abrirProgramar(context, original: item),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Row(children: [
            IconeArea(areaDe(item.descricao).icone, cor: item.feito ? AppColors.dim : cor, fundo: passou ? AppColors.fundoDanger : (perto ? AppColors.fundoWarn : null)),
            const SizedBox(width: 12),
            Expanded(
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Text(item.descricao,
                    style: TextStyle(
                        color: item.feito ? AppColors.dim : AppColors.text,
                        fontSize: 16,
                        fontWeight: FontWeight.w600,
                        decoration: item.feito ? TextDecoration.lineThrough : null)),
                if (!item.feito && linha != null) Text(linha, style: TextStyle(color: passou || perto ? cor : AppColors.dim, fontSize: 14)),
              ]),
            ),
            IconButton(
              tooltip: t.feito,
              iconSize: 30,
              icon: Icon(item.feito ? Icons.check_circle : Icons.check_circle_outline, color: item.feito ? AppColors.ok : AppColors.dim),
              onPressed: onFeito,
            ),
          ]),
          if (item.feito)
            Padding(
              padding: const EdgeInsets.only(top: 12, right: 8),
              child: Wrap(spacing: 8, runSpacing: 8, children: [
                Pilula(texto: t.porNoHistorico, icone: Icons.history, onTap: onHistorico),
                if (onDeNovo != null && item.intervaloKm != null)
                  Pilula(texto: t.repetirAos(km(odometro! + item.intervaloKm!)), icone: Icons.repeat, onTap: onDeNovo!),
              ]),
            )
          else if (progresso != null || item.intervaloKm != null)
            Padding(
              padding: const EdgeInsets.only(top: 12, right: 8),
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                if (progresso != null) ...[_Barra(progresso!, cor), const SizedBox(height: 8)],
                Wrap(spacing: 14, runSpacing: 4, children: [
                  if (item.kmAlvo != null) _dado(Icons.flag_outlined, km(item.kmAlvo!)),
                  if (data != null) _dado(Icons.event, diaMes(data!)),
                  if (item.intervaloKm != null) _dado(Icons.repeat, km(item.intervaloKm!)),
                ]),
              ]),
            ),
        ]),
      ),
    );
  }
}

class _CartaoRevisao extends ConsumerWidget {
  final Revisao r;
  final String termo; // termo da lupa (sem acento/caixa), '' se não buscando
  final Area? area; // filtro de ícone ligado
  final VoidCallback onEditar, onExcluir;
  const _CartaoRevisao({super.key, required this.r, required this.termo, required this.area, required this.onEditar, required this.onExcluir});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final t = ref.watch(stringsProvider);
    // O que casa com a busca ou com o filtro vem primeiro, em destaque.
    bool casa(String it) => (termo.isNotEmpty && semAcento(it).contains(termo)) || (area != null && areaDe(it) == area);
    final nomes = [for (final it in r.itens) separaPreco(it).$1];
    final ordenados = [...nomes.where(casa), ...nomes.where((n) => !casa(n))];
    final icone = area ?? (r.titulo.isNotEmpty && areaDe(r.titulo) != Area.outro ? areaDe(r.titulo) : _areasDe(r).first);

    return _DeslizaParaApagar(
      id: r.id,
      onExcluir: onExcluir,
      child: Cartao(
        padding: const EdgeInsets.fromLTRB(14, 13, 16, 14),
        onTap: onEditar,
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Row(children: [
            IconeArea(r.ehRevisao && area == null ? Icons.event_repeat : icone.icone),
            const SizedBox(width: 12),
            Expanded(
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Text(r.titulo.isNotEmpty ? r.titulo : (r.ehRevisao ? t.revisao : t.reparo),
                    maxLines: 1, overflow: TextOverflow.ellipsis, style: TextStyle(color: AppColors.text, fontSize: 16, fontWeight: FontWeight.w600)),
                Text([diaMes(r.data), if (r.odometro != null) km(r.odometro!)].join(', '), style: TextStyle(color: AppColors.dim, fontSize: 13.5)),
              ]),
            ),
            if (r.custo != null) ...[
              const SizedBox(width: 8),
              Text(moeda(r.custo!), style: TextStyle(color: AppColors.text, fontSize: 15, fontWeight: FontWeight.w600)),
            ],
          ]),
          if (nomes.isNotEmpty) ...[
            const SizedBox(height: 11),
            Text.rich(
              TextSpan(children: [
                for (var i = 0; i < ordenados.length; i++) ...[
                  if (i > 0) const TextSpan(text: ', '),
                  TextSpan(
                      text: ordenados[i], style: casa(ordenados[i]) ? TextStyle(color: AppColors.accentTexto, fontWeight: FontWeight.w600) : null),
                ],
              ]),
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(color: AppColors.dim, fontSize: 14, height: 1.35),
            ),
          ],
          if (r.local.isNotEmpty) ...[const SizedBox(height: 7), _dado(Icons.place_outlined, r.local)],
        ]),
      ),
    );
  }
}
