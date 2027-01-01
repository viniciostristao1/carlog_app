/// Ponte chat → CarLog: o Claude deixa comandos numa caixa na VPS; o app os busca
/// SÓ quando o usuário puxa a Home para baixo (nada roda sozinho), aplica nos
/// stores pelos próprios repositórios (por isso a nuvem continua sincronizando) e
/// confirma. Sobe também uma foto dos dados, para o chat consultar. Cobre
/// abastecimento, calibragem e, desde a v0.55.0, histórico de serviços,
/// programação e lembretes (decisões do dono, 2026-12-20 e 2027-01-01).
///
/// O endereço e a chave NÃO estão no código (repo público): o dono cola um
/// "código de conexão" `https://…|chave` em Configurações; fica só no aparelho
/// (`ponte_codigo_v1`, fora do backup e da nuvem). Manual: `ponte/LEIA-ME.md`.
library;

import 'dart:convert';
import 'dart:io';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../features/revisoes/itens_sugeridos.dart';
import '../models/abastecimento.dart';
import '../models/calibragem.dart';
import '../models/lembrete.dart';
import '../models/programacao.dart';
import '../models/revisao.dart';
import '../models/veiculo.dart';
import '../util/consumo.dart';
import 'alertas.dart';
import 'repositories.dart';

part 'ponte_manutencao.dart';

const _codigoKey = 'ponte_codigo_v1';
const _aplicadosKey = 'ponte_aplicados_v1';

typedef Resultado = ({bool ok, String msg});

/// Estado que os comandos alteram (listas mutáveis; quem chama grava o diff).
class DadosPonte {
  DadosPonte({
    required this.veiculos,
    required this.selId,
    required this.abastecimentos,
    required this.calibragens,
    List<Revisao>? revisoes,
    List<ItemProgramado>? programacao,
    List<Lembrete>? lembretes,
  })  : revisoes = revisoes ?? [],
        programacao = programacao ?? [],
        lembretes = lembretes ?? [];
  final List<Veiculo> veiculos;
  final String? selId;
  final List<Abastecimento> abastecimentos;
  final List<Calibragem> calibragens;
  final List<Revisao> revisoes;
  final List<ItemProgramado> programacao;
  final List<Lembrete> lembretes;

  /// Item sem carro (dado antigo) é do primeiro, como nas telas.
  List<Abastecimento> abastecimentosDe(String? veiculoId) {
    final primeiro = veiculos.firstOrNull?.id;
    return [for (final a in abastecimentos) if ((a.veiculoId ?? primeiro) == (veiculoId ?? primeiro)) a];
  }
}

String _norm(String s) => s
    .toLowerCase()
    .replaceAll(RegExp('[áàâãä]'), 'a')
    .replaceAll(RegExp('[éèêë]'), 'e')
    .replaceAll(RegExp('[íìîï]'), 'i')
    .replaceAll(RegExp('[óòôõö]'), 'o')
    .replaceAll(RegExp('[úùûü]'), 'u')
    .replaceAll('ç', 'c')
    .trim();

/// Referência curta de um item (o fim do id: a parte aleatória, que difere).
String refDe(String id) => id.length <= 6 ? id : id.substring(id.length - 6);

DateTime? _data(String s, DateTime hoje, {bool futura = false}) {
  if (!RegExp(r'^\d{4}-\d{2}-\d{2}$').hasMatch(s)) return null;
  final p = s.split('-').map(int.parse).toList();
  final d = DateTime(p[0], p[1], p[2], 12);
  if (d.year != p[0] || d.month != p[1] || d.day != p[2]) return null;
  if (d.isAfter(hoje.add(Duration(days: futura ? 3660 : 1)))) return null;
  return d;
}

/// Número opcional: ausente/''/null = sem valor; texto ou número inválido = erro.
({bool erro, double? v}) _num(Object? x) {
  if (x == null) return (erro: false, v: null);
  if (x is num) return (erro: false, v: x.toDouble());
  final t = '$x'.trim();
  if (t.isEmpty) return (erro: false, v: null);
  final n = double.tryParse(t.replaceAll(',', '.'));
  return n == null ? (erro: true, v: null) : (erro: false, v: n);
}

({Veiculo? v, String? erro}) _veiculo(DadosPonte d, Object? q) {
  if (d.veiculos.isEmpty) return (v: null, erro: 'não há carro cadastrado no app');
  final txt = _norm('${q ?? ''}');
  if (txt.isEmpty || txt == '-') {
    final sel = d.veiculos.where((v) => v.id == d.selId);
    return (v: sel.isNotEmpty ? sel.first : d.veiculos.first, erro: null);
  }
  final achados = d.veiculos.where((v) {
    final alvo = _norm('${v.apelido} ${v.placa} ${v.marca} ${v.modelo}');
    return alvo.contains(txt);
  }).toList();
  if (achados.length == 1) return (v: achados.first, erro: null);
  final nomes = d.veiculos.map((v) => v.apelido).join(', ');
  return (
    v: null,
    erro: achados.isEmpty ? 'carro "$q" não existe ($nomes)' : 'mais de um carro com "$q" ($nomes)',
  );
}

/// Acha um item pelo id completo ou pela referência (fim do id), sem ambiguidade.
({T? item, String? erro}) _achar<T>(List<T> itens, String Function(T) idDe, Object? q, String oque) {
  final r = '${q ?? ''}'.trim();
  if (r.length < 4) return (item: null, erro: 'diga o id ou a referência do $oque (ver o extrato)');
  final exato = itens.where((i) => idDe(i) == r).toList();
  final achados = exato.isNotEmpty ? exato : itens.where((i) => idDe(i).endsWith(r)).toList();
  if (achados.length == 1) return (item: achados.first, erro: null);
  return (item: null, erro: achados.isEmpty ? '$oque "$r" não existe' : 'mais de um $oque com "$r"');
}

String _nv(double? v, [int casas = 2]) => v == null ? '—' : v.toStringAsFixed(casas).replaceAll('.', ',');
String _dtxt(DateTime d) =>
    '${d.day.toString().padLeft(2, '0')}/${d.month.toString().padLeft(2, '0')}/${d.year}';

/// Aplica UM comando em [d] (muta as listas). Nunca lança: devolve ok/msg.
Resultado aplicarComandoCarlog(DadosPonte d, Map<String, dynamic> cmd, {DateTime? hoje}) {
  final agora = hoje ?? DateTime.now();
  final op = '${cmd['op']}';
  try {
    switch (op) {
      case 'abast_add':
        return _abastAdd(d, cmd, agora);
      case 'abast_edit':
        return _abastEdit(d, cmd, agora);
      case 'abast_del':
        return _abastDel(d, cmd);
      case 'calib_add':
        return _calibAdd(d, cmd, agora);
      case 'calib_edit':
        return _calibEdit(d, cmd, agora);
      case 'calib_del':
        return _calibDel(d, cmd);
      case 'serv_add':
        return _servAdd(d, cmd, agora);
      case 'serv_edit':
        return _servEdit(d, cmd, agora);
      case 'serv_del':
        return _servDel(d, cmd);
      case 'prog_add':
        return _progAdd(d, cmd, agora);
      case 'prog_edit':
        return _progEdit(d, cmd);
      case 'prog_del':
        return _progDel(d, cmd);
      case 'lemb_add':
        return _lembAdd(d, cmd, agora);
      case 'lemb_edit':
        return _lembEdit(d, cmd, agora);
      case 'lemb_del':
        return _lembDel(d, cmd);
    }
  } catch (e) {
    return (ok: false, msg: 'não consegui aplicar: $e');
  }
  return (ok: false, msg: 'comando desconhecido "$op"');
}

/// Preenche o que falta entre litros, preço por litro e total (dois dos três bastam).
({double? litros, double? preco}) _completar(double? litros, double? preco, double? total) {
  if (total != null && total > 0) {
    if (litros != null && litros > 0 && preco == null) {
      return (litros: litros, preco: double.parse((total / litros).toStringAsFixed(3)));
    }
    if (preco != null && preco > 0 && litros == null) {
      return (litros: double.parse((total / preco).toStringAsFixed(3)), preco: preco);
    }
  }
  return (litros: litros, preco: preco);
}

String? _validarAbast(double? odo, double? litros, double? preco) {
  if (odo != null && odo <= 0) return 'odômetro inválido';
  if (litros != null && litros <= 0) return 'litros inválidos';
  if (preco != null && preco <= 0) return 'preço por litro inválido';
  return null;
}

bool? _bool(Object? x) {
  if (x is bool) return x;
  final t = _norm('${x ?? ''}');
  if (const {'sim', 's', 'true', '1'}.contains(t)) return true;
  if (const {'nao', 'n', 'false', '0'}.contains(t)) return false;
  return null;
}

Resultado _abastAdd(DadosPonte d, Map<String, dynamic> c, DateTime hoje) {
  final vr = _veiculo(d, c['veiculo']);
  if (vr.erro != null) return (ok: false, msg: vr.erro!);
  final data = _data('${c['data'] ?? ''}', hoje);
  if (data == null) return (ok: false, msg: 'data inválida "${c['data']}"');
  final o = _num(c['odometro']), l = _num(c['litros']), p = _num(c['preco']), t = _num(c['total']);
  if (o.erro || l.erro || p.erro || t.erro) return (ok: false, msg: 'número inválido');
  final cheio = c['cheio'] == null ? true : _bool(c['cheio']);
  if (cheio == null) return (ok: false, msg: 'cheio: sim ou nao');
  final comp = _completar(l.v, p.v, t.v);
  final erro = _validarAbast(o.v, comp.litros, comp.preco);
  if (erro != null) return (ok: false, msg: erro);
  if (o.v == null && comp.litros == null && comp.preco == null && t.v == null) {
    return (ok: false, msg: 'abastecimento sem odômetro, litros, preço ou total');
  }
  final id = 'ponte-${c['id']}';
  if (d.abastecimentos.any((a) => a.id == id)) return (ok: true, msg: 'já estava lançado');
  final a = Abastecimento(
    id: id,
    veiculoId: vr.v!.id,
    data: data,
    odometro: o.v,
    litros: comp.litros,
    precoLitro: comp.preco,
    tanqueCheio: cheio,
    posto: '${c['posto'] ?? ''}',
    combustivel: ('${c['combustivel'] ?? ''}').isEmpty ? null : '${c['combustivel']}',
    observacao: '${c['obs'] ?? ''}',
  );
  d.abastecimentos.add(a);
  return (ok: true, msg: 'abastecimento lançado (ref ${refDe(id)}): ${vr.v!.apelido}, ${_dtxt(data)}, '
      'odômetro ${_nv(a.odometro, 0)}, ${_nv(a.litros)} L a R\$ ${_nv(a.precoLitro, 3)} = R\$ ${_nv(a.total)}');
}


Resultado _abastEdit(DadosPonte d, Map<String, dynamic> c, DateTime hoje) {
  final r = _achar<Abastecimento>(d.abastecimentos, (a) => a.id, c['alvo'], 'abastecimento');
  if (r.erro != null) return (ok: false, msg: r.erro!);
  final a = r.item!;
  final n = c['novo'];
  if (n is! Map || n.isEmpty) return (ok: false, msg: 'edição sem campos novos');
  const campos = {'data', 'odometro', 'litros', 'preco', 'total', 'cheio', 'posto', 'combustivel', 'obs', 'ignorado'};
  final fora = n.keys.where((k) => !campos.contains(k)).toList();
  if (fora.isNotEmpty) return (ok: false, msg: 'campo desconhecido: ${fora.join(', ')}');

  var data = a.data;
  if (n.containsKey('data')) {
    final x = _data('${n['data']}', hoje);
    if (x == null) return (ok: false, msg: 'data inválida "${n['data']}"');
    data = x;
  }
  double? campo(String k, double? atual, List<bool> erro) {
    if (!n.containsKey(k)) return atual;
    final x = _num(n[k]);
    if (x.erro) erro.add(true);
    return x.v;
  }

  final erro = <bool>[];
  final odo = campo('odometro', a.odometro, erro);
  var litros = campo('litros', a.litros, erro);
  var preco = campo('preco', a.precoLitro, erro);
  final total = campo('total', null, erro);
  if (erro.isNotEmpty) return (ok: false, msg: 'número inválido');
  if (n.containsKey('total') && total != null) {
    // Total novo: reajusta o preço (se mudou litros não) ou os litros (se mudou preço).
    if (n.containsKey('litros') || !n.containsKey('preco')) {
      if (litros != null && litros > 0) preco = double.parse((total / litros).toStringAsFixed(3));
    } else if (preco != null && preco > 0) {
      litros = double.parse((total / preco).toStringAsFixed(3));
    }
  }
  final ev = _validarAbast(odo, litros, preco);
  if (ev != null) return (ok: false, msg: ev);
  var cheio = a.tanqueCheio;
  if (n.containsKey('cheio')) {
    final b = _bool(n['cheio']);
    if (b == null) return (ok: false, msg: 'cheio: sim ou nao');
    cheio = b;
  }
  var ign = a.ignorado;
  if (n.containsKey('ignorado')) {
    final b = _bool(n['ignorado']);
    if (b == null) return (ok: false, msg: 'ignorado: sim ou nao');
    ign = b;
  }
  final comb = n.containsKey('combustivel') ? ('${n['combustivel'] ?? ''}'.isEmpty ? null : '${n['combustivel']}') : a.combustivel;
  final novo = Abastecimento(
    id: a.id,
    veiculoId: a.veiculoId,
    data: data,
    odometro: odo,
    litros: litros,
    precoLitro: preco,
    tanqueCheio: cheio,
    posto: n.containsKey('posto') ? '${n['posto'] ?? ''}' : a.posto,
    combustivel: comb,
    observacao: n.containsKey('obs') ? '${n['obs'] ?? ''}' : a.observacao,
    ignorado: ign,
  );
  d.abastecimentos[d.abastecimentos.indexWhere((x) => x.id == a.id)] = novo;
  return (ok: true, msg: 'abastecimento ${refDe(a.id)} editado: ${_dtxt(novo.data)}, odômetro ${_nv(novo.odometro, 0)}, '
      '${_nv(novo.litros)} L a R\$ ${_nv(novo.precoLitro, 3)} = R\$ ${_nv(novo.total)}');
}

Resultado _abastDel(DadosPonte d, Map<String, dynamic> c) {
  final r = _achar<Abastecimento>(d.abastecimentos, (a) => a.id, c['alvo'], 'abastecimento');
  if (r.erro != null) return (ok: false, msg: r.erro!);
  final a = r.item!;
  d.abastecimentos.removeWhere((x) => x.id == a.id);
  return (ok: true, msg: 'abastecimento ${refDe(a.id)} apagado: ${_dtxt(a.data)}, odômetro ${_nv(a.odometro, 0)}, R\$ ${_nv(a.total)}');
}

String? _validarPsi(double? x) => (x != null && (x < 5 || x > 80)) ? 'pressão fora do normal (5 a 80 psi)' : null;

Resultado _calibAdd(DadosPonte d, Map<String, dynamic> c, DateTime hoje) {
  final vr = _veiculo(d, c['veiculo']);
  if (vr.erro != null) return (ok: false, msg: vr.erro!);
  final data = _data('${c['data'] ?? ''}', hoje);
  if (data == null) return (ok: false, msg: 'data inválida "${c['data']}"');
  final di = _num(c['dianteira']), tr = _num(c['traseira']);
  if (di.erro || tr.erro) return (ok: false, msg: 'número inválido');
  final e = _validarPsi(di.v) ?? _validarPsi(tr.v);
  if (e != null) return (ok: false, msg: e);
  final id = 'ponte-${c['id']}';
  if (d.calibragens.any((x) => x.id == id)) return (ok: true, msg: 'já estava lançada');
  d.calibragens.add(Calibragem(
    id: id,
    veiculoId: vr.v!.id,
    data: data,
    pressaoDianteira: di.v,
    pressaoTraseira: tr.v,
    observacao: '${c['obs'] ?? ''}',
  ));
  return (ok: true, msg: 'calibragem lançada (ref ${refDe(id)}): ${vr.v!.apelido}, ${_dtxt(data)}, '
      'dianteira ${_nv(di.v, 1)} psi, traseira ${_nv(tr.v, 1)} psi');
}

Resultado _calibEdit(DadosPonte d, Map<String, dynamic> c, DateTime hoje) {
  final r = _achar<Calibragem>(d.calibragens, (x) => x.id, c['alvo'], 'calibragem');
  if (r.erro != null) return (ok: false, msg: r.erro!);
  final a = r.item!;
  final n = c['novo'];
  if (n is! Map || n.isEmpty) return (ok: false, msg: 'edição sem campos novos');
  const campos = {'data', 'dianteira', 'traseira', 'obs'};
  final fora = n.keys.where((k) => !campos.contains(k)).toList();
  if (fora.isNotEmpty) return (ok: false, msg: 'campo desconhecido: ${fora.join(', ')}');
  var data = a.data;
  if (n.containsKey('data')) {
    final x = _data('${n['data']}', hoje);
    if (x == null) return (ok: false, msg: 'data inválida "${n['data']}"');
    data = x;
  }
  var di = a.pressaoDianteira, tr = a.pressaoTraseira;
  if (n.containsKey('dianteira')) {
    final x = _num(n['dianteira']);
    if (x.erro) return (ok: false, msg: 'número inválido');
    di = x.v;
  }
  if (n.containsKey('traseira')) {
    final x = _num(n['traseira']);
    if (x.erro) return (ok: false, msg: 'número inválido');
    tr = x.v;
  }
  final e = _validarPsi(di) ?? _validarPsi(tr);
  if (e != null) return (ok: false, msg: e);
  d.calibragens[d.calibragens.indexWhere((x) => x.id == a.id)] = Calibragem(
    id: a.id,
    veiculoId: a.veiculoId,
    data: data,
    pressaoDianteira: di,
    pressaoTraseira: tr,
    observacao: n.containsKey('obs') ? '${n['obs'] ?? ''}' : a.observacao,
  );
  return (ok: true, msg: 'calibragem ${refDe(a.id)} editada: ${_dtxt(data)}, dianteira ${_nv(di, 1)} psi, traseira ${_nv(tr, 1)} psi');
}

Resultado _calibDel(DadosPonte d, Map<String, dynamic> c) {
  final r = _achar<Calibragem>(d.calibragens, (x) => x.id, c['alvo'], 'calibragem');
  if (r.erro != null) return (ok: false, msg: r.erro!);
  final a = r.item!;
  d.calibragens.removeWhere((x) => x.id == a.id);
  return (ok: true, msg: 'calibragem ${refDe(a.id)} apagada: ${_dtxt(a.data)}');
}

// ───────────────────────────── rede ─────────────────────────────

/// Código de conexão `https://endereço|chave`; null se não houver ou estiver malformado.
({String url, String token})? lerCodigo(String? codigo) {
  if (codigo == null) return null;
  final i = codigo.indexOf('|');
  if (i <= 0) return null;
  final url = codigo.substring(0, i).trim().replaceAll(RegExp(r'/+$'), '');
  final token = codigo.substring(i + 1).trim();
  if (!url.startsWith('https://') || token.isEmpty) return null;
  return (url: url, token: token);
}

Future<String?> carregarCodigo() async => (await SharedPreferences.getInstance()).getString(_codigoKey);

Future<void> salvarCodigo(String c) async {
  final p = await SharedPreferences.getInstance();
  if (c.trim().isEmpty) {
    await p.remove(_codigoKey);
  } else {
    await p.setString(_codigoKey, c.trim());
  }
}

Future<Map<String, dynamic>> _http(String metodo, ({String url, String token}) cx, String caminho, [Object? corpo]) async {
  final cli = HttpClient()..connectionTimeout = const Duration(seconds: 8);
  try {
    final uri = Uri.parse('${cx.url}$caminho');
    final req = await (metodo == 'GET' ? cli.getUrl(uri) : cli.postUrl(uri)).timeout(const Duration(seconds: 10));
    req.headers.set('Authorization', 'Bearer ${cx.token}');
    if (corpo != null) {
      req.headers.contentType = ContentType.json;
      req.add(utf8.encode(jsonEncode(corpo)));
    }
    final resp = await req.close().timeout(const Duration(seconds: 15));
    final txt = await resp.transform(utf8.decoder).join();
    if (resp.statusCode == 401) throw const HttpException('chave recusada');
    if (resp.statusCode != 200) throw HttpException('servidor respondeu ${resp.statusCode}');
    return jsonDecode(txt) as Map<String, dynamic>;
  } finally {
    cli.close(force: true);
  }
}

/// Foto para o chat consultar. O texto lido da nota (`textoBruto`) fica de fora:
/// pode trazer nome, CPF e endereço.
Map<String, dynamic> fotoParaChat(DadosPonte d) => {
      'veiculos': [
        for (final v in d.veiculos)
          {
            'id': v.id,
            'apelido': v.apelido,
            'marca': v.marca,
            'modelo': v.modelo,
            'ano': v.ano,
            'combustivel': v.combustivel.rotulo,
            'tanqueLitros': v.tanqueLitros,
            'pressaoDianteira': v.pressaoDianteira,
            'pressaoTraseira': v.pressaoTraseira,
            'selecionado': v.id == d.selId,
          },
      ],
      'abastecimentos': [
        for (final a in d.abastecimentos) {...a.toJson(), 'ref': refDe(a.id), 'total': a.total},
      ],
      'calibragens': [
        for (final c in d.calibragens) {...c.toJson(), 'ref': refDe(c.id)},
      ],
      'revisoes': [
        for (final r in d.revisoes) {...r.toJson()..remove('textoBruto'), 'ref': refDe(r.id)},
      ],
      'programacao': [
        for (final p in d.programacao)
          {
            ...p.toJson(),
            'ref': refDe(p.id),
            'kmAtual': ultimoOdometro(d.abastecimentosDe(p.veiculoId)),
            'avisa': d.lembretes.any((l) => l.programacaoId == p.id),
          },
      ],
      'lembretes': [
        for (final l in d.lembretes) {...l.toJson(), 'ref': refDe(l.id)},
      ],
    };

/// Grava no app só o que mudou (pelos repositórios: a nuvem acompanha).
Future<void> _gravarDiff<T>(
  List<T> antes,
  List<T> depois,
  String Function(T) idDe,
  Map<String, dynamic> Function(T) json,
  Future<void> Function(T) salvar,
  Future<void> Function(String) remover,
) async {
  final velho = {for (final x in antes) idDe(x): jsonEncode(json(x))};
  final ids = <String>{};
  for (final x in depois) {
    ids.add(idDe(x));
    if (velho[idDe(x)] != jsonEncode(json(x))) await salvar(x);
  }
  for (final id in velho.keys) {
    if (!ids.contains(id)) await remover(id);
  }
}

/// Busca e aplica os comandos pendentes. Devolve o texto para o usuário, ou null
/// se não há código de conexão (aí o puxar-para-baixo não faz nada).
Future<String?> sincronizarPonte(WidgetRef ref) async {
  final cx = lerCodigo(await carregarCodigo());
  if (cx == null) return null;
  try {
    final veiculos = await ref.read(veiculosProvider.future);
    final selId = await ref.read(veiculoSelIdProvider.future);
    final abOrig = await ref.read(abastecimentosProvider.future);
    final calOrig = await ref.read(calibragemProvider.future);
    final revOrig = await ref.read(revisoesProvider.future);
    final progOrig = await ref.read(programacaoProvider.future);
    final lembOrig = await ref.read(lembretesProvider.future);
    final dados = DadosPonte(
      veiculos: veiculos,
      selId: selId,
      abastecimentos: List.of(abOrig),
      calibragens: List.of(calOrig),
      revisoes: List.of(revOrig),
      programacao: List.of(progOrig),
      lembretes: List.of(lembOrig),
    );
    final r = await _http('GET', cx, '/pendentes');
    final cmds = (r['cmds'] as List? ?? const []).cast<Map<String, dynamic>>();
    var feitos = 0, falhas = 0;
    if (cmds.isNotEmpty) {
      final p = await SharedPreferences.getInstance();
      final aplicados = (p.getStringList(_aplicadosKey) ?? <String>[]).toList();
      final resultados = <Map<String, dynamic>>[];
      for (final c in cmds) {
        final id = '${c['id']}';
        if (aplicados.contains(id)) {
          resultados.add({'id': id, 'ok': true, 'msg': 'já aplicado antes'});
          continue;
        }
        final res = aplicarComandoCarlog(dados, c);
        res.ok ? feitos++ : falhas++;
        aplicados.add(id);
        resultados.add({'id': id, 'ok': res.ok, 'msg': res.msg});
      }
      await _gravarDiff<Abastecimento>(abOrig, dados.abastecimentos, (a) => a.id, (a) => a.toJson(),
          ref.read(abastecimentosProvider.notifier).salvar, ref.read(abastecimentosProvider.notifier).remover);
      await _gravarDiff<Calibragem>(calOrig, dados.calibragens, (a) => a.id, (a) => a.toJson(),
          ref.read(calibragemProvider.notifier).salvar, ref.read(calibragemProvider.notifier).remover);
      await _gravarDiff<Revisao>(revOrig, dados.revisoes, (a) => a.id, (a) => a.toJson(),
          ref.read(revisoesProvider.notifier).salvar, ref.read(revisoesProvider.notifier).remover);
      await _gravarDiff<ItemProgramado>(progOrig, dados.programacao, (a) => a.id, (a) => a.toJson(),
          ref.read(programacaoProvider.notifier).salvar, ref.read(programacaoProvider.notifier).remover);
      await _gravarDiff<Lembrete>(lembOrig, dados.lembretes, (a) => a.id, (a) => a.toJson(),
          ref.read(lembretesProvider.notifier).salvar, ref.read(lembretesProvider.notifier).remover);
      await p.setStringList(_aplicadosKey, aplicados.length > 300 ? aplicados.sublist(aplicados.length - 300) : aplicados);
      await _http('POST', cx, '/feito', {'resultados': resultados});
    }
    await _http('POST', cx, '/extrato', fotoParaChat(dados));
    if (cmds.isEmpty) return 'Nada novo do chat.';
    return falhas == 0
        ? 'Chat: $feitos alteração(ões) aplicada(s).'
        : 'Chat: $feitos aplicada(s), $falhas não deu(ram) certo (o chat explica).';
  } on SocketException {
    return 'Sem conexão com a ponte. Tente de novo com internet.';
  } on HttpException catch (e) {
    return 'Ponte: ${e.message}';
  } catch (_) {
    return 'Não consegui falar com a ponte.';
  }
}
