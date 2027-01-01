import 'dart:convert';

import 'package:carlog/features/home/home_screen.dart';
import 'package:carlog/features/revisoes/itens_sugeridos.dart';
import 'package:carlog/features/revisoes/revisao_form_screen.dart';
import 'package:carlog/features/revisoes/revisoes_screen.dart';
import 'package:carlog/models/abastecimento.dart';
import 'package:carlog/models/programacao.dart';
import 'package:carlog/services/repositories.dart';
import 'package:carlog/util/consumo.dart';
import 'package:carlog/util/format.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'apoio.dart';

void main() {
  setUpAll(preparaTelas);

  Finder chave(String k) => find.byKey(ValueKey(k));

  Future<void> toca(WidgetTester t, Finder f) async {
    // a lista só constrói o que está perto da tela
    if (f.evaluate().isEmpty) await t.scrollUntilVisible(f, 150, scrollable: find.byType(Scrollable).first);
    await t.ensureVisible(f);
    await espera(t);
    await t.tap(f);
    await espera(t);
  }

  test('cada peça cai no ícone certo, também em maiúsculas e sem acento', () {
    for (final (nome, area) in [
      ('Óleo do motor', Area.oleo),
      ('OLEO MOTOR 5W30', Area.oleo),
      ('Filtro de óleo', Area.filtro),
      ('Filtro do ar-condicionado (cabine)', Area.filtro),
      ('Óleo do câmbio automático', Area.cambio),
      ('Disco de embreagem', Area.cambio),
      ('Discos de freio', Area.freio),
      ('Lâmpada da lanterna/freio', Area.freio),
      ('Lâmpada do farol', Area.luz),
      ('Cabos de vela', Area.vela),
      ('Rolamento de roda dianteira', Area.suspensao),
      ('Aditivo do radiador (arrefecimento)', Area.radiador),
      ('Buzina', Area.outro),
    ]) {
      expect(areaDe(nome), area, reason: nome);
    }
    for (final (area, nome) in atalhos) {
      expect(areaDe(nome), area, reason: nome);
      expect(itensSugeridos.any((s) => s.nome == nome), isTrue, reason: nome);
    }
  });

  test('campo de km põe o ponto de milhar e lê de volta sem virar decimal', () {
    TextEditingValue v(String s) => TextEditingValue(text: s, selection: TextSelection.collapsed(offset: s.length));
    final f = FormatoKm();
    final r = f.formatEditUpdate(v('17.309'), v('17.3095'));
    expect((r.text, r.selection.end), ('173.095', 7));
    expect(f.formatEditUpdate(v('1.000'), v('.000')).text, '0');
    expect(f.formatEditUpdate(v('1'), v('')).text, '');
    expect((digitos('173.095'), digitos('')), (173095, null));
  });

  test('barra do item programado', () {
    final hoje = DateTime.now();
    final ab = [
      Abastecimento(id: '1', data: hoje.subtract(const Duration(days: 60)), odometro: 10000),
      Abastecimento(id: '2', data: hoje, odometro: 12500),
    ];
    ItemProgramado item({double? alvo, int? intervalo}) => ItemProgramado(
        id: 'i', criadoEm: hoje.subtract(const Duration(days: 30)), descricao: 'x', kmAlvo: alvo, intervaloKm: intervalo);
    expect(progressoProgramado(item(alvo: 20000), ab), .25); // desde o km de quando foi criado
    expect(progressoProgramado(item(alvo: 15000, intervalo: 5000), ab), .5);
    expect(progressoProgramado(item(alvo: 12000), ab), 1);
    expect(progressoProgramado(item(), ab), isNull);
    expect(progressoProgramado(item(alvo: 20000), const []), isNull);
  });

  group('programar', () {
    testWidgets('dois toques e Salvar: peça, km sugerido e aviso', (t) async {
      final c = await abreTela(t, const RevisoesScreen());
      await t.tap(find.text('Adicionar'));
      await espera(t);
      expect(t.widget<FilledButton>(find.widgetWithText(FilledButton, 'Salvar')).onPressed, isNull);
      await toca(t, chave('peca:Óleo do motor'));
      expect(find.text('58.250'), findsOneWidget);
      await toca(t, find.text('+ 5.000'));
      await toca(t, chave('peca:Velas de ignição')); // o km escolhido à mão não muda
      await toca(t, find.text('Salvar'));
      final it = c.read(programacaoProvider).value!.last;
      expect((it.descricao, it.kmAlvo, it.veiculoId, it.intervaloKm), ('Velas de ignição', 53250, 'a', null));
      expect(c.read(lembretesProvider).value!.where((l) => l.programacaoId == it.id), hasLength(1));
    });

    testWidgets('abrir e salvar sem mexer não muda o km nem cria aviso', (t) async {
      final c = await abreTela(t, const RevisoesScreen());
      final antes = c.read(programacaoProvider).value!.single.toJson();
      await t.tap(find.text('Correia dentada'));
      await espera(t);
      await toca(t, find.text('Salvar'));
      expect(c.read(programacaoProvider).value!.single.toJson(), antes);
      expect(c.read(lembretesProvider).value, hasLength(2));
    });

    testWidgets('feito resolve o aviso, vai para o histórico e se repete', (t) async {
      final d = dadosExemplo();
      d['programacao_v1'] = jsonEncode([
        {'id': 'p', 'veiculoId': 'a', 'descricao': 'Óleo do motor', 'kmAlvo': 48000.0, 'intervaloKm': 10000, 'criadoEm': iso(10)}
      ]);
      d['lembretes_v1'] = jsonEncode([
        {'id': 'l', 'veiculoId': 'a', 'tipo': 'revisao', 'titulo': 'Óleo do motor', 'vencimento': iso(1), 'programacaoId': 'p'}
      ]);
      final c = await abreTela(t, const RevisoesScreen(), prefs: d);
      expect(find.text('passou 250 km'), findsOneWidget);
      await t.tap(find.byTooltip('Feito'));
      await espera(t);
      expect(c.read(lembretesProvider).value!.single.pago, isTrue);

      await t.tap(find.text('Pôr no histórico'));
      await espera(t);
      await toca(t, find.text('Salvar'));
      final r = c.read(revisoesProvider).value!.last;
      expect((r.itens.single, r.veiculoId), ('Óleo do motor', 'a'));

      await t.tap(find.text('De novo aos 58.250 km'));
      await espera(t);
      final it = c.read(programacaoProvider).value!.single;
      expect((it.feito, it.kmAlvo), (false, 58250));
      expect(c.read(lembretesProvider).value!.single.pago, isFalse);
    });

    testWidgets('deslizar apaga o item e Desfazer devolve', (t) async {
      final c = await abreTela(t, const RevisoesScreen());
      await t.drag(find.text('Correia dentada'), const Offset(-500, 0));
      await espera(t, 900);
      expect(c.read(programacaoProvider).value, isEmpty);
      await t.tap(find.text('Desfazer'));
      await espera(t);
      expect(c.read(programacaoProvider).value, hasLength(1));
    });

    testWidgets('também abre pela tela inicial, em Outro', (t) async {
      await abreTela(t, const HomeScreen());
      await t.tap(find.text('Outro'));
      await espera(t);
      await t.tap(find.text('Programar'));
      await espera(t);
      expect(find.text('O que programar?'), findsOneWidget);
    });
  });

  group('histórico', () {
    testWidgets('registrar só tocando: peças, km sugerido, ontem e oficina', (t) async {
      final c = await abreTela(t, const RevisaoFormScreen());
      await toca(t, chave('peca:Óleo do motor'));
      await toca(t, chave('peca:Filtro de óleo'));
      await toca(t, chave('peca:Pneus'));
      await toca(t, chave('peca:Pneus')); // segundo toque tira
      await toca(t, find.textContaining('Usar '));
      await t.enterText(chave('R\$'), '250,50');
      await toca(t, find.text('Ontem'));
      await toca(t, find.text('Auto Center'));
      await t.drag(find.byType(ListView), const Offset(0, 1500));
      await espera(t);
      await toca(t, find.text('Reparo'));
      await t.tap(find.text('Salvar'));
      await espera(t);
      final r = c.read(revisoesProvider).value!.last;
      expect(r.itens, ['Óleo do motor', 'Filtro de óleo']);
      expect((r.custo, r.local, r.ehRevisao, r.veiculoId), (250.5, 'Auto Center', false, 'a'));
      expect(r.odometro, greaterThan(48250));
      expect(r.data.day, DateTime.now().subtract(const Duration(days: 1)).day);
    });

    testWidgets('peça fora da grade: escreve e usa', (t) async {
      final c = await abreTela(t, const RevisaoFormScreen());
      await toca(t, chave('peca:outro'));
      await t.enterText(find.byType(TextField).last, 'Buzina');
      await espera(t);
      await t.tap(find.text('Usar "Buzina"'));
      await espera(t);
      await t.tap(find.text('Salvar'));
      await espera(t);
      expect(c.read(revisoesProvider).value!.last.itens, ['Buzina']);
    });

    testWidgets('abrir um serviço antigo e salvar sem mexer não altera nada', (t) async {
      final c = await abreTela(t, const RevisoesScreen());
      final antes = c.read(revisoesProvider).value!.map((r) => r.toJson().toString()).toSet();
      await t.tap(find.text('Histórico'));
      await espera(t, 900);
      await t.tap(find.text('Revisão dos 45 mil'));
      await espera(t);
      await t.tap(find.text('Salvar'));
      await espera(t);
      expect(c.read(revisoesProvider).value!.map((r) => r.toJson().toString()).toSet(), antes);
    });

    testWidgets('o ícone filtra e responde quando foi a última vez', (t) async {
      await abreTela(t, const RevisoesScreen());
      await t.tap(find.text('Histórico'));
      await espera(t, 900);
      await t.tap(chave('area:filtro'));
      await espera(t);
      expect(find.text('Última vez: há 130 dias'), findsOneWidget);
      expect(find.text('3.150 km rodados depois'), findsOneWidget);
      expect(find.text('Pastilha de freio'), findsNothing);
      await t.tap(chave('area:filtro'));
      await espera(t);
      expect(find.text('Pastilha de freio'), findsOneWidget);
    });
  });
}
