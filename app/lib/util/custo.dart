import '../models/abastecimento.dart';
import '../models/revisao.dart';

/// Quanto o carro custou num período: combustível + revisões/reparos.
/// Só entra o que tem valor lançado (nada é estimado).
class CustoPeriodo {
  final double combustivel;
  final double servicos;
  final double km; // rodados no período, pelas leituras de odômetro
  const CustoPeriodo({required this.combustivel, required this.servicos, required this.km});

  double get total => combustivel + servicos;

  /// R$ por km rodado (null se o km do período não é conhecido).
  double? get porKm => km > 0 && total > 0 ? total / km : null;
}

/// Custo de [inicio] (inclusive) até [fim] (exclusive).
CustoPeriodo custoEntre(
  DateTime inicio,
  DateTime fim,
  List<Abastecimento> abastecimentos,
  List<Revisao> revisoes,
) {
  bool dentro(DateTime d) => !d.isBefore(inicio) && d.isBefore(fim);
  return CustoPeriodo(
    combustivel: abastecimentos.where((a) => dentro(a.data)).fold(0.0, (s, a) => s + a.total),
    servicos: revisoes.where((r) => dentro(r.data)).fold(0.0, (s, r) => s + (r.custo ?? 0)),
    km: kmEntre(inicio, fim, abastecimentos, revisoes),
  );
}

CustoPeriodo custoDoMes(int ano, int mes, List<Abastecimento> ab, List<Revisao> rev) =>
    custoEntre(DateTime(ano, mes), DateTime(ano, mes + 1), ab, rev);

CustoPeriodo custoDoAno(int ano, List<Abastecimento> ab, List<Revisao> rev) =>
    custoEntre(DateTime(ano), DateTime(ano + 1), ab, rev);

/// Km rodados no período: da última leitura ANTES dele (senão, da primeira
/// dentro) até a maior leitura dentro. Usa abastecimentos e revisões.
double kmEntre(DateTime inicio, DateTime fim, List<Abastecimento> ab, List<Revisao> rev) {
  final leituras = [
    for (final a in ab) if (a.odometro != null) (a.data, a.odometro!),
    for (final r in rev) if (r.odometro != null) (r.data, r.odometro!),
  ]..sort((a, b) => a.$1.compareTo(b.$1));
  double? base, menor, maior;
  for (final (d, o) in leituras) {
    if (d.isBefore(inicio)) {
      base = base == null || o > base ? o : base;
    } else if (d.isBefore(fim)) {
      menor = menor == null || o < menor ? o : menor;
      maior = maior == null || o > maior ? o : maior;
    }
  }
  if (maior == null) return 0;
  final km = maior - (base ?? menor!);
  return km > 0 ? km : 0;
}

/// Primeiro dia com algum lançamento (para saber até onde dá para voltar).
DateTime? primeiroLancamento(List<Abastecimento> ab, List<Revisao> rev) {
  final datas = [for (final a in ab) a.data, for (final r in rev) r.data]..sort();
  return datas.firstOrNull;
}

// ─────────────────────── Combustível mês a mês (gráfico) ───────────────────────

/// Totais dos abastecimentos de um mês do calendário.
class MesCombustivel {
  final int ano, mes;
  final double gasto;
  final double litros;

  /// Preço médio do litro (só o que tem litros e preço); null se não há.
  final double? preco;
  final List<Abastecimento> itens; // mais recente primeiro
  const MesCombustivel({
    required this.ano,
    required this.mes,
    required this.gasto,
    required this.litros,
    required this.preco,
    required this.itens,
  });
}

/// Agrupa por mês (mais recente primeiro). Só meses com abastecimento.
List<MesCombustivel> abastecimentosPorMes(List<Abastecimento> ab) {
  final grupos = <(int, int), List<Abastecimento>>{};
  for (final a in ab) {
    (grupos[(a.data.year, a.data.month)] ??= []).add(a);
  }
  final meses = [
    for (final e in grupos.entries)
      () {
        final itens = e.value..sort((a, b) => b.data.compareTo(a.data));
        final comPreco = itens.where((a) => a.litros != null && a.precoLitro != null);
        final lp = comPreco.fold(0.0, (s, a) => s + a.litros!);
        final gasto = itens.fold(0.0, (s, a) => s + a.total);
        return MesCombustivel(
          ano: e.key.$1,
          mes: e.key.$2,
          gasto: gasto,
          litros: itens.fold(0.0, (s, a) => s + (a.litros ?? 0)),
          preco: lp > 0 ? gasto / lp : null,
          itens: itens,
        );
      }(),
  ];
  return meses..sort((a, b) => a.ano != b.ano ? b.ano.compareTo(a.ano) : b.mes.compareTo(a.mes));
}
