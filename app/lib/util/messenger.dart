import 'package:flutter/material.dart';

/// Chave global do ScaffoldMessenger — permite mostrar SnackBar de qualquer lugar
/// (inclusive de serviços, sem BuildContext).
final scaffoldMessengerKey = GlobalKey<ScaffoldMessengerState>();

void avisar(String msg) {
  scaffoldMessengerKey.currentState
    ?..clearSnackBars()
    ..showSnackBar(SnackBar(content: Text(msg)));
}

/// Aviso com o botão Desfazer (6 s). Chame DEPOIS de apagar/alterar; [desfazer]
/// põe de volta. Capture os notifiers antes: a tela pode já ter fechado.
void avisarComDesfazer(String msg, String rotulo, Future<void> Function() desfazer) {
  scaffoldMessengerKey.currentState
    ?..clearSnackBars()
    ..showSnackBar(SnackBar(
      content: Text(msg),
      duration: const Duration(seconds: 6),
      persist: false, // com ação, o Flutter deixaria o aviso preso na tela
      action: SnackBarAction(label: rotulo, onPressed: desfazer),
    ));
}
