import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../l10n/strings.dart';
import '../../models/abastecimento.dart';
import '../../services/prefs.dart';
import '../../services/repositories.dart';
import '../../theme/app_colors.dart';
import '../../util/consumo.dart';
import '../../util/format.dart';
import '../../util/ids.dart';
import '../../util/messenger.dart';
import '../../widgets/campo_sugestoes.dart';
import '../../widgets/pecas.dart';

enum _Campo { km, litros, valor }

/// Registrar (ou corrigir) um abastecimento: três números grandes e um teclado
/// próprio, para digitar em pé no posto. O resto fica nas pílulas.
class AbastecimentoFormScreen extends ConsumerStatefulWidget {
  final Abastecimento? original;
  const AbastecimentoFormScreen({super.key, this.original});

  @override
  ConsumerState<AbastecimentoFormScreen> createState() => _AbastecimentoFormScreenState();
}

class _AbastecimentoFormScreenState extends ConsumerState<AbastecimentoFormScreen> {
  // o que foi digitado: só dígitos e, em litros/valor, uma vírgula
  String _km = '', _litros = '', _valor = '';
  bool _precoLitro = false; // _valor é o preço do litro (senão, o valor pago)
  bool _mexeuNoValor = false; // litros ou valor digitados: recalcula o preço
  _Campo _campo = _Campo.km;
  bool _primeiraTecla = true; // a primeira tecla num campo cheio troca o número
  late DateTime _data;
  late bool _cheio, _ignorado;
  final _posto = TextEditingController();
  final _obs = TextEditingController();

  Abastecimento? get _original => widget.original;

  @override
  void initState() {
    super.initState();
    final o = _original;
    _km = o?.odometro?.toStringAsFixed(0) ?? '';
    _litros = _texto(o?.litros, 3);
    _valor = o?.litros != null && o?.precoLitro != null ? _texto(o!.total, 2) : '';
    if (o?.precoLitro != null && o?.litros == null) {
      _precoLitro = true;
      _valor = _texto(o!.precoLitro, 3);
    }
    _data = o?.data ?? DateTime.now();
    _cheio = o?.tanqueCheio ?? true;
    _ignorado = o?.ignorado ?? false;
    _posto.text = o?.posto ?? '';
    _obs.text = o?.observacao ?? '';
  }

  @override
  void dispose() {
    _posto.dispose();
    _obs.dispose();
    super.dispose();
  }

  /// 36.25 → "36,25"; 36.0 → "36" (sem zeros sobrando).
  static String _texto(double? v, int casas) {
    if (v == null) return '';
    var s = v.toStringAsFixed(casas);
    s = s.replaceAll(RegExp(r'0+$'), '').replaceAll(RegExp(r'\.$'), '');
    return s.replaceAll('.', ',');
  }

  double? _num(String s) => double.tryParse(s.replaceAll(',', '.'));

  /// "48690" → "48.690"; "1234,5" → "1.234,5".
  static String _mostra(String s) {
    if (s.isEmpty) return s;
    final p = s.split(',');
    final int0 = p[0].isEmpty ? '0' : p[0].replaceAllMapped(RegExp(r'\B(?=(\d{3})+$)'), (_) => '.');
    return p.length > 1 ? '$int0,${p[1]}' : int0;
  }

  String _de(_Campo c) => switch (c) { _Campo.km => _km, _Campo.litros => _litros, _Campo.valor => _valor };

  void _poe(_Campo c, String v) => setState(() {
        switch (c) {
          case _Campo.km:
            _km = v;
          case _Campo.litros:
            _litros = v;
            _mexeuNoValor = true;
          case _Campo.valor:
            _valor = v;
            _mexeuNoValor = true;
        }
      });

  void _tecla(String k) {
    HapticFeedback.selectionClick();
    var s = _de(_campo);
    if (k == '<') {
      _primeiraTecla = false;
      if (s.isNotEmpty) _poe(_campo, s.substring(0, s.length - 1));
      return;
    }
    if (_primeiraTecla) s = '';
    _primeiraTecla = false;
    if (k == ',') {
      if (_campo == _Campo.km || s.contains(',')) return;
      return _poe(_campo, s.isEmpty ? '0,' : '$s,');
    }
    final i = s.indexOf(',');
    final casas = _campo == _Campo.valor && !_precoLitro ? 2 : 3;
    if (i >= 0 ? s.length - i > casas : s.length >= (_campo == _Campo.km ? 7 : 5)) return;
    _poe(_campo, s == '0' ? k : '$s$k');
  }

  void _foca(_Campo c) => setState(() {
        _campo = c;
        _primeiraTecla = _de(c).isNotEmpty;
      });

  /// Maior quilometragem já registrada, sem contar este abastecimento.
  double? get _ultimoKm => ultimoOdometro([
        for (final a in ref.watch(abastecimentosDoVeiculoProvider))
          if (a.id != _original?.id) a,
      ]);

  Future<void> _salvar() async {
    final t = ref.read(stringsProvider);
    final o = _original;
    final km = _num(_km);
    var litros = _num(_litros);
    final valor = _num(_valor);
    if (litros == 0) litros = null;
    double? preco;
    if (_precoLitro) {
      preco = valor;
    } else if (valor != null && litros != null) {
      preco = valor / litros;
    }
    // sem mexer em litros/valor, fica exatamente o que estava salvo
    if (o != null && !_mexeuNoValor) {
      litros = o.litros;
      preco = o.precoLitro;
    }
    if (!_precoLitro && valor != null && valor > 0 && litros == null) {
      _foca(_Campo.litros);
      return _dica(t.faltamLitros); // o valor sozinho se perderia (total = litros × preço)
    }
    if (km == null && litros == null && preco == null) return _dica(t.preenchaUmCampo);
    await ref.read(abastecimentosProvider.notifier).salvar(Abastecimento(
          id: o?.id ?? novoId(),
          veiculoId: o?.veiculoId ?? ref.read(veiculoSelecionadoProvider)?.id,
          data: _data,
          odometro: km,
          litros: litros,
          precoLitro: preco,
          tanqueCheio: _cheio,
          posto: _posto.text.trim(),
          combustivel: o?.combustivel,
          observacao: _obs.text.trim(),
          ignorado: _ignorado,
        ));
    if (mounted) Navigator.of(context).pop();
  }

  void _dica(String s) => ScaffoldMessenger.of(context)
    ..clearSnackBars()
    ..showSnackBar(SnackBar(content: Text(s)));

  Future<void> _excluir() async {
    final n = ref.read(abastecimentosProvider.notifier);
    final t = ref.read(stringsProvider);
    final o = _original!;
    await n.remover(o.id);
    if (mounted) Navigator.of(context).pop();
    avisarComDesfazer(t.apagado, t.desfazer, () => n.salvar(o));
  }

  Future<void> _escolherData() async {
    final d = await showDatePicker(
      context: context,
      initialDate: _data,
      firstDate: DateTime(2000),
      lastDate: DateTime.now().add(const Duration(days: 1)),
    );
    if (d != null) setState(() => _data = d);
  }

  /// Postos já usados, mais recentes primeiro.
  List<String> _postos() {
    final l = [...ref.read(abastecimentosDoVeiculoProvider)]..sort((a, b) => b.data.compareTo(a.data));
    return {for (final a in l) if (a.posto.trim().isNotEmpty) a.posto.trim()}.toList();
  }

  Future<void> _abrirPosto() async {
    final t = ref.read(stringsProvider);
    await abrirFolha(
      context,
      Builder(
        builder: (c) => Folha(titulo: t.posto, filhos: [
          CampoSugestoes(controller: _posto, label: t.postoOpc, hint: t.postoHint, sugestoes: _postos()),
          FilledButton(onPressed: () => Navigator.of(c).pop(), child: Text(t.pronto)),
        ]),
      ),
    );
    if (mounted) setState(() {});
  }

  Future<void> _abrirMais() async {
    final t = ref.read(stringsProvider);
    await abrirFolha(
      context,
      StatefulBuilder(builder: (c, refaz) {
        void muda(VoidCallback f) {
          setState(f);
          refaz(() {});
        }

        Widget chave(String nome, String dica, bool v, ValueChanged<bool> f) => SwitchListTile(
              contentPadding: EdgeInsets.zero,
              value: v,
              onChanged: f,
              title: Text(nome, style: TextStyle(color: AppColors.text, fontSize: 15.5, fontWeight: FontWeight.w500)),
              subtitle: Text(dica, style: TextStyle(color: AppColors.dim, fontSize: 13)),
            );
        return Folha(titulo: t.maisOpcoes, filhos: [
          chave(t.informarPreco, t.informarPrecoSub, _precoLitro, (v) => muda(() => _trocaTipoDeValor(v))),
          chave(t.ignorarNoCalculo, t.ignorarNoCalculoDica, _ignorado, (v) => muda(() => _ignorado = v)),
          const SizedBox(height: 10),
          TextField(controller: _obs, textCapitalization: TextCapitalization.sentences, decoration: InputDecoration(labelText: t.observacaoOpc)),
          const SizedBox(height: 16),
          FilledButton(onPressed: () => Navigator.of(c).pop(), child: Text(t.pronto)),
        ]);
      }),
    );
    if (mounted) setState(() {});
  }

  /// Valor pago ↔ preço do litro, convertendo o número já digitado.
  void _trocaTipoDeValor(bool preco) {
    final v = _num(_valor), l = _num(_litros);
    if (v != null && l != null && l > 0) {
      _valor = preco ? _texto(v / l, 3) : _texto(v * l, 2);
    } else {
      _valor = '';
    }
    _precoLitro = preco;
  }

  String _dataTexto(AppStrings t) {
    final h = DateTime.now();
    final dias = DateTime(h.year, h.month, h.day).difference(DateTime(_data.year, _data.month, _data.day)).inDays;
    return dias == 0 ? t.hojeCap : dias == 1 ? t.ontemCap : diaMes(_data);
  }

  @override
  Widget build(BuildContext context) {
    final t = ref.watch(stringsProvider);
    final ultimo = _ultimoKm;
    final km = _num(_km), litros = _num(_litros), valor = _num(_valor);
    final sugestao = _original == null && _km.isEmpty
        ? sugestaoOdometro(ref.watch(abastecimentosDoVeiculoProvider), ref.watch(revisoesDoVeiculoProvider))
        : null;
    final conta = valor != null && litros != null && litros > 0
        ? (_precoLitro ? t.totalDe(moeda(valor * litros)) : t.porLitro(moeda(valor / litros)))
        : null;

    return Scaffold(
      appBar: AppBar(
        title: Text(_original == null ? t.abastecer : t.abastecimento),
        actions: [
          if (_original != null)
            IconButton(tooltip: t.excluir, icon: Icon(Icons.delete_outline, color: AppColors.danger), onPressed: _excluir),
          const SizedBox(width: 8),
        ],
      ),
      body: SafeArea(
        child: Column(children: [
          Expanded(
            child: ListView(padding: const EdgeInsets.fromLTRB(20, 10, 20, 8), children: [
              _numero(
                _Campo.km,
                t.quilometragem,
                depois: 'km',
                detalhe: km == null || ultimo == null
                    ? null
                    : km < ultimo
                        ? t.kmMenor('${n0(ultimo)} km')
                        : km > ultimo
                            ? t.kmDesdeUltimo('${n0(km - ultimo)} km')
                            : null,
                alerta: km != null && ultimo != null && km < ultimo && _original == null,
                direita: sugestao == null
                    ? null
                    : Pilula(
                        texto: t.usarSugestao('${n0(sugestao)} km'),
                        onTap: () {
                          _poe(_Campo.km, '$sugestao');
                          _foca(_Campo.km);
                        }),
              ),
              const SizedBox(height: 10),
              _numero(_Campo.litros, t.litrosCampo, depois: 'L'),
              const SizedBox(height: 10),
              _numero(_Campo.valor, _precoLitro ? t.precoDoLitro : t.valorPago, antes: 'R\$', detalhe: conta),
              const SizedBox(height: 14),
              Wrap(spacing: 8, runSpacing: 8, children: [
                Pilula(texto: t.enchiTanque, marcada: _cheio, icone: _cheio ? Icons.check : null, onTap: () => setState(() => _cheio = !_cheio)),
                Pilula(texto: _dataTexto(t), icone: Icons.event, onTap: _escolherData),
                Pilula(texto: _posto.text.trim().isEmpty ? t.posto : _posto.text.trim(), icone: Icons.place_outlined, onTap: _abrirPosto),
                Pilula(texto: t.maisOpcoes, icone: Icons.tune, onTap: _abrirMais),
              ]),
            ]),
          ),
          Padding(padding: const EdgeInsets.fromLTRB(20, 6, 20, 0), child: _Teclado(onTecla: _tecla, comVirgula: _campo != _Campo.km)),
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 10, 20, 14),
            child: SizedBox(width: double.infinity, child: FilledButton(onPressed: _salvar, child: Text(t.salvar))),
          ),
        ]),
      ),
    );
  }

  Widget _numero(_Campo c, String nome, {String? antes, String? depois, String? detalhe, bool alerta = false, Widget? direita}) {
    final ativo = _campo == c;
    final v = _de(c);
    final unidade = TextStyle(color: AppColors.dim, fontSize: 16);
    return Semantics(
      button: true,
      selected: ativo,
      label: '$nome ${_mostra(v)}',
      excludeSemantics: direita == null,
      child: Cartao(
        key: ValueKey(c.name),
        marcado: ativo,
        padding: const EdgeInsets.fromLTRB(17, 10, 12, 10),
        onTap: () => _foca(c),
        child: Row(children: [
          Expanded(
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text(nome, maxLines: 1, overflow: TextOverflow.ellipsis, style: TextStyle(color: AppColors.dim, fontSize: 14)),
              Row(crossAxisAlignment: CrossAxisAlignment.center, children: [
                if (antes != null) ...[Text(antes, style: unidade), const SizedBox(width: 6)],
                Flexible(
                  child: FittedBox(
                    fit: BoxFit.scaleDown,
                    child: Text(v.isEmpty ? '0' : _mostra(v),
                        style: TextStyle(
                            color: v.isEmpty ? AppColors.lineStrong : AppColors.text,
                            fontSize: 28,
                            height: 1.25,
                            fontWeight: FontWeight.w600,
                            fontFeatures: const [FontFeature.tabularFigures()])),
                  ),
                ),
                if (ativo) Container(width: 2.5, height: 27, margin: const EdgeInsets.only(left: 2), color: AppColors.accent),
                if (depois != null) ...[const SizedBox(width: 6), Text(depois, style: unidade)],
              ]),
              if (detalhe != null) Text(detalhe, style: TextStyle(color: alerta ? AppColors.danger : AppColors.dim, fontSize: 13.5)),
            ]),
          ),
          ?direita,
        ]),
      ),
    );
  }
}

/// Teclado de números com teclas largas.
class _Teclado extends StatelessWidget {
  final ValueChanged<String> onTecla;
  final bool comVirgula;
  const _Teclado({required this.onTecla, required this.comVirgula});

  @override
  Widget build(BuildContext context) {
    // tela baixa: teclas menores para os campos continuarem à vista
    final h = MediaQuery.sizeOf(context).height < 740 ? 44.0 : 52.0;
    Widget tecla(String k) {
      final apagada = k == ',' && !comVirgula;
      return Expanded(
        child: Padding(
          padding: const EdgeInsets.all(4),
          child: Material(
            color: AppColors.surface,
            borderRadius: BorderRadius.circular(15),
            child: InkWell(
              borderRadius: BorderRadius.circular(15),
              onTap: apagada ? null : () => onTecla(k),
              child: SizedBox(
                height: h,
                child: Center(
                  child: k == '<'
                      ? Icon(Icons.backspace_outlined, size: 24, color: AppColors.text, semanticLabel: '⌫')
                      : Text(k,
                          textScaler: TextScaler.noScaling,
                          style: TextStyle(fontSize: 24, fontWeight: FontWeight.w600, color: apagada ? AppColors.lineStrong : AppColors.text)),
                ),
              ),
            ),
          ),
        ),
      );
    }

    return Column(mainAxisSize: MainAxisSize.min, children: [
      for (final l in const ['123', '456', '789', ',0<']) Row(children: [for (final k in l.split('')) tecla(k)]),
    ]);
  }
}
