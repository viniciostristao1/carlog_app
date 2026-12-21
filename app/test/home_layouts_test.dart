import 'package:carlog/features/home/layouts_home.dart';
import 'package:carlog/features/home/topo_veiculo.dart';
import 'package:carlog/l10n/strings.dart';
import 'package:carlog/models/veiculo.dart';
import 'package:carlog/theme/app_colors.dart';
import 'package:carlog/util/consumo.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

/// Os 3 layouts novos da home (Racing, Lista e Teclas) não podem estourar em
/// nenhum tema nem com a fonte no máximo (1,3×). Estes testes montam cada um
/// com dados falsos e cobram que nenhuma exceção de layout apareça.
void main() {
  DadosTopo dados({
    double? consumo = 11.4,
    int? calibDias = 11,
    bool revisaoVencida = false,
    int alertas = 2,
    VoidCallback? onCalibragem,
    VoidCallback? onFipe,
    VoidCallback? onConsumo,
    VoidCallback? onRevisoes,
    VoidCallback? onLembretes,
  }) =>
      DadosTopo(
        veiculo: const Veiculo(
          id: 'v',
          apelido: 'Corsa',
          marca: 'GM - Chevrolet',
          modelo: 'Corsa Hat. Maxx 1.4 8V',
          ano: 2012,
          placa: 'ITI999',
          fipeValor: 32818,
        ),
        odo: 169211,
        kmMes: 695,
        gastoMes: 414.55,
        ultimaCalib: calibDias == null
            ? null
            : DateTime.now().subtract(Duration(days: calibDias)),
        prev: PrevisaoRevisao(
            alvoKm: 176710,
            faltamKm: revisaoVencida ? -300 : 7499,
            mediaKmMes12: 1200,
            vencida: revisaoVencida),
        progresso: const ProgressoRevisao(
            baseKm: 166710,
            alvoKm: 176710,
            atualKm: 169211,
            fracao: .25,
            faltamKm: 7499),
        agora: DateTime.now(),
        escala: 1,
        consumo: consumo,
        alertas: alertas,
        onAbastecimento: () {},
        onConsumo: onConsumo ?? () {},
        onFipe: onFipe ?? () {},
        onCalibragem: onCalibragem ?? () {},
        onRevisoes: onRevisoes ?? () {},
        onLembretes: onLembretes ?? () {},
        onEditarVeiculo: () {},
      );

  Future<void> monta(WidgetTester tester, Widget w, {double fonte = 1.0}) async {
    await tester.pumpWidget(MaterialApp(
      builder: (context, child) => MediaQuery.withClampedTextScaling(
        minScaleFactor: fonte,
        maxScaleFactor: fonte,
        child: child!,
      ),
      home: Scaffold(body: SingleChildScrollView(child: w)),
    ));
  }

  final layouts = <String, Widget Function()>{
    'Racing': () => LayoutRacing(d: dados(), t: const AppStrings(Idioma.pt)),
    'Lista': () => LayoutLista(d: dados(), t: const AppStrings(Idioma.pt)),
    'Teclas': () => LayoutTeclas(d: dados(), t: const AppStrings(Idioma.pt)),
    'Cartões': () => LayoutCartoes(d: dados(), t: const AppStrings(Idioma.pt)),
  };

  layouts.forEach((nome, build) {
    testWidgets('$nome renderiza sem estouro (fonte normal)', (t) async {
      await monta(t, build());
      expect(t.takeException(), isNull);
      expect(find.text('Abastecimento'), findsWidgets);
    });

    testWidgets('$nome renderiza sem estouro (fonte 1,3×)', (t) async {
      await monta(t, build(), fonte: 1.3);
      expect(t.takeException(), isNull);
    });
  });

  testWidgets('Racing mostra o odômetro e a falta p/ revisão', (t) async {
    await monta(t, LayoutRacing(d: dados(), t: const AppStrings(Idioma.pt)));
    expect(find.textContaining('169.211'), findsOneWidget);
    expect(find.textContaining('7.499'), findsOneWidget);
    expect(find.text('2'), findsOneWidget); // badge de lembretes no anel
  });

  testWidgets('Lista mostra os resumos (consumo, FIPE e lembretes)', (t) async {
    await monta(t, LayoutLista(d: dados(), t: const AppStrings(Idioma.pt)));
    expect(find.textContaining('11,4'), findsOneWidget);
    expect(find.textContaining('32.818'), findsOneWidget);
    expect(find.text('2 vencidos'), findsOneWidget);
  });

  testWidgets('Lista sem consumo mostraria travessão (não quebra)', (t) async {
    await monta(t,
        LayoutLista(d: dados(consumo: null), t: const AppStrings(Idioma.pt)));
    expect(t.takeException(), isNull);
  });

  testWidgets('Cartões mostra valor por categoria (cada um num cartão)',
      (t) async {
    await monta(t, LayoutCartoes(d: dados(), t: const AppStrings(Idioma.pt)));
    expect(find.textContaining('414,55'), findsOneWidget); // gasto do mês
    expect(find.textContaining('11,4'), findsOneWidget); // consumo km/L
    expect(find.textContaining('32.818'), findsOneWidget); // FIPE
    expect(find.text('2 vencidos'), findsOneWidget); // lembretes
    expect(find.text('2'), findsOneWidget); // badge no cartão de lembretes
  });

  testWidgets('layouts no tema Daylight (claro) não estouram', (t) async {
    AppColors.aplicarTema(TemaApp.daylight);
    addTearDown(() => AppColors.aplicarTema(TemaApp.terracota));
    for (final build in layouts.values) {
      await monta(t, build());
      expect(t.takeException(), isNull);
    }
  });

  testWidgets('Atenção mostra o alerta de lembretes e o total', (t) async {
    await monta(t, LayoutAtencao(d: dados(), t: const AppStrings(Idioma.pt)));
    expect(find.text('Uma coisa pede atenção'), findsOneWidget);
    expect(find.text('Lembretes vencidos'), findsOneWidget);
    expect(find.textContaining('7.499'), findsOneWidget); // revisão em "em dia"
  });

  testWidgets('Atenção soma revisão vencida e calibragem de 30+ dias',
      (t) async {
    await monta(
        t,
        LayoutAtencao(
            d: dados(calibDias: 44, revisaoVencida: true),
            t: const AppStrings(Idioma.pt)));
    expect(find.text('3 coisas pedem atenção'), findsOneWidget);
    expect(find.text('Revisão vencida'), findsOneWidget);
    expect(find.textContaining('vale calibrar'), findsOneWidget);
  });

  testWidgets('Atenção sem nenhum alerta diz que está tudo em dia',
      (t) async {
    await monta(
        t,
        LayoutAtencao(
            d: dados(alertas: 0, calibDias: 11),
            t: const AppStrings(Idioma.pt)));
    expect(find.text('Tudo em dia'), findsOneWidget);
    expect(find.text('Lembretes vencidos'), findsNothing);
    expect(find.text('EM DIA'), findsOneWidget);
  });

  testWidgets('Atenção: cada linha de "em dia" abre a sua tela', (t) async {
    final abertas = <String>[];
    await monta(
        t,
        LayoutAtencao(
            d: dados(
              alertas: 0,
              onCalibragem: () => abertas.add('calib'),
              onFipe: () => abertas.add('fipe'),
              onConsumo: () => abertas.add('consumo'),
              onRevisoes: () => abertas.add('rev'),
              onLembretes: () => abertas.add('lemb'),
            ),
            t: const AppStrings(Idioma.pt)));
    for (final nome in ['Calibragem', 'Minha FIPE', 'Consumo / Média', 'Revisões', 'Lembretes']) {
      await t.tap(find.text(nome).first);
      await t.pump();
    }
    expect(abertas, ['calib', 'fipe', 'consumo', 'rev', 'lemb']);
  });

  testWidgets('Atenção não estoura com fonte 1,3× nem no tema claro',
      (t) async {
    await monta(
        t,
        LayoutAtencao(
            d: dados(calibDias: 44, revisaoVencida: true),
            t: const AppStrings(Idioma.pt)),
        fonte: 1.3);
    expect(t.takeException(), isNull);
    AppColors.aplicarTema(TemaApp.daylight);
    addTearDown(() => AppColors.aplicarTema(TemaApp.terracota));
    await monta(
        t,
        LayoutAtencao(
            d: dados(calibDias: 44, revisaoVencida: true),
            t: const AppStrings(Idioma.pt)));
    expect(t.takeException(), isNull);
  });
}
