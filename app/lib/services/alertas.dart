import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../models/abastecimento.dart';
import '../models/lembrete.dart';
import '../models/programacao.dart';
import '../util/consumo.dart';
import '../util/format.dart';
import '../util/ids.dart';
import 'repositories.dart';

/// O lembrete venceu? Data+hora efetiva já passou e não está pago.
bool lembreteVencido(Lembrete l, {DateTime? agora}) =>
    !l.pago && !comHoraEfetiva(l.vencimento).isAfter(agora ?? DateTime.now());

/// Lembretes vencidos do carro selecionado, do mais antigo para o mais novo.
/// Continuam aqui até serem pagos ou remarcados (só abrir a tela não resolve).
final lembretesVencidosProvider = Provider<List<Lembrete>>((ref) {
  final agora = DateTime.now();
  return ref
      .watch(lembretesDoVeiculoProvider)
      .where((l) => lembreteVencido(l, agora: agora))
      .toList()
    ..sort((a, b) => a.vencimento.compareTo(b.vencimento));
});

/// O próximo lembrete que ainda não venceu (ou null).
final proximoLembreteProvider = Provider<Lembrete?>((ref) {
  final agora = DateTime.now();
  final futuros = ref
      .watch(lembretesDoVeiculoProvider)
      .where((l) => !l.pago && !lembreteVencido(l, agora: agora))
      .toList()
    ..sort((a, b) => a.vencimento.compareTo(b.vencimento));
  return futuros.firstOrNull;
});

/// Como o lembrete fica depois de "Já paguei": sem repetição, fica pago;
/// mensal/anual, vai para o próximo período e segue ativo.
Lembrete lembreteResolvido(Lembrete l) {
  final d = l.vencimento;
  return switch (l.recorrencia) {
    Recorrencia.nenhuma => l.copyWith(pago: true),
    Recorrencia.mensal => l.copyWith(vencimento: _maisMeses(d, 1), pago: false),
    Recorrencia.anual => l.copyWith(vencimento: _maisMeses(d, 12), pago: false),
  };
}

/// Mesmo dia, [n] meses depois; dia que não existe vira o último do mês
/// (31/01 → 28/02, e não 03/03).
DateTime _maisMeses(DateTime d, int n) {
  final ultimo = DateTime(d.year, d.month + n + 1, 0).day;
  return DateTime(d.year, d.month + n, d.day > ultimo ? ultimo : d.day, d.hour, d.minute);
}

/// O lembrete de previsão que um item da Programar deve ter: novo, [atual] com
/// data/título em dia, ou null (aviso desligado, ou item sem km nem frequência).
/// O vínculo é pelo `programacaoId`; lembrete manual nunca passa por aqui.
Lembrete? lembreteDoItem(ItemProgramado item, Lembrete? atual, List<Abastecimento> abastecimentos, int mesesFallback, {required bool avisar}) {
  if (!avisar || (item.kmAlvo == null && item.intervaloKm == null)) return null;
  final venc = previsaoLembreteProgramado(item, abastecimentos, mesesFallback);
  if (atual == null) {
    return Lembrete(
      id: novoId(),
      veiculoId: item.veiculoId,
      tipo: TipoLembrete.revisao,
      titulo: item.descricao,
      vencimento: venc,
      pago: item.feito,
      programacaoId: item.id,
    );
  }
  // Alvo novo = nova ocorrência: volta a avisar (desmarca o "pago").
  return atual.copyWith(titulo: item.descricao, vencimento: venc, pago: item.feito || (atual.vencimento == venc && atual.pago));
}
