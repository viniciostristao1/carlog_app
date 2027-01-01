# CLAUDE.md — CarLog

Carregado automaticamente em toda sessão do Claude Code neste repo. Curto de propósito: as regras vivem em `AGENTS.md`
(não duplique aqui).

1. **Ler o `AGENTS.md` inteiro (§0 a §8) antes de agir** — único arquivo de entrada (regras, fluxo com a DeepSeek §1, release §4, estado §7).
2. **Ao abrir a sessão:** `git pull`, `git status -sb` (há commit local não publicado? ver §7) e o topo do `APRENDIZADOS.md`.
3. **Use as skills do projeto** (`.claude/skills/`): `publicar-carlog`, `trocar-icone` e `ponte-carlog` (pedidos do dono pelo chat, abastecimento, calibragem, revisões, programar e lembretes: `ponte/LEIA-ME.md`).
4. **DeepSeek só em branch `deepseek/*`**; quem audita faz o bump, mescla e corta a release. Ninguém commita direto no `main` sem passar por isso.
5. **Verificação = `PROTOCOLO_VPS.md`:** `analyze lib/` + `test -j 1`, um por vez; APK/AAB **só pelo CI**.
6. **Versão em 3 lugares** (`pubspec`, texto em `config_screen.dart`, `README`) — o teste `versao_label_test` trava; fechar o ciclo com o link do APK.
7. Repo **PÚBLICO**: nenhum segredo (`*.jks`, `key.properties`, `google-services.json`); não mexer em keystore, Firebase nem `applicationId`; **Play Store é do usuário**.
