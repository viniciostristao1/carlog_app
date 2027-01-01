# AGENTS.md — CarLog (guia único para qualquer IA: Claude, DeepSeek etc.)

> Este é o **único arquivo de entrada** do projeto. O antigo `INICIO.md` foi fundido aqui (§7 estado atual, §8 o projeto);
> a cópia velha está em [`docs/INICIO_ate_2026-12-02.md`](docs/INICIO_ate_2026-12-02.md) (histórico, desatualizada de propósito).
> O repositório é **self-contained**: tudo que você precisa está aqui, sem depender de memória externa.

## 0. Ordem de leitura e papéis dos documentos

1. **Este `AGENTS.md` inteiro** (§0 a §8).
2. [`ARQUITETURA.md`](ARQUITETURA.md) — padrões (como adicionar store/tela/sync; multi-veículo).
3. [`APRENDIZADOS.md`](APRENDIZADOS.md) — notas técnicas por versão; **gotchas de build — ler antes de mexer em Gradle/dependências**.
4. [`PROTOCOLO_VPS.md`](PROTOCOLO_VPS.md) — como rodar `analyze`/testes sem derrubar a VPS.
5. O código da feature que vai tocar (`app/lib/features/<feature>/`).

| Documento | Papel |
|---|---|
| `AGENTS.md` | regras, fluxo, estado atual (§7) e mapa do projeto (§8) |
| `CLAUDE.md` | lembrete curto carregado pelo Claude Code; aponta para cá |
| `README.md` | vitrine (o que o app é + link do APK) |
| `ARQUITETURA.md` | padrões de código (stores, telas, sync, notificações, FIPE, OCR, testes) |
| `APRENDIZADOS.md` | notas técnicas por versão (topo = mais recente) |
| `ATUALIZACOES.md` | changelog em linguagem do usuário (topo = mais recente) |
| `IDEIAS.md` | planos e futuro (inclui monetização) |
| `FIREBASE.md` | como a nuvem foi ligada, modelo de dados, regras do Firestore |
| `OCR.md` | motor "Ler foto" + log de casos |
| `LANCAMENTO.md` | pacote da Play Store (ficha, Data Safety, roteiro do Console) |
| `docs/` | arquivo histórico (`INICIO` antigo) |

### Skills do projeto (`.claude/skills/`, com link em `/root/.claude/skills/`)

| Skill | Por que existe | Quando usar | Como operar | Fonte da verdade |
|---|---|---|---|---|
| `publicar-carlog` | o ciclo tem muitos passos em ordem fixa (auditar branch da DeepSeek, versão, push, CI, `release.sh`, docs, link) e o texto "vX" de Configurações já ficou 4 versões atrasado | ao terminar/mesclar uma mudança aprovada ("publica", "manda o APK", "solta a versão") | seguir os passos da skill, um comando pesado por vez | `AGENTS.md` §1, §3–§5, `scripts/release.sh`, `.github/workflows/build-apk.yml` |
| `trocar-icone` | o ícone/logo foi trocado 5 vezes (v0.26, 0.34, 0.37, 0.43, 0.46); cada vez exige script, `flutter_launcher_icons` e o `store/icon_512` | quando o usuário mandar uma arte nova de ícone ou logo | `tools/gerar_icone.py` → `dart run flutter_launcher_icons` → `store/icon_512.png` | `tools/gerar_icone.py`, `APRENDIZADOS.md` (v0.43.0 e v0.46.0) |
| `ponte-carlog` | o dono pede no chat para lançar/corrigir/apagar abastecimento, calibragem, revisão, troca programada e lembrete; comando é real, vale só quando ele puxa a Home, e a foto pode estar velha | pedido sobre abastecimento, calibragem, revisão/reparo, troca programada ou lembrete, ou "quanto gastei", "quando troquei o óleo" | `consulta.py` → `carlog.py` → dono puxa → `resultados` | `ponte/LEIA-ME.md`, §6 |

## 1. Regras de ouro (NÃO violar)

- **Projeto isolado.** Só `/root/carlog_app/`. NUNCA tocar em `/root/trading*`, `/root/calistenia_app`, `/root/lista_app`, `/root/adm-projetos`,
  `/root/orcamento-web`, `/root/xadrez_mate` nem em outro app.
- **Fluxo com a DeepSeek (em uso: PRs #23 e #25).** O `main` compila e vira release, então mudança não auditada não entra direto nele:
  - **DeepSeek:** branch `deepseek/<assunto>`, implementa, roda a verificação (§3) e abre PR (ou deixa a branch pronta). **Nunca** commita no `main`,
    **nunca** roda `release.sh`, **nunca** mexe em versão/tag.
  - **Auditor (Claude/usuário):** confere o diff, roda `analyze`/`test`, checa os gotchas (§2), faz o *version bump* (§4), mescla, acompanha o CI e corta a release.
- **Nunca commitar segredos:** `*.jks`, `key.properties`, `google-services.json` (no `.gitignore`). O repositório é **PÚBLICO**. O `firebase_options.dart` **é** versionado
  (os valores não são segredo; NÃO troque projeto/chaves). Senha da keystore: só no secret `KEYSTORE_PASSWORD` (não existe cópia em documento).
- **Não** mexer na keystore de upload, no projeto Firebase (`carlog-b4ef3`) nem no `applicationId` (`com.vinyapps.carlog`) — quebra assinatura, login e atualizações.
- **Não compilar APK/AAB localmente** (VPS fraca) — build só na nuvem. Verifique só com `analyze` + `test` (`PROTOCOLO_VPS.md`).
- **Push em `app/**` dispara o CI** (compila o APK e atualiza o release rolante `ci-latest`). Mudança de `app/**` sem versão nova não vai para o GitHub "de passagem".
- **Uma IA não publica na Play Store** (upload do AAB é do usuário no Console). No máximo gera o AAB (`build-aab.yml`) e avisa.
- **Não** apagar/editar arquivos que você não criou sem necessidade. As imagens soltas na raiz (`file_0000…png`, `1786658805549.png`, captura do Pinterest) são arte-fonte
  citada em `APRENDIZADOS.md`/`ATUALIZACOES.md`: não mover nem apagar sem o usuário.

## 2. Convenções de código e gotchas de build (conferidos)

- **Português (pt-BR)** em todo texto de UI (idiomas pt/en/es em `lib/l10n/strings.dart`, `AppStrings`).
- **Cores só via `AppColors`** (`theme/app_colors.dart`, getters sobre a paleta ativa: Colheita ou Mata) — nunca `Color(0x…)` solto nem `const` em widget que usa `AppColors`. **Um destaque só** (`accent`): assunto não tem cor própria. Texto pequeno colorido = `accentTexto`.
  Botões, chips, campos, folhas e abas vêm de `theme/app_theme.dart`; cartão, segmentos, pílula e folha, de `widgets/pecas.dart`. Títulos em Fraunces (`titulo(n)`), resto em Inter.
- **Apagar = agir na hora + `avisarComDesfazer`** (`util/messenger.dart`), sem pergunta antes (só "Limpar tudo" e excluir carro perguntam).
- **Formatação via `util/format.dart`** (`moeda`, `km`, `litros`, `kmL`, `dataCurta`, `dataLonga`, `parseNumero` — aceita vírgula ou ponto). **IDs via `novoId()`** (`util/ids.dart`).
- **Estado = Riverpod**; persistência local = `shared_preferences` (fonte da verdade). Arquitetura por feature: `features/<x>/`, modelos em `models/`, lógica pura em `util/` **com teste**.
- **Todo modelo tem `toJson`/`fromJson`.** Store novo persistido exige o checklist de `ARQUITETURA.md` (chave em `store_keys`, provider, sync) — senão a nuvem não cobre.
- **Multi-veículo (até 3):** telas leem via providers filtrados por `veiculoId` (ver `ARQUITETURA.md`) — não leia a lista crua de um store.
- **Gotchas de build (NÃO reintroduzir):**
  - ⛔ Minify/R8 e `shrinkResources` **desligados** no release (`app/android/app/build.gradle.kts`): R8 com ML Kit + Firebase estourava a RAM do runner (exit 143).
  - ⛔ **Não** re-adicionar `flutter_timezone` (conflito de JVM target); o fuso é fixo `America/Sao_Paulo`.
  - ⛔ Heap do Gradle em `-Xmx4G` (`app/android/gradle.properties`); 8G estourava o runner.
  - ✅ ML Kit exige as regras `-dontwarn` em `app/android/app/proguard-rules.pro` e `kotlin.jvm.target.validation.mode=warning`.
  - ✅ `build-apk.yml` (push) compila **só o APK**; o AAB sai por `build-aab.yml` (manual). Plugin nativo novo: `analyze` não pega erro de Gradle/R8/memória — valide no CI.

## 3. Verificação local (comandos exatos)

Antes: `free -h` (veja [`PROTOCOLO_VPS.md`](PROTOCOLO_VPS.md)). **Um comando por vez**, em `app/`:

```bash
cd /root/carlog_app/app
/root/flutter/bin/flutter analyze lib/     # esperado: "No issues found!"
/root/flutter/bin/flutter test -j 1        # esperado: "All tests passed!" (total no §7)
```

Guarda de documentação: `app/test/versao_label_test.dart` falha se o texto "· vX.Y.Z" de Configurações (`config_screen.dart`) ou o "Versão atual" do `README.md`
não forem a versão do `pubspec.yaml`. **O CI não roda `analyze` nem testes** — quem garante isso é a VPS, antes do push.

## 4. Versão e release (passo do auditor, depois do merge no `main`)

1. `app/pubspec.yaml` → `version: X.Y.Z+N` (`+N` = versionCode, **sempre maior**; mudança visível = MINOR). Atualizar **junto**: o texto "· vX.Y.Z" em
   `app/lib/features/config/config_screen.dart` e o "Versão atual" do `README.md` (o teste `versao_label_test.dart` trava os dois).
2. `git push origin main` → CI compila o APK e publica no release rolante `ci-latest`. Acompanhar: `gh run watch <id> --exit-status`.
3. CI verde → `scripts/release.sh vX.Y.Z "<nota de 1 linha>"` (publica o APK de nome fixo `carlog.apk`).
4. Docs: 1 linha no topo de `ATUALIZACOES.md` (se visível ao usuário) · nota no topo de `APRENDIZADOS.md` · §7 deste arquivo.
5. **Sempre enviar ao usuário o link direto do APK** (repo público, abre sem login):
   `https://github.com/viniciostristao1/carlog_app/releases/latest/download/carlog.apk` (página: `…/releases/latest`).

Mudança **só de documentação/skills** (raiz, `docs/`, `.claude/`) = commit + push, **sem** versão: o CI só dispara em `app/**` e no próprio workflow.

## 5. Definition of Done

- [ ] `flutter analyze lib/` limpo e `flutter test -j 1` verde (ou "não rodei" dito ao usuário).
- [ ] Texto pt-BR; cores via `AppColors`; formatação via `format.dart`; store novo com o checklist da `ARQUITETURA.md`.
- [ ] Nenhum gotcha do §2 reintroduzido; nenhum segredo no diff; nada fora de `/root/carlog_app/`.
- [ ] 1 linha em `ATUALIZACOES.md` (se visível) + nota em `APRENDIZADOS.md`.
- [ ] DeepSeek: branch `deepseek/<assunto>`, sem commit no `main`, sem mexer em versão/release.
- [ ] Release feita **e** link enviado (se houve versão); versão igual no `pubspec`, em Configurações e no `README`.
- [ ] **Atualizar o §7 deste arquivo** (versão, nº de testes, commits locais, pendências).
- [ ] `git status` limpo, nada de `flutter`/`dart` rodando.

## 6. Canal externo

- **Abastecimento pedido no chat vai para dois apps** (dono, 2026-12-23): CarLog (tudo) + Nestwallet (valor, Carro → Gasolina); ver a skill `ponte-carlog`.
- **Ponte com o chat (v0.53.0, 2026-12-21; ampliada na v0.55.0):** o dono pede no chat do Claude e a IA lança, corrige e apaga **abastecimentos, calibragens, serviços do histórico, trocas programadas e lembretes** pelo app instalado: caixa na VPS (`/opt/carlog-ponte`), o app só busca quando o dono **puxa a Home para baixo**. Manual: [`ponte/LEIA-ME.md`](ponte/LEIA-ME.md); skill `ponte-carlog`. Repo público: endereço e chave **não** estão no repo (código de conexão só no celular e em `/opt/carlog-ponte/.env`). Mudou o formato dos comandos → `ponte.dart` (ou `ponte_manutencao.dart`) + teste + `carlog.py` + manual juntos.
- **DeepSeek:** só por branch/PR (§1). Ela não vê a memória do Claude: tudo que precisa está neste repositório.
- **Firebase** (projeto `carlog-b4ef3`): login Google + Firestore, `kFirebaseConfigured = true` (`app/lib/firebase_config.dart`). Regras em `firestore.rules`; **o deploy das regras é
  manual** (colar no console — `FIREBASE.md`). Não troque projeto/chaves. Cada store local vira um campo JSON em `users/{uid}` (lista em `store_keys.dart`).
- **Play Store:** manual, só o usuário (`LANCAMENTO.md`; AAB por `gh workflow run build-aab.yml`; cada upload exige `versionCode` maior). Política/termos: repo `carlog-privacidade`.
- **FIPE:** API pública gratuita (parallelum), sem chave.

## 7. Estado atual (conferido em 2027-01-01)

- **Versão:** `0.55.0+67` no `pubspec.yaml` (2027-01-01): Programar e Histórico com ícones; revisões, programação e lembretes pelo chat. Repositório PÚBLICO.
- **Verificação:** `flutter analyze lib/` → "No issues found!"; `flutter test -j 1` → **122 testes, todos verdes** (2027-01-01). Da v0.55.0: `revisoes_icones_test.dart` e mais casos em `ponte_test.dart`. Da v0.54.0: `telas_test.dart` (comportamento), `custo_test.dart` (custo, contraste das cores), `previa_test.dart` (todas as telas, nas duas cores e em 340×640 com letra 1,3), `apoio.dart` (dados inventados + fontes).
- **Não conferido no aparelho (v0.55.0):** as telas novas de Revisões e o primeiro comando `serv`/`prog`/`lemb` de verdade (o dono estava na v0.53.1 em 31/12/2026). **Pendente de decisão dele:** se o valor de revisão pedido no chat também entra no Nestwallet.
- **Não conferido no aparelho (v0.54.0):** conforto do teclado de números, toque no km/L, leitura do verde Mata no sol.
- **Corrigido na v0.51.1:** Configurações mostrava "v0.47.0" fixo desde a v0.48; agora mostra a versão real e o teste `versao_label_test.dart` trava pubspec × tela × README. Nenhum commit local pendente.
- **Últimas versões:** v0.55.0 Revisões com ícones e ponte ampliada; v0.54.0 layout novo; v0.53.x ponte com o chat; v0.52.0 modo de topo "Atenção" (só o que pede ação, com chips de carro); v0.51.1 versão certa em Configurações; v0.51.0 "Média por mês" no Consumo; v0.50.0 trecho fora da média; v0.49.0 abastecimento ignorado no cálculo; v0.48.0 home em cartões. Detalhe em `ATUALIZACOES.md`.
- **CI:** `build-apk.yml` (push em `main` com `app/**`) só compila e publica em `ci-latest`; `build-aab.yml` é manual. Nenhum roda `analyze`/`test`.
- **Play Store:** pacote pronto em `LANCAMENTO.md`; o `INICIO` antigo dizia que o AAB em `ci-latest` era da v0.38.0 e que `feature_graphic.png` ainda tinha arte antiga —
  **não conferi** o estado atual no Console nem o AAB hoje. Falta só o usuário (criar app, subir AAB, teste fechado).
- **Branches remotas** `deepseek/*` (várias já mescladas) ficam como estão.
- **Não conferi:** AAB atual em `ci-latest`; `FIREBASE.md` "Estado atual" (descrevia o flag como `false`, mas o código tem `true` — corrigido neste commit).

## 8. O projeto (referência)

**Diário do carro do usuário** — app Flutter (Android, marca VinyApps), pacote `com.vinyapps.carlog`, nome de exibição "CarLog", `minSdk 23` (exigência do Firebase Auth),
Flutter 3.44.7 / Dart 3.12.2 em `/root/flutter`. **Local primeiro** (funciona offline); nuvem opcional e automática quando logado no Google.

**O que existe:** tela inicial com os modos **Grade** e **Atenção** (botão no topo; `features/home/`: `home_screen`, `dados_home`, `modo_grade`, `modo_atencao`), carro no topo (toque no nome troca/edita), barra de baixo Abastecer + Outro; duas cores, **Colheita** e **Mata**;
**Abastecer** com teclado próprio (`features/abastecimento/`), **Combustível** (`features/combustivel/`: gráfico de consumo/gasto/preço + abastecimentos por mês; km/L por trecho tanque-cheio→tanque-cheio, trecho fora da média, média avulsa), **Custo do carro** (`features/custo/`, cálculo em `util/custo.dart`: combustível + revisões e reparos por mês/ano/tudo e por km), **Revisões** (Programar + Histórico com grade de ícones, filtro por parte do carro e busca,
previsão por ritmo, OCR "Fotografar a nota"), **Minha FIPE** (cascata marca/modelo/ano, "Atualizar FIPE"), **Calibragem**, **Lembretes** (notificações, fuso fixo), **multi-veículo até 3**,
**backup** exportar/importar (mescla por id, local vence, nunca apaga), idiomas pt/en/es.

**Princípios:** rápido (poucos toques) · local primeiro · sem dado inventado (média e consumo saem do que o usuário lança) · tudo editável e excluível.

**Mapa de `app/lib/`:** `models/` (veiculo, abastecimento, revisao, programacao, lembrete, calibragem, media_manual…), `services/` (`repositories.dart`, `store_keys.dart`, `sync_service.dart`,
`auth_service.dart`, `notifications.dart`, `alertas.dart`, `ocr_service.dart` + `ocr/`), `util/` (`consumo.dart`, `format.dart`, `ids.dart`, `messenger.dart`), `theme/`, `l10n/`, `widgets/`,
`features/` (`home`, `veiculo`, `abastecimento`, `media`, `revisoes`, `fipe`, `calibragem`, `lembretes`, `config`), `firebase_config.dart`, `firebase_options.dart`. Padrões em `ARQUITETURA.md`.

**Testes** (`app/test/`): consumo, revisão, backup (merge), OCR (casos/data/filtro/km), FIPE, formatação, itens sugeridos, custo, telas (comportamento e prévia), ponte, `versao_label_test` (guarda de versão).

**Ferramentas:** `tools/gerar_icone.py` (Pillow, `tools_venv/`, roda da raiz do repo) · `scripts/release.sh` · `store/` (ícone 512, gráfico de recurso, screenshots).

**Monetização decidida (2026-09-17):** lança grátis (1 veículo); Premium = desbloqueio único (~R$ 19,90) libera múltiplos veículos + gráficos/backup avançados — entra em v1.1; plano em `IDEIAS.md`.

Links: página `https://github.com/viniciostristao1/carlog_app/releases/latest` · APK direto no §4.
