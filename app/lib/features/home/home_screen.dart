import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../l10n/strings.dart';
import '../../models/veiculo.dart';
import '../../services/alertas.dart';
import '../../services/ponte.dart';
import '../../services/prefs.dart';
import '../../services/repositories.dart';
import '../../theme/app_colors.dart';
import '../../util/consumo.dart';
import '../../widgets/botao_redondo.dart';
import '../../widgets/placa_mercosul.dart';
import '../abastecimento/abastecimento_screen.dart';
import '../calibragem/calibragem_screen.dart';
import '../config/config_screen.dart';
import '../fipe/fipe_screen.dart';
import '../lembretes/lembretes_screen.dart';
import '../media/media_screen.dart';
import '../revisoes/revisoes_screen.dart';
import '../veiculo/veiculo_form_screen.dart';
import 'layouts_home.dart';
import 'topo_veiculo.dart';

class HomeScreen extends ConsumerWidget {
  const HomeScreen({super.key});

  void _abrir(BuildContext context, Widget tela) {
    Navigator.of(context).push(MaterialPageRoute(builder: (_) => tela));
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final veiculo = ref.watch(veiculoSelecionadoProvider);
    final t = ref.watch(stringsProvider);
    // Com fonte maior, dá mais altura aos botões p/ o rótulo não estourar.
    final escala = ref.watch(fonteProvider).value?.fator ?? 1.0;
    final modo = ref.watch(modoTopoProvider).value ?? ModoTopo.painel;
    // Os 3 primeiros modos mudam só o topo do cartão; os novos (Racing, Lista e
    // Teclas) são layouts completos da home.
    final classico = modo == ModoTopo.painel ||
        modo == ModoTopo.grade ||
        modo == ModoTopo.progresso;
    final dados =
        (veiculo != null && !classico) ? _dadosTopo(context, ref, veiculo) : null;

    void editarVeiculo() =>
        _abrir(context, VeiculoFormScreen(veiculo: veiculo));

    return Scaffold(
      appBar: AppBar(
        titleSpacing: 12,
        title: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            ClipRRect(
              borderRadius: BorderRadius.circular(7),
              child: Image.asset('assets/icon/carlog_logo.png',
                  width: 28, height: 28),
            ),
            const SizedBox(width: 8),
            const Text('CarLog'),
          ],
        ),
        actions: [
          if (veiculo != null) const TopoModoBotao(),
          IconButton(
            tooltip: t.configuracoes,
            icon: const Icon(Icons.settings_outlined),
            onPressed: () => _abrir(context, const ConfigScreen()),
          ),
        ],
      ),
      body: SafeArea(
        // Puxar para baixo = buscar o que o chat pediu (ponte; sem código, não faz nada).
        child: RefreshIndicator(
          onRefresh: () async {
            final msg = await sincronizarPonte(ref);
            if (msg != null && context.mounted) {
              ScaffoldMessenger.of(context)
                ..hideCurrentSnackBar()
                ..showSnackBar(SnackBar(content: Text(msg)));
            }
          },
          child: ListView(
          physics: const AlwaysScrollableScrollPhysics(),
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 32),
          children: [
            if (veiculo == null) ...[
              _CabecalhoVeiculo(veiculo: null, onEditar: editarVeiculo),
              ..._atalhosClassicos(context, ref, t, escala),
            ] else if (classico) ...[
              _CabecalhoVeiculo(veiculo: veiculo, onEditar: editarVeiculo),
              const _OutrosCarros(),
              ..._atalhosClassicos(context, ref, t, escala),
            ] else if (modo == ModoTopo.atencao) ...[
              const _SeletorCarros(),
              LayoutAtencao(d: dados!, t: t),
            ] else ...[
              switch (modo) {
                ModoTopo.racing => LayoutRacing(d: dados!, t: t),
                ModoTopo.lista => LayoutLista(d: dados!, t: t),
                ModoTopo.teclas => LayoutTeclas(d: dados!, t: t),
                ModoTopo.cartoes => LayoutCartoes(d: dados!, t: t),
                _ => const SizedBox.shrink(),
              },
              const _OutrosCarros(),
            ],
          ],
        ),
        ),
      ),
    );
  }

  /// Rótulo + grade 3×2 de atalhos dos modos clássicos (também vale sem carro
  /// cadastrado — era o comportamento antes dos layouts novos).
  List<Widget> _atalhosClassicos(
          BuildContext context, WidgetRef ref, AppStrings t, double escala) =>
      [
        const SizedBox(height: 20),
        Padding(
          padding: const EdgeInsets.only(left: 4, bottom: 4),
          child: Text(
            t.oQueRegistrar,
            style: TextStyle(
              color: AppColors.dim,
              fontSize: 13,
              fontWeight: FontWeight.w600,
            ),
          ),
        ),
        const SizedBox(height: 12),
        GridView.count(
          crossAxisCount: 3,
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          mainAxisSpacing: 20,
          crossAxisSpacing: 8,
          childAspectRatio: (0.82 / escala).clamp(0.6, 0.82),
          children: [
            BotaoRedondo(
              icone: Icons.local_gas_station,
              rotulo: t.catAbastecimento,
              cor: AppColors.leg(AppColors.catAbastecimento),
              onTap: () => _abrir(context, const AbastecimentoScreen()),
            ),
            BotaoRedondo(
              icone: Icons.speed,
              rotulo: t.catConsumo,
              cor: AppColors.leg(AppColors.catConsumo),
              onTap: () => _abrir(context, const MediaScreen()),
            ),
            BotaoRedondo(
              icone: Icons.build_circle_outlined,
              rotulo: t.catRevisoes,
              cor: AppColors.leg(AppColors.catRevisoes),
              onTap: () => _abrir(context, const RevisoesScreen()),
            ),
            BotaoRedondo(
              icone: Icons.request_quote_outlined,
              rotulo: t.catFipe,
              cor: AppColors.leg(AppColors.catFipe),
              onTap: () => _abrir(context, const FipeScreen()),
            ),
            BotaoRedondo(
              icone: Icons.tire_repair,
              rotulo: t.catCalibragem,
              cor: AppColors.leg(AppColors.catCalibragem),
              onTap: () => _abrir(context, const CalibragemScreen()),
            ),
            BotaoRedondo(
              icone: Icons.event_available_outlined,
              rotulo: t.catLembretes,
              cor: AppColors.leg(AppColors.catLembretes),
              badge: ref.watch(alertasNaoLidosProvider),
              onTap: () => _abrir(context, const LembretesScreen()),
            ),
          ],
        ),
      ];
}

/// Chips de carro no topo do modo Atenção (troca o veículo sem rolar até o fim).
class _SeletorCarros extends ConsumerWidget {
  const _SeletorCarros();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final veiculos = ref.watch(veiculosProvider).value ?? const [];
    if (veiculos.isEmpty) return const SizedBox.shrink();
    final selId = ref.watch(veiculoSelecionadoProvider)?.id;
    final t = ref.watch(stringsProvider);
    return Padding(
      padding: const EdgeInsets.only(bottom: 14),
      child: Wrap(
        spacing: 8,
        runSpacing: 8,
        children: [
          for (final v in veiculos)
            _ChipCarro(
              rotulo: v.titulo,
              selecionado: v.id == selId,
              onTap: () =>
                  ref.read(veiculoSelIdProvider.notifier).definir(v.id),
            ),
          if (veiculos.length < maxVeiculos)
            _ChipCarro(
              rotulo: '+ ${t.adicionarCarro}',
              selecionado: false,
              onTap: () => Navigator.of(context).push(MaterialPageRoute(
                  builder: (_) => const VeiculoFormScreen())),
            ),
        ],
      ),
    );
  }
}

class _ChipCarro extends StatelessWidget {
  final String rotulo;
  final bool selecionado;
  final VoidCallback onTap;
  const _ChipCarro({
    required this.rotulo,
    required this.selecionado,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final borda = selecionado ? AppColors.accent : AppColors.line;
    return Material(
      color: selecionado ? AppColors.accent : AppColors.surface,
      shape: StadiumBorder(side: BorderSide(color: borda)),
      child: InkWell(
        customBorder: const StadiumBorder(),
        onTap: onTap,
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 240),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 9),
            child: Text(
              rotulo,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                color: selecionado ? AppColors.onAccent : AppColors.text,
                fontSize: 13.5,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Monta os dados da home (topo clássico e layouts novos) para um veículo.
DadosTopo _dadosTopo(BuildContext context, WidgetRef ref, Veiculo v) {
  final abastecimentos = ref.watch(abastecimentosDoVeiculoProvider);
  final revisoes = ref.watch(revisoesDoVeiculoProvider);
  final calibragens = ref.watch(calibragemDoVeiculoProvider);
  final agora = DateTime.now();

  final odo = ultimoOdometro(abastecimentos);
  final kmMes = kmRodadosNoMes(abastecimentos, agora.year, agora.month);
  final gastoMes = abastecimentos
      .where((a) => a.data.year == agora.year && a.data.month == agora.month)
      .fold<double>(0, (s, a) => s + a.total);
  final ultimaCalib = calibragens.isEmpty
      ? null
      : (calibragens.map((c) => c.data).reduce((a, b) => a.isAfter(b) ? a : b));

  void abrir(Widget tela) =>
      Navigator.of(context).push(MaterialPageRoute(builder: (_) => tela));

  return DadosTopo(
    veiculo: v,
    odo: odo,
    kmMes: kmMes,
    gastoMes: gastoMes,
    ultimaCalib: ultimaCalib,
    prev: preverRevisao(v, abastecimentos, revisoes),
    progresso: progressoRevisao(v, abastecimentos, revisoes),
    agora: agora,
    escala: ref.watch(fonteProvider).value?.fator ?? 1.0,
    consumo: calcularConsumo(abastecimentos).mediaGeral,
    alertas: ref.watch(alertasNaoLidosProvider),
    onAbastecimento: () => abrir(const AbastecimentoScreen()),
    onConsumo: () => abrir(const MediaScreen()),
    onFipe: () => abrir(const FipeScreen()),
    onCalibragem: () => abrir(const CalibragemScreen()),
    onRevisoes: () => abrir(const RevisoesScreen()),
    onLembretes: () => abrir(const LembretesScreen()),
    onEditarVeiculo: () => abrir(VeiculoFormScreen(veiculo: v)),
  );
}

class _CabecalhoVeiculo extends ConsumerWidget {
  final Veiculo? veiculo;
  final VoidCallback onEditar;
  const _CabecalhoVeiculo({required this.veiculo, required this.onEditar});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final t = ref.watch(stringsProvider);
    final v = veiculo;
    if (v == null) {
      return Card(
        child: InkWell(
          borderRadius: BorderRadius.circular(18),
          onTap: onEditar,
          child: Padding(
            padding: const EdgeInsets.all(20),
            child: Row(
              children: [
                Icon(Icons.directions_car_filled,
                    color: AppColors.accent, size: 34),
                const SizedBox(width: 16),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(t.cadastrarMeuCarro,
                          style: TextStyle(
                              color: AppColors.text,
                              fontSize: 17,
                              fontWeight: FontWeight.w700)),
                      const SizedBox(height: 4),
                      Text(t.busquePelaFipe,
                          style:
                              TextStyle(color: AppColors.dim, fontSize: 13)),
                    ],
                  ),
                ),
                Icon(Icons.chevron_right, color: AppColors.dim),
              ],
            ),
          ),
        ),
      );
    }

    final dados = _dadosTopo(context, ref, v);
    // No tema claro (Madeira), inverte a caixa do carro: fundo bege mais escuro
    // (pedido do usuário — melhora a leitura). Nos temas escuros, o padrão.
    final claro = AppColors.brilho == Brightness.light;
    final corCard = claro ? AppColors.surface2 : AppColors.surface;

    // Título compacto: marca (fonte pequena em cima) + modelo em NEGRITO numa
    // ÚNICA linha (item 5 — antes ocupava duas). O apelido e o resto
    // (ano/combustível) ficam na linha de baixo.
    final marca = v.marca.trim();
    final modelo = v.modelo.trim();
    // Linha da marca: ano + combustível à direita (ex.: "2022 · Flex").
    final anoCombustivel = [
      if (v.ano != null) '${v.ano}',
      t.rotuloCombustivel(v.combustivel),
    ].where((s) => s.isNotEmpty).join(' · ');
    // Sobrou só o apelido para a linha de baixo (se houver).
    final infoExtra = v.apelido.trim();

    final modo = ref.watch(modoTopoProvider).value ?? ModoTopo.painel;

    return Card(
      color: corCard,
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Tocar no nome/identificação abre a edição do veículo (o antigo
                // lápis saiu — libera espaço para o nome, que era cortado).
                Expanded(
                  child: InkWell(
                    onTap: onEditar,
                    borderRadius: BorderRadius.circular(10),
                    child: Semantics(
                      button: true,
                      label: t.editar,
                      child: Padding(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 2, vertical: 2),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            if (marca.isEmpty && modelo.isEmpty)
                              Row(
                                crossAxisAlignment: CrossAxisAlignment.baseline,
                                textBaseline: TextBaseline.alphabetic,
                                children: [
                                  Expanded(
                                    child: Text(v.titulo,
                                        maxLines: 1,
                                        overflow: TextOverflow.ellipsis,
                                        style: TextStyle(
                                            color: AppColors.text,
                                            fontSize: 18,
                                            fontWeight: FontWeight.w700)),
                                  ),
                                  if (anoCombustivel.isNotEmpty)
                                    Padding(
                                      padding: const EdgeInsets.only(left: 8),
                                      child: Text(anoCombustivel,
                                          style: TextStyle(
                                              color: AppColors.dim,
                                              fontSize: 13,
                                              fontWeight: FontWeight.w600,
                                              letterSpacing: 0.2)),
                                    ),
                                ],
                              )
                            else ...[
                              // Linha 1: marca à esquerda e ANO à direita (antes
                              // da placa). Linha 2: modelo. Linha 3: apelido/comb.
                              Row(
                                crossAxisAlignment: CrossAxisAlignment.baseline,
                                textBaseline: TextBaseline.alphabetic,
                                children: [
                                  Expanded(
                                    child: Text(marca,
                                        maxLines: 1,
                                        overflow: TextOverflow.ellipsis,
                                        style: TextStyle(
                                            color: AppColors.dim,
                                            fontSize: 13,
                                            fontWeight: FontWeight.w600,
                                            letterSpacing: 0.2)),
                                  ),
                                  if (anoCombustivel.isNotEmpty)
                                    Padding(
                                      padding: const EdgeInsets.only(left: 8),
                                      child: Text(anoCombustivel,
                                          style: TextStyle(
                                              color: AppColors.dim,
                                              fontSize: 13,
                                              fontWeight: FontWeight.w600,
                                              letterSpacing: 0.2)),
                                    ),
                                ],
                              ),
                              if (modelo.isNotEmpty)
                                Text(modelo,
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: TextStyle(
                                        color: AppColors.text,
                                        fontSize: 18,
                                        fontWeight: FontWeight.w700)),
                            ],
                            if (infoExtra.isNotEmpty)
                              Padding(
                                padding: const EdgeInsets.only(top: 2),
                                child: Text(infoExtra,
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: TextStyle(
                                        color: AppColors.dim,
                                        fontSize: 12.5)),
                              ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
                if (v.placa.trim().isNotEmpty)
                  Padding(
                    padding: const EdgeInsets.only(left: 8, top: 2),
                    child: PlacaMercosul(placa: v.placa),
                  ),
              ],
            ),
            const SizedBox(height: 12),
            // Este cartão só é montado nos modos clássicos (os novos têm
            // layouts próprios em `layouts_home.dart`).
            switch (modo) {
              ModoTopo.grade => TopoGrade(d: dados),
              ModoTopo.progresso => TopoProgresso(d: dados),
              _ => TopoPainel(d: dados),
            },
          ],
        ),
      ),
    );
  }

}

/// Outros carros (os não-selecionados), logo abaixo do principal: cada um ocupa
/// metade da largura. Tocar troca o carro ativo. O botão "Adicionar" aparece
/// enquanto não bateu o limite (até 3 carros) e ocupa a metade que sobra.
class _OutrosCarros extends ConsumerWidget {
  const _OutrosCarros();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final veiculos = ref.watch(veiculosProvider).value ?? const [];
    // Sem carro algum, o cartão "Cadastrar meu carro" já cobre — nada aqui.
    if (veiculos.isEmpty) return const SizedBox.shrink();
    final selId = ref.watch(veiculoSelecionadoProvider)?.id;
    final t = ref.watch(stringsProvider);
    final outros = veiculos.where((v) => v.id != selId).toList();

    final tiles = <Widget>[
      ...outros.map((v) => _CarroTile(
            titulo: v.titulo,
            placa: v.placa,
            onTap: () =>
                ref.read(veiculoSelIdProvider.notifier).definir(v.id),
          )),
      if (veiculos.length < maxVeiculos)
        _CarroTile.adicionar(
          label: t.adicionarCarro,
          onTap: () => Navigator.of(context).push(
              MaterialPageRoute(builder: (_) => const VeiculoFormScreen())),
        ),
    ];
    if (tiles.isEmpty) return const SizedBox.shrink();

    // Row de Expanded: 1 tile ocupa a linha toda; 2 tiles, metade cada.
    // IntrinsicHeight dá ao Row uma altura limitada — sem ele, o
    // CrossAxisAlignment.stretch pediria altura infinita dentro do ListView
    // (erro de layout que sumia com os botões abaixo).
    return Padding(
      padding: const EdgeInsets.only(top: 12),
      child: IntrinsicHeight(
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            for (var i = 0; i < tiles.length; i++) ...[
              if (i > 0) const SizedBox(width: 10),
              Expanded(child: tiles[i]),
            ],
          ],
        ),
      ),
    );
  }
}

class _CarroTile extends StatelessWidget {
  final String titulo;
  final String placa;
  final String label;
  final bool ehAdicionar;
  final VoidCallback onTap;
  const _CarroTile({
    required this.titulo,
    required this.placa,
    required this.onTap,
  })  : ehAdicionar = false,
        label = '';
  const _CarroTile.adicionar({required this.onTap, required this.label})
      : titulo = '',
        placa = '',
        ehAdicionar = true;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: AppColors.surface,
      borderRadius: BorderRadius.circular(14),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(14),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(14),
            border: Border.all(
                color: ehAdicionar ? AppColors.accent : AppColors.line),
          ),
          child: ehAdicionar
              ? Row(children: [
                  Icon(Icons.add, size: 18, color: AppColors.accent),
                  SizedBox(width: 8),
                  Expanded(
                    child: Text(label,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                            color: AppColors.accent,
                            fontSize: 13,
                            fontWeight: FontWeight.w600)),
                  ),
                ])
              : Row(children: [
                  Icon(Icons.directions_car_filled,
                      size: 18, color: AppColors.dim),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(titulo,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                                color: AppColors.text,
                                fontSize: 13.5,
                                fontWeight: FontWeight.w700)),
                        if (placa.trim().isNotEmpty)
                          Text(placa.toUpperCase(),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: TextStyle(
                                  color: AppColors.dim2,
                                  fontSize: 11,
                                  letterSpacing: 0.8)),
                      ],
                    ),
                  ),
                ]),
        ),
      ),
    );
  }
}
