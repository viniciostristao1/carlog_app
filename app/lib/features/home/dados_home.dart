import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../models/lembrete.dart';
import '../../models/veiculo.dart';
import '../../services/alertas.dart';
import '../../services/prefs.dart';
import '../../services/repositories.dart';
import '../../util/consumo.dart';
import '../../util/custo.dart';

/// Calibragem pede atenção a partir de 30 dias (mesmo limite da tela dela).
const diasCalibAlerta = 30;

/// Tudo que os dois modos da tela inicial mostram, já calculado.
class DadosHome {
  final Veiculo? veiculo;
  final double? odometro;
  final double kmMes;
  final double gastoMes; // combustível
  final double? consumo; // km/L, média geral
  final PrevisaoRevisao revisao;
  final DateTime? ultimaCalib;
  final bool calibAdiada; // "Lembrar em 7 dias" ainda valendo
  final List<Lembrete> vencidos;
  final Lembrete? proximo;
  final CustoPeriodo custoMes;

  const DadosHome({
    required this.veiculo,
    required this.odometro,
    required this.kmMes,
    required this.gastoMes,
    required this.consumo,
    required this.revisao,
    required this.ultimaCalib,
    required this.calibAdiada,
    required this.vencidos,
    required this.proximo,
    required this.custoMes,
  });

  int? get diasCalib => ultimaCalib == null ? null : DateTime.now().difference(ultimaCalib!).inDays;
  bool get calibPede => (diasCalib ?? 0) >= diasCalibAlerta && !calibAdiada;
  int get avisos => vencidos.length + (revisao.vencida ? 1 : 0) + (calibPede ? 1 : 0);
}

final dadosHomeProvider = Provider<DadosHome>((ref) {
  final v = ref.watch(veiculoSelecionadoProvider);
  final ab = ref.watch(abastecimentosDoVeiculoProvider);
  final rev = ref.watch(revisoesDoVeiculoProvider);
  final fora = ref.watch(trechosExcluidosDoVeiculoProvider);
  final calib = ref.watch(calibragemDoVeiculoProvider).map((c) => c.data).toList()..sort();
  final adiada = ref.watch(calibAdiadaProvider).value?[v?.id ?? ''];
  final agora = DateTime.now();
  final custo = custoDoMes(agora.year, agora.month, ab, rev);
  return DadosHome(
    veiculo: v,
    odometro: ultimoOdometro(ab),
    kmMes: kmRodadosNoMes(ab, agora.year, agora.month),
    gastoMes: custo.combustivel,
    consumo: calcularConsumo(ab, excluidos: {for (final e in fora) e.id}).mediaGeral,
    revisao: v == null ? PrevisaoRevisao.vazio : preverRevisao(v, ab, rev),
    ultimaCalib: calib.lastOrNull,
    calibAdiada: adiada != null && adiada.isAfter(agora),
    vencidos: ref.watch(lembretesVencidosProvider),
    proximo: ref.watch(proximoLembreteProvider),
    custoMes: custo,
  );
});
