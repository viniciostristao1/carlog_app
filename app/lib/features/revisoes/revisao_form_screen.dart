import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:image_picker/image_picker.dart';

import '../../l10n/strings.dart';
import '../../models/revisao.dart';
import '../../services/ocr_service.dart';
import '../../services/prefs.dart';
import '../../services/repositories.dart';
import '../../theme/app_colors.dart';
import '../../util/consumo.dart';
import '../../util/format.dart';
import '../../util/ids.dart';
import '../../util/messenger.dart';
import '../../widgets/campo_sugestoes.dart';
import '../../widgets/pecas.dart';
import 'grade_pecas.dart';
import 'itens_sugeridos.dart';

class RevisaoFormScreen extends ConsumerStatefulWidget {
  final Revisao? original;
  final List<String> itensIniciais; // vindo de um item feito na Programar
  const RevisaoFormScreen({super.key, this.original, this.itensIniciais = const []});

  @override
  ConsumerState<RevisaoFormScreen> createState() => _RevisaoFormScreenState();
}

class _RevisaoFormScreenState extends ConsumerState<RevisaoFormScreen> {
  late final TextEditingController _titulo;
  late final TextEditingController _odometro;
  late final TextEditingController _custo;
  late final TextEditingController _local;
  late final TextEditingController _texto;
  late final TextEditingController _observacao;
  late DateTime _data;
  late List<String> _itens;
  late bool _ehRevisao;
  bool _ocrLoading = false;

  @override
  void initState() {
    super.initState();
    final o = widget.original;
    _titulo = TextEditingController(text: o?.titulo ?? '');
    _odometro = TextEditingController(text: o?.odometro != null ? n0(o!.odometro!) : '');
    _custo = TextEditingController(text: o?.custo != null ? n2(o!.custo!) : '');
    _local = TextEditingController(text: o?.local ?? '');
    _texto = TextEditingController(text: o?.textoBruto ?? '');
    _observacao = TextEditingController(text: o?.observacao ?? '');
    _data = o?.data ?? DateTime.now();
    _itens = [...(o?.itens ?? widget.itensIniciais)];
    _ehRevisao = o?.ehRevisao ?? true;
    for (final c in [_odometro, _custo]) {
      c.addListener(() => setState(() {}));
    }
  }

  /// Oficinas já usadas, mais recentes primeiro (sugestão ao preencher).
  List<String> _oficinasAnteriores() {
    final lista = ref.read(revisoesDoVeiculoProvider);
    final ordenados = [...lista]..sort((a, b) => b.data.compareTo(a.data));
    final vistos = <String>[];
    for (final r in ordenados) {
      final o = r.local.trim();
      if (o.isNotEmpty && !vistos.contains(o)) vistos.add(o);
    }
    return vistos;
  }

  /// O serviço mais recente com peças, para o "Igual à última".
  Revisao? _ultima() {
    if (widget.original != null) return null;
    final l = ref.watch(revisoesDoVeiculoProvider).where((r) => r.itens.isNotEmpty).toList()..sort((a, b) => b.data.compareTo(a.data));
    return l.firstOrNull;
  }

  void _repetir(Revisao u) => setState(() {
        // sem os preços: são os da outra vez
        for (final it in u.itens) {
          final nome = separaPreco(it).$1;
          if (_indice(nome) < 0) _itens.add(nome);
        }
        if (_local.text.trim().isEmpty) _local.text = u.local;
      });

  int _indice(String nome) => _itens.indexWhere((it) => semAcento(separaPreco(it).$1) == semAcento(nome));

  /// Toque num botão da grade: põe ou tira a peça.
  void _alternar(String nome) => setState(() {
        final i = _indice(nome);
        i < 0 ? _itens.add(nome) : _itens.removeAt(i);
      });

  @override
  void dispose() {
    for (final c in [
      _titulo,
      _odometro,
      _custo,
      _local,
      _texto,
      _observacao,
    ]) {
      c.dispose();
    }
    super.dispose();
  }

  /// Toca num item já incluído para editar nome e/ou preço (também serve para
  /// pôr preço num item sugerido, que entra sem valor).
  Future<void> _editarItem(int i) async {
    final t = ref.read(stringsProvider);
    final (nome0, preco0) = separaPreco(_itens[i]);
    final nomeCtrl = TextEditingController(text: nome0);
    final precoCtrl =
        TextEditingController(text: preco0 != null ? n2(preco0) : '');
    final ok = await showDialog<bool>(
      context: context,
      builder: (_) => AlertDialog(
        backgroundColor: AppColors.surface,
        title: Text(t.editarItem),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: nomeCtrl,
              autofocus: true,
              textCapitalization: TextCapitalization.sentences,
              decoration: InputDecoration(labelText: t.nomeDaPeca),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: precoCtrl,
              keyboardType:
                  const TextInputType.numberWithOptions(decimal: true),
              decoration: InputDecoration(
                  labelText: t.preco, prefixText: 'R\$ ', hintText: '0,00'),
            ),
          ],
        ),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(context, false),
              child: Text(t.cancelar)),
          TextButton(
              onPressed: () => Navigator.pop(context, true),
              child: Text(t.salvar)),
        ],
      ),
    );
    if (ok == true) {
      final nome = nomeCtrl.text.trim();
      if (nome.isNotEmpty) {
        setState(() =>
            _itens[i] = juntaPreco(nome, parseNumero(precoCtrl.text)));
      }
    }
    nomeCtrl.dispose();
    precoCtrl.dispose();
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

  Future<void> _lerFoto() async {
    final source = await showModalBottomSheet<ImageSource>(
      context: context,
      backgroundColor: AppColors.surface,
      shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(top: Radius.circular(20))),
      builder: (_) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const SizedBox(height: 8),
            ListTile(
              leading: Icon(Icons.photo_camera_outlined,
                  color: AppColors.accent),
              title: Text(ref.read(stringsProvider).tirarFoto,
                  style: TextStyle(color: AppColors.text)),
              onTap: () => Navigator.pop(context, ImageSource.camera),
            ),
            ListTile(
              leading: Icon(Icons.photo_library_outlined,
                  color: AppColors.accent),
              title: Text(ref.read(stringsProvider).escolherGaleria,
                  style: TextStyle(color: AppColors.text)),
              onTap: () => Navigator.pop(context, ImageSource.gallery),
            ),
            const SizedBox(height: 8),
          ],
        ),
      ),
    );
    if (source == null) return;

    setState(() => _ocrLoading = true);
    OcrResultado? res;
    try {
      res = await OcrService().lerDe(source);
    } catch (_) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(
            content: Text(ref.read(stringsProvider).naoLeuImagem)));
      }
    } finally {
      if (mounted) setState(() => _ocrLoading = false);
    }
    if (res == null) return;
    if (res.itens.isEmpty) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(
            content: Text(ref.read(stringsProvider).nenhumTextoFoto)));
      }
      return;
    }

    if (!mounted) return;
    final selecionados = await showModalBottomSheet<List<ItemLido>>(
      context: context,
      isScrollControlled: true,
      // Sem isto a folha sobe até o topo e o título fica embaixo da câmera /
      // barra de status do Android (item 2). useSafeArea mantém abaixo do notch.
      useSafeArea: true,
      backgroundColor: AppColors.surface,
      shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(top: Radius.circular(20))),
      builder: (_) =>
          _OcrReviewSheet(resultado: res!, t: ref.read(stringsProvider)),
    );

    final ocr = res;
    setState(() {
      // Só a descrição da peça — o OCR não amarra preço a item (o usuário põe
      // o preço tocando na peça).
      for (final it in selecionados ?? const <ItemLido>[]) {
        _itens.add(it.descricao);
      }
      final base = _texto.text.trim();
      _texto.text =
          base.isEmpty ? ocr.textoBruto : '$base\n${ocr.textoBruto}';
      // Total do orçamento → custo (se ainda vazio).
      if (ocr.total != null && parseNumero(_custo.text) == null) {
        _custo.text = n2(ocr.total!);
      }
      // Quilometragem detectada → campo de odômetro (se ainda vazio) — item 4.
      if (ocr.km != null && _odometro.text.trim().isEmpty) {
        _odometro.text = n0(ocr.km!);
      }
      // Data do serviço lida no documento → campo de data. Só quando ainda está
      // em HOJE (lançamento novo): edição de revisão antiga preserva a data.
      final hoje = DateTime.now();
      final emHoje = _data.year == hoje.year &&
          _data.month == hoje.month &&
          _data.day == hoje.day;
      if (ocr.dataServico != null && emHoje) {
        _data = ocr.dataServico!;
      }
    });
  }

  Future<void> _excluir() async {
    final n = ref.read(revisoesProvider.notifier);
    final t = ref.read(stringsProvider);
    final r = widget.original!;
    await n.remover(r.id);
    if (mounted) Navigator.of(context).pop();
    avisarComDesfazer(t.apagado, t.desfazer, () => n.salvar(r));
  }

  Future<void> _salvar() async {
    if (_titulo.text.trim().isEmpty && _itens.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(
          content: Text(ref.read(stringsProvider).escolhaUmaPeca)));
      return;
    }
    final r = Revisao(
      id: widget.original?.id ?? novoId(),
      veiculoId:
          widget.original?.veiculoId ?? ref.read(veiculoSelecionadoProvider)?.id,
      data: _data,
      odometro: digitos(_odometro.text)?.toDouble(),
      titulo: _titulo.text.trim(),
      itens: _itens,
      custo: parseNumero(_custo.text),
      local: _local.text.trim(),
      textoBruto: _texto.text.trim(),
      observacao: _observacao.text.trim(),
      ehRevisao: _ehRevisao,
    );
    await ref.read(revisoesProvider.notifier).salvar(r);
    if (mounted) Navigator.of(context).pop();
  }

  Future<void> _abrirMais() async {
    final t = ref.read(stringsProvider);
    Widget campo(TextEditingController c, String nome, String dica, {int linhas = 1}) => Padding(
          padding: const EdgeInsets.only(bottom: 12),
          child: TextField(
            controller: c,
            minLines: 1,
            maxLines: linhas,
            textCapitalization: TextCapitalization.sentences,
            decoration: InputDecoration(labelText: nome, hintText: dica),
          ),
        );
    await abrirFolha(
      context,
      Builder(
        builder: (c) => Folha(titulo: t.maisOpcoes, filhos: [
          campo(_titulo, t.titulo, t.tituloRevisaoHint),
          campo(_observacao, t.observacoes, t.observacoesHint, linhas: 4),
          campo(_texto, t.textoOrcamento, t.coleOrcamento, linhas: 5),
          FilledButton(onPressed: () => Navigator.of(c).pop(), child: Text(t.pronto)),
        ]),
      ),
    );
    if (mounted) setState(() {});
  }

  Future<void> _abrirOficina() async {
    final t = ref.read(stringsProvider);
    await abrirFolha(
      context,
      Builder(
        builder: (c) => Folha(titulo: t.onde, filhos: [
          CampoSugestoes(controller: _local, label: t.oficinaConcessionaria, hint: t.oficinaHint, sugestoes: _oficinasAnteriores()),
          FilledButton(onPressed: () => Navigator.of(c).pop(), child: Text(t.pronto)),
        ]),
      ),
    );
    if (mounted) setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    final t = ref.watch(stringsProvider);
    final ultima = _itens.isEmpty ? _ultima() : null;
    final sugKm = widget.original == null && _odometro.text.isEmpty
        ? sugestaoOdometro(ref.watch(abastecimentosDoVeiculoProvider), ref.watch(revisoesDoVeiculoProvider))
        : null;
    final soma = _itens.fold<double>(0, (s, it) => s + (separaPreco(it).$2 ?? 0));
    final temMais = [_titulo, _observacao, _texto].any((c) => c.text.trim().isNotEmpty);

    return Scaffold(
      appBar: AppBar(
        title: Text(_ehRevisao ? t.revisao : t.reparo),
        actions: [
          if (widget.original != null)
            IconButton(tooltip: t.excluir, icon: Icon(Icons.delete_outline, color: AppColors.danger), onPressed: _excluir),
          const SizedBox(width: 8),
        ],
      ),
      bottomNavigationBar: SafeArea(
        child: Padding(
          padding: EdgeInsets.fromLTRB(20, 8, 20, 14 + MediaQuery.viewInsetsOf(context).bottom),
          child: FilledButton(onPressed: _salvar, child: Text(t.salvar)),
        ),
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(20, 8, 20, 20),
        children: [
          Segmentos(opcoes: [t.revisao, t.reparo], atual: _ehRevisao ? 0 : 1, onMudar: (i) => setState(() => _ehRevisao = i == 0)),
          const SizedBox(height: 7),
          Text(_ehRevisao ? t.contaProxima : t.soHistorico, textAlign: TextAlign.center, style: TextStyle(color: AppColors.dim, fontSize: 13)),
          const SizedBox(height: 14),
          _cartaoFoto(t),
          const SizedBox(height: 20),
          TituloParte(t.oQueFoiFeito),
          const SizedBox(height: 10),
          if (ultima != null) ...[
            Align(alignment: Alignment.centerLeft, child: Pilula(texto: t.repetirUltima, icone: Icons.history, onTap: () => _repetir(ultima))),
            const SizedBox(height: 10),
          ],
          GradePecas(marcada: (n) => _indice(n) >= 0, onTocar: _alternar),
          if (_itens.isNotEmpty) ...[const SizedBox(height: 10), _escolhidas(t)],
          const SizedBox(height: 14),
          Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Expanded(child: _numero(_odometro, 'km', Icons.speed, inteiro: true)),
            const SizedBox(width: 10),
            Expanded(child: _numero(_custo, 'R\$', Icons.payments_outlined)),
          ]),
          if (sugKm != null || (soma > 0 && _custo.text.isEmpty)) ...[
            const SizedBox(height: 8),
            Wrap(spacing: 8, runSpacing: 8, children: [
              if (sugKm != null) Pilula(texto: t.usarSugestao(km(sugKm)), icone: Icons.auto_awesome, onTap: () => _odometro.text = n0(sugKm)),
              if (soma > 0 && _custo.text.isEmpty) Pilula(texto: t.somarPecas(moeda(soma)), icone: Icons.add, onTap: () => _custo.text = n2(soma)),
            ]),
          ],
          const SizedBox(height: 20),
          TituloParte(t.quando),
          const SizedBox(height: 10),
          _pilulasData(t),
          const SizedBox(height: 20),
          TituloParte(t.onde),
          const SizedBox(height: 10),
          _pilulasOficina(t),
          const SizedBox(height: 20),
          Align(
            alignment: Alignment.centerLeft,
            child: Pilula(texto: t.maisOpcoes, icone: temMais ? Icons.check : Icons.tune, onTap: _abrirMais),
          ),
        ],
      ),
    );
  }

  /// O caminho mais curto: a foto da nota preenche quase tudo.
  Widget _cartaoFoto(AppStrings t) => Cartao(
        onTap: _ocrLoading ? null : _lerFoto,
        padding: const EdgeInsets.fromLTRB(14, 13, 12, 13),
        child: Row(children: [
          IconeArea(Icons.photo_camera_outlined, fundo: AppColors.accent, cor: AppColors.onAccent),
          const SizedBox(width: 12),
          Expanded(
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text(_ocrLoading ? t.lendo : t.fotografarNota, style: TextStyle(color: AppColors.text, fontSize: 16, fontWeight: FontWeight.w600)),
              Text(t.preencheSozinho, style: TextStyle(color: AppColors.dim, fontSize: 13.5)),
            ]),
          ),
          if (_ocrLoading)
            const SizedBox(width: 20, height: 20, child: CircularProgressIndicator(strokeWidth: 2))
          else
            Icon(Icons.chevron_right, color: AppColors.dim),
        ]),
      );

  /// Peças escolhidas: toque põe o preço, X tira.
  Widget _escolhidas(AppStrings t) => Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Wrap(spacing: 8, children: [
          for (final (i, it) in _itens.indexed)
            InputChip(
              label: Text(it),
              backgroundColor: AppColors.surface2,
              labelStyle: TextStyle(color: AppColors.text),
              deleteIconColor: AppColors.dim,
              onPressed: () => _editarItem(i),
              onDeleted: () => setState(() => _itens.removeAt(i)),
            ),
          if (_itens.length > 3)
            ActionChip(
              avatar: Icon(Icons.delete_sweep_outlined, size: 18, color: AppColors.dim),
              label: Text(t.limpar),
              onPressed: () => setState(_itens.clear),
            ),
        ]),
        Text(t.toquePecaEditar, style: TextStyle(color: AppColors.dim, fontSize: 13)),
      ]);

  Widget _numero(TextEditingController c, String unidade, IconData icone, {bool inteiro = false}) => TextField(
        key: ValueKey(unidade),
        controller: c,
        keyboardType: TextInputType.numberWithOptions(decimal: !inteiro),
        inputFormatters: inteiro ? [FormatoKm()] : null,
        style: TextStyle(color: AppColors.text, fontSize: 20, fontWeight: FontWeight.w600),
        decoration: InputDecoration(
          labelText: unidade,
          prefixIcon: Icon(icone, color: AppColors.accent),
          contentPadding: const EdgeInsets.fromLTRB(4, 16, 12, 16),
        ),
      );

  Widget _pilulasData(AppStrings t) {
    final h = DateTime.now();
    final dias = DateTime(h.year, h.month, h.day).difference(DateTime(_data.year, _data.month, _data.day)).inDays;
    final outra = dias != 0 && dias != 1;
    return Wrap(spacing: 8, runSpacing: 8, children: [
      Pilula(texto: t.hojeCap, marcada: dias == 0, onTap: () => setState(() => _data = h)),
      Pilula(texto: t.ontemCap, marcada: dias == 1, onTap: () => setState(() => _data = DateTime(h.year, h.month, h.day - 1))),
      Pilula(texto: outra ? diaMes(_data) : t.outraData, icone: Icons.event, marcada: outra, onTap: _escolherData),
    ]);
  }

  Widget _pilulasOficina(AppStrings t) {
    final atual = _local.text.trim();
    final nomes = <String>[..._oficinasAnteriores().take(3)];
    if (atual.isNotEmpty && !nomes.contains(atual)) nomes.insert(0, atual);
    return Wrap(spacing: 8, runSpacing: 8, children: [
      for (final n in nomes)
        Pilula(texto: n, icone: Icons.place_outlined, marcada: n == atual, onTap: () => setState(() => _local.text = n == atual ? '' : n)),
      Pilula(texto: t.outraOficina, icone: Icons.add, onTap: _abrirOficina),
    ]);
  }
}

/// Revisão do OCR: mostra as linhas lidas (com valor detectado) para o usuário
/// escolher o que importar como itens. O texto completo é salvo à parte (buscável).
class _OcrReviewSheet extends StatefulWidget {
  final OcrResultado resultado;
  final AppStrings t;
  const _OcrReviewSheet({required this.resultado, required this.t});

  @override
  State<_OcrReviewSheet> createState() => _OcrReviewSheetState();
}

class _OcrReviewSheetState extends State<_OcrReviewSheet> {
  late final List<bool> _sel;
  final _busca = TextEditingController();

  @override
  void initState() {
    super.initState();
    // Por padrão, marca linhas "de item" (curtas o bastante); pula linhas muito
    // longas (provável cabeçalho/observação).
    _sel = widget.resultado.itens
        .map((it) => it.descricao.length <= 48)
        .toList();
    _busca.addListener(() => setState(() {}));
  }

  @override
  void dispose() {
    _busca.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final t = widget.t;
    final itens = widget.resultado.itens;
    final marcados = _sel.where((s) => s).length;

    // Índices dos itens que combinam com a busca (lupa) — a seleção continua
    // guardada pelo índice original, então filtrar não perde o que foi marcado.
    final termo = semAcento(_busca.text.trim());
    final visiveis = <int>[
      for (var i = 0; i < itens.length; i++)
        if (termo.isEmpty || semAcento(itens[i].descricao).contains(termo)) i,
    ];

    return Padding(
      padding: EdgeInsets.fromLTRB(
          16, 16, 16, MediaQuery.of(context).viewInsets.bottom + 16),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              IconButton(
                padding: EdgeInsets.zero,
                constraints: const BoxConstraints(),
                visualDensity: VisualDensity.compact,
                tooltip: t.voltar,
                icon: Icon(Icons.arrow_back, color: AppColors.text),
                onPressed: () => Navigator.pop(context),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Text(t.oQueImportar,
                    style: TextStyle(
                        color: AppColors.text,
                        fontSize: 18,
                        fontWeight: FontWeight.w600)),
              ),
            ],
          ),
          const SizedBox(height: 4),
          Text(
            t.oQueImportarSub,
            style: TextStyle(color: AppColors.dim, fontSize: 12.5),
          ),
          const SizedBox(height: 10),
          TextField(
            controller: _busca,
            decoration: InputDecoration(
              isDense: true,
              hintText: t.buscarItemOrcamento,
              prefixIcon: Icon(Icons.search, color: AppColors.dim),
              suffixIcon: _busca.text.isNotEmpty
                  ? IconButton(
                      icon: Icon(Icons.close, color: AppColors.dim),
                      onPressed: () => _busca.clear(),
                    )
                  : null,
            ),
          ),
          const SizedBox(height: 8),
          Flexible(
            child: visiveis.isEmpty
                ? Padding(
                    padding: const EdgeInsets.symmetric(vertical: 24),
                    child: Text(t.nenhumItemEncontrado,
                        style: TextStyle(color: AppColors.dim)),
                  )
                : ListView.builder(
                    shrinkWrap: true,
                    itemCount: visiveis.length,
                    itemBuilder: (_, k) {
                      final i = visiveis[k];
                      final it = itens[i];
                      return CheckboxListTile(
                        value: _sel[i],
                        onChanged: (v) => setState(() => _sel[i] = v ?? false),
                        dense: true,
                        contentPadding: EdgeInsets.zero,
                        activeColor: AppColors.accent,
                        controlAffinity: ListTileControlAffinity.leading,
                        title: Text(it.descricao,
                            style: TextStyle(
                                color: AppColors.text, fontSize: 14)),
                        secondary: it.valor != null
                            ? Text('R\$ ${n2(it.valor!)}',
                                style: TextStyle(
                                    color: AppColors.dim,
                                    fontWeight: FontWeight.w600))
                            : null,
                      );
                    },
                  ),
          ),
          const SizedBox(height: 8),
          Row(
            children: [
              TextButton(
                // Marca/desmarca apenas os itens visíveis (respeita a busca).
                onPressed: visiveis.isEmpty
                    ? null
                    : () => setState(() {
                          final marcar = visiveis.any((i) => !_sel[i]);
                          for (final i in visiveis) {
                            _sel[i] = marcar;
                          }
                        }),
                child: Text(
                    visiveis.any((i) => !_sel[i]) ? t.marcarTodos : t.desmarcarTodos),
              ),
              const Spacer(),
              FilledButton(
                onPressed: () {
                  final out = <ItemLido>[];
                  for (var i = 0; i < itens.length; i++) {
                    if (_sel[i]) out.add(itens[i]);
                  }
                  Navigator.pop(context, out);
                },
                child: Text(t.importarN(marcados)),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
