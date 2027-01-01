import 'package:carlog/models/abastecimento.dart';
import 'package:carlog/models/calibragem.dart';
import 'package:carlog/models/revisao.dart';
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

  Resultado faz(DadosPonte d, Map<String, dynamic> c) => aplicarComandoCarlog(d, c, hoje: hoje);
  DadosPonte comKm() => dados(ab: [
        Abastecimento(id: 'k1', veiculoId: 'v1', data: DateTime(2026, 11, 20), odometro: 9000),
        Abastecimento(id: 'k2', data: DateTime(2026, 12, 20), odometro: 10000), // sem carro = do primeiro
        Abastecimento(id: 'k3', veiculoId: 'v2', data: DateTime(2026, 12, 20), odometro: 777),
      ]);

  test('histórico: lança com peças e preço, não duplica, edita só o pedido, apaga', () {
    final d = dados();
    final c = {
      'op': 'serv_add', 'id': 'ffffffff0001', 'criado': 1.5, 'veiculo': '', 'data': '2026-12-19',
      'itens': 'Óleo do motor; Filtro de óleo@45,90 ;', 'odometro': 10000.0, 'custo': 250.0, 'oficina': 'Oficina X',
    };
    final r = faz(d, c);
    expect(r.ok, true, reason: r.msg);
    expect(faz(d, c).ok, true);
    final s = d.revisoes.single;
    expect(s.itens, ['Óleo do motor', 'Filtro de óleo — R\$ 45,90']); // mesmo formato da tela
    expect((s.veiculoId, s.custo, s.local, s.ehRevisao, s.odometro), ('v1', 250, 'Oficina X', true, 10000));
    final ref = refDe(s.id);
    expect(faz(d, {'op': 'serv_edit', 'alvo': ref, 'novo': {'custo': 300, 'tipo': 'reparo'}}).ok, true);
    expect((d.revisoes.single.custo, d.revisoes.single.ehRevisao, d.revisoes.single.itens.length), (300, false, 2));
    expect(faz(d, {'op': 'serv_del', 'alvo': ref}).ok, true);
    expect(d.revisoes, isEmpty);
  });

  test('histórico: inválido não mexe em nada', () {
    final d = dados();
    const base = {'op': 'serv_add', 'id': 'x1', 'veiculo': '', 'data': '2026-12-19', 'itens': 'Óleo'};
    for (final extra in [
      {'data': '2027-03-01'}, {'itens': ''}, {'itens': 'Óleo@caro'}, {'custo': -1}, {'tipo': 'troca'}, {'cor': 'azul'}, {'veiculo': 'foguete'},
    ]) {
      expect(faz(d, {...base, ...extra}).ok, false, reason: '$extra');
    }
    expect(d.revisoes, isEmpty);
  });

  test('programar: "daqui a" usa o km do carro certo e cria o aviso; feito resolve; apagar leva o aviso', () {
    final d = comKm();
    final r = faz(d, {'op': 'prog_add', 'id': 'ffffffff0002', 'veiculo': '', 'peca': 'Pneus', 'daqui': 5000.0, 'cada': 40000.0});
    expect(r.ok, true, reason: r.msg);
    final it = d.programacao.single;
    expect((it.descricao, it.kmAlvo, it.intervaloKm, it.veiculoId), ('Pneus', 15000, 40000, 'v1'));
    expect((d.lembretes.single.programacaoId, d.lembretes.single.titulo, d.lembretes.single.pago), (it.id, 'Pneus', false));
    final ref = refDe(it.id);
    expect(faz(d, {'op': 'prog_edit', 'alvo': ref, 'novo': {'feito': true}}).ok, true);
    expect((d.programacao.single.feito, d.programacao.single.kmAlvo, d.lembretes.single.pago), (true, 15000, true));
    expect(faz(d, {'op': 'prog_edit', 'alvo': ref, 'novo': {'feito': false, 'km': 16000.0, 'daqui': 10.0}}).ok, false);
    expect(faz(d, {'op': 'prog_edit', 'alvo': ref, 'novo': {'feito': false, 'avisar': false}}).ok, true);
    expect(d.lembretes, isEmpty);
    expect(faz(d, {'op': 'prog_edit', 'alvo': ref, 'novo': {'avisar': true}}).ok, true);
    expect(faz(d, {'op': 'prog_del', 'alvo': ref}).ok, true);
    expect((d.programacao.length, d.lembretes.length), (0, 0));
    expect(faz(dados(), {'op': 'prog_add', 'id': 'x', 'veiculo': '', 'peca': 'Óleo', 'daqui': 100.0}).ok, false); // sem km registrado
  });

  test('lembrete: data futura, hora padrão 9h, "já paguei" respeita a repetição', () {
    final d = dados();
    final r = faz(d, {'op': 'lemb_add', 'id': 'ffffffff0003', 'veiculo': '', 'tipo': 'ipva', 'data': '2027-01-31', 'valor': 900.0, 'repete': 'mensal'});
    expect(r.ok, true, reason: r.msg);
    expect(d.lembretes.single.vencimento, DateTime(2027, 1, 31, 9));
    final ref = refDe(d.lembretes.single.id);
    expect(faz(d, {'op': 'lemb_edit', 'alvo': ref, 'novo': {'pago': true}}).ok, true);
    expect((d.lembretes.single.vencimento, d.lembretes.single.pago), (DateTime(2027, 2, 28, 9), false));
    expect(faz(d, {'op': 'lemb_edit', 'alvo': ref, 'novo': {'repete': 'nao', 'hora': '18:30', 'pago': true}}).ok, true);
    expect((d.lembretes.single.vencimento, d.lembretes.single.pago, d.lembretes.single.valor), (DateTime(2027, 2, 28, 18, 30), true, 900));
    for (final n in [{'tipo': 'festa'}, {'hora': '25:00'}, {'repete': 'semanal'}, {'pago': 'talvez'}, {'tipo': 'outro'}]) {
      expect(faz(d, {'op': 'lemb_edit', 'alvo': ref, 'novo': n}).ok, false, reason: '$n');
    }
    expect(faz(d, {'op': 'lemb_del', 'alvo': ref}).ok, true);
    expect(d.lembretes, isEmpty);
  });

  test('foto para o chat: leva tudo, menos o texto lido da nota', () {
    final d = comKm()..revisoes.add(Revisao(id: 'rrrrrrrr', data: hoje, titulo: 'X', textoBruto: 'CPF 000'));
    faz(d, {'op': 'prog_add', 'id': 'ffffffff0004', 'veiculo': '', 'peca': 'Óleo', 'km': 15000.0});
    final f = fotoParaChat(d);
    expect((f['revisoes'] as List).single.containsKey('textoBruto'), false);
    final p = (f['programacao'] as List).single as Map;
    expect((p['kmAtual'], p['avisa']), (10000, true));
    expect((f['lembretes'] as List).length, 1);
    expect('$f'.contains('CPF'), false);
  });
}
