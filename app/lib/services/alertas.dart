import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../models/lembrete.dart';
import '../util/format.dart';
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
