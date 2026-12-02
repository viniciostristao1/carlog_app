---
name: publicar-carlog
description: Publica uma versão nova do CarLog (/root/carlog_app) fechando o ciclo — audita a branch deepseek/* quando houver, analyze + testes, versão em 3 lugares (pubspec + texto em config_screen.dart + README), merge/push, CI verde, scripts/release.sh, docs (ATUALIZACOES + APRENDIZADOS + AGENTS §7) e entrega do link FIXO do APK. Usar ao terminar ou mesclar uma melhoria/bugfix aprovada ("publica", "manda o APK", "solta a versão", "mescla o PR da DeepSeek"). Não usar para mudança só de documentação/skills (commit + push, sem versão), nem para a Play Store (upload é do usuário), nem para compilar Android local.
---

# Publicar versão — CarLog

Fonte da verdade: `AGENTS.md` §1, §2, §3, §4, `PROTOCOLO_VPS.md`, `scripts/release.sh` e `.github/workflows/build-apk.yml`. Se divergir do AGENTS, vale o AGENTS (e conserte esta skill).

## Portão
- **DeepSeek nunca commita no `main`** nem corta release: o trabalho dela chega em `deepseek/<assunto>` (PR). Quem audita é você/o usuário. Branch da DeepSeek sem auditoria = não mesclar.
- **Commit local pendente** (ver `git log origin/main..HEAD` e `AGENTS.md` §7): o push o leva junto e o CI publica o app com ele. Confirme que ele deve entrar na versão.
- Só documentação/skills? → commit + push **sem** versão e sem `release.sh` (o CI só dispara em `app/**`).
- **Nunca** `flutter build` local; **nunca** publicar na Play Store. O **CI não roda analyze/test**: a verificação local é obrigatória.
- Gotchas de build (AGENTS §2) no diff? Minify/R8, `flutter_timezone`, heap do Gradle → **parar**.

## Passos
1. **Pré-voo:** `cd /root/carlog_app && git pull && git status -sb`. Segredo no status (`*.jks`, `key.properties`, `google-services.json`) = **parar**. Última versão: `gh release list -L 3` e `grep '^version:' app/pubspec.yaml`.
2. **Auditar a branch** (se houver): `git fetch && git diff origin/main...origin/deepseek/<assunto> --stat`; ler o diff; conferir pt-BR, `AppColors`, `format.dart`, store novo com o checklist da `ARQUITETURA.md`, nada de segredo.
3. **Verificar** (`free -h` antes; um por vez), em `app/`: `/root/flutter/bin/flutter analyze lib/` ("No issues found!") e `/root/flutter/bin/flutter test -j 1`.
4. **Versão em 3 lugares:** `app/pubspec.yaml` (`X.Y.Z+N`, `+N` sempre maior; visível = minor) · texto `· vX.Y.Z` em `app/lib/features/config/config_screen.dart` · "Versão atual" no `README.md`.
   Rodar `flutter test test/versao_label_test.dart -j 1`.
5. **Mesclar e subir:** mesclar a branch no `main` (PR no GitHub ou `git merge --no-ff`), `git push origin main` (com a linha de atribuição do Claude). `gh run list --limit 1` → `gh run watch <id> --exit-status`.
   CI vermelho → `gh run view <id> --log-failed`, corrigir, nova versão.
6. **Cortar a release** (só com CI verde): `scripts/release.sh vX.Y.Z "<nota de 1 linha>"`.
7. **Docs (depois de cortar):** 1 linha no topo de `ATUALIZACOES.md` · nota no topo de `APRENDIZADOS.md` · `AGENTS.md` §7 (versão, nº de testes, pendências). Commit + push só de docs.

## Conferência
```bash
gh release view vX.Y.Z --json tagName,assets --jq '.tagName, [.assets[].name]'
curl -sIL -o /dev/null -w '%{http_code}\n' https://github.com/viniciostristao1/carlog_app/releases/latest/download/carlog.apk   # 200
git status -sb   # sincronizado; nada de flutter/dart rodando
```

## Entrega
Mensagem ao usuário: versão, o link **FIXO** `https://github.com/viniciostristao1/carlog_app/releases/latest/download/carlog.apk` (nunca "versão X"), o **commit**, o run do Actions e 1–3 itens do que re-testar.
Enquanto o CI roda, avisar que o link atualiza em ~5 min.

## Nunca
- Subir versão sem atualizar o texto de Configurações (já ficou em "v0.47.0" por 4 versões).
- Dar push de `app/**` sem versão "de passagem"; mexer em keystore, projeto Firebase (`carlog-b4ef3`) ou `applicationId`.
- Publicar o AAB na Play Store; commitar `*.jks`, `key.properties`, `google-services.json`.
- Mesclar branch da DeepSeek sem ter lido o diff.
