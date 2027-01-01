import 'package:flutter/material.dart';

import '../../util/format.dart';

/// Parte do carro de uma peça/serviço: dá o ícone na grade, na Programar e no
/// Histórico, e é o filtro do Histórico.
enum Area {
  oleo(Icons.water_drop_outlined),
  filtro(Icons.filter_alt_outlined),
  freio(Icons.album_outlined),
  pneu(Icons.tire_repair),
  alinhamento(Icons.straighten),
  bateria(Icons.battery_charging_full),
  vela(Icons.bolt),
  correia(Icons.sync),
  radiador(Icons.device_thermostat),
  palheta(Icons.umbrella_outlined),
  luz(Icons.lightbulb_outline),
  suspensao(Icons.height),
  cambio(Icons.settings_outlined),
  ar(Icons.ac_unit),
  outro(Icons.build_outlined);

  final IconData icone;
  const Area(this.icone);
}

/// Palavras que denunciam a parte do carro, da mais específica para a mais
/// geral ("filtro de óleo" é filtro; "disco de embreagem" é câmbio, não freio).
const _palavras = <(Area, List<String>)>[
  (Area.cambio, ['embreagem', 'cambio', 'transmissao']),
  (Area.filtro, ['filtro']),
  (Area.ar, ['ar condicionado', 'ar-condicionado', 'higienizacao']),
  (Area.correia, ['correia', 'polia', 'tensor']),
  (Area.freio, ['freio', 'pastilha', 'lona', 'pinca']),
  (Area.luz, ['lampada', 'farol', 'lanterna']),
  (Area.palheta, ['palheta', 'limpador']),
  (Area.alinhamento, ['alinhamento', 'balanceamento', 'geometria', 'cambagem']),
  (Area.pneu, ['pneu', 'rodizio']),
  (Area.bateria, ['bateria']),
  (Area.vela, ['vela', 'bobina']),
  (Area.radiador, ['radiador', 'arrefecimento', 'aditivo', "d'agua", 'agua']),
  (Area.suspensao, ['amortecedor', 'suspensao', 'bucha', 'bieleta', 'pivo', 'barra axial', 'articulacao', 'ponteira', 'direcao', 'rolamento', 'mola']),
  (Area.oleo, ['oleo', 'lubrificante']),
];

Area areaDe(String item) {
  final n = semAcento(item);
  for (final (area, palavras) in _palavras) {
    if (palavras.any(n.contains)) return area;
  }
  return Area.outro;
}

/// Os botões da grade "O que foi feito?" / "O que programar?": as trocas mais
/// comuns. O resto fica atrás do botão Outro.
const atalhos = <(Area, String)>[
  (Area.oleo, 'Óleo do motor'),
  (Area.filtro, 'Filtro de óleo'),
  (Area.filtro, 'Filtro de ar'),
  (Area.freio, 'Pastilhas de freio'),
  (Area.pneu, 'Pneus'),
  (Area.alinhamento, 'Alinhamento e balanceamento'),
  (Area.bateria, 'Bateria'),
  (Area.vela, 'Velas de ignição'),
  (Area.correia, 'Correia dentada'),
  (Area.radiador, 'Aditivo do radiador (arrefecimento)'),
  (Area.palheta, 'Palhetas do limpador'),
];

// Uma peça do histórico guarda nome + preço opcional num só texto:
// "Nome — R$ 00,00".
const _sepPreco = ' — R\$ ';

(String, double?) separaPreco(String item) {
  final i = item.lastIndexOf(_sepPreco);
  if (i < 0) return (item, null);
  final preco = parseNumero(item.substring(i + _sepPreco.length));
  return preco == null ? (item, null) : (item.substring(0, i), preco);
}

String juntaPreco(String nome, double? preco) => preco != null ? '$nome$_sepPreco${n2(preco)}' : nome;

/// Frequência comum da peça, em km (0 = sem sugestão).
int intervaloSugerido(String nome) => itensSugeridos.where((s) => s.nome == nome).firstOrNull?.intervaloKm ?? 0;

/// Item de manutenção comum, para autocomplete na aba "Programar". O `intervaloKm`
/// é uma sugestão GENÉRICA (varia por veículo/uso) que já vem preenchida quando o
/// usuário escolhe a sugestão — sempre editável.
class ItemSugerido {
  final String nome;
  final int intervaloKm;
  const ItemSugerido(this.nome, this.intervaloKm);
}

const itensSugeridos = <ItemSugerido>[
  ItemSugerido('Óleo do motor', 10000),
  ItemSugerido('Filtro de óleo', 10000),
  ItemSugerido('Filtro de ar', 10000),
  ItemSugerido('Filtro de combustível', 20000),
  ItemSugerido('Filtro do ar-condicionado (cabine)', 15000),
  ItemSugerido('Velas de ignição', 30000),
  ItemSugerido('Cabos de vela', 40000),
  ItemSugerido('Correia dentada', 50000),
  ItemSugerido('Correia dos acessórios (alternador)', 40000),
  ItemSugerido('Fluido de freio', 20000),
  ItemSugerido('Pastilhas de freio', 30000),
  ItemSugerido('Pastilhas de freio (dianteiras)', 30000),
  ItemSugerido('Pastilhas de freio (traseiras)', 40000),
  ItemSugerido('Discos de freio', 60000),
  ItemSugerido('Pneus', 40000),
  ItemSugerido('Rodízio dos pneus', 10000),
  ItemSugerido('Alinhamento e balanceamento', 10000),
  ItemSugerido('Geometria (alinhamento de direção)', 10000),
  ItemSugerido('Balanceamento das rodas', 10000),
  ItemSugerido('Cambagem', 0),
  ItemSugerido('Bieleta (estabilizador)', 0),
  ItemSugerido('Bucha da suspensão', 0),
  ItemSugerido('Articulação da direção', 0),
  ItemSugerido('Barra axial', 0),
  ItemSugerido('Bucha da barra estabilizadora', 0),
  ItemSugerido('Ponteira de direção', 0),
  ItemSugerido('Polia (tensor/alternador)', 0),
  ItemSugerido('Amortecedores dianteiros', 60000),
  ItemSugerido('Amortecedores traseiros', 60000),
  ItemSugerido('Bateria', 40000),
  ItemSugerido('Aditivo do radiador (arrefecimento)', 40000),
  ItemSugerido('Filtro pressurizado (combustível)', 20000),
  ItemSugerido('Lâmpada do farol', 0),
  ItemSugerido('Lâmpada da lanterna/freio', 0),
  ItemSugerido('Óleo do câmbio (manual)', 60000),
  ItemSugerido('Óleo do câmbio automático', 60000),
  ItemSugerido('Rolamento de embreagem', 0),
  ItemSugerido('Disco de embreagem', 0),
  ItemSugerido('Platô de embreagem', 0),
  ItemSugerido('Fluido da direção hidráulica', 40000),
  ItemSugerido('Palhetas do limpador', 15000),
  ItemSugerido('Sonda lambda (sensor de oxigênio)', 80000),
  ItemSugerido('Vela de aquecimento (diesel)', 60000),
  ItemSugerido('Rolamento de roda dianteira', 60000),
  ItemSugerido('Rolamento de roda traseira', 60000),
];

/// Sugestões que combinam com o texto digitado (sem acento/caixa), até [max].
List<ItemSugerido> sugestoesPara(String termo, {int max = 6}) {
  final t = semAcento(termo.trim());
  if (t.isEmpty) return const [];
  final r = itensSugeridos.where((s) => semAcento(s.nome).contains(t)).toList();
  return r.length > max ? r.sublist(0, max) : r;
}
