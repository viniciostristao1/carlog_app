import 'package:flutter/material.dart';

/// Os dois temas do CarLog (escolha do dono, 23/12/2026): **Colheita** (claro:
/// creme, cartões brancos e um só laranja; o mesmo do Orçamentos) e **Mata**
/// (escuro: verde bem escuro com pêssego, como no Vixya). Salvo pelo `name`.
enum TemaApp { colheita, mata }

/// Uma paleta completa. Um só destaque ([accent]): as categorias não têm cor.
class Paleta {
  final Color bg, surface, surface2, line, lineStrong, text, dim, dim2;
  final Color accent, onAccent, accentTexto;
  final Color danger, ok, warn, fundoDanger, fundoWarn;
  final Color sombra;
  final Brightness brilho;
  const Paleta({
    required this.bg,
    required this.surface,
    required this.surface2,
    required this.line,
    required this.lineStrong,
    required this.text,
    required this.dim,
    required this.dim2,
    required this.accent,
    required this.onAccent,
    required this.accentTexto,
    required this.danger,
    required this.ok,
    required this.warn,
    required this.fundoDanger,
    required this.fundoWarn,
    required this.sombra,
    required this.brilho,
  });
}

/// Cores do app: getters sobre a paleta atual (por isso NÃO entram em `const`).
abstract final class AppColors {
  static Paleta _pal = _colheita;

  /// Troca a paleta atual (chamado em `buildAppTheme`, a cada (re)build do tema).
  static void aplicarTema(TemaApp t) => _pal = _palDe(t);

  static Color get bg => _pal.bg;
  static Color get surface => _pal.surface; // cartão
  static Color get surface2 => _pal.surface2; // botão calmo, campo, trilho
  static Color get line => _pal.line;
  static Color get lineStrong => _pal.lineStrong;
  static Color get text => _pal.text;
  static Color get dim => _pal.dim;
  static Color get dim2 => _pal.dim2;
  static Color get accent => _pal.accent; // ação principal, ícones e gráfico
  static Color get onAccent => _pal.onAccent;
  static Color get accentTexto => _pal.accentTexto; // destaque legível em texto pequeno
  static Brightness get brilho => _pal.brilho;

  /// Botão forte e escolha marcada (preto no claro, creme no escuro).
  static Color get ink => _pal.text;
  static Color get onInk => _pal.bg;

  static Color get danger => _pal.danger;
  static Color get ok => _pal.ok;
  static Color get warn => _pal.warn;
  static Color get fundoDanger => _pal.fundoDanger;
  static Color get fundoWarn => _pal.fundoWarn;
  static Color get sombra => _pal.sombra;

  // ---- helpers p/ preview do seletor de tema ----
  static Color accentDoTema(TemaApp t) => _palDe(t).accent;
  static Color fundoDoTema(TemaApp t) => _palDe(t).bg;
  static Color superficieDoTema(TemaApp t) => _palDe(t).surface;

  // ---- placa Mercosul (reprodução da placa física: faixa azul + fundo claro) ----
  static const placaAzul = Color(0xFF0B4CA8); // faixa superior
  static const placaBranco = Color(0xFFF7F9FC); // fundo da placa
  static const placaPreto = Color(0xFF16181C); // caracteres/borda
  static const bandeiraVerde = Color(0xFF009739); // bandeira do Brasil
  static const bandeiraAmarelo = Color(0xFFFEDD00);
  static const bandeiraAzul = Color(0xFF012169);

  static Paleta _palDe(TemaApp t) => switch (t) {
        TemaApp.colheita => _colheita,
        TemaApp.mata => _mata,
      };

  /// Colheita: tons do tema de mesmo nome do Orçamentos web (`src/index.css`).
  static const Paleta _colheita = Paleta(
    bg: Color(0xFFFFF8F1),
    surface: Color(0xFFFFFFFF),
    surface2: Color(0xFFF6ECDF),
    line: Color(0xFFEDE4D8),
    lineStrong: Color(0xFFE3D6C5),
    text: Color(0xFF1D1E1C),
    dim: Color(0xFF615F5C),
    dim2: Color(0xFF777571),
    accent: Color(0xFFFA5D00),
    onAccent: Color(0xFFFFFFFF),
    accentTexto: Color(0xFFC24A00),
    danger: Color(0xFFB3352B),
    ok: Color(0xFF287042),
    warn: Color(0xFF8A5A00),
    fundoDanger: Color(0xFFFCE4E0),
    fundoWarn: Color(0xFFFFF0D0),
    sombra: Color(0x1FC08A30),
    brilho: Brightness.light,
  );

  /// Mata: verde bem escuro, creme e pêssego (família do Vixya, `theme.dart`).
  static const Paleta _mata = Paleta(
    bg: Color(0xFF12302A),
    surface: Color(0xFF1B4238),
    surface2: Color(0xFF265247),
    line: Color(0xFF2E5C50),
    lineStrong: Color(0xFF437264),
    text: Color(0xFFF6EFE0),
    dim: Color(0xFFB3C8BF),
    dim2: Color(0xFF98B3A9),
    accent: Color(0xFFFFB48A),
    onAccent: Color(0xFF1C1A15),
    accentTexto: Color(0xFFFFB48A),
    danger: Color(0xFFFFA594),
    ok: Color(0xFF8FD9A8),
    warn: Color(0xFFFFD27A),
    fundoDanger: Color(0xFF573A33),
    fundoWarn: Color(0xFF4C4A2C),
    sombra: Color(0x00000000),
    brilho: Brightness.dark,
  );
}

/// Título em Fraunces. O resto do app usa Inter (padrão do tema).
TextStyle titulo(double tamanho) => TextStyle(
      fontFamily: 'Fraunces',
      fontWeight: FontWeight.w600,
      fontSize: tamanho,
      height: 1.12,
      letterSpacing: -.2,
      color: AppColors.text,
    );
