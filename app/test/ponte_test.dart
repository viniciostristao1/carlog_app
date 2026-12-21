import 'package:carlog/models/abastecimento.dart';
import 'package:carlog/models/calibragem.dart';
import 'package:carlog/models/veiculo.dart';
import 'package:carlog/services/ponte.dart';
import 'package:flutter_test/flutter_test.dart';

// Dados fictícios.
DadosPonte dados({List<Abastecimento>? ab, List<Calibragem>? cal}) => DadosPonte(
      veiculos: const [
        Veiculo(id: 'v1', apelido: 'Carro Azul', modelo: 'Modelo A', placa: 'AAA1A11'),
        Veiculo(id: 'v2', apelido: 'Moto', modelo: 'Modelo B'),
      ],
      selId: 'v1',
      abastecimentos: ab ?? [],
      calibragens: cal ?? [],
    );

final hoje = DateTime(2026, 12, 20);

Map<String, dynamic> add(String id, {String veiculo = '', Map<String, dynamic> extra = const {}}) => {
      'op': 'abast_add',
      'id': id,
      'veiculo': veiculo,
      'data': '2026-12-19',
      'odometro': 12345,
      'litros': 40.0,
      'preco': 5.5,
      ...extra,
    };

void main() {
  test('abastecimento: lança no carro selecionado, repetir não duplica', () {
    final d = dados();
    final r = aplicarComandoCarlog(d, add('aaaaaaaaaaaa'), hoje: hoje);
    expect(r.ok, true, reason: r.msg);
    final a = d.abastecimentos.single;
    expect(a.veiculoId, 'v1');
    expect(a.odometro, 12345);
    expect(a.total, closeTo(220, 0.001));
    expect(a.tanqueCheio, true);
    expect(aplicarComandoCarlog(d, add('aaaaaaaaaaaa'), hoje: hoje).ok, true);
    expect(d.abastecimentos.length, 1);
  });

  test('abastecimento: carro por nome; ambíguo ou inexistente falha; total completa o preço', () {
    final d = dados();
    expect(aplicarComandoCarlog(d, add('b1', veiculo: 'moto'), hoje: hoje).ok, true);
    expect(d.abastecimentos.single.veiculoId, 'v2');
    expect(aplicarComandoCarlog(d, add('b2', veiculo: 'foguete'), hoje: hoje).ok, false);
    final r = aplicarComandoCarlog(
        d, add('b3', extra: {'preco': null, 'total': 200.0}), hoje: hoje);
    expect(r.ok, true, reason: r.msg);
    expect(d.abastecimentos.last.precoLitro, closeTo(5.0, 0.001));
  });

  test('abastecimento: dados inválidos não mexem em nada', () {
    final d = dados();
    for (final extra in [
      {'data': '2026-02-31'},
      {'data': '2027-12-31'},
      {'litros': -1},
      {'odometro': 'abc'},
      {'cheio': 'talvez'},
    ]) {
      expect(aplicarComandoCarlog(d, add('x', extra: extra), hoje: hoje).ok, false, reason: '$extra');
    }
    expect(d.abastecimentos, isEmpty);
  });

  test('abastecimento: edita por referência, limpa campo com vazio, apaga', () {
    final d = dados();
    aplicarComandoCarlog(d, add('cccccccc1234'), hoje: hoje);
    final ref = refDe(d.abastecimentos.single.id);
    var r = aplicarComandoCarlog(
        d, {'op': 'abast_edit', 'alvo': ref, 'novo': {'odometro': 12400, 'posto': 'Posto X'}}, hoje: hoje);
    expect(r.ok, true, reason: r.msg);
    expect(d.abastecimentos.single.odometro, 12400);
    expect(d.abastecimentos.single.posto, 'Posto X');
    expect(d.abastecimentos.single.litros, 40.0); // intacto
    r = aplicarComandoCarlog(d, {'op': 'abast_edit', 'alvo': ref, 'novo': {'odometro': ''}}, hoje: hoje);
    expect(d.abastecimentos.single.odometro, isNull);
    // total novo reajusta o preço (litros mantidos)
    aplicarComandoCarlog(d, {'op': 'abast_edit', 'alvo': ref, 'novo': {'total': 240.0}}, hoje: hoje);
    expect(d.abastecimentos.single.precoLitro, closeTo(6.0, 0.001));
    expect(aplicarComandoCarlog(d, {'op': 'abast_edit', 'alvo': ref, 'novo': {'cor': 'azul'}}, hoje: hoje).ok, false);
    expect(aplicarComandoCarlog(d, {'op': 'abast_edit', 'alvo': 'zzzzzz', 'novo': {'posto': 'a'}}, hoje: hoje).ok, false);
    expect(aplicarComandoCarlog(d, {'op': 'abast_del', 'alvo': ref}, hoje: hoje).ok, true);
    expect(d.abastecimentos, isEmpty);
    expect(aplicarComandoCarlog(d, {'op': 'abast_del', 'alvo': ref}, hoje: hoje).ok, false);
  });

  test('calibragem: lança, edita, apaga; pressão absurda falha', () {
    final d = dados();
    final c = {'op': 'calib_add', 'id': 'dddddddd5678', 'veiculo': '', 'data': '2026-12-18', 'dianteira': 32.0, 'traseira': 30.0};
    expect(aplicarComandoCarlog(d, c, hoje: hoje).ok, true);
    expect(aplicarComandoCarlog(d, c, hoje: hoje).ok, true);
    expect(d.calibragens.length, 1);
    expect(aplicarComandoCarlog(d, {...c, 'id': 'e', 'dianteira': 300.0}, hoje: hoje).ok, false);
    final ref = refDe(d.calibragens.single.id);
    expect(aplicarComandoCarlog(d, {'op': 'calib_edit', 'alvo': ref, 'novo': {'traseira': 31.5, 'obs': 'rodízio'}}, hoje: hoje).ok, true);
    expect(d.calibragens.single.pressaoTraseira, 31.5);
    expect(d.calibragens.single.pressaoDianteira, 32.0);
    expect(d.calibragens.single.observacao, 'rodízio');
    expect(aplicarComandoCarlog(d, {'op': 'calib_del', 'alvo': ref}, hoje: hoje).ok, true);
    expect(d.calibragens, isEmpty);
  });

  test('comando desconhecido e código de conexão', () {
    expect(aplicarComandoCarlog(dados(), {'op': 'x'}, hoje: hoje).ok, false);
    expect(lerCodigo('https://exemplo.test/carlog|segredo'), (url: 'https://exemplo.test/carlog', token: 'segredo'));
    expect(lerCodigo('http://inseguro|x'), isNull);
    expect(lerCodigo('semchave'), isNull);
    expect(lerCodigo(null), isNull);
  });
}
