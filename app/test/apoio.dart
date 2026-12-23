import 'dart:convert';
import 'dart:io';
import 'package:carlog/theme/app_colors.dart';
import 'package:carlog/theme/app_theme.dart';
import 'package:carlog/util/messenger.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Fontes de verdade nos testes de tela (sem isso o texto vira blocos largos).
Future<void> preparaTelas() async {
  await initializeDateFormatting();
  Future<void> carrega(String familia, List<String> arquivos) async {
    final f = FontLoader(familia);
    for (final a in arquivos) {
      f.addFont(Future.value(ByteData.view(File(a).readAsBytesSync().buffer)));
    }
    await f.load();
  }

  await carrega('Inter', [for (final p in ['Regular', 'Medium', 'SemiBold']) 'assets/fonts/Inter-$p.ttf']);
  await carrega('Fraunces', ['assets/fonts/Fraunces-SemiBold.ttf']);
  const icones = '/root/flutter/bin/cache/artifacts/material_fonts/MaterialIcons-Regular.otf';
  if (File(icones).existsSync()) await carrega('MaterialIcons', [icones]);
}

String iso(int diasAtras) => DateTime.now().subtract(Duration(days: diasAtras)).toIso8601String();

/// Carro inventado, com 9 abastecimentos, uma revisão, um reparo, calibragem há
/// 38 dias, seguro vencido e IPVA pela frente.
Map<String, Object> dadosExemplo() => {
      'idioma_v1': 'pt',
      'veiculos_v1': jsonEncode([
        {
          'id': 'a', 'apelido': '', 'marca': 'GM - Chevrolet', 'modelo': 'Onix Hatch LT 1.0 8V Flex 5p Mec.', 'ano': 2021, 'placa': 'ABC1D23',
          'fipeValor': 64350.0, 'fipeMesRef': 'dezembro de 2026', 'pressaoDianteira': 32.0, 'pressaoTraseira': 32.0
        },
        {'id': 'b', 'apelido': 'Fiat Uno', 'marca': 'Fiat', 'modelo': 'UNO MILLE', 'placa': 'XYZ4E56'}
      ]),
      'veiculo_sel_v1': 'a',
      'abastecimentos_v1': jsonEncode([
        for (var i = 0; i < 9; i++)
          {
            'id': 'x$i', 'veiculoId': 'a', 'data': iso(4 + i * 19), 'odometro': 48250.0 - i * 430, 'litros': 35.0 + (i * 7 % 4),
            'precoLitro': 5.89 + (i % 4) * .07, 'tanqueCheio': true, 'posto': i.isEven ? 'Posto Avenida' : 'Central'
          }
      ]),
      'calibragem_v1': jsonEncode([
        {'id': 'c', 'veiculoId': 'a', 'data': iso(38), 'pressaoDianteira': 32.0, 'pressaoTraseira': 32.0}
      ]),
      'revisoes_v1': jsonEncode([
        {'id': 'r', 'veiculoId': 'a', 'data': iso(130), 'odometro': 45100.0, 'titulo': 'Revisão dos 45 mil', 'itens': ['Óleo', 'Filtro de ar', 'Velas'], 'custo': 890.0, 'local': 'Auto Center'},
        {'id': 'r2', 'veiculoId': 'a', 'data': iso(40), 'odometro': 47300.0, 'titulo': 'Pastilha de freio', 'itens': ['Pastilha'], 'custo': 320.0, 'ehRevisao': false}
      ]),
      'lembretes_v1': jsonEncode([
        {'id': 'l', 'veiculoId': 'a', 'tipo': 'seguro', 'titulo': '', 'valor': 1240.0, 'vencimento': iso(2)},
        {'id': 'm', 'veiculoId': 'a', 'tipo': 'ipva', 'titulo': '', 'vencimento': iso(-28)}
      ]),
      'programacao_v1': jsonEncode([
        {'id': 'p', 'veiculoId': 'a', 'descricao': 'Correia dentada', 'kmAlvo': 60000.0, 'criadoEm': iso(10)}
      ]),
    };

/// Abre [tela] com os dados e o tema dados, como no app (sem Firebase).
Future<ProviderContainer> abreTela(WidgetTester t, Widget tela,
    {Map<String, Object>? prefs, TemaApp tema = TemaApp.colheita, Size tamanho = const Size(390, 844), double letra = 1, Key? foto}) async {
  SharedPreferences.setMockInitialValues(prefs ?? dadosExemplo());
  t.view.physicalSize = tamanho * 2;
  t.view.devicePixelRatio = 2;
  addTearDown(t.view.reset);
  final caixa = ProviderContainer();
  addTearDown(caixa.dispose);
  final tt = buildAppTheme(tema);
  addTearDown(() => AppColors.aplicarTema(TemaApp.colheita));
  await t.pumpWidget(RepaintBoundary(
    key: foto,
    child: UncontrolledProviderScope(
      container: caixa,
      child: MaterialApp(
        debugShowCheckedModeBanner: false,
        scaffoldMessengerKey: scaffoldMessengerKey,
        theme: tt,
        locale: const Locale('pt', 'BR'),
        localizationsDelegates: const [GlobalMaterialLocalizations.delegate, GlobalWidgetsLocalizations.delegate, GlobalCupertinoLocalizations.delegate],
        supportedLocales: const [Locale('pt', 'BR')],
        builder: (_, child) => MediaQuery.withClampedTextScaling(minScaleFactor: letra, maxScaleFactor: letra, child: child!),
        home: tela,
      ),
    ),
  ));
  await espera(t);
  return caixa;
}

Future<void> espera(WidgetTester t, [int ms = 500]) async {
  for (var i = 0; i < ms ~/ 50; i++) {
    await t.pump(const Duration(milliseconds: 50));
  }
}
