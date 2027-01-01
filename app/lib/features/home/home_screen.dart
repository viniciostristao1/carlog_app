import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../l10n/strings.dart';
import '../../models/veiculo.dart';
import '../../services/ponte.dart';
import '../../services/prefs.dart';
import '../../services/repositories.dart';
import '../../theme/app_colors.dart';
import '../../util/messenger.dart';
import '../../widgets/pecas.dart';
import '../../widgets/placa_mercosul.dart';
import '../abastecimento/abastecimento_form_screen.dart';
import '../calibragem/calibragem_screen.dart';
import '../combustivel/combustivel_screen.dart';
import '../config/config_screen.dart';
import '../custo/custo_screen.dart';
import '../fipe/fipe_screen.dart';
import '../lembretes/lembretes_screen.dart';
import '../revisoes/programar_folha.dart';
import '../revisoes/revisao_form_screen.dart';
import '../revisoes/revisoes_screen.dart';
import '../veiculo/veiculo_form_screen.dart';
import 'dados_home.dart';
import 'modo_atencao.dart';
import 'modo_grade.dart';

/// Tela inicial: o carro no topo, Grade | Atenção, e embaixo os botões de
/// registrar. Puxar para baixo busca o que o chat pediu (ponte).
class HomeScreen extends ConsumerWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final t = ref.watch(stringsProvider);
    final d = ref.watch(dadosHomeProvider);
    final modo = ref.watch(modoTopoProvider).value ?? ModoTopo.grade;
    void abrir(Widget tela) => Navigator.of(context).push(MaterialPageRoute(builder: (_) => tela));
    final rotas = RotasHome(
      combustivel: () => abrir(const CombustivelScreen(aba: AbaCombustivel.gasto)),
      consumo: () => abrir(const CombustivelScreen()),
      revisoes: () => abrir(const RevisoesScreen()),
      calibragem: () => abrir(const CalibragemScreen()),
      lembretes: () => abrir(const LembretesScreen()),
      fipe: () => abrir(const FipeScreen()),
      custo: () => abrir(const CustoScreen()),
    );

    return Scaffold(
      body: SafeArea(
        bottom: false,
        child: Column(children: [
          _Topo(veiculo: d.veiculo),
          if (d.veiculo != null)
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 14, 20, 2),
              child: Segmentos(
                opcoes: [t.modoGrade, d.avisos > 0 ? '${t.modoAtencao} (${d.avisos})' : t.modoAtencao],
                atual: modo.index,
                onMudar: (i) => ref.read(modoTopoProvider.notifier).definir(ModoTopo.values[i]),
              ),
            ),
          Expanded(
            child: RefreshIndicator(
              color: AppColors.accent,
              backgroundColor: AppColors.surface,
              onRefresh: () async {
                final msg = await sincronizarPonte(ref);
                if (msg != null) avisar(msg);
              },
              child: ListView(
                key: PageStorageKey(modo),
                physics: const AlwaysScrollableScrollPhysics(),
                padding: const EdgeInsets.fromLTRB(20, 12, 20, 20),
                children: [
                  if (d.veiculo == null) ...[_CadastrarCarro(t: t), const SizedBox(height: 12)],
                  modo == ModoTopo.grade || d.veiculo == null ? ModoGrade(d: d, t: t, rotas: rotas) : ModoAtencao(d: d, t: t, rotas: rotas),
                ],
              ),
            ),
          ),
        ]),
      ),
      bottomNavigationBar: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 8, 20, 14),
          child: Row(children: [
            Expanded(
              child: FilledButton.icon(
                onPressed: () => abrir(const AbastecimentoFormScreen()),
                icon: const Icon(Icons.local_gas_station, size: 23),
                label: FittedBox(fit: BoxFit.scaleDown, child: Text(t.abastecer, maxLines: 1)),
              ),
            ),
            const SizedBox(width: 10),
            FilledButton.icon(
              style: FilledButton.styleFrom(backgroundColor: AppColors.ink, foregroundColor: AppColors.onInk),
              onPressed: () => abrirFolha(context, _FolhaRegistrar(t: t)),
              icon: const Icon(Icons.add, size: 23),
              label: Text(t.outro),
            ),
          ]),
        ),
      ),
    );
  }
}

class _Topo extends ConsumerWidget {
  final Veiculo? veiculo;
  const _Topo({required this.veiculo});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final t = ref.watch(stringsProvider);
    final v = veiculo;
    final linha = v == null
        ? ''
        : [
            if (v.marcaCurta.isNotEmpty && v.marcaCurta != v.nomeCurto) v.marcaCurta,
            if (v.ano != null) '${v.ano}',
            t.rotuloCombustivel(v.combustivel).toLowerCase(),
          ].join(', ');
    return Padding(
      padding: const EdgeInsets.fromLTRB(12, 8, 14, 0),
      child: Row(children: [
        Expanded(
          child: v == null
              ? Padding(padding: const EdgeInsets.fromLTRB(8, 8, 0, 8), child: Text('CarLog', style: titulo(28)))
              : InkWell(
                  borderRadius: BorderRadius.circular(14),
                  onTap: () => abrirFolha(context, const _FolhaCarros()),
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(8, 4, 6, 4),
                    child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                      Row(children: [
                        Flexible(child: Text(v.nomeCurto, maxLines: 1, overflow: TextOverflow.ellipsis, style: titulo(28))),
                        const SizedBox(width: 2),
                        Icon(Icons.expand_more, size: 24, color: AppColors.text),
                      ]),
                      const SizedBox(height: 1),
                      Text(linha, maxLines: 1, overflow: TextOverflow.ellipsis, style: TextStyle(color: AppColors.dim, fontSize: 13.5)),
                    ]),
                  ),
                ),
        ),
        if (v != null && v.placa.trim().isNotEmpty) ...[const SizedBox(width: 6), PlacaMercosul(placa: v.placa)],
        const SizedBox(width: 8),
        IconButton(
          tooltip: t.configuracoes,
          style: IconButton.styleFrom(backgroundColor: AppColors.surface2, fixedSize: const Size(42, 42)),
          icon: Icon(Icons.settings_outlined, size: 22, color: AppColors.text),
          onPressed: () => Navigator.of(context).push(MaterialPageRoute(builder: (_) => const ConfigScreen())),
        ),
      ]),
    );
  }
}

class _CadastrarCarro extends StatelessWidget {
  final AppStrings t;
  const _CadastrarCarro({required this.t});

  @override
  Widget build(BuildContext context) => Cartao(
        padding: const EdgeInsets.all(18),
        onTap: () => Navigator.of(context).push(MaterialPageRoute(builder: (_) => const VeiculoFormScreen())),
        child: Row(children: [
          Icon(Icons.directions_car_filled, color: AppColors.accent, size: 34),
          const SizedBox(width: 14),
          Expanded(
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text(t.cadastrarMeuCarro, style: TextStyle(color: AppColors.text, fontSize: 17, fontWeight: FontWeight.w600)),
              const SizedBox(height: 2),
              Text(t.busquePelaFipe, style: TextStyle(color: AppColors.dim, fontSize: 13.5)),
            ]),
          ),
          Icon(Icons.chevron_right, color: AppColors.dim),
        ]),
      );
}

/// Trocar de carro, editar ou adicionar (até 3).
class _FolhaCarros extends ConsumerWidget {
  const _FolhaCarros();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final t = ref.watch(stringsProvider);
    final carros = ref.watch(veiculosProvider).value ?? const [];
    final atual = ref.watch(veiculoSelecionadoProvider)?.id;
    void form(Veiculo? v) {
      Navigator.of(context).pop();
      Navigator.of(context).push(MaterialPageRoute(builder: (_) => VeiculoFormScreen(veiculo: v)));
    }

    return Folha(titulo: t.seusCarros, filhos: [
      for (final v in carros)
        Padding(
          padding: const EdgeInsets.only(bottom: 10),
          child: Cartao(
            marcado: v.id == atual,
            padding: const EdgeInsets.fromLTRB(16, 8, 6, 8),
            onTap: () {
              ref.read(veiculoSelIdProvider.notifier).definir(v.id);
              Navigator.of(context).pop();
            },
            child: Row(children: [
              Expanded(
                child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Text(v.nomeCurto, maxLines: 1, overflow: TextOverflow.ellipsis, style: TextStyle(color: AppColors.text, fontSize: 16.5, fontWeight: FontWeight.w600)),
                  Text([if (v.modelo.trim().isNotEmpty) v.modelo.trim(), if (v.placa.trim().isNotEmpty) v.placa.trim().toUpperCase()].join(', '),
                      maxLines: 1, overflow: TextOverflow.ellipsis, style: TextStyle(color: AppColors.dim, fontSize: 13.5)),
                ]),
              ),
              IconButton(tooltip: t.editar, icon: Icon(Icons.edit_outlined, size: 21, color: AppColors.text), onPressed: () => form(v)),
            ]),
          ),
        ),
      if (carros.length < maxVeiculos)
        OutlinedButton.icon(onPressed: () => form(null), icon: const Icon(Icons.add, size: 20), label: Text(t.adicionarCarro)),
    ]);
  }
}

/// "Outro": calibragem, revisão, troca programada ou lembrete, já no registro.
class _FolhaRegistrar extends ConsumerWidget {
  final AppStrings t;
  const _FolhaRegistrar({required this.t});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final nav = Navigator.of(context);
    Widget op(IconData i, String nome, VoidCallback f) => Expanded(
          child: Cartao(
            padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 20),
            onTap: () {
              nav.pop();
              f();
            },
            child: Column(children: [
              Icon(i, size: 30, color: AppColors.accent),
              const SizedBox(height: 9),
              FittedBox(fit: BoxFit.scaleDown, child: Text(nome, style: TextStyle(color: AppColors.text, fontSize: 14.5, fontWeight: FontWeight.w600))),
            ]),
          ),
        );
    return Folha(titulo: t.oQueRegistrar, filhos: [
      Row(children: [
        op(Icons.tire_repair, t.calibragem, () => abrirRegistroCalibragem(nav.context, ref.read(veiculoSelecionadoProvider))),
        const SizedBox(width: 10),
        op(Icons.build_circle_outlined, t.revisao, () => nav.push(MaterialPageRoute(builder: (_) => const RevisaoFormScreen()))),
      ]),
      const SizedBox(height: 10),
      Row(children: [
        op(Icons.event_repeat, t.programar, () => abrirProgramar(nav.context)),
        const SizedBox(width: 10),
        op(Icons.event_available, t.lembrete, () => abrirLembrete(nav.context)),
      ]),
    ]);
  }
}
