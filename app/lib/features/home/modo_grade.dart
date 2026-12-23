import 'package:flutter/material.dart';

import '../../l10n/strings.dart';
import '../../theme/app_colors.dart';
import '../../util/format.dart';
import '../../widgets/pecas.dart';
import 'carro_desenho.dart';
import 'dados_home.dart';

/// Para onde cada cartão da tela inicial leva.
class RotasHome {
  final VoidCallback combustivel, consumo, revisoes, calibragem, lembretes, fipe, custo;
  const RotasHome({
    required this.combustivel,
    required this.consumo,
    required this.revisoes,
    required this.calibragem,
    required this.lembretes,
    required this.fipe,
    required this.custo,
  });
}

/// Modo **Grade**: a quilometragem, um cartão por assunto (com o número do
/// momento) e o custo do mês. O que pede atenção fica com fundo amarelo.
class ModoGrade extends StatelessWidget {
  final DadosHome d;
  final AppStrings t;
  final RotasHome rotas;
  const ModoGrade({super.key, required this.d, required this.t, required this.rotas});

  @override
  Widget build(BuildContext context) {
    final r = d.revisao;
    final falta = r.faltamKm;
    final cartoes = [
      _Assunto(Icons.local_gas_station, d.gastoMes > 0 ? moeda(d.gastoMes) : '—', t.combustivelTitulo, t.nesteMes, rotas.combustivel),
      _Assunto(Icons.speed, d.consumo != null ? kmL(d.consumo!) : '—', t.consumo, t.mediaGeralCurta, rotas.consumo),
      _Assunto(
          Icons.build_circle_outlined,
          r.vencida
              ? t.revisaoVencidaCurta
              : r.data != null
                  ? diaMes(r.data!)
                  : (falta != null && falta > 0 ? km(falta) : '—'),
          t.catRevisoes,
          falta != null && falta > 0 ? t.faltamKm(km(falta)) : '',
          rotas.revisoes,
          pede: r.vencida),
      _Assunto(Icons.tire_repair, d.ultimaCalib == null ? '—' : t.desdeAte(d.ultimaCalib!), t.catCalibragem,
          d.ultimaCalib == null ? t.nuncaRegistrada : (d.calibPede ? t.valeCalibrarCurto : t.emDia), rotas.calibragem,
          pede: d.calibPede),
      d.vencidos.isNotEmpty
          ? _Assunto(Icons.event_busy, t.nVencidos(d.vencidos.length), t.catLembretes, t.nomeLembrete(d.vencidos.first), rotas.lembretes, pede: true)
          : _Assunto(Icons.event_available, d.proximo != null ? diaMes(d.proximo!.vencimento) : t.nenhum, t.catLembretes,
              d.proximo != null ? t.nomeLembrete(d.proximo!) : '', rotas.lembretes),
      _Assunto(Icons.sell_outlined, d.veiculo?.fipeValor != null ? reais0(d.veiculo!.fipeValor!) : '—', t.fipe, d.veiculo?.fipeMesRef ?? '', rotas.fipe),
    ];
    return Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
      Cartao(
        padding: const EdgeInsets.fromLTRB(18, 14, 14, 14),
        onTap: rotas.combustivel,
        child: Row(children: [
          Expanded(
            flex: 10,
            child: d.odometro == null
                ? Text(t.semKm, style: TextStyle(color: AppColors.dim, fontSize: 14.5))
                : Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                    FittedBox(
                      fit: BoxFit.scaleDown,
                      child: Text(km(d.odometro!), style: TextStyle(color: AppColors.text, fontSize: 26, fontWeight: FontWeight.w600, height: 1.15, fontFeatures: const [FontFeature.tabularFigures()])),
                    ),
                    const SizedBox(height: 2),
                    if (d.kmMes > 0) Text(t.kmNesteMes(km(d.kmMes)), style: TextStyle(color: AppColors.dim, fontSize: 13.5)),
                  ]),
          ),
          const SizedBox(width: 12),
          const Expanded(flex: 11, child: CarroDesenho()),
        ]),
      ),
      for (var i = 0; i < cartoes.length; i += 2) ...[
        const SizedBox(height: 10),
        IntrinsicHeight(
          child: Row(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
            Expanded(child: cartoes[i]),
            const SizedBox(width: 10),
            Expanded(child: cartoes[i + 1]),
          ]),
        ),
      ],
      const SizedBox(height: 10),
      Cartao(
        padding: const EdgeInsets.fromLTRB(16, 15, 12, 15),
        onTap: rotas.custo,
        child: Row(children: [
          Icon(Icons.payments_outlined, size: 23, color: AppColors.accent),
          const SizedBox(width: 12),
          Expanded(
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text(t.custoCarro, style: TextStyle(color: AppColors.text, fontSize: 15, fontWeight: FontWeight.w500)),
              Text(t.nesteMes, style: TextStyle(color: AppColors.dim, fontSize: 13)),
            ]),
          ),
          Text(d.custoMes.total > 0 ? moeda(d.custoMes.total) : '—', style: TextStyle(color: AppColors.text, fontSize: 17, fontWeight: FontWeight.w600)),
          Icon(Icons.chevron_right, color: AppColors.dim),
        ]),
      ),
    ]);
  }
}

class _Assunto extends StatelessWidget {
  final IconData icone;
  final String valor, nome, detalhe;
  final VoidCallback onTap;
  final bool pede;
  const _Assunto(this.icone, this.valor, this.nome, this.detalhe, this.onTap, {this.pede = false});

  @override
  Widget build(BuildContext context) => Cartao(
        cor: pede ? AppColors.fundoWarn : null,
        padding: const EdgeInsets.fromLTRB(15, 13, 12, 13),
        onTap: onTap,
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Row(children: [
            Icon(icone, size: 23, color: AppColors.accent),
            const Spacer(),
            if (pede) Container(width: 11, height: 11, decoration: BoxDecoration(color: AppColors.accent, shape: BoxShape.circle)),
          ]),
          const SizedBox(height: 13),
          FittedBox(
            fit: BoxFit.scaleDown,
            alignment: Alignment.centerLeft,
            child: Text(valor, style: TextStyle(color: AppColors.text, fontSize: 20, fontWeight: FontWeight.w600, height: 1.2, fontFeatures: const [FontFeature.tabularFigures()])),
          ),
          const SizedBox(height: 2),
          Text(nome, maxLines: 1, overflow: TextOverflow.ellipsis, style: TextStyle(color: AppColors.text, fontSize: 14, fontWeight: FontWeight.w500)),
          Text(detalhe, maxLines: 1, overflow: TextOverflow.ellipsis, style: TextStyle(color: AppColors.dim, fontSize: 13)),
        ]),
      );
}
