import 'package:carlog/features/abastecimento/abastecimento_form_screen.dart';
import 'package:carlog/features/combustivel/combustivel_screen.dart';
import 'package:carlog/features/home/home_screen.dart';
import 'package:carlog/features/lembretes/lembretes_screen.dart';
import 'package:carlog/features/revisoes/revisoes_screen.dart';
import 'package:carlog/services/prefs.dart';
import 'package:carlog/services/repositories.dart';
import 'package:carlog/theme/app_colors.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'apoio.dart';

void main() {
  setUpAll(preparaTelas);

  Future<void> digita(WidgetTester t, String s) async {
    for (final k in s.split('')) {
      await t.tap(find.text(k).last);
      await t.pump();
    }
  }

  Future<void> campo(WidgetTester t, String nome) async {
    await t.tap(find.byKey(ValueKey(nome)));
    await t.pump();
  }

  Future<void> desfaz(WidgetTester t) async {
    await t.tap(find.text('Desfazer'));
    await espera(t);
  }

  group('tela inicial', () {
    testWidgets('modo antigo que não existe mais abre em Grade; trocar para Atenção fica guardado', (t) async {
      final c = await abreTela(t, const HomeScreen(), prefs: {...dadosExemplo(), 'modoTopo_v1': 'racing', 'tema_v1': 'terracota'});
      expect(c.read(modoTopoProvider).value, ModoTopo.grade);
      expect(await c.read(temaProvider.future), TemaApp.colheita); // os temas antigos saíram
      expect(find.text('Combustível'), findsOneWidget);
      await t.tap(find.text('Atenção (2)'));
      await espera(t);
      expect(find.text('2 coisas pedem atenção'), findsOneWidget);
      final outra = ProviderContainer();
      addTearDown(outra.dispose);
      expect(await outra.read(modoTopoProvider.future), ModoTopo.atencao);
    });

    testWidgets('"Já paguei" resolve o lembrete ali mesmo, e Desfazer traz de volta', (t) async {
      final c = await abreTela(t, const HomeScreen(), prefs: {...dadosExemplo(), 'modoTopo_v1': 'atencao'});
      await t.tap(find.text('Já paguei'));
      await espera(t);
      expect(find.text('Uma coisa pede atenção'), findsOneWidget);
      expect(c.read(lembretesProvider).value!.firstWhere((l) => l.id == 'l').pago, isTrue);
      await desfaz(t);
      expect(find.text('2 coisas pedem atenção'), findsOneWidget);
    });

    testWidgets('lembrete vencido continua avisando depois de só abrir a tela de Lembretes', (t) async {
      await abreTela(t, const HomeScreen());
      await t.tap(find.text('Lembretes'));
      await espera(t);
      await t.tap(find.byType(BackButton));
      await espera(t);
      expect(find.text('1 vencido'), findsOneWidget);
    });

    testWidgets('"Calibrei hoje" registra com a pressão recomendada; "Lembrar em 7 dias" cala o aviso', (t) async {
      final c = await abreTela(t, const HomeScreen(), prefs: {...dadosExemplo(), 'modoTopo_v1': 'atencao'});
      await t.tap(find.text('Lembrar em 7 dias'));
      await espera(t);
      expect(find.text('Calibrar os pneus'), findsNothing);
      expect(c.read(calibragemProvider).value, hasLength(1)); // adiar não registra calibragem
      await desfaz(t);
      await t.tap(find.text('Calibrei hoje'));
      await espera(t);
      final cal = c.read(calibragemProvider).value!;
      expect(cal, hasLength(2));
      expect((cal.last.pressaoDianteira, cal.last.veiculoId), (32, 'a'));
      expect(find.text('Calibrar os pneus'), findsNothing);
    });

    testWidgets('trocar de carro pelo nome mostra os dados do outro', (t) async {
      await abreTela(t, const HomeScreen());
      await t.tap(find.text('Onix'));
      await espera(t);
      await t.tap(find.text('Fiat Uno'));
      await espera(t);
      expect(find.text('Quilometragem ainda não registrada'), findsOneWidget);
    });

    testWidgets('sem carro cadastrado: oferece cadastrar e não quebra', (t) async {
      await abreTela(t, const HomeScreen(), prefs: {'idioma_v1': 'pt'});
      expect(find.text('Cadastrar meu carro'), findsOneWidget);
      expect(find.text('Abastecer'), findsOneWidget);
    });
  });

  group('abastecer (teclado grande)', () {
    testWidgets('km, litros e valor: calcula o preço do litro e salva no carro certo', (t) async {
      final c = await abreTela(t, const HomeScreen());
      await t.tap(find.text('Abastecer'));
      await espera(t);
      await digita(t, '48690');
      expect(find.text('440 km desde o último'), findsOneWidget);
      await campo(t, 'litros');
      await digita(t, '40');
      await campo(t, 'valor');
      await digita(t, '240,50');
      expect(find.textContaining('por litro'), findsOneWidget);
      await t.tap(find.text('Salvar'));
      await espera(t);
      final a = c.read(abastecimentosProvider).value!.last;
      expect((a.odometro, a.litros, a.veiculoId, a.tanqueCheio), (48690, 40, 'a', true));
      expect(a.total, closeTo(240.5, 1e-9));
      expect(find.text('48.690 km'), findsOneWidget); // voltou para a tela inicial atualizada
    });

    testWidgets('valor sem litros não se perde calado: pede os litros', (t) async {
      final c = await abreTela(t, const AbastecimentoFormScreen());
      await campo(t, 'valor');
      await digita(t, '200');
      await t.tap(find.text('Salvar'));
      await t.pump();
      expect(find.textContaining('Digite também os litros'), findsOneWidget);
      expect(c.read(abastecimentosProvider).value ?? const [], hasLength(9));
    });

    testWidgets('abrir para corrigir e salvar sem mexer não altera nem um centavo', (t) async {
      final c = await abreTela(t, const CombustivelScreen());
      final antes = c.read(abastecimentosProvider).value!.map((a) => a.toJson().toString()).toList();
      await t.tap(find.textContaining('Dia ').first);
      await espera(t);
      await t.tap(find.text('Salvar'));
      await espera(t);
      expect(c.read(abastecimentosProvider).value!.map((a) => a.toJson().toString()).toList(), antes);
    });

    testWidgets('a primeira tecla num número já preenchido troca o número; apagar vai um a um', (t) async {
      final c = await abreTela(t, const CombustivelScreen());
      await t.tap(find.textContaining('Dia ').first);
      await espera(t);
      await campo(t, 'litros');
      await digita(t, '41');
      await t.tap(find.byIcon(Icons.backspace_outlined));
      await digita(t, '2,55');
      await t.tap(find.text('Salvar'));
      await espera(t);
      final a = c.read(abastecimentosProvider).value!.firstWhere((a) => a.id == 'x0');
      expect(a.litros, 42.55);
      expect(a.total, closeTo(35 * 5.89, .01)); // o valor pago ficou o mesmo
    });
  });

  group('combustível', () {
    testWidgets('tocar no km/L tira o trecho da média e dá para voltar', (t) async {
      final c = await abreTela(t, const CombustivelScreen());
      await t.tap(find.text('12,3 km/L').first);
      await espera(t);
      await t.tap(find.text('Tirar da média'));
      await espera(t);
      expect(c.read(trechosExcluidosProvider).value, hasLength(1));
      await t.tap(find.text('12,3 km/L').first);
      await espera(t);
      await t.tap(find.text('Voltar para a média'));
      await espera(t);
      expect(c.read(trechosExcluidosProvider).value, isEmpty);
    });

    testWidgets('deslizar apaga e Desfazer devolve igual', (t) async {
      final c = await abreTela(t, const CombustivelScreen());
      final antes = c.read(abastecimentosProvider).value!.firstWhere((a) => a.id == 'x0').toJson().toString();
      await t.drag(find.textContaining('Dia ').first, const Offset(-500, 0));
      await espera(t, 900);
      expect(c.read(abastecimentosProvider).value, hasLength(8));
      await desfaz(t);
      expect(c.read(abastecimentosProvider).value!.firstWhere((a) => a.id == 'x0').toJson().toString(), antes);
    });

    testWidgets('limpar tudo pergunta, apaga só este carro e também desfaz', (t) async {
      final c = await abreTela(t, const CombustivelScreen());
      await t.tap(find.byIcon(Icons.more_vert));
      await espera(t);
      await t.tap(find.text('Limpar tudo'));
      await espera(t);
      await t.tap(find.text('Limpar tudo').last);
      await espera(t);
      expect(c.read(abastecimentosProvider).value, isEmpty);
      await desfaz(t);
      expect(c.read(abastecimentosProvider).value, hasLength(9));
    });
  });

  testWidgets('lembrete e revisão: deslizar apaga, Desfazer devolve', (t) async {
    var c = await abreTela(t, const LembretesScreen());
    await t.drag(find.text('Seguro'), const Offset(-500, 0));
    await espera(t, 900);
    expect(c.read(lembretesProvider).value, hasLength(1));
    await desfaz(t);
    expect(c.read(lembretesProvider).value, hasLength(2));

    c = await abreTela(t, const RevisoesScreen());
    await t.tap(find.text('Histórico'));
    await espera(t, 900);
    await t.drag(find.text('Pastilha de freio'), const Offset(-500, 0));
    await espera(t, 900);
    expect(c.read(revisoesProvider).value, hasLength(1));
    await desfaz(t);
    expect(c.read(revisoesProvider).value, hasLength(2));
  });

  testWidgets('o aviso com Desfazer some sozinho', (t) async {
    await abreTela(t, const LembretesScreen());
    await t.drag(find.text('Seguro'), const Offset(-500, 0));
    await espera(t, 900);
    expect(find.text('Desfazer'), findsOneWidget);
    await espera(t, 8000);
    expect(find.text('Desfazer'), findsNothing);
  });
}
