import '../models/abastecimento.dart';
import '../models/programacao.dart';
import '../models/revisao.dart';
import '../models/veiculo.dart';

/// Um trecho de consumo "tanque cheio → tanque cheio". A distância é a diferença
/// de odômetro entre dois abastecimentos completos; os litros são tudo que foi
/// abastecido no intervalo (inclui abastecimentos parciais no meio).
class TrechoConsumo {
  final DateTime dataInicio;
  final DateTime dataFim;
  final double distancia; // km
  final double litros;
  final double custo; // R$ gastos no intervalo
  final int
  ignoradosNoMeio; // nº de abastecimentos IGNORADOS absorvidos no trecho

  /// Fora da média: o usuário marcou o trecho como não-confiável (ex.: km
  /// anotada errada). Continua visível na lista, mas não entra na média geral,
  /// no melhor/pior nem no total gasto.
  final bool foraDaMedia;

  const TrechoConsumo({
    required this.dataInicio,
    required this.dataFim,
    required this.distancia,
    required this.litros,
    required this.custo,
    this.ignoradosNoMeio = 0,
    this.foraDaMedia = false,
  });

  /// Chave estável do trecho (início → fim). É o `id` persistido quando o
  /// usuário marca o trecho como fora da média.
  String get id => idTrecho(dataInicio, dataFim);

  double get kmPorLitro => litros > 0 ? distancia / litros : 0;
  double get custoPorKm => distancia > 0 ? custo / distancia : 0;

  /// Trecho mesclado: a âncora intermediária foi ignorada e seus litros entraram
  /// aqui (rótulo "inclui N ignorado" na tela).
  bool get temIgnorado => ignoradosNoMeio > 0;
}

/// Chave estável de um trecho (início → fim). Não usa odômetro/litros de
/// propósito: se o usuário corrigir um abastecimento, a marcação "fora da
/// média" do intervalo continua valendo.
String idTrecho(DateTime inicio, DateTime fim) =>
    '${inicio.toIso8601String()}__${fim.toIso8601String()}';

/// Resultado consolidado do consumo a partir do histórico de abastecimentos.
///
/// Os trechos marcados em [excluidos] (ver [idTrecho]) continuam em [trechos],
/// com [TrechoConsumo.foraDaMedia], mas NÃO entram na média geral, no melhor
/// nem no pior — a média geral segue ponderada (km válidos ÷ litros válidos).
/// O total gasto e os litros totais somam TODOS os trechos (nada é "desgasto").
/// Sem [excluidos], comporta-se como antes.
class ResumoConsumo {
  final List<TrechoConsumo> trechos; // mais recente primeiro
  final double? mediaGeral; // km/L ponderada (distância/litros do total)
  final double? melhor; // melhor km/L de um trecho
  final double? pior; // pior km/L de um trecho
  final double totalLitros;
  final double totalGasto;

  const ResumoConsumo({
    required this.trechos,
    required this.mediaGeral,
    required this.melhor,
    required this.pior,
    required this.totalLitros,
    required this.totalGasto,
  });

  bool get temMedia => mediaGeral != null;
  static const vazio = ResumoConsumo(
    trechos: [],
    mediaGeral: null,
    melhor: null,
    pior: null,
    totalLitros: 0,
    totalGasto: 0,
  );
}

/// Calcula os trechos full-to-full. Só considera abastecimentos com **odômetro e
/// litros informados** (campos são opcionais). Precisa de ≥2 tanques cheios.
ResumoConsumo calcularConsumo(
  List<Abastecimento> abastecimentos, {
  Set<String> excluidos = const {},
}) {
  final ordenados =
      abastecimentos
          .where((a) => a.odometro != null && a.litros != null)
          .toList()
        ..sort((a, b) => a.odometro!.compareTo(b.odometro!));

  final trechos = <TrechoConsumo>[];
  int? iAnteriorCheio;
  double litrosAcumulados = 0;
  double custoAcumulado = 0;
  int ignoradosAcum = 0;

  for (var j = 0; j < ordenados.length; j++) {
    final atual = ordenados[j];
    if (iAnteriorCheio != null) {
      litrosAcumulados += atual.litros!;
      custoAcumulado += atual.total;
      if (atual.ignorado) ignoradosAcum++;
    }
    // Um abastecimento IGNORADO não fecha trecho nem vira âncora (como um tanque
    // NÃO cheio) — mas seus litros/custo já somaram acima, entrando no próximo
    // trecho válido. Isso é o correto "tanque cheio → tanque cheio" quando a
    // âncora do meio é furada por um abastecimento esquecido.
    if (atual.tanqueCheio && !atual.ignorado) {
      if (iAnteriorCheio != null) {
        final anterior = ordenados[iAnteriorCheio];
        final dist = atual.odometro! - anterior.odometro!;
        if (dist > 0 && litrosAcumulados > 0) {
          trechos.add(
            TrechoConsumo(
              dataInicio: anterior.data,
              dataFim: atual.data,
              distancia: dist,
              litros: litrosAcumulados,
              custo: custoAcumulado,
              ignoradosNoMeio: ignoradosAcum,
            ),
          );
        }
      }
      iAnteriorCheio = j;
      litrosAcumulados = 0;
      custoAcumulado = 0;
      ignoradosAcum = 0;
    }
  }

  if (trechos.isEmpty) return ResumoConsumo.vazio;

  final validos = trechos
      .map(
        (t) => excluidos.contains(t.id)
            ? TrechoConsumo(
                dataInicio: t.dataInicio,
                dataFim: t.dataFim,
                distancia: t.distancia,
                litros: t.litros,
                custo: t.custo,
                ignoradosNoMeio: t.ignoradosNoMeio,
                foraDaMedia: true,
              )
            : t,
      )
      .toList();
  final contam = validos.where((t) => !t.foraDaMedia).toList();
  // Totais (gasto/litros) somam TODOS os trechos, inclusive os fora da média.
  final gastoTotal = validos.fold<double>(0, (s, t) => s + t.custo);
  final litrosTodos = validos.fold<double>(0, (s, t) => s + t.litros);
  if (contam.isEmpty) {
    validos.sort((a, b) => b.dataFim.compareTo(a.dataFim)); // recente primeiro
    return ResumoConsumo(
      trechos: validos,
      mediaGeral: null,
      melhor: null,
      pior: null,
      totalLitros: litrosTodos,
      totalGasto: gastoTotal,
    );
  }

  final distTotal = contam.fold<double>(0, (s, t) => s + t.distancia);
  final litrosTotal = contam.fold<double>(0, (s, t) => s + t.litros);
  final kmls = contam.map((t) => t.kmPorLitro).toList()..sort();

  validos.sort((a, b) => b.dataFim.compareTo(a.dataFim)); // recente primeiro

  return ResumoConsumo(
    trechos: validos,
    mediaGeral: litrosTotal > 0 ? distTotal / litrosTotal : null,
    melhor: kmls.last,
    pior: kmls.first,
    totalLitros: litrosTodos,
    totalGasto: gastoTotal,
  );
}

// ─────────────────────────── Média histórica por mês ───────────────────────────

/// Agregado de um mês para a seção "Média por mês".
///
/// Regra de atribuição: cada trecho pertence ao mês em que o tanque foi
/// FECHADO ([TrechoConsumo.dataFim]).
///
/// O [km], os [litros] e a [media] usam só os trechos que contam
/// (a média é km ÷ litros dos válidos); o [gasto] soma TODOS os trechos do
/// mês, inclusive os fora da média (mesma regra do total gasto geral).
class MesConsumo {
  final int ano;
  final int mes;
  final double km;
  final double litros;
  final double? media;
  final double gasto;
  final List<TrechoConsumo> trechos; // todos do mês, recente primeiro

  const MesConsumo({
    required this.ano,
    required this.mes,
    required this.km,
    required this.litros,
    required this.media,
    required this.gasto,
    required this.trechos,
  });
}

/// Agrupa [trechos] por mês de fechamento (dataFim), do mais recente para o
/// mais antigo. Só meses com trechos. Leitura pura: não cria nem altera nada.
List<MesConsumo> agruparTrechosPorMes(List<TrechoConsumo> trechos) {
  final porMes = <String, List<TrechoConsumo>>{};
  for (final t in trechos) {
    final chave = '${t.dataFim.year}-${t.dataFim.month}';
    (porMes[chave] ??= []).add(t);
  }
  final meses = porMes.values.map((lista) {
    lista.sort((a, b) => b.dataFim.compareTo(a.dataFim));
    final validos = lista.where((t) => !t.foraDaMedia).toList();
    final km = validos.fold<double>(0, (s, t) => s + t.distancia);
    final litros = validos.fold<double>(0, (s, t) => s + t.litros);
    return MesConsumo(
      ano: lista.first.dataFim.year,
      mes: lista.first.dataFim.month,
      km: km,
      litros: litros,
      media: litros > 0 ? km / litros : null,
      gasto: lista.fold<double>(0, (s, t) => s + t.custo),
      trechos: List.of(lista),
    );
  }).toList();
  meses.sort((a, b) {
    final c = b.ano.compareTo(a.ano);
    return c != 0 ? c : b.mes.compareTo(a.mes);
  });
  return meses;
}

/// Km rodados num mês, a partir das leituras de odômetro dos abastecimentos.
/// Usa a última leitura antes do mês como base; senão a menor leitura do mês.
double kmRodadosNoMes(List<Abastecimento> abastecimentos, int ano, int mes) {
  final inicio = DateTime(ano, mes);
  final fim = DateTime(ano, mes + 1);
  final ordenados = abastecimentos.where((a) => a.odometro != null).toList()
    ..sort((a, b) => a.data.compareTo(b.data));

  double? base;
  double? maxNoMes;
  double? minNoMes;
  for (final a in ordenados) {
    final o = a.odometro!;
    if (a.data.isBefore(inicio)) {
      base = o;
    } else if (a.data.isBefore(fim)) {
      maxNoMes = (maxNoMes == null || o > maxNoMes) ? o : maxNoMes;
      minNoMes = (minNoMes == null || o < minNoMes) ? o : minNoMes;
    }
  }
  if (maxNoMes == null) return 0;
  final origem = base ?? minNoMes!;
  final km = maxNoMes - origem;
  return km > 0 ? km : 0;
}

/// Ritmo em **km/dia** pela janela dos últimos [dias] dias (fallback = tudo).
double? ritmoKmPorDia(List<Abastecimento> abastecimentos, {int dias = 90}) {
  final validos = abastecimentos.where((a) => a.odometro != null).toList()
    ..sort((a, b) => a.data.compareTo(b.data));
  if (validos.length < 2) return null;
  final corte = DateTime.now().subtract(Duration(days: dias));
  var janela = validos.where((a) => !a.data.isBefore(corte)).toList();
  if (janela.length < 2) janela = validos;
  final dist = janela.last.odometro! - janela.first.odometro!;
  final ndias = janela.last.data.difference(janela.first.data).inDays;
  if (dist <= 0 || ndias <= 0) return null;
  return dist / ndias;
}

/// Data provável para percorrer [faltamKm], dado um ritmo em km/dia.
DateTime? previsaoData(double faltamKm, double? kmPorDia) {
  if (kmPorDia == null || kmPorDia <= 0 || faltamKm <= 0) return null;
  final dias = (faltamKm / kmPorDia).ceil();
  return DateTime.now().add(Duration(days: dias));
}

/// Odômetro mais recente conhecido (maior leitura registrada).
double? ultimoOdometro(List<Abastecimento> abastecimentos) {
  final odos = abastecimentos
      .where((a) => a.odometro != null)
      .map((a) => a.odometro!);
  if (odos.isEmpty) return null;
  return odos.reduce((a, b) => a > b ? a : b);
}

/// Sugestão de odômetro = último + ritmo (km/dia) × dias desde a última leitura.
/// Usa abastecimentos + revisões juntos (mesma base da previsão de revisão).
/// Sem pelo menos 2 leituras não existe ritmo → não sugere (null), em vez de
/// repetir o último odômetro. Mesmo no mesmo dia da última leitura, projeta
/// 1 dia de rodagem — é uma ESTIMATIVA de onde o carro provavelmente está.
int? sugestaoOdometro(List<Abastecimento> ab, List<Revisao> revs) {
  final leituras = _leituras(ab, revs);
  if (leituras.length < 2) return null;
  double odo = leituras.first.$2;
  DateTime dataOdo = leituras.first.$1;
  for (final l in leituras) {
    if (l.$2 > odo) {
      odo = l.$2;
      dataOdo = l.$1;
    }
    if (l.$1.isAfter(dataOdo) && l.$2 == odo) dataOdo = l.$1;
  }
  final corte = DateTime.now().subtract(const Duration(days: 365));
  var jan = leituras.where((l) => !l.$1.isBefore(corte)).toList();
  if (jan.length < 2) jan = leituras;
  final dist = jan.last.$2 - jan.first.$2;
  final ndias = jan.last.$1.difference(jan.first.$1).inDays;
  if (dist <= 0 || ndias <= 0) return null;
  final kmDia = dist / ndias;
  final dias = DateTime.now().difference(dataOdo).inDays;
  final est = odo + kmDia * (dias < 1 ? 1 : dias);
  return est.round();
}

// ─────────────────────────── Previsão de revisão ───────────────────────────

/// Previsão da próxima revisão, combinando abastecimentos + revisões.
class PrevisaoRevisao {
  final double? alvoKm; // odômetro estimado da próxima revisão
  final double? faltamKm; // alvoKm - odômetro atual (negativo = já passou)
  final DateTime? data; // data provável
  final double? mediaKmMes12; // média de km/mês nos últimos 12 meses
  final bool vencida;

  const PrevisaoRevisao({
    this.alvoKm,
    this.faltamKm,
    this.data,
    this.mediaKmMes12,
    this.vencida = false,
  });

  static const vazio = PrevisaoRevisao();
}

/// Todas as leituras de odômetro (abastecimentos + revisões), por data.
List<(DateTime, double)> _leituras(List<Abastecimento> ab, List<Revisao> revs) {
  final r = <(DateTime, double)>[];
  for (final a in ab) {
    if (a.odometro != null) r.add((a.data, a.odometro!));
  }
  for (final v in revs) {
    if (v.odometro != null) r.add((v.data, v.odometro!));
  }
  r.sort((a, b) => a.$1.compareTo(b.$1));
  return r;
}

/// Estima a próxima revisão. **Alvo (km) = última REVISÃO + intervalo do
/// CADASTRO** (fixo). Reparos (`ehRevisao == false`) não entram na base do alvo
/// nem da data — só as revisões contam; o odômetro deles, porém, continua
/// valendo como leitura do km atual. O que melhora é a **DATA**: km atual =
/// maior leitura de abastecimentos + revisões; ritmo = km/dia dos últimos 12
/// meses juntando as duas fontes. Se não der por km, cai para o tempo (última
/// revisão + intervalo de meses do cadastro).
PrevisaoRevisao preverRevisao(
  Veiculo v,
  List<Abastecimento> abastecimentos,
  List<Revisao> revisoes,
) {
  final leituras = _leituras(abastecimentos, revisoes);
  if (leituras.isEmpty) return PrevisaoRevisao.vazio;

  double odoAtual = leituras.first.$2;
  for (final l in leituras) {
    if (l.$2 > odoAtual) odoAtual = l.$2;
  }

  // ritmo km/dia nos últimos 12 meses (fallback = todo o histórico)
  double? kmDia;
  if (leituras.length >= 2) {
    final corte = DateTime.now().subtract(const Duration(days: 365));
    var jan = leituras.where((l) => !l.$1.isBefore(corte)).toList();
    if (jan.length < 2) jan = leituras;
    final dist = jan.last.$2 - jan.first.$2;
    final dias = jan.last.$1.difference(jan.first.$1).inDays;
    if (dist > 0 && dias > 0) kmDia = dist / dias;
  }
  final media12 = kmDia != null ? kmDia * 30 : null;

  // Só revisões entram na base do cálculo (reparo fica de fora).
  final revsBase = revisoes.where((r) => r.ehRevisao).toList();

  // Alvo (km) = odômetro da ÚLTIMA revisão + o intervalo do CADASTRO (fixo).
  final revsOdo = revsBase.where((r) => r.odometro != null).toList()
    ..sort((a, b) => a.odometro!.compareTo(b.odometro!));
  final baseOdo = revsOdo.isNotEmpty ? revsOdo.last.odometro! : odoAtual;
  final alvoKm = baseOdo + v.revisaoIntervaloKm;
  final faltamKm = alvoKm - odoAtual;

  // DATA = data da última revisão + o tempo para rodar UM intervalo no ritmo dos
  // últimos 12 meses (método do usuário — robusto a odômetro desatualizado). Sem
  // ritmo: última revisão + o intervalo de meses do cadastro.
  final revsData = [...revsBase]..sort((a, b) => a.data.compareTo(b.data));
  DateTime? data;
  if (revsData.isNotEmpty) {
    final ult = revsData.last.data;
    if (kmDia != null && kmDia > 0) {
      data = ult.add(Duration(days: (v.revisaoIntervaloKm / kmDia).round()));
    } else {
      data = DateTime(ult.year, ult.month + v.revisaoIntervaloMeses, ult.day);
    }
  }

  final vencida = data != null ? data.isBefore(DateTime.now()) : faltamKm <= 0;

  return PrevisaoRevisao(
    alvoKm: alvoKm,
    faltamKm: faltamKm,
    data: data,
    mediaKmMes12: media12,
    vencida: vencida,
  );
}

// ─────────────────────────── Progresso da revisão ───────────────────────────

/// Progresso do intervalo até a próxima revisão (alimenta a barra da home).
class ProgressoRevisao {
  final double? baseKm; // odômetro da última revisão (início do intervalo)
  final double? alvoKm; // odômetro alvo da próxima revisão
  final double? atualKm; // odômetro atual conhecido
  final double? fracao; // 0..1 (1 = chegou/passou do alvo)
  final double? faltamKm;

  const ProgressoRevisao({
    this.baseKm,
    this.alvoKm,
    this.atualKm,
    this.fracao,
    this.faltamKm,
  });

  static const vazio = ProgressoRevisao();
}

/// Combina [preverRevisao] com o intervalo do cadastro para dar a fração já
/// percorrida desde a última revisão. Sem intervalo (> 0) ou sem alvo → vazio.
ProgressoRevisao progressoRevisao(
  Veiculo v,
  List<Abastecimento> abastecimentos,
  List<Revisao> revisoes,
) {
  if (v.revisaoIntervaloKm <= 0) return ProgressoRevisao.vazio;
  final prev = preverRevisao(v, abastecimentos, revisoes);
  final alvo = prev.alvoKm;
  if (alvo == null) return ProgressoRevisao.vazio;
  final atual = alvo - (prev.faltamKm ?? 0);
  final base = alvo - v.revisaoIntervaloKm;
  final fracao = ((atual - base) / v.revisaoIntervaloKm).clamp(0.0, 1.0);
  return ProgressoRevisao(
    baseKm: base,
    alvoKm: alvo,
    atualKm: atual,
    fracao: fracao,
    faltamKm: prev.faltamKm,
  );
}

// ──────────────────── Item da Programar ────────────────────

/// Quanto do caminho até o km-alvo já foi rodado (0 a 1), para a barra. Começa
/// um intervalo antes do alvo ou, sem intervalo, no km de quando o item foi
/// criado. `null` = falta o alvo ou o km atual.
double? progressoProgramado(ItemProgramado item, List<Abastecimento> abastecimentos) {
  final alvo = item.kmAlvo, odo = ultimoOdometro(abastecimentos);
  if (alvo == null || odo == null) return null;
  if (odo >= alvo) return 1;
  final double base;
  if ((item.intervaloKm ?? 0) > 0) {
    base = alvo - item.intervaloKm!;
  } else {
    final antes = abastecimentos.where((a) => !a.data.isAfter(item.criadoEm)).toList();
    base = ultimoOdometro(antes) ?? odo;
  }
  return base >= alvo ? 0 : ((odo - base) / (alvo - base)).clamp(0.0, 1.0);
}

// ──────────────────── Lembrete do item da Programar ────────────────────

/// Data prevista do lembrete de um item da Programar: pelo **km-alvo** do item
/// ou, sem alvo, pelo **próximo ciclo** a partir do km atual (`odo + intervalo`),
/// convertendo a distância em data pelo ritmo de rodagem (km/dia). Alvo já
/// vencido → hoje às 9h (aparece como alerta na hora). Sem leitura de km, cai no
/// intervalo de meses do cadastro ([mesesFallback]).
DateTime previsaoLembreteProgramado(
  ItemProgramado item,
  List<Abastecimento> abastecimentos,
  int mesesFallback,
) {
  final odo = ultimoOdometro(abastecimentos);
  final ritmo = ritmoKmPorDia(abastecimentos);
  final alvo =
      item.kmAlvo ??
      (odo != null && item.intervaloKm != null
          ? odo + item.intervaloKm!
          : null);
  if (alvo != null && odo != null) {
    final falta = alvo - odo;
    if (falta <= 0) return _as9(DateTime.now());
    final d = previsaoData(falta, ritmo);
    if (d != null) return _as9(d);
  }
  return _as9(DateTime.now().add(Duration(days: mesesFallback * 30)));
}

DateTime _as9(DateTime d) => DateTime(d.year, d.month, d.day, 9);
