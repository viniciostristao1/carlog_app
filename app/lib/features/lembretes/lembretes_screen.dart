import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../models/lembrete.dart';
import '../../services/alertas.dart';
import '../../services/prefs.dart';
import '../../services/repositories.dart';
import '../../theme/app_colors.dart';
import '../../util/format.dart';
import '../../util/ids.dart';
import '../../util/messenger.dart';
import '../../widgets/estado_vazio.dart';
import '../../widgets/pecas.dart';

/// Folha de criar/editar um lembrete (também usada pela tela inicial).
Future<void> abrirLembrete(BuildContext context, {Lembrete? original}) =>
    abrirFolha(context, _LembreteFormSheet(original: original));

class LembretesScreen extends ConsumerWidget {
  const LembretesScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final t = ref.watch(stringsProvider);
    final lista = [...(ref.watch(lembretesDoVeiculoProvider))]
      ..sort((a, b) {
        if (a.pago != b.pago) return a.pago ? 1 : -1;
        return a.vencimento.compareTo(b.vencimento);
      });

    return Scaffold(
      appBar: AppBar(title: Text(t.lembretes)),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => abrirLembrete(context),
        icon: const Icon(Icons.add),
        label: Text(t.novo),
      ),
      body: lista.isEmpty
          ? EstadoVazio(
              icone: Icons.event_available_outlined,
              titulo: t.semLembretes,
              subtitulo: t.semLembretesSub,
            )
          : ListView(
              padding: const EdgeInsets.fromLTRB(16, 12, 16, 96),
              children: lista
                  .map((l) => _CartaoLembrete(
                        l: l,
                        onEditar: () => abrirLembrete(context, original: l),
                        onPago: () => _marcarPago(ref, l),
                        onExcluir: () => _apagar(ref, l),
                      ))
                  .toList(),
            ),
    );
  }

  Future<void> _marcarPago(WidgetRef ref, Lembrete l) async {
    final n = ref.read(lembretesProvider.notifier);
    final t = ref.read(stringsProvider);
    if (l.pago) return n.salvar(l.copyWith(pago: false));
    await n.salvar(lembreteResolvido(l));
    avisarComDesfazer(t.marcadoFeito, t.desfazer, () => n.salvar(l));
  }

  Future<void> _apagar(WidgetRef ref, Lembrete l) async {
    final n = ref.read(lembretesProvider.notifier);
    final t = ref.read(stringsProvider);
    await n.remover(l.id);
    avisarComDesfazer(t.apagado, t.desfazer, () => n.salvar(l));
  }
}

class _CartaoLembrete extends ConsumerWidget {
  final Lembrete l;
  final VoidCallback onEditar;
  final VoidCallback onPago;
  final VoidCallback onExcluir;
  const _CartaoLembrete({
    required this.l,
    required this.onEditar,
    required this.onPago,
    required this.onExcluir,
  });

  Color _corPrazo(int dias) {
    if (dias < 0) return AppColors.danger;
    if (dias <= 15) return AppColors.warn;
    return AppColors.dim;
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final t = ref.watch(stringsProvider);
    final dias = DateTime(l.vencimento.year, l.vencimento.month, l.vencimento.day)
        .difference(DateTime.now())
        .inDays;
    final cor = l.pago ? AppColors.dim2 : _corPrazo(dias);

    return Dismissible(
      key: ValueKey(l.id),
      direction: DismissDirection.endToStart,
      background: Container(
        alignment: Alignment.centerRight,
        padding: const EdgeInsets.only(right: 20),
        margin: const EdgeInsets.only(bottom: 10),
        decoration: BoxDecoration(
          color: AppColors.danger.withValues(alpha: 0.18),
          borderRadius: BorderRadius.circular(16),
        ),
        child: Icon(Icons.delete_outline, color: AppColors.danger),
      ),
      onDismissed: (_) => onExcluir(),
      child: Container(
        margin: const EdgeInsets.only(bottom: 10),
        child: Material(
          color: AppColors.surface,
          borderRadius: BorderRadius.circular(16),
          child: InkWell(
            onTap: onEditar,
            borderRadius: BorderRadius.circular(16),
            child: Padding(
              padding: const EdgeInsets.all(14),
              child: Row(
                children: [
                  Container(
                    width: 42,
                    height: 42,
                    decoration: BoxDecoration(
                      color: !l.pago && dias < 0 ? AppColors.fundoDanger : AppColors.surface2,
                      borderRadius: BorderRadius.circular(13),
                    ),
                    child: Icon(
                        l.pago ? Icons.event_available : (dias < 0 ? Icons.event_busy : Icons.event),
                        size: 22,
                        color: !l.pago && dias < 0 ? AppColors.danger : AppColors.text),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          t.nomeLembrete(l),
                          style: TextStyle(
                            color: l.pago ? AppColors.dim : AppColors.text,
                            fontSize: 16,
                            fontWeight: FontWeight.w600,
                            decoration: l.pago ? TextDecoration.lineThrough : null,
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          l.pago ? t.pago : '${t.desdeAte(l.vencimento)}, ${dataCurta(l.vencimento)}',
                          style: TextStyle(color: cor, fontSize: 13.5),
                        ),
                        if (l.valor != null || l.titulo.trim().isNotEmpty)
                          Text(
                            [if (l.titulo.trim().isNotEmpty) t.rotuloTipoLembrete(l.tipo), if (l.valor != null) moeda(l.valor!)].join(', '),
                            style: TextStyle(color: AppColors.dim, fontSize: 13.5),
                          ),
                      ],
                    ),
                  ),
                  IconButton(
                    tooltip: l.recorrencia == Recorrencia.nenhuma
                        ? t.marcarPago
                        : t.pagoProximoPeriodo,
                    icon: Icon(
                      l.pago
                          ? Icons.check_circle
                          : Icons.check_circle_outline,
                      color: l.pago ? AppColors.ok : AppColors.dim,
                    ),
                    onPressed: onPago,
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _LembreteFormSheet extends ConsumerStatefulWidget {
  final Lembrete? original;
  const _LembreteFormSheet({this.original});

  @override
  ConsumerState<_LembreteFormSheet> createState() => _LembreteFormSheetState();
}

class _LembreteFormSheetState extends ConsumerState<_LembreteFormSheet> {
  late final TextEditingController _titulo;
  late final TextEditingController _valor;
  late TipoLembrete _tipo;
  late Recorrencia _recorrencia;
  late DateTime _vencimento;
  late TimeOfDay _hora;

  @override
  void initState() {
    super.initState();
    final o = widget.original;
    _titulo = TextEditingController(text: o?.titulo ?? '');
    _valor = TextEditingController(text: o?.valor != null ? n2(o!.valor!) : '');
    _tipo = o?.tipo ?? TipoLembrete.ipva;
    _recorrencia = o?.recorrencia ?? Recorrencia.nenhuma;
    if (o != null) {
      _vencimento = o.vencimento;
      final ef = comHoraEfetiva(o.vencimento); // hora antiga 00:00 → 09:00
      _hora = TimeOfDay(hour: ef.hour, minute: ef.minute);
    } else {
      final d = DateTime.now().add(const Duration(days: 30));
      _vencimento = DateTime(d.year, d.month, d.day, 9);
      _hora = const TimeOfDay(hour: 9, minute: 0);
    }
  }

  @override
  void dispose() {
    _titulo.dispose();
    _valor.dispose();
    super.dispose();
  }

  Future<void> _escolherData() async {
    final d = await showDatePicker(
      context: context,
      initialDate: _vencimento,
      firstDate: DateTime(2000),
      lastDate: DateTime(2100),
    );
    if (d != null) setState(() => _vencimento = d);
  }

  Future<void> _escolherHora() async {
    final h = await showTimePicker(context: context, initialTime: _hora);
    if (h != null) setState(() => _hora = h);
  }

  Future<void> _salvar() async {
    final venc = DateTime(_vencimento.year, _vencimento.month,
        _vencimento.day, _hora.hour, _hora.minute);
    final l = Lembrete(
      id: widget.original?.id ?? novoId(),
      veiculoId:
          widget.original?.veiculoId ?? ref.read(veiculoSelecionadoProvider)?.id,
      tipo: _tipo,
      titulo: _titulo.text.trim(),
      vencimento: venc,
      valor: parseNumero(_valor.text),
      recorrencia: _recorrencia,
      pago: widget.original?.pago ?? false,
      observacao: widget.original?.observacao ?? '',
      programacaoId: widget.original?.programacaoId,
    );
    await ref.read(lembretesProvider.notifier).salvar(l);
    if (mounted) Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    final t = ref.watch(stringsProvider);
    return Padding(
      padding: EdgeInsets.fromLTRB(
          20, 18, 20, MediaQuery.of(context).viewInsets.bottom + 20),
      child: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(widget.original == null ? t.novoLembrete : t.lembrete,
                style: TextStyle(
                    color: AppColors.text,
                    fontSize: 18,
                    fontWeight: FontWeight.w600)),
            const SizedBox(height: 16),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: TipoLembrete.values.map((tipo) {
                final sel = tipo == _tipo;
                return ChoiceChip(
                  label: Text(t.rotuloTipoLembrete(tipo)),
                  selected: sel,
                  onSelected: (_) => setState(() => _tipo = tipo),
                  showCheckmark: false,
                  selectedColor: AppColors.ink,
                  backgroundColor: AppColors.surface2,
                  side: BorderSide.none,
                  shape: const StadiumBorder(),
                  labelStyle: TextStyle(color: sel ? AppColors.onInk : AppColors.text, fontWeight: FontWeight.w600),
                );
              }).toList(),
            ),
            const SizedBox(height: 14),
            TextField(
              controller: _titulo,
              textCapitalization: TextCapitalization.sentences,
              decoration: InputDecoration(
                  labelText: t.tituloOpc,
                  hintText: t.tituloLembreteHint),
            ),
            const SizedBox(height: 12),
            InkWell(
              onTap: _escolherData,
              borderRadius: BorderRadius.circular(14),
              child: Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
                decoration: BoxDecoration(
                  color: AppColors.surface2,
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(color: AppColors.line),
                ),
                child: Row(children: [
                  Icon(Icons.event, color: AppColors.dim, size: 20),
                  const SizedBox(width: 12),
                  Text(t.venceEm(dataLonga(_vencimento)),
                      style: TextStyle(
                          color: AppColors.text, fontWeight: FontWeight.w600)),
                ]),
              ),
            ),
            const SizedBox(height: 10),
            InkWell(
              onTap: _escolherHora,
              borderRadius: BorderRadius.circular(14),
              child: Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
                decoration: BoxDecoration(
                  color: AppColors.surface2,
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(color: AppColors.line),
                ),
                child: Row(children: [
                  Icon(Icons.schedule, color: AppColors.dim, size: 20),
                  const SizedBox(width: 12),
                  Text(
                      t.horarioEm(
                          horaCurta(DateTime(2000, 1, 1, _hora.hour, _hora.minute))),
                      style: TextStyle(
                          color: AppColors.text, fontWeight: FontWeight.w600)),
                ]),
              ),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: _valor,
              keyboardType:
                  const TextInputType.numberWithOptions(decimal: true),
              decoration:
                  InputDecoration(labelText: t.valorRsOpc),
            ),
            const SizedBox(height: 14),
            Text(t.repeticao,
                style: TextStyle(
                    color: AppColors.dim,
                    fontSize: 13,
                    fontWeight: FontWeight.w600)),
            const SizedBox(height: 8),
            Wrap(
              spacing: 8,
              children: Recorrencia.values.map((rec) {
                final sel = rec == _recorrencia;
                return ChoiceChip(
                  label: Text(t.rotuloRecorrencia(rec)),
                  selected: sel,
                  onSelected: (_) => setState(() => _recorrencia = rec),
                  showCheckmark: false,
                  selectedColor: AppColors.ink,
                  backgroundColor: AppColors.surface2,
                  side: BorderSide.none,
                  shape: const StadiumBorder(),
                  labelStyle: TextStyle(color: sel ? AppColors.onInk : AppColors.text, fontWeight: FontWeight.w600),
                );
              }).toList(),
            ),
            const SizedBox(height: 20),
            SizedBox(width: double.infinity, child: FilledButton(onPressed: _salvar, child: Text(t.salvar))),
          ],
        ),
      ),
    );
  }
}
