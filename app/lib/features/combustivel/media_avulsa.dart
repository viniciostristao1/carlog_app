import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../models/media_manual.dart';
import '../../services/prefs.dart';
import '../../services/repositories.dart';
import '../../theme/app_colors.dart';
import '../../util/format.dart';
import '../../util/ids.dart';

/// Médias avulsas (cidade × rodovia): medidas à mão, fora dos abastecimentos.
class ResumoMedias extends ConsumerWidget {
  final List<MediaManual> medias;
  const ResumoMedias({super.key, required this.medias});

  double? _mediaDe(TipoTrecho tipo) {
    final ms = medias.where((m) => m.tipo == tipo && m.litros > 0);
    if (ms.isEmpty) return null;
    final km = ms.fold<double>(0, (s, m) => s + m.km);
    final l = ms.fold<double>(0, (s, m) => s + m.litros);
    return l > 0 ? km / l : null;
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final t = ref.watch(stringsProvider);
    if (medias.isEmpty) {
      return Card(
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Text(
            t.usarCalcularMedia,
            style: TextStyle(color: AppColors.dim, fontSize: 13.5),
          ),
        ),
      );
    }
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Row(
          children: [
            for (final tipo in TipoTrecho.values) ...[
              Expanded(
                child: Column(
                  children: [
                    Text(
                      _mediaDe(tipo) != null ? kmL(_mediaDe(tipo)!) : '—',
                      style: TextStyle(
                        color: AppColors.accent,
                        fontSize: 15,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      t.rotuloTipoTrecho(tipo),
                      style: TextStyle(color: AppColors.dim2, fontSize: 11.5),
                    ),
                  ],
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

class CartaoMedia extends ConsumerWidget {
  final MediaManual m;
  final VoidCallback onExcluir;
  const CartaoMedia({super.key, required this.m, required this.onExcluir});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final t = ref.watch(stringsProvider);
    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(14),
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
            decoration: BoxDecoration(
              color: AppColors.accent.withValues(alpha: 0.15),
              borderRadius: BorderRadius.circular(7),
            ),
            child: Text(
              t.rotuloTipoTrecho(m.tipo),
              style: TextStyle(
                color: AppColors.accent,
                fontSize: 11.5,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              '${n0(m.km)} km · ${n1(m.litros)} L · ${dataCurta(m.data)}',
              style: TextStyle(color: AppColors.dim, fontSize: 12.5),
            ),
          ),
          Text(
            kmL(m.kmPorLitro),
            style: TextStyle(
              color: AppColors.text,
              fontSize: 14,
              fontWeight: FontWeight.w600,
            ),
          ),
          IconButton(
            icon: Icon(Icons.close, size: 18, color: AppColors.dim2),
            onPressed: onExcluir,
          ),
        ],
      ),
    );
  }
}

/// Bottom sheet: calcula e salva uma média avulsa.
class CalculadoraSheet extends ConsumerStatefulWidget {
  const CalculadoraSheet({super.key});

  @override
  ConsumerState<CalculadoraSheet> createState() => _CalculadoraSheetState();
}

class _CalculadoraSheetState extends ConsumerState<CalculadoraSheet> {
  final _km = TextEditingController();
  final _litros = TextEditingController();
  TipoTrecho _tipo = TipoTrecho.misto;

  @override
  void initState() {
    super.initState();
    for (final c in [_km, _litros]) {
      c.addListener(() => setState(() {}));
    }
  }

  @override
  void dispose() {
    _km.dispose();
    _litros.dispose();
    super.dispose();
  }

  double? get _resultado {
    final k = parseNumero(_km.text);
    final l = parseNumero(_litros.text);
    if (k == null || l == null || l <= 0) return null;
    return k / l;
  }

  Future<void> _salvar() async {
    final k = parseNumero(_km.text);
    final l = parseNumero(_litros.text);
    if (k == null || l == null || l <= 0) return;
    await ref
        .read(mediasProvider.notifier)
        .salvar(
          MediaManual(
            id: novoId(),
            veiculoId: ref.read(veiculoSelecionadoProvider)?.id,
            data: DateTime.now(),
            km: k,
            litros: l,
            tipo: _tipo,
          ),
        );
    if (mounted) Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    final t = ref.watch(stringsProvider);
    final r = _resultado;
    return Padding(
      padding: EdgeInsets.fromLTRB(
        20,
        18,
        20,
        MediaQuery.of(context).viewInsets.bottom + 20,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            t.calcularMedia,
            style: TextStyle(
              color: AppColors.text,
              fontSize: 18,
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: 16),
          Row(
            children: [
              Expanded(
                child: TextField(
                  controller: _km,
                  keyboardType: const TextInputType.numberWithOptions(
                    decimal: true,
                  ),
                  decoration: InputDecoration(labelText: t.kmPercorridos),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: TextField(
                  controller: _litros,
                  keyboardType: const TextInputType.numberWithOptions(
                    decimal: true,
                  ),
                  decoration: InputDecoration(labelText: t.litrosGastos),
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          Wrap(
            spacing: 8,
            children: TipoTrecho.values.map((tipo) {
              final sel = tipo == _tipo;
              return ChoiceChip(
                label: Text(t.rotuloTipoTrecho(tipo)),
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
          const SizedBox(height: 18),
          Center(
            child: Text(
              r != null ? kmL(r) : '—',
              style: TextStyle(
                color: AppColors.accent,
                fontSize: 34,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
          const SizedBox(height: 18),
          FilledButton(
            onPressed: r != null ? _salvar : null,
            child: Text(t.salvarMedicao),
          ),
        ],
      ),
    );
  }
}
