// Guarda de versão: o texto "· vX.Y.Z" da tela de Configurações e o "Versão atual" do README
// têm que ser a versão do pubspec (AGENTS.md §4). Já aconteceu de a tela ficar em "v0.47.0"
// por quatro versões seguidas (v0.48 a v0.51).
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

/// '0.51.0' de "version: 0.51.0+61" no texto do pubspec.
String versaoDoPubspec(String yaml) {
  final m = RegExp(r'^version:\s*(\d+\.\d+\.\d+)\+\d+\s*$', multiLine: true).firstMatch(yaml);
  if (m == null) throw FormatException('pubspec sem "version: X.Y.Z+N"');
  return m.group(1)!;
}

/// '0.51.0' de "... · v0.51.0'" no fonte de config_screen.dart.
String versaoDaTelaConfig(String dart) {
  final m = RegExp(r'· v(\d+\.\d+\.\d+)').firstMatch(dart);
  if (m == null) throw FormatException('config_screen sem "· vX.Y.Z"');
  return m.group(1)!;
}

/// '0.51.0' de "**Versão atual:** `v0.51.0` — ..." no texto do README.
String versaoDoReadme(String md) {
  final m = RegExp(r'\*\*Versão atual:\*\*\s*`v(\d+\.\d+\.\d+)').firstMatch(md);
  if (m == null) throw FormatException('README sem "**Versão atual:** `vX.Y.Z`"');
  return m.group(1)!;
}

void main() {
  final pub = versaoDoPubspec(File('pubspec.yaml').readAsStringSync());

  test('texto de Configurações = versão do pubspec', () {
    final tela = versaoDaTelaConfig(File('lib/features/config/config_screen.dart').readAsStringSync());
    expect(tela, pub, reason: 'Configurações mostra v$tela mas o pubspec está em $pub — atualize config_screen.dart (AGENTS.md §4)');
  });

  test('README (Versão atual) = versão do pubspec', () {
    final doc = versaoDoReadme(File('../README.md').readAsStringSync());
    expect(doc, pub, reason: 'README diz v$doc mas o pubspec está em $pub — atualize o README (AGENTS.md §4)');
  });

  test('o guarda reprova textos fora do formato e versões diferentes', () {
    expect(() => versaoDoPubspec('name: x\nversion: 1.0\n'), throwsFormatException);
    expect(() => versaoDaTelaConfig("Text('CarLog')"), throwsFormatException);
    expect(() => versaoDoReadme('Versão atual: 0.51.0'), throwsFormatException);
    expect(versaoDoPubspec('version: 0.52.0+62\n'), '0.52.0');
    expect(versaoDaTelaConfig("Text('\${t.appTagline} · v0.47.0',"), '0.47.0');
    expect(versaoDoReadme('**Versão atual:** `v0.51.0` — nota'), '0.51.0');
    expect(versaoDaTelaConfig("· v0.47.0") == versaoDoPubspec('version: 0.51.0+61\n'), isFalse);
  });
}
