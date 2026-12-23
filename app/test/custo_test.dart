import 'package:carlog/models/abastecimento.dart';
import 'package:carlog/models/lembrete.dart';
import 'package:carlog/models/revisao.dart';
import 'package:carlog/models/veiculo.dart';
import 'package:carlog/services/alertas.dart';
import 'package:carlog/theme/app_colors.dart';
import 'package:carlog/util/custo.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

Abastecimento ab(String d, double? odo, {double? l, double? p}) =>
    Abastecimento(id: d, data: DateTime.parse(d), odometro: odo, litros: l, precoLitro: p);
Revisao rev(String d, {double? odo, double? custo, bool ehRevisao = true}) =>
    Revisao(id: d, data: DateTime.parse(d), odometro: odo, custo: custo, ehRevisao: ehRevisao);

void main() {
  final abast = [
    ab('2026-10-20', 1000, l: 30, p: 6),
    ab('2026-11-10', 1300, l: 25, p: 6),
    ab('2026-11-28', 1600, l: 25, p: 6),
    ab('2027-01-05', 2000, l: 40, p: 6),
  ];
  final revs = [rev('2026-11-15', odo: 1400, custo: 500), rev('2026-11-20', custo: 100, ehRevisao: false), rev('2026-12-01')];

  group('custo do carro', () {
    test('mês = combustível + revisões e reparos; km desde a última leitura do mês anterior', () {
      final c = custoDoMes(2026, 11, abast, revs);
      expect(c.combustivel, 300);
      expect(c.servicos, 600); // reparo também é gasto
      expect(c.total, 900);
      expect(c.km, 600); // 1000 → 1600
      expect(c.porKm, closeTo(1.5, 1e-9));
    });
    test('mês sem quilometragem não inventa custo por km', () {
      final c = custoDoMes(2026, 12, abast, revs);
      expect(c.total, 0);
      expect(c.porKm, isNull);
    });
    test('ano separa 2026 de 2027 e a soma dos anos é o total', () {
      final a = custoDoAno(2026, abast, revs), b = custoDoAno(2027, abast, revs);
      final t = custoEntre(DateTime(1900), DateTime(9999), abast, revs);
      expect(a.total + b.total, t.total);
      expect(a.km + b.km, t.km);
      expect(t.km, 1000);
    });
    test('sem nada lançado: zero, sem erro', () {
      final c = custoDoMes(2026, 1, const [], const []);
      expect((c.total, c.km, c.porKm), (0, 0, null));
      expect(primeiroLancamento(const [], const []), isNull);
    });
    test('combustível por mês: preço médio pondera pelos litros e ignora o que não tem preço', () {
      final m = abastecimentosPorMes([ab('2026-11-10', 1, l: 10, p: 6), ab('2026-11-20', 2, l: 30, p: 5), ab('2026-11-25', 3, l: 20)]).single;
      expect(m.gasto, 210);
      expect(m.preco, closeTo(5.25, 1e-9));
      expect(m.litros, 60);
      expect(m.itens.first.data.day, 25);
    });
  });

  group('lembrete resolvido', () {
    Lembrete l(DateTime d, Recorrencia r) => Lembrete(id: '1', veiculoId: null, tipo: TipoLembrete.seguro, titulo: '', vencimento: d, recorrencia: r);
    test('sem repetição fica pago; mensal e anual vão para o próximo período', () {
      expect(lembreteResolvido(l(DateTime(2026, 5, 10, 9), Recorrencia.nenhuma)).pago, isTrue);
      final m = lembreteResolvido(l(DateTime(2027, 1, 31, 9), Recorrencia.mensal));
      expect((m.pago, m.vencimento), (false, DateTime(2027, 2, 28, 9))); // e não 3 de março
      expect(lembreteResolvido(l(DateTime(2026, 5, 10, 9), Recorrencia.anual)).vencimento, DateTime(2027, 5, 10, 9));
    });
  });

  test('nome curto do carro sai do apelido ou do começo do modelo', () {
    String n(String modelo, {String apelido = ''}) => Veiculo(id: '1', apelido: apelido, marca: 'GM - Chevrolet', modelo: modelo).nomeCurto;
    expect(n('Onix Hatch LT 1.0'), 'Onix');
    expect(n('CORSA HAT. MAXX 1.4'), 'Corsa');
    expect(n('GRAND SIENA ATTRACTIV'), 'Grand Siena');
    expect(n('HB20 Comfort'), 'HB20');
    expect(n('Onix', apelido: 'Branquinho'), 'Branquinho');
    expect(n(''), 'Chevrolet');
    expect(const Veiculo(id: '1', apelido: '').nomeCurto, 'Meu carro');
  });

  test('as duas cores têm contraste de leitura (4,5) nos textos', () {
    double c(Color a, Color b) {
      final x = a.computeLuminance(), y = b.computeLuminance();
      return ((x > y ? x : y) + .05) / ((x > y ? y : x) + .05);
    }

    addTearDown(() => AppColors.aplicarTema(TemaApp.colheita));
    for (final t in TemaApp.values) {
      AppColors.aplicarTema(t);
      for (final fundo in [AppColors.bg, AppColors.surface]) {
        for (final (n, cor) in [('text', AppColors.text), ('dim', AppColors.dim), ('accentTexto', AppColors.accentTexto), ('ok', AppColors.ok), ('danger', AppColors.danger), ('warn', AppColors.warn)]) {
          expect(c(cor, fundo), greaterThan(4.5), reason: '${t.name} $n');
        }
      }
      expect(c(AppColors.text, AppColors.fundoWarn), greaterThan(4.5));
      expect(c(AppColors.dim, AppColors.fundoWarn), greaterThan(4.5));
      expect(c(AppColors.danger, AppColors.fundoDanger), greaterThan(4.5));
      expect(c(AppColors.onInk, AppColors.ink), greaterThan(4.5));
    }
  });
}
