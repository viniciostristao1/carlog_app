import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../l10n/strings.dart';
import '../theme/app_colors.dart';

/// Preferências de aparência (tema e tamanho de fonte), guardadas no aparelho.
/// São locais (não sincronizam): cada aparelho tem a sua.

// ─────────────────────────────── Tema ───────────────────────────────

/// v2 (dez/2026): os temas antigos saíram, então todos começam em Colheita; dali em diante vale a escolha feita em Configurações.
const _kTema = 'tema_v2';

/// Tema escolhido. Padrão = Colheita.
final temaProvider =
    AsyncNotifierProvider<TemaNotifier, TemaApp>(TemaNotifier.new);

class TemaNotifier extends AsyncNotifier<TemaApp> {
  @override
  Future<TemaApp> build() async {
    final prefs = await SharedPreferences.getInstance();
    final s = prefs.getString(_kTema);
    return TemaApp.values.firstWhere(
      (t) => t.name == s,
      orElse: () => TemaApp.colheita,
    );
  }

  Future<void> definir(TemaApp t) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_kTema, t.name);
    state = AsyncData(t);
  }
}

// ─────────────────────────── Modo do topo (home) ───────────────────────────

/// Os dois modos da tela inicial (botão Grade | Atenção no topo): **grade** = um
/// cartão por assunto; **atencao** = só o que pede ação. Preferência local (não
/// sincroniza), salva pelo `name`; modo antigo que não existe mais vira Grade.
enum ModoTopo { grade, atencao }

const _kModoTopo = 'modoTopo_v1';

final modoTopoProvider =
    AsyncNotifierProvider<ModoTopoNotifier, ModoTopo>(ModoTopoNotifier.new);

class ModoTopoNotifier extends AsyncNotifier<ModoTopo> {
  @override
  Future<ModoTopo> build() async {
    final prefs = await SharedPreferences.getInstance();
    final s = prefs.getString(_kModoTopo);
    return ModoTopo.values.firstWhere(
      (m) => m.name == s,
      orElse: () => ModoTopo.grade,
    );
  }

  Future<void> definir(ModoTopo m) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_kModoTopo, m.name);
    state = AsyncData(m);
  }
}

// ─────────────────────── Aviso de calibragem adiado ───────────────────────

const _kCalibAdiada = 'calib_adiada_v1';

/// "Lembrar em 7 dias" no aviso de calibragem: id do carro → até quando o aviso
/// fica quieto. Local do aparelho.
final calibAdiadaProvider =
    AsyncNotifierProvider<CalibAdiadaNotifier, Map<String, DateTime>>(
        CalibAdiadaNotifier.new);

class CalibAdiadaNotifier extends AsyncNotifier<Map<String, DateTime>> {
  @override
  Future<Map<String, DateTime>> build() async {
    final prefs = await SharedPreferences.getInstance();
    final m = <String, DateTime>{};
    for (final e in prefs.getStringList(_kCalibAdiada) ?? const <String>[]) {
      final i = e.lastIndexOf('|');
      final d = i < 0 ? null : DateTime.tryParse(e.substring(i + 1));
      if (d != null) m[e.substring(0, i)] = d;
    }
    return m;
  }

  /// [ate] nulo = volta a avisar.
  Future<void> definir(String veiculoId, DateTime? ate) async {
    final m = {...(state.value ?? const <String, DateTime>{})};
    ate == null ? m.remove(veiculoId) : m[veiculoId] = ate;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setStringList(_kCalibAdiada,
        [for (final e in m.entries) '${e.key}|${e.value.toIso8601String()}']);
    state = AsyncData(m);
  }
}

// ─────────────────────────── Tamanho de fonte ───────────────────────────

/// Fatores de escala de fonte oferecidos (vale para o app inteiro). Normal = 1.0
/// (o tamanho de hoje); uma opção menor e duas maiores.
enum TamanhoFonte { menor, normal, maior, maximo }

extension TamanhoFonteX on TamanhoFonte {
  double get fator => switch (this) {
        TamanhoFonte.menor => 0.9,
        TamanhoFonte.normal => 1.0,
        TamanhoFonte.maior => 1.15,
        TamanhoFonte.maximo => 1.3,
      };
}

const _kFonte = 'fontScale_v1';

/// Escala de fonte escolhida. Padrão = Normal (1.0), o tamanho atual.
final fonteProvider =
    AsyncNotifierProvider<FonteNotifier, TamanhoFonte>(FonteNotifier.new);

class FonteNotifier extends AsyncNotifier<TamanhoFonte> {
  @override
  Future<TamanhoFonte> build() async {
    final prefs = await SharedPreferences.getInstance();
    final s = prefs.getString(_kFonte);
    return TamanhoFonte.values.firstWhere(
      (t) => t.name == s,
      orElse: () => TamanhoFonte.normal,
    );
  }

  Future<void> definir(TamanhoFonte t) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_kFonte, t.name);
    state = AsyncData(t);
  }
}

// ─────────────────────────────── Idioma ───────────────────────────────

const _kIdioma = 'idioma_v1';

/// Idioma do app (pt/en/es). Na 1ª vez segue o idioma do aparelho: pt → pt;
/// es → es; qualquer outro → inglês.
final idiomaProvider =
    AsyncNotifierProvider<IdiomaNotifier, Idioma>(IdiomaNotifier.new);

class IdiomaNotifier extends AsyncNotifier<Idioma> {
  @override
  Future<Idioma> build() async {
    final prefs = await SharedPreferences.getInstance();
    final s = prefs.getString(_kIdioma);
    if (s != null) {
      return Idioma.values.firstWhere((i) => i.name == s,
          orElse: () => Idioma.pt);
    }
    final loc =
        WidgetsBinding.instance.platformDispatcher.locale.languageCode;
    return switch (loc) {
      'pt' => Idioma.pt,
      'es' => Idioma.es,
      _ => Idioma.en,
    };
  }

  Future<void> definir(Idioma i) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_kIdioma, i.name);
    state = AsyncData(i);
  }
}

/// Textos do app no idioma atual. Assista este provider e use `t.xxx`.
final stringsProvider = Provider<AppStrings>(
    (ref) => AppStrings(ref.watch(idiomaProvider).value ?? Idioma.pt));

