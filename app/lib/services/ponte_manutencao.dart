part of 'ponte.dart';

// Comandos do chat para o histórico de serviços (serv_*), a Programar (prog_*)
// e os lembretes (lemb_*). Mesmas regras de ponte.dart: funções puras, que mudam
// as listas de [DadosPonte] só quando o comando inteiro é válido.

Map<String, dynamic>? _novo(Map<String, dynamic> c) => c['novo'] is Map && (c['novo'] as Map).isNotEmpty ? Map<String, dynamic>.from(c['novo'] as Map) : null;

String? _camposFora(Map<String, dynamic> n, Set<String> campos) {
  final fora = n.keys.where((k) => !campos.contains(k));
  return fora.isEmpty ? null : 'campo desconhecido: ${fora.join(', ')}';
}

String _txt(Map<String, dynamic> n, String k, [String atual = '']) => n.containsKey(k) ? '${n[k] ?? ''}'.trim() : atual;

/// "Óleo do motor; Filtro de óleo@45,90" → peças, com preço opcional após o @.
({List<String> itens, String? erro}) _itens(String s) {
  final out = <String>[];
  for (final parte in s.split(';')) {
    final i = parte.lastIndexOf('@');
    final nome = (i < 0 ? parte : parte.substring(0, i)).trim();
    if (nome.isEmpty) continue;
    final p = _num(i < 0 ? null : parte.substring(i + 1));
    if (p.erro || (p.v ?? 0) < 0) return (itens: const [], erro: 'preço inválido em "${parte.trim()}"');
    out.add(juntaPreco(nome, p.v));
  }
  return (itens: out, erro: null);
}

// ───────────────────────── histórico de serviços ─────────────────────────

const _camposServ = {'data', 'odometro', 'titulo', 'itens', 'custo', 'oficina', 'obs', 'tipo'};

/// Monta o serviço com os campos de [n] por cima de [base].
({Revisao? r, String? erro}) _montaServ(Revisao base, Map<String, dynamic> n, DateTime hoje) {
  final fora = _camposFora(n, _camposServ);
  if (fora != null) return (r: null, erro: fora);
  var data = base.data;
  if (n.containsKey('data')) {
    final x = _data('${n['data']}', hoje);
    if (x == null) return (r: null, erro: 'data inválida "${n['data']}"');
    data = x;
  }
  final odo = n.containsKey('odometro') ? _num(n['odometro']) : (erro: false, v: base.odometro);
  final custo = n.containsKey('custo') ? _num(n['custo']) : (erro: false, v: base.custo);
  if (odo.erro || custo.erro || (odo.v ?? 1) <= 0 || (custo.v ?? 0) < 0) return (r: null, erro: 'número inválido');
  var itens = base.itens;
  if (n.containsKey('itens')) {
    final x = _itens('${n['itens'] ?? ''}');
    if (x.erro != null) return (r: null, erro: x.erro);
    itens = x.itens;
  }
  var ehRevisao = base.ehRevisao;
  if (n.containsKey('tipo')) {
    final t = _norm('${n['tipo']}');
    if (t != 'revisao' && t != 'reparo') return (r: null, erro: 'tipo: revisao ou reparo');
    ehRevisao = t == 'revisao';
  }
  final titulo = _txt(n, 'titulo', base.titulo);
  if (titulo.isEmpty && itens.isEmpty) return (r: null, erro: 'diga o que foi feito (itens ou titulo)');
  return (
    r: Revisao(
      id: base.id,
      veiculoId: base.veiculoId,
      data: data,
      odometro: odo.v,
      titulo: titulo,
      itens: itens,
      custo: custo.v,
      local: _txt(n, 'oficina', base.local),
      textoBruto: base.textoBruto,
      observacao: _txt(n, 'obs', base.observacao),
      ehRevisao: ehRevisao,
    ),
    erro: null,
  );
}

String _descServ(Revisao r) => '${r.ehRevisao ? 'revisão' : 'reparo'} de ${_dtxt(r.data)}, '
    '${[if (r.titulo.isNotEmpty) r.titulo, ...r.itens].join(', ')}, odômetro ${_nv(r.odometro, 0)}, R\$ ${_nv(r.custo)}';

Resultado _servAdd(DadosPonte d, Map<String, dynamic> c, DateTime hoje) {
  final vr = _veiculo(d, c['veiculo']);
  if (vr.erro != null) return (ok: false, msg: vr.erro!);
  final id = 'ponte-${c['id']}';
  if (d.revisoes.any((r) => r.id == id)) return (ok: true, msg: 'já estava lançado');
  final n = {...c}..removeWhere((k, _) => const {'op', 'id', 'criado', 'veiculo'}.contains(k));
  if (!n.containsKey('data')) return (ok: false, msg: 'faltou a data');
  final m = _montaServ(Revisao(id: id, veiculoId: vr.v!.id, data: hoje), n, hoje);
  if (m.erro != null) return (ok: false, msg: m.erro!);
  d.revisoes.add(m.r!);
  return (ok: true, msg: 'lançado no histórico (ref ${refDe(id)}), ${vr.v!.nomeCurto}: ${_descServ(m.r!)}');
}

Resultado _servEdit(DadosPonte d, Map<String, dynamic> c, DateTime hoje) {
  final r = _achar<Revisao>(d.revisoes, (x) => x.id, c['alvo'], 'serviço');
  if (r.erro != null) return (ok: false, msg: r.erro!);
  final n = _novo(c);
  if (n == null) return (ok: false, msg: 'edição sem campos novos');
  final m = _montaServ(r.item!, n, hoje);
  if (m.erro != null) return (ok: false, msg: m.erro!);
  d.revisoes[d.revisoes.indexWhere((x) => x.id == m.r!.id)] = m.r!;
  return (ok: true, msg: 'serviço ${refDe(m.r!.id)} editado: ${_descServ(m.r!)}');
}

Resultado _servDel(DadosPonte d, Map<String, dynamic> c) {
  final r = _achar<Revisao>(d.revisoes, (x) => x.id, c['alvo'], 'serviço');
  if (r.erro != null) return (ok: false, msg: r.erro!);
  d.revisoes.removeWhere((x) => x.id == r.item!.id);
  return (ok: true, msg: 'serviço ${refDe(r.item!.id)} apagado: ${_descServ(r.item!)}');
}

// ─────────────────────────────── programar ───────────────────────────────

/// `km` = odômetro em que vence; `daqui` = km a partir do atual; `cada` =
/// frequência; `avisar` = cria o lembrete; `feito` = marca/desmarca.
const _camposProg = {'peca', 'km', 'daqui', 'cada', 'avisar', 'feito'};

({ItemProgramado? it, bool avisar, String? erro}) _montaProg(DadosPonte d, ItemProgramado base, Map<String, dynamic> n, {required bool avisava}) {
  ({ItemProgramado? it, bool avisar, String? erro}) falha(String e) => (it: null, avisar: false, erro: e);
  final fora = _camposFora(n, _camposProg);
  if (fora != null) return falha(fora);
  final peca = _txt(n, 'peca', base.descricao);
  if (peca.isEmpty) return falha('diga a peça ou o serviço');
  final km = _num(n['km']), daqui = _num(n['daqui']), cada = _num(n['cada']);
  if (km.erro || daqui.erro || cada.erro || [km.v, daqui.v, cada.v].any((x) => x != null && x <= 0)) return falha('número inválido');
  var alvo = n.containsKey('km') ? km.v : base.kmAlvo;
  if (daqui.v != null) {
    if (km.v != null) return falha('use km ou daqui, não os dois');
    final odo = ultimoOdometro(d.abastecimentosDe(base.veiculoId));
    if (odo == null) return falha('não há quilometragem registrada; diga o km exato');
    alvo = odo + daqui.v!;
  }
  final avisar = n.containsKey('avisar') ? _bool(n['avisar']) : avisava;
  final feito = n.containsKey('feito') ? _bool(n['feito']) : base.feito;
  if (avisar == null || feito == null) return falha('avisar e feito: sim ou nao');
  final intervalo = n.containsKey('cada') ? cada.v?.round() : base.intervaloKm;
  return (
    it: base.copyWith(
        descricao: peca, feito: feito, kmAlvo: alvo, intervaloKm: intervalo, limparKmAlvo: alvo == null, limparIntervalo: intervalo == null),
    avisar: avisar,
    erro: null,
  );
}

/// Põe o lembrete ligado ao item em dia, pela mesma regra da tela.
void _sincronizaLembrete(DadosPonte d, ItemProgramado it, bool avisar) {
  final i = d.lembretes.indexWhere((l) => l.programacaoId == it.id);
  final meses = d.veiculos.where((v) => v.id == it.veiculoId).firstOrNull?.revisaoIntervaloMeses ?? 6;
  final novo = lembreteDoItem(it, i < 0 ? null : d.lembretes[i], d.abastecimentosDe(it.veiculoId), meses, avisar: avisar);
  d.lembretes.removeWhere((l) => l.programacaoId == it.id);
  if (novo != null) d.lembretes.insert(i < 0 ? d.lembretes.length : i, novo);
}

String _descProg(ItemProgramado it, bool avisa) => [
      it.descricao,
      if (it.kmAlvo != null) 'aos ${_nv(it.kmAlvo, 0)} km',
      if (it.intervaloKm != null) 'a cada ${it.intervaloKm} km',
      if (it.feito) 'feito',
      avisa ? 'com aviso' : 'sem aviso',
    ].join(', ');

Resultado _gravaProg(DadosPonte d, ItemProgramado it, bool avisar, String prefixo) {
  final i = d.programacao.indexWhere((x) => x.id == it.id);
  i < 0 ? d.programacao.add(it) : d.programacao[i] = it;
  _sincronizaLembrete(d, it, avisar);
  return (ok: true, msg: '$prefixo: ${_descProg(it, d.lembretes.any((l) => l.programacaoId == it.id))}');
}

Resultado _progAdd(DadosPonte d, Map<String, dynamic> c, DateTime hoje) {
  final vr = _veiculo(d, c['veiculo']);
  if (vr.erro != null) return (ok: false, msg: vr.erro!);
  final id = 'ponte-${c['id']}';
  if (d.programacao.any((x) => x.id == id)) return (ok: true, msg: 'já estava programado');
  final n = {...c}..removeWhere((k, _) => const {'op', 'id', 'criado', 'veiculo'}.contains(k));
  final m = _montaProg(d, ItemProgramado(id: id, veiculoId: vr.v!.id, criadoEm: hoje, descricao: ''), n, avisava: true);
  if (m.erro != null) return (ok: false, msg: m.erro!);
  return _gravaProg(d, m.it!, m.avisar, 'programado (ref ${refDe(id)}), ${vr.v!.nomeCurto}');
}

Resultado _progEdit(DadosPonte d, Map<String, dynamic> c) {
  final r = _achar<ItemProgramado>(d.programacao, (x) => x.id, c['alvo'], 'item programado');
  if (r.erro != null) return (ok: false, msg: r.erro!);
  final n = _novo(c);
  if (n == null) return (ok: false, msg: 'edição sem campos novos');
  final m = _montaProg(d, r.item!, n, avisava: d.lembretes.any((l) => l.programacaoId == r.item!.id));
  if (m.erro != null) return (ok: false, msg: m.erro!);
  return _gravaProg(d, m.it!, m.avisar, 'item ${refDe(m.it!.id)} mudado');
}

Resultado _progDel(DadosPonte d, Map<String, dynamic> c) {
  final r = _achar<ItemProgramado>(d.programacao, (x) => x.id, c['alvo'], 'item programado');
  if (r.erro != null) return (ok: false, msg: r.erro!);
  d.programacao.removeWhere((x) => x.id == r.item!.id);
  d.lembretes.removeWhere((l) => l.programacaoId == r.item!.id);
  return (ok: true, msg: 'item programado ${refDe(r.item!.id)} apagado: ${r.item!.descricao}');
}

// ─────────────────────────────── lembretes ───────────────────────────────

const _camposLemb = {'tipo', 'data', 'hora', 'titulo', 'valor', 'repete', 'obs', 'pago'};

({Lembrete? l, String? erro}) _montaLemb(Lembrete base, Map<String, dynamic> n, DateTime hoje) {
  final fora = _camposFora(n, _camposLemb);
  if (fora != null) return (l: null, erro: fora);
  var tipo = base.tipo;
  if (n.containsKey('tipo')) {
    final x = TipoLembrete.values.where((t) => t.name == _norm('${n['tipo']}')).firstOrNull;
    if (x == null) return (l: null, erro: 'tipo: ${TipoLembrete.values.map((t) => t.name).join(', ')}');
    tipo = x;
  }
  var venc = base.vencimento;
  if (n.containsKey('data')) {
    final x = _data('${n['data']}', hoje, futura: true);
    if (x == null) return (l: null, erro: 'data inválida "${n['data']}"');
    venc = DateTime(x.year, x.month, x.day, venc.hour, venc.minute);
  }
  if (n.containsKey('hora')) {
    final h = RegExp(r'^([01]?\d|2[0-3]):([0-5]\d)$').firstMatch('${n['hora']}');
    if (h == null) return (l: null, erro: 'hora inválida "${n['hora']}" (use HH:MM)');
    venc = DateTime(venc.year, venc.month, venc.day, int.parse(h[1]!), int.parse(h[2]!));
  }
  final valor = n.containsKey('valor') ? _num(n['valor']) : (erro: false, v: base.valor);
  if (valor.erro || (valor.v ?? 0) < 0) return (l: null, erro: 'número inválido');
  var rec = base.recorrencia;
  if (n.containsKey('repete')) {
    final x = switch (_norm('${n['repete'] ?? ''}')) {
      '' || 'nao' || 'nenhuma' => Recorrencia.nenhuma,
      'mensal' => Recorrencia.mensal,
      'anual' => Recorrencia.anual,
      _ => null,
    };
    if (x == null) return (l: null, erro: 'repete: nao, mensal ou anual');
    rec = x;
  }
  final pago = n.containsKey('pago') ? _bool(n['pago']) : null;
  if (n.containsKey('pago') && pago == null) return (l: null, erro: 'pago: sim ou nao');
  final titulo = _txt(n, 'titulo', base.titulo);
  if (tipo == TipoLembrete.outro && titulo.isEmpty) return (l: null, erro: 'diga o título do lembrete');
  final l = Lembrete(
    id: base.id,
    veiculoId: base.veiculoId,
    tipo: tipo,
    titulo: titulo,
    vencimento: venc,
    valor: valor.v,
    recorrencia: rec,
    pago: pago == false ? false : base.pago,
    observacao: _txt(n, 'obs', base.observacao),
    programacaoId: base.programacaoId,
  );
  // "Já paguei": com repetição, vai para o próximo período, como na tela.
  return (l: pago == true ? lembreteResolvido(l) : l, erro: null);
}

String _descLemb(Lembrete l) => [
      l.titulo.isEmpty ? l.tipo.rotulo : '${l.tipo.rotulo} "${l.titulo}"',
      'vence ${_dtxt(l.vencimento)}',
      if (l.valor != null) 'R\$ ${_nv(l.valor)}',
      if (l.recorrencia != Recorrencia.nenhuma) l.recorrencia.rotulo.toLowerCase(),
      if (l.pago) 'pago',
    ].join(', ');

Resultado _lembAdd(DadosPonte d, Map<String, dynamic> c, DateTime hoje) {
  final vr = _veiculo(d, c['veiculo']);
  if (vr.erro != null) return (ok: false, msg: vr.erro!);
  final id = 'ponte-${c['id']}';
  if (d.lembretes.any((x) => x.id == id)) return (ok: true, msg: 'já estava lançado');
  final n = {...c}..removeWhere((k, _) => const {'op', 'id', 'criado', 'veiculo'}.contains(k));
  if (!n.containsKey('data') || !n.containsKey('tipo')) return (ok: false, msg: 'faltou o tipo ou a data');
  final base = Lembrete(id: id, veiculoId: vr.v!.id, tipo: TipoLembrete.outro, titulo: '', vencimento: DateTime(hoje.year, hoje.month, hoje.day, 9));
  final m = _montaLemb(base, n, hoje);
  if (m.erro != null) return (ok: false, msg: m.erro!);
  d.lembretes.add(m.l!);
  return (ok: true, msg: 'lembrete criado (ref ${refDe(id)}), ${vr.v!.nomeCurto}: ${_descLemb(m.l!)}');
}

Resultado _lembEdit(DadosPonte d, Map<String, dynamic> c, DateTime hoje) {
  final r = _achar<Lembrete>(d.lembretes, (x) => x.id, c['alvo'], 'lembrete');
  if (r.erro != null) return (ok: false, msg: r.erro!);
  final n = _novo(c);
  if (n == null) return (ok: false, msg: 'edição sem campos novos');
  final m = _montaLemb(r.item!, n, hoje);
  if (m.erro != null) return (ok: false, msg: m.erro!);
  d.lembretes[d.lembretes.indexWhere((x) => x.id == m.l!.id)] = m.l!;
  return (ok: true, msg: 'lembrete ${refDe(m.l!.id)} mudado: ${_descLemb(m.l!)}');
}

Resultado _lembDel(DadosPonte d, Map<String, dynamic> c) {
  final r = _achar<Lembrete>(d.lembretes, (x) => x.id, c['alvo'], 'lembrete');
  if (r.erro != null) return (ok: false, msg: r.erro!);
  d.lembretes.removeWhere((x) => x.id == r.item!.id);
  return (ok: true, msg: 'lembrete ${refDe(r.item!.id)} apagado: ${_descLemb(r.item!)}');
}
