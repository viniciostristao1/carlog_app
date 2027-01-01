import 'dart:io';
import 'dart:ui' as ui;
import 'package:carlog/features/calibragem/calibragem_screen.dart';
import 'package:carlog/features/combustivel/combustivel_screen.dart';
import 'package:carlog/features/config/config_screen.dart';
import 'package:carlog/features/custo/custo_screen.dart';
import 'package:carlog/features/fipe/fipe_screen.dart';
import 'package:carlog/features/home/home_screen.dart';
import 'package:carlog/features/lembretes/lembretes_screen.dart';
import 'package:carlog/features/revisoes/revisao_form_screen.dart';
import 'package:carlog/features/revisoes/revisoes_screen.dart';
import 'package:carlog/theme/app_colors.dart';
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';
import 'apoio.dart';

/// Percorre as telas nas duas cores e num celular pequeno com letra máxima:
/// falha se algo estourar. `PREVIA=/pasta flutter test test/previa_test.dart`
/// também grava os PNGs, para olhar antes de publicar.
final _pasta = Platform.environment['PREVIA'] ?? '';
final _k = GlobalKey();

void _repinta(RenderObject o) {
  o.markNeedsPaint();
  o.visitChildren(_repinta);
}

void main() {
  setUpAll(preparaTelas);

  Future<void> foto(WidgetTester t, String n) async {
    expect(t.takeException(), isNull, reason: n);
    if (_pasta.isEmpty) return;
    debugDisableShadows = false; // sombra de verdade só na foto
    _repinta(_k.currentContext!.findRenderObject()!);
    await t.pump();
    await t.runAsync(() async {
      final i = await (_k.currentContext!.findRenderObject() as RenderRepaintBoundary).toImage(pixelRatio: 2);
      File('$_pasta/$n.png').writeAsBytesSync((await i.toByteData(format: ui.ImageByteFormat.png))!.buffer.asUint8List());
    });
    debugDisableShadows = true;
  }

  for (final (nome, tema, tam, letra) in [
    ('colheita', TemaApp.colheita, const Size(390, 844), 1.0),
    ('mata', TemaApp.mata, const Size(390, 844), 1.0),
    ('pequeno', TemaApp.colheita, const Size(340, 640), 1.3),
  ]) {
    Future<void> abre(WidgetTester t, Widget w) => abreTela(t, w, tema: tema, tamanho: tam, letra: letra, foto: _k);

    testWidgets('$nome: tela inicial, abastecer e folhas', (t) async {
      await abre(t, const HomeScreen());
      await foto(t, '${nome}_01grade');
      await t.tap(find.textContaining('Atenção'));
      await espera(t);
      await foto(t, '${nome}_02atencao');
      await t.tap(find.text('Outro'));
      await espera(t);
      await foto(t, '${nome}_03outro');
      await t.tapAt(const Offset(20, 60));
      await espera(t);
      await t.tap(find.byIcon(Icons.expand_more));
      await espera(t);
      await foto(t, '${nome}_04carros');
      await t.tapAt(const Offset(20, 60));
      await espera(t);
      await t.tap(find.text('Abastecer'));
      await espera(t);
      await foto(t, '${nome}_05abastecer_vazio');
      for (final k in '48690'.split('')) {
        await t.tap(find.text(k).last);
      }
      await t.tap(find.byKey(const ValueKey('litros')));
      await t.pump();
      for (final k in '36,2'.split('')) {
        await t.tap(find.text(k).last);
      }
      await t.ensureVisible(find.byKey(const ValueKey('valor')));
      await espera(t);
      await t.tap(find.byKey(const ValueKey('valor')));
      await t.pump();
      for (final k in '216,48'.split('')) {
        await t.tap(find.text(k).last);
      }
      await espera(t, 200);
      await foto(t, '${nome}_06abastecer');
      await t.ensureVisible(find.text('Mais opções'));
      await espera(t);
      await t.tap(find.text('Mais opções'));
      await espera(t);
      await foto(t, '${nome}_07mais');
    });

    testWidgets('$nome: as outras telas', (t) async {
      await abre(t, const CombustivelScreen());
      await foto(t, '${nome}_10consumo');
      await t.tap(find.text('Gasto'));
      await espera(t);
      await foto(t, '${nome}_11gasto');
      await t.tap(find.text('Preço'));
      await espera(t);
      await foto(t, '${nome}_12preco');
      await abre(t, const CustoScreen());
      await foto(t, '${nome}_13custo_mes');
      await t.tap(find.text('Ano'));
      await espera(t);
      await foto(t, '${nome}_14custo_ano');
      await t.tap(find.text('Tudo'));
      await espera(t);
      await foto(t, '${nome}_15custo_tudo');
      await abre(t, const RevisoesScreen());
      await foto(t, '${nome}_16programar');
      await t.tap(find.text('Adicionar'));
      await espera(t);
      await t.tap(find.byKey(const ValueKey('peca:Óleo do motor')));
      await espera(t);
      await foto(t, '${nome}_16b_nova');
      Navigator.of(t.element(find.text('O que programar?'))).pop();
      await espera(t);
      await t.tap(find.byIcon(Icons.check_circle_outline).first);
      await espera(t);
      await foto(t, '${nome}_16c_feito');
      await t.tap(find.text('Histórico'));
      await espera(t, 900);
      await foto(t, '${nome}_17historico');
      await t.tap(find.byKey(const ValueKey('area:filtro')));
      await espera(t);
      await foto(t, '${nome}_17b_filtro');
      await abre(t, const RevisaoFormScreen());
      await foto(t, '${nome}_18revisao');
      await t.ensureVisible(find.byKey(const ValueKey('peca:Óleo do motor')));
      await t.tap(find.byKey(const ValueKey('peca:Óleo do motor')));
      await t.pump();
      await t.ensureVisible(find.byKey(const ValueKey('peca:Pneus')));
      await t.tap(find.byKey(const ValueKey('peca:Pneus')));
      await espera(t);
      await foto(t, '${nome}_18b_escolhidas');
      await t.ensureVisible(find.byKey(const ValueKey('peca:outro')));
      await espera(t);
      await t.tap(find.byKey(const ValueKey('peca:outro')));
      await espera(t);
      await foto(t, '${nome}_18c_outro');
      Navigator.of(t.element(find.text('Cabos de vela'))).pop();
      await espera(t);
      await t.scrollUntilVisible(find.text('Mais opções'), 200, scrollable: find.byType(Scrollable).first);
      await espera(t);
      await foto(t, '${nome}_18d_fim');
      await abre(t, const CalibragemScreen());
      await foto(t, '${nome}_19calibragem');
      await t.tap(find.text('Registrar'));
      await espera(t);
      await foto(t, '${nome}_20calibrar');
      Navigator.of(t.element(find.text('Salvar'))).pop();
      await espera(t);
      await abre(t, const LembretesScreen());
      await foto(t, '${nome}_21lembretes');
      await t.tap(find.text('Novo'));
      await espera(t);
      await foto(t, '${nome}_22lembrete');
      await abre(t, const FipeScreen());
      await foto(t, '${nome}_23fipe');
      await abre(t, const ConfigScreen());
      await foto(t, '${nome}_24config');
      await t.pumpWidget(const SizedBox());
      await t.pump(const Duration(seconds: 2));
    });
  }
}
