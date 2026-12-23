import 'package:flutter/material.dart';

import 'app_colors.dart';

/// Tema do CarLog (ponto único de verdade visual), na paleta do [tema] escolhido.
/// Botões, chips, campos e folhas saem daqui: não estilizar um a um nas telas.
ThemeData buildAppTheme(TemaApp tema) {
  // Define a paleta atual ANTES de ler os tokens (fundo/superfície/texto).
  AppColors.aplicarTema(tema);
  final scheme = ColorScheme(
    brightness: AppColors.brilho,
    primary: AppColors.accent,
    onPrimary: AppColors.onAccent,
    secondary: AppColors.accent,
    onSecondary: AppColors.onAccent,
    surface: AppColors.surface,
    onSurface: AppColors.text,
    error: AppColors.danger,
    onError: Colors.white,
  );

  const forte = TextStyle(fontFamily: 'Inter', fontSize: 15, fontWeight: FontWeight.w600);
  Color marcado(Set<WidgetState> s, Color sim, Color nao) =>
      s.contains(WidgetState.selected) ? sim : nao;

  return ThemeData(
    useMaterial3: true,
    brightness: AppColors.brilho,
    colorScheme: scheme,
    scaffoldBackgroundColor: AppColors.bg,
    canvasColor: AppColors.bg,
    fontFamily: 'Inter',
    splashFactory: InkRipple.splashFactory,
    iconTheme: IconThemeData(color: AppColors.text),
    appBarTheme: AppBarTheme(
      backgroundColor: AppColors.bg,
      foregroundColor: AppColors.text,
      surfaceTintColor: Colors.transparent,
      elevation: 0,
      scrolledUnderElevation: 0,
      centerTitle: false,
      titleSpacing: 8,
      titleTextStyle: titulo(24),
    ),
    // "Voltar" num círculo calmo, igual em todas as telas.
    actionIconTheme: ActionIconThemeData(
      backButtonIconBuilder: (_) => Container(
        width: 40,
        height: 40,
        decoration: BoxDecoration(color: AppColors.surface2, shape: BoxShape.circle),
        child: Icon(Icons.arrow_back, size: 21, color: AppColors.text),
      ),
    ),
    cardTheme: CardThemeData(
      color: AppColors.surface,
      elevation: 0,
      margin: EdgeInsets.zero,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
    ),
    dividerTheme: DividerThemeData(color: AppColors.line, thickness: 1),
    bottomSheetTheme: BottomSheetThemeData(
      backgroundColor: AppColors.bg,
      surfaceTintColor: Colors.transparent,
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(28))),
    ),
    dialogTheme: DialogThemeData(
      backgroundColor: AppColors.surface,
      surfaceTintColor: Colors.transparent,
      titleTextStyle: titulo(21),
      contentTextStyle: TextStyle(fontFamily: 'Inter', fontSize: 15, height: 1.4, color: AppColors.text),
    ),
    popupMenuTheme: PopupMenuThemeData(
      color: AppColors.surface,
      surfaceTintColor: Colors.transparent,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16), side: BorderSide(color: AppColors.line)),
    ),
    inputDecorationTheme: InputDecorationTheme(
      filled: true,
      fillColor: AppColors.brilho == Brightness.light ? AppColors.surface : AppColors.surface2,
      hintStyle: TextStyle(color: AppColors.dim2),
      labelStyle: TextStyle(color: AppColors.dim),
      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(16),
        borderSide: BorderSide.none,
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(16),
        borderSide: BorderSide(color: AppColors.line),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(16),
        borderSide: BorderSide(color: AppColors.accent, width: 2),
      ),
    ),
    filledButtonTheme: FilledButtonThemeData(
      style: FilledButton.styleFrom(
        backgroundColor: AppColors.accent,
        foregroundColor: AppColors.onAccent,
        textStyle: forte.copyWith(fontSize: 16.5),
        minimumSize: const Size(0, 52),
        padding: const EdgeInsets.symmetric(horizontal: 20),
        shape: const StadiumBorder(),
      ),
    ),
    outlinedButtonTheme: OutlinedButtonThemeData(
      style: OutlinedButton.styleFrom(
        backgroundColor: AppColors.surface2,
        foregroundColor: AppColors.text,
        side: BorderSide.none,
        textStyle: forte.copyWith(fontSize: 14.5),
        minimumSize: const Size(0, 44),
        padding: const EdgeInsets.symmetric(horizontal: 16),
        shape: const StadiumBorder(),
      ),
    ),
    textButtonTheme: TextButtonThemeData(
      style: TextButton.styleFrom(foregroundColor: AppColors.accentTexto, textStyle: forte.copyWith(fontSize: 14.5)),
    ),
    floatingActionButtonTheme: FloatingActionButtonThemeData(
      backgroundColor: AppColors.accent,
      foregroundColor: AppColors.onAccent,
      elevation: 2,
      extendedTextStyle: forte,
      shape: const StadiumBorder(),
    ),
    chipTheme: ChipThemeData(
      backgroundColor: AppColors.surface2,
      side: BorderSide.none,
      shape: const StadiumBorder(),
      labelStyle: TextStyle(fontFamily: 'Inter', fontSize: 14, fontWeight: FontWeight.w500, color: AppColors.text),
      iconTheme: IconThemeData(color: AppColors.text, size: 18),
    ),
    tabBarTheme: TabBarThemeData(
      dividerColor: AppColors.line,
      labelStyle: forte,
      unselectedLabelStyle: forte.copyWith(fontWeight: FontWeight.w500),
    ),
    switchTheme: SwitchThemeData(
      thumbColor: WidgetStateProperty.resolveWith((s) => marcado(s, Colors.white, AppColors.surface)),
      trackColor: WidgetStateProperty.resolveWith((s) => marcado(s, AppColors.accent, AppColors.lineStrong)),
      trackOutlineColor: const WidgetStatePropertyAll(Colors.transparent),
    ),
    snackBarTheme: SnackBarThemeData(
      backgroundColor: AppColors.ink,
      contentTextStyle: TextStyle(fontFamily: 'Inter', fontSize: 14.5, color: AppColors.onInk),
      actionTextColor: AppColors.brilho == Brightness.light ? const Color(0xFFFF9A5C) : const Color(0xFFB34400),
      behavior: SnackBarBehavior.floating,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
    ),
    listTileTheme: ListTileThemeData(iconColor: AppColors.dim),
  );
}
