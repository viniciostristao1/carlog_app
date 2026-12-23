import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../l10n/strings.dart';
import '../../models/calibragem.dart';
import '../../models/lembrete.dart';
import '../../services/alertas.dart';
import '../../services/prefs.dart';
import '../../services/repositories.dart';
import '../../theme/app_colors.dart';
import '../../util/format.dart';
import '../../util/ids.dart';
import '../../util/messenger.dart';
import '../../widgets/pecas.dart';
import '../lembretes/lembretes_screen.dart';
import '../revisoes/revisao_form_screen.dart';
import 'dados_home.dart';
import 'modo_grade.dart' show RotasHome;

/// Modo **Atenção**: só o que pede ação, cada aviso com o botão que resolve, e o
/// resto do carro numa lista "Em dia".
class ModoAtencao extends ConsumerWidget {
  final DadosHome d;
  final AppStrings t;
  final RotasHome rotas;
  const ModoAtencao({super.key, required this.d, required this.t, required this.rotas});

  static const _maxLembretes = 3;

  Future<void> _resolver(WidgetRef ref, Lembrete l) async {
    final n = ref.read(lembretesProvider.notifier);
    await n.salvar(lembreteResolvido(l));
    avisarComDesfazer(t.marcadoFeito, t.desfazer, () => n.salvar(l));
  }

  Future<void> _calibrei(WidgetRef ref) async {
    final n = ref.read(calibragemProvider.notifier);
    final c = Calibragem(
      id: novoId(),
      veiculoId: d.veiculo?.id,
      data: DateTime.now(),
      pressaoDianteira: d.veiculo?.pressaoDianteira,
      pressaoTraseira: d.veiculo?.pressaoTraseira,
    );
    await n.salvar(c);
    avisarComDesfazer(t.calibragemRegistrada, t.desfazer, () => n.remover(c.id));
  }

  Future<void> _adiar(WidgetRef ref) async {
    final n = ref.read(calibAdiadaProvider.notifier);
    final id = d.veiculo?.id ?? '';
    await n.definir(id, DateTime.now().add(const Duration(days: 7)));
    avisarComDesfazer(t.avisoAdiado, t.desfazer, () => n.definir(id, null));
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final r = d.revisao;
    final avisos = <Widget>[
      for (final l in d.vencidos.take(_maxLembretes))
        _Aviso(
          grave: true,
          icone: Icons.event_busy,
          titulo: t.venceu(t.nomeLembrete(l)),
          detalhe: [t.desdeAte(l.vencimento), if (l.valor != null) moeda(l.valor!)].join(', '),
          forte: t.ehConta(l.tipo) ? t.jaPaguei : t.feito,
          onForte: () => _resolver(ref, l),
          calmo: t.mudarData,
          onCalmo: () => abrirLembrete(context, original: l),
        ),
      if (d.vencidos.length > _maxLembretes)
        Center(child: TextButton(onPressed: rotas.lembretes, child: Text(t.maisLembretes(d.vencidos.length - _maxLembretes)))),
      if (r.vencida)
        _Aviso(
          grave: true,
          icone: Icons.build_circle_outlined,
          titulo: t.revisaoVencida,
          detalhe: r.data != null ? '${t.estavaPrevista} ${t.paraODia(dataCurta(r.data!))}' : t.revisaoPodeVencida,
          forte: t.registrarRevisao,
          onForte: () => Navigator.of(context).push(MaterialPageRoute(builder: (_) => const RevisaoFormScreen())),
          calmo: t.verRevisoes,
          onCalmo: rotas.revisoes,
        ),
      if (d.calibPede)
        _Aviso(
          grave: false,
          icone: Icons.tire_repair,
          titulo: t.calibrarPneus,
          detalhe: t.ultimaFoi(t.desdeAte(d.ultimaCalib!)),
          forte: t.calibreiHoje,
          onForte: () => _calibrei(ref),
          calmo: t.lembrar7Dias,
          onCalmo: () => _adiar(ref),
        ),
    ];

    final emDia = <(String, String, VoidCallback)>[
      if (!r.vencida && (r.data != null || (r.faltamKm ?? 0) > 0))
        (t.catRevisoes, r.data != null ? diaMes(r.data!) : t.faltamKm(km(r.faltamKm!)), rotas.revisoes),
      if (d.consumo != null) (t.consumo, kmL(d.consumo!), rotas.consumo),
      if (!d.calibPede && d.ultimaCalib != null) (t.catCalibragem, t.desdeAte(d.ultimaCalib!), rotas.calibragem),
      if (d.vencidos.isEmpty) (t.catLembretes, d.proximo != null ? '${t.nomeLembrete(d.proximo!)}, ${diaMes(d.proximo!.vencimento)}' : t.nenhum, rotas.lembretes),
      if (d.veiculo?.fipeValor != null) (t.fipe, reais0(d.veiculo!.fipeValor!), rotas.fipe),
      if (d.custoMes.total > 0) (t.custoCarro, moeda(d.custoMes.total), rotas.custo),
    ];

    return Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
      Padding(
        padding: const EdgeInsets.fromLTRB(2, 6, 2, 0),
        child: Text(t.atencaoTitulo(d.avisos), style: titulo(27)),
      ),
      if (avisos.isEmpty)
        Padding(
          padding: const EdgeInsets.fromLTRB(2, 6, 2, 0),
          child: Text(t.atencaoTudoOk, style: TextStyle(color: AppColors.dim, fontSize: 15)),
        ),
      for (final a in avisos) Padding(padding: const EdgeInsets.only(top: 12), child: a),
      if (emDia.isNotEmpty) ...[
        const SizedBox(height: 22),
        TituloParte(t.emDiaTitulo),
        const SizedBox(height: 10),
        Cartao(
          padding: EdgeInsets.zero,
          child: Column(children: [
            for (var i = 0; i < emDia.length; i++) ...[
              if (i > 0) Divider(height: 1, indent: 16, endIndent: 16, color: AppColors.line),
              InkWell(
                onTap: emDia[i].$3,
                borderRadius: Cartao.raio,
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(14, 13, 10, 13),
                  child: Row(children: [
                    Icon(Icons.check_circle, size: 20, color: AppColors.ok),
                    const SizedBox(width: 10),
                    Text(emDia[i].$1, style: TextStyle(color: AppColors.text, fontSize: 15, fontWeight: FontWeight.w500)),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Text(emDia[i].$2,
                          textAlign: TextAlign.end, maxLines: 1, overflow: TextOverflow.ellipsis, style: TextStyle(color: AppColors.dim, fontSize: 14.5)),
                    ),
                    Icon(Icons.chevron_right, size: 21, color: AppColors.dim),
                  ]),
                ),
              ),
            ],
          ]),
        ),
      ],
    ]);
  }
}

class _Aviso extends StatelessWidget {
  final bool grave;
  final IconData icone;
  final String titulo, detalhe, forte, calmo;
  final VoidCallback onForte, onCalmo;
  const _Aviso({
    required this.grave,
    required this.icone,
    required this.titulo,
    required this.detalhe,
    required this.forte,
    required this.onForte,
    required this.calmo,
    required this.onCalmo,
  });

  @override
  Widget build(BuildContext context) {
    final estilo = OutlinedButton.styleFrom(padding: const EdgeInsets.symmetric(horizontal: 8), minimumSize: const Size(0, 46));
    Widget texto(String s) => FittedBox(fit: BoxFit.scaleDown, child: Text(s, maxLines: 1));
    return Cartao(
      child: Column(children: [
        Row(children: [
          Container(
            width: 44,
            height: 44,
            decoration: BoxDecoration(color: grave ? AppColors.fundoDanger : AppColors.fundoWarn, borderRadius: BorderRadius.circular(14)),
            child: Icon(icone, size: 24, color: grave ? AppColors.danger : AppColors.warn),
          ),
          const SizedBox(width: 13),
          Expanded(
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text(titulo, style: TextStyle(color: AppColors.text, fontSize: 17, fontWeight: FontWeight.w600, height: 1.25)),
              const SizedBox(height: 1),
              Text(detalhe, style: TextStyle(color: AppColors.dim, fontSize: 14)),
            ]),
          ),
        ]),
        const SizedBox(height: 14),
        Row(children: [
          Expanded(
            child: OutlinedButton(
              style: estilo.copyWith(backgroundColor: WidgetStatePropertyAll(AppColors.ink), foregroundColor: WidgetStatePropertyAll(AppColors.onInk)),
              onPressed: onForte,
              child: texto(forte),
            ),
          ),
          const SizedBox(width: 8),
          Expanded(child: OutlinedButton(style: estilo, onPressed: onCalmo, child: texto(calmo))),
        ]),
      ]),
    );
  }
}
