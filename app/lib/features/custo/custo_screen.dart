import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../l10n/strings.dart';
import '../../services/prefs.dart';
import '../../services/repositories.dart';
import '../../theme/app_colors.dart';
import '../../util/custo.dart';
import '../../util/format.dart';
import '../../widgets/grafico_meses.dart';
import '../../widgets/pecas.dart';
import '../combustivel/combustivel_screen.dart';
import '../revisoes/revisoes_screen.dart';

/// Quanto o carro custa: combustível + revisões e reparos, por mês, por ano ou
/// desde o começo, e por km rodado.
class CustoScreen extends ConsumerStatefulWidget {
  const CustoScreen({super.key});

  @override
  ConsumerState<CustoScreen> createState() => _CustoScreenState();
}

enum _Aba { mes, ano, tudo }

class _CustoScreenState extends ConsumerState<CustoScreen> {
  _Aba _aba = _Aba.mes;
  int _volta = 0; // quantos meses/anos para trás (0 = o atual)

  @override
  Widget build(BuildContext context) {
    final t = ref.watch(stringsProvider);
    final ab = ref.watch(abastecimentosDoVeiculoProvider);
    final rev = ref.watch(revisoesDoVeiculoProvider);
    final hoje = DateTime.now();
    final primeiro = primeiroLancamento(ab, rev) ?? hoje;

    DateTime inicioDe(int volta) => _aba == _Aba.mes ? DateTime(hoje.year, hoje.month - volta) : DateTime(hoje.year - volta);
    CustoPeriodo custo(int volta) {
      final i = inicioDe(volta);
      return _aba == _Aba.mes ? custoDoMes(i.year, i.month, ab, rev) : custoDoAno(i.year, ab, rev);
    }

    final maxVolta = _aba == _Aba.mes ? (hoje.year - primeiro.year) * 12 + hoje.month - primeiro.month : hoje.year - primeiro.year;
    final c = _aba == _Aba.tudo ? custoEntre(DateTime(1900), DateTime(9999), ab, rev) : custo(_volta);
    final inicio = inicioDe(_volta);
    final nome = switch (_aba) {
      _Aba.mes => mesAno(inicio),
      _Aba.ano => '${inicio.year}',
      _Aba.tudo => t.desde(mesAno(primeiro).toLowerCase()),
    };

    // 6 períodos que incluem o escolhido (o mais recente à direita)
    const n = 6;
    final direita = _volta < n ? 0 : _volta - n + 1;
    final voltas = [for (var i = n - 1; i >= 0; i--) direita + i];
    final valores = [for (final v in voltas) v > maxVolta ? null : custo(v).total];

    return Scaffold(
      appBar: AppBar(title: Text(t.custoCarro)),
      body: ListView(padding: const EdgeInsets.fromLTRB(20, 10, 20, 28), children: [
        Segmentos(
          opcoes: [t.porMesAba, t.porAnoAba, t.desdeInicio],
          atual: _aba.index,
          onMudar: (i) => setState(() {
            _aba = _Aba.values[i];
            _volta = 0;
          }),
        ),
        const SizedBox(height: 14),
        Cartao(
          padding: const EdgeInsets.fromLTRB(18, 12, 12, 16),
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Row(children: [
              Expanded(child: Text(nome, style: TextStyle(color: AppColors.dim, fontSize: 15.5))),
              if (_aba != _Aba.tudo) ...[
                _seta(Icons.chevron_left, t.anterior, _volta < maxVolta ? () => setState(() => _volta++) : null),
                _seta(Icons.chevron_right, t.seguinte, _volta > 0 ? () => setState(() => _volta--) : null),
              ] else
                const SizedBox(height: 44),
            ]),
            FittedBox(
              fit: BoxFit.scaleDown,
              alignment: Alignment.centerLeft,
              child: Text(moeda(c.total), style: TextStyle(color: AppColors.text, fontSize: 38, height: 1.15, fontWeight: FontWeight.w600, fontFeatures: const [FontFeature.tabularFigures()])),
            ),
            const SizedBox(height: 4),
            Text(
                c.total <= 0
                    ? t.custoVazio
                    : c.porKm != null
                        ? t.porKm(moeda(c.porKm!))
                        : t.semKmPeriodo,
                style: TextStyle(color: c.porKm != null ? AppColors.accentTexto : AppColors.dim, fontSize: 15.5, fontWeight: FontWeight.w600)),
            if (c.km > 0) Text(t.kmRodados(km(c.km)), style: TextStyle(color: AppColors.dim, fontSize: 14)),
            if (_aba != _Aba.tudo && maxVolta > 0) ...[
              const SizedBox(height: 14),
              GraficoMeses(
                barras: true,
                rotulos: [for (final v in voltas) _aba == _Aba.mes ? mesCurto(inicioDe(v)) : '${inicioDe(v).year}'],
                valores: valores,
                texto: n0,
                atual: voltas.indexOf(_volta),
                onEscolher: (i) {
                  if (voltas[i] <= maxVolta) setState(() => _volta = voltas[i]);
                },
              ),
            ],
          ]),
        ),
        const SizedBox(height: 12),
        _parte(t, Icons.local_gas_station, t.combustivelTitulo, c.combustivel, c.total, () => const CombustivelScreen(aba: AbaCombustivel.gasto)),
        const SizedBox(height: 10),
        _parte(t, Icons.build_circle_outlined, t.revisoesReparos, c.servicos, c.total, () => const RevisoesScreen()),
      ]),
    );
  }

  Widget _seta(IconData i, String dica, VoidCallback? f) => IconButton(
        tooltip: dica,
        icon: Icon(i, size: 26, color: f == null ? AppColors.lineStrong : AppColors.text),
        onPressed: f,
      );

  Widget _parte(AppStrings t, IconData i, String nome, double valor, double total, Widget Function() tela) {
    final f = total > 0 ? valor / total : 0.0;
    return Cartao(
      padding: const EdgeInsets.fromLTRB(16, 15, 12, 16),
      onTap: () => Navigator.of(context).push(MaterialPageRoute(builder: (_) => tela())),
      child: Column(children: [
        Row(children: [
          Icon(i, size: 23, color: AppColors.accent),
          const SizedBox(width: 12),
          Expanded(
            child: FittedBox(
              fit: BoxFit.scaleDown,
              alignment: Alignment.centerLeft,
              child: Text(nome, style: TextStyle(color: AppColors.text, fontSize: 15.5, fontWeight: FontWeight.w500)),
            ),
          ),
          const SizedBox(width: 8),
          Text(moeda(valor), style: TextStyle(color: AppColors.text, fontSize: 16.5, fontWeight: FontWeight.w600)),
          Icon(Icons.chevron_right, color: AppColors.dim),
        ]),
        const SizedBox(height: 11),
        Row(children: [
          Expanded(
            child: ClipRRect(
              borderRadius: BorderRadius.circular(5),
              child: LinearProgressIndicator(value: f, minHeight: 8, color: AppColors.accent, backgroundColor: AppColors.surface2),
            ),
          ),
          SizedBox(width: 50, child: Text('${(f * 100).round()}%', textAlign: TextAlign.end, style: TextStyle(color: AppColors.dim, fontSize: 14))),
          const SizedBox(width: 6),
        ]),
      ]),
    );
  }
}
