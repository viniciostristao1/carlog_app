> 🗄️ **Arquivo histórico (2026-12-02).** Este era o `INICIO.md`; foi fundido no [`AGENTS.md`](../AGENTS.md) (§7 estado atual, §8 o projeto).
> O conteúdo abaixo está **desatualizado de propósito** (estado em v0.47.0; hoje o app está em v0.51.0) e não deve ser usado como referência.
> Serve só pela história das versões 0.12–0.47 (o detalhe técnico de cada uma está também em `APRENDIZADOS.md`).

# CarLog — INÍCIO (ler primeiro em toda tarefa)

App **Flutter** que é o **diário do carro do usuário**. Tela principal com **botões
redondos** (atalhos rápidos) para lançar/consultar: **abastecimento**, **consumo/média**,
**revisões**, **minha FIPE**, **calibragem de pneus** e **lembretes** (IPVA/seguro/etc.).
Design escuro "painel de carro". Meta futura: **Play Store**.

> ⚠️ Projeto isolado. Vive **só** em `/root/carlog_app/`.
> NUNCA tocar em `/root/trading/`, `/root/trading_acoes/`, `/root/trading_opcoes/`,
> `/root/calistenia_app/`, `/root/lista_app/`, `/root/adm-projetos/`.

> 📓 **Fluxo fixo (harness):** ao fim de cada bloco significativo →
> 1. `cd app && /root/flutter/bin/flutter analyze lib/` (e `flutter test` se tocou lógica) limpo;
> 2. **subir a versão** em `app/pubspec.yaml` (`X.Y.Z+N` → o `+N` é o versionCode, tem de crescer;
>    a tag do release = `vX.Y.Z`);
> 3. registrar em [`APRENDIZADOS.md`](../APRENDIZADOS.md) (técnico) e, se for visível ao usuário,
>    UMA LINHA em [`ATUALIZACOES.md`](../ATUALIZACOES.md) (topo = mais recente); planos → [`IDEIAS.md`](../IDEIAS.md);
> 4. **commit + push na `main`** → o CI compila o APK/AAB na nuvem e publica no `ci-latest`;
>    depois `scripts/release.sh vX.Y.Z "<nota>"` corta o release nomeado (link perene `carlog.apk`).
>
> Papéis dos docs: referência (`INICIO`) · **como contribuir/regras (`AGENTS.md` — LER antes de editar
> código)** · mapa de padrões (`ARQUITETURA.md`) · técnico/gotchas (`APRENDIZADOS`) · changelog do
> usuário (`ATUALIZACOES`) · futuro (`IDEIAS`) · nuvem (`FIREBASE`) · **motor "Ler foto" + log de casos
> (`OCR.md`)**.

## ⭐ ESTADO ATUAL (2026-09-22) — ler primeiro pós-/clear

### 🚀 LANÇAMENTO PLAY STORE — em preparação (revisado 2026-09-22 / v0.47.0)
Pacote de loja pronto (colável em [`LANCAMENTO.md`](../LANCAMENTO.md)):
- **AAB assinado:** workflow **`build-aab.yml`** (workflow_dispatch, só AAB). Roda
  `gh workflow run build-aab.yml` → AAB em `ci-latest/app-release.aab`, assinado c/ upload key
  SHA-1 `3E:DA:91:…:CB:21`. O AAB que está no `ci-latest` é de **v0.38.0 / versionCode 48** →
  **regerar antes de subir** (o `main` está em **v0.47.0 / 57**; cada upload exige versionCode maior).
- **Política + Termos** no ar: https://viniciostristao1.github.io/carlog-privacidade/ (+ `/termos.html`),
  repo público `carlog-privacidade`.
- **store/**: `icon_512.png` **regerado** com o ícone novo (hexágono) + `feature_graphic.png`
  (1024×500, ⚠️ ainda com a arte antiga → refazer) + 4 screenshots de 16/09 formatados
  (`store/screenshots/`, ≈1,98:1 RGB; crus em `originais/`; opcional refazer com os temas/modos).
- **Ficha** (nome `CarLog: gastos do carro`, descrições), **Data Safety**, **classificação**,
  **declaração de alarmes exatos** (lembretes) e roteiro do Console → tudo em `LANCAMENTO.md`.
- ⚠️ **Senha da keystore** só existe no secret `KEYSTORE_PASSWORD` (não há cópia em doc) → usuário
  precisa recuperar/anotar; Play App Signing mitiga. Keystore local em `app/android/app/upload-keystore.jks`.
- **Falta (só o usuário, no Console):** criar app → ficha → subir AAB+gráficos+prints → App content
  → teste fechado ≥12/14d → produção. Conta dev = a mesma (aprovada) do Save List.

**v0.47.0 — BOTÃO "ATUALIZAR FIPE"** (`analyze` limpo, 72 testes). Na tela **Minha FIPE**, abaixo de "Informar valor manualmente", botão **Atualizar FIPE** (só com veículo cadastrado): reconsulta a FIPE pelo triênio marca/modelo/ano já salvo (`codigosDaTabela`) sem refazer a cascata, atualiza valor/mês ref/data com spinner (`_atualizando`) e snackbar; falha de rede → `fipeIndisponivel`; sem código → `fipeSemCodigo`. Teste puro em `test/fipe_codigos_test.dart`. Base anterior:

**v0.46.0 — LOGO INTERNO = ÍCONE NOVO (HEXÁGONO)** (`analyze` limpo, 68 testes). O logo ao lado de "CarLog" no topo da home agora é a arte do hexágono (mesma do launcher): `gerar_icone.py` com `LOGO_ORIGEM` = arte do ícone; `carlog_logo.png` regerado (256) e mipmaps intactos. Base anterior:

**v0.45.0 — TEMA DAYLIGHT (CLARO) + EXPRESSO FORA** (`analyze` limpo, 68 testes). `TemaApp.daylight` (claro branco/azul, `brilho light`) no seletor de Config; `_espresso` removida do enum/paleta (quem usava cai no Terracota — preferência é por `name`). `nomeTema` passou a receber `TemaApp` (não depende mais de índice). Com o modo **Lista** fica igual à ideia 4. Preview: `adm-projetos-design/carlog-tema-daylight.html`. Base anterior:

**v0.44.0 — TEMA NEON DRIFT + MODOS RACING/LISTA/TECLAS** (`analyze` limpo, 65 testes). `TemaApp.neonDrift` (fim do enum; preto + verde ácido) no seletor de Config; `ModoTopo` ganhou `racing/lista/teclas` (ciclo do botão ao lado da engrenagem) com layouts puros em `features/home/layouts_home.dart` (DadosTopo + AppStrings, sem Riverpod), usando as cores do tema. `DadosTopo` ganhou consumo/alertas/onLembretes/onEditarVeiculo; `_dadosTopo()` extraído no home. Preview: `adm-projetos-design/carlog-tema-neon-3-modos.html`. Base anterior:

**v0.43.0 — NOVO ÍCONE (HEXÁGONO)** (`analyze` limpo, 54 testes). Ícone do launcher regerado a partir de `file_00000000acb0820e81c5c909b92a0586.png` (hexágono azul/âmbar com carro, ferramentas, checklist e bomba) via `tools/gerar_icone.py` + `dart run flutter_launcher_icons`; `store/icon_512.png` regerado. O logo de dentro (carro neon) segue igual. Base anterior:

**v0.42.0 — PROGRAMAR + LEMBRETES** (`analyze` limpo, 54 testes). (1) O check da Programar só marca/desmarca `feito` — saiu o reagendamento que somava o intervalo a cada toque. (2) `Lembrete.programacaoId` liga o lembrete-previsão ao item: criado/atualizado ao salvar (novo **e** edição), removido com o item ou switch off; `previsaoLembreteProgramado()` (4 testes) usa o km-alvo ou `odo + intervalo` e o ritmo; vencido → hoje 9h. (3) Histórico: oficina na linha do título com ` • `. Base anterior:

**v0.41.0 — AJUSTES NO HISTÓRICO** (`analyze` limpo, 50 testes). Chip **"+N"** centralizado (`textAlign` só no contador) e **oficina na linha do título** — o `local` virou `TextSpan` (12.5/dim) no `Text.rich` do título e saiu da linha `data · km`. Base anterior:

**v0.40.0 — HISTÓRICO COM 8 ITENS EM GRADE** (`analyze` limpo, 50 testes). A caixa de cada revisão/reparo mostra até **8 itens** (antes 4), **3 por linha** via `_gradeItens()` (Rows de `Expanded`; o `Wrap` saiu) e o 9º chip vira o **"+N"** quando passa de 8. Fora da busca o nome passa por `resumo()` (10 letras + "…", em `util/format.dart` + `test/format_test.dart`); na busca fica inteiro p/ o destaque. Base anterior:

**v0.39.0 — REVISÃO × REPARO** (`analyze` limpo, 46 testes). Caixinha **Revisão** na AppBar do form de serviço (novo já vem marcado; edição preserva): `Revisao.ehRevisao` (default/legado sem o campo = revisão) e `preverRevisao` usa só revisões na base do alvo e da data — o odômetro de reparos continua valendo como leitura do km atual/ritmo. Título fixo "Revisão" do topo removido a pedido; card sem título mostra Revisão/Reparo. Testes: 2 casos em `consumo_test.dart` + `test/revisao_test.dart`. Base anterior:

**v0.38.0 — PAINEL COM DATA + DATA DO SERVIÇO NO OCR** (`analyze` limpo, 41 testes). (1) `TopoPainel` mostra a **data** prevista da revisão (barra continua com "faltam km"). (2) "Ler foto" lê a **data do serviço** (`services/ocr/ocr_data.dart` + `OcrResultado.dataServico`) e preenche o campo quando ainda está em hoje; `test/ocr_data_test.dart` (7 casos) + log no `OCR.md`. Base anterior:

**v0.37.0 — LOGO INTERNO CARRO NEON + VALOR TOTAL PADRÃO** (`analyze` limpo, 34 testes). (1) Logo do AppBar virou o carro neon (`carlog_logo.png` gerado da nova arte; ícone do launcher intacto). (2) Abastecimento novo abre em "Valor total" (`_modoTotal = o == null`); edição abre em Preço/Litro. Preview: `adm-projetos-design/carlog-logo-carro.html`. Base anterior:

**v0.36.0 — ABASTECIMENTO SIMPLES + ODÔMETRO POR RITMO** (`analyze` limpo, 34 testes). (1) "Repetir último" removido do abastecimento. (2) `sugestaoOdometro` agora estima `último + km/dia × max(1, dias)` e exige ≥2 leituras (sem ritmo → sem chip). (3) Chips "Valor total" (esquerda) / "Preço/Litro" (direita), sem "Informar". (4) Frase sob "Enchi o tanque" removida. Base anterior:

**v0.35.0 — REVISÕES SEM KITS + MAIS PEÇAS** (`analyze` limpo, 30 testes). Kits sugeridos removidos do form de revisão (chips + `_aplicarKit`); `itensSugeridos` ganhou articulação da direção, barra axial, bucha da barra estabilizadora, ponteira de direção e embreagem (rolamento, disco, platô) — teste novo em `test/itens_sugeridos_test.dart`. Base anterior:

**v0.34.0 — LOGO NEON AZUL + COMBUSTÍVEL NO ANO** (`analyze` limpo, 28 testes). (1) Ícone/launcher e logo do topo regenerados da arte neon azul (`file_00000000c22c820e8d17f9cdb5a0d15b.png`; `tools/gerar_icone.py` adaptado + `flutter_launcher_icons`). (2) Linha da marca agora tem **"ano · combustível"** à direita (ex.: "2022 · Flex"). Preview: `adm-projetos-design/carlog-placa-mercosul.html`. Base anterior:

**v0.33.0 — ANO NA LINHA DA MARCA** (`analyze` limpo, 28 testes). Primeira linha do cartão: **marca à esquerda + ano à direita**, placa no canto (marca → ano → placa); modelo abaixo. Preview: `adm-projetos-design/carlog-placa-mercosul.html`. Base anterior:

**v0.32.0 — EDITAR PELO NOME DO CARRO** (`analyze` limpo, 28 testes). O ícone de lápis saiu do cartão; **tocar na identificação do veículo** abre a edição (`InkWell` + `Semantics`), liberando espaço para o nome. Base anterior:

**v0.31.0 — PLACA MERCOSUL COMPACTA** (`analyze` limpo, 28 testes). Placa mais estreita (largura = altura×2.45, ~88 px) e **cantos de cima arredondados iguais aos de baixo** (raio explícito na faixa azul). Preview: `adm-projetos-design/carlog-placa-mercosul.html`. Base anterior:

**v0.30.0 — PLACA MERCOSUL** (`analyze` limpo, 28 testes). O chip de texto da placa virou uma **placa Mercosul em miniatura** desenhada em Flutter (`widgets/placa_mercosul.dart`): faixa azul com logo + BRASIL + bandeira e código em preto no fundo claro (400×130). Preview: `adm-projetos-design/carlog-placa-mercosul.html`. Base anterior:

**v0.29.0 — MODO DO TOPO EM BOTÃO ÚNICO** (`analyze` limpo, 28 testes). O seletor de 3 segmentos saiu do cartão do veículo; agora `TopoModoBotao` (`features/home/topo_veiculo.dart`) fica na **AppBar, à esquerda da engrenagem**, e alterna Painel → Grade → Progresso a cada toque (escolha salva em `modoTopoProvider`). Base anterior:

**v0.28.0 — TOPO DA HOME COM 3 MODOS** (`analyze` limpo, 28 testes). Seletor tipo grade×pasta dentro do cartão do veículo alterna **Painel digital** / **Grade por categoria** / **Progresso da revisão**; escolha salva (`modoTopoProvider`, `prefs.dart`). Lógica da barra em `progressoRevisao()` (`util/consumo.dart`, testada); UI em `features/home/topo_veiculo.dart`. Preview: `adm-projetos-design/carlog-topo-modos.html`. Base anterior:

**v0.27.0 — BOTÕES FILL DEGRADÊ** (`analyze` limpo, 25 testes). Os 6 atalhos da home deixaram o visual "tonal + borda" e agora são **preenchidos com degradê** (cor da categoria → tom 28% mais escuro, `HSLColor.withLightness(lightness*0.72)`) com ícone branco (`botao_redondo.dart`). Aprovado pela Variação 5 do preview `adm-projetos-design/carlog-botoes-fill.html`. Base anterior:

**v0.26.0 — NOVO LOGO (FUNDO PRETO)** (`analyze` limpo, 25 testes). Ícone/launcher regenerado a partir de `file_000000005e94820e9ffd7d6feec8260a.png`; adaptive background `#000000`. Base anterior:

**v0.25.0 — DESFAZER SUGESTÕES** (`analyze` limpo, 25 testes). Após tocar `Sugerido`/`Repetir`/`Kits` aparece botão **Desfazer** (↩) para voltar; antes de usar, **X** dispensa. Base anterior:

**v0.24.0 — DISPENSAR SUGESTÕES** (`analyze` limpo, 25 testes). Chips `Sugerido` e `Repetir último/última` ganharam **X** para dispensar o automático. Base anterior:

**v0.23.0 — LEMBRETE AUTO** (`analyze` limpo, 25 testes). Ao programar item (km-alvo/a cada) cria `Lembrete revisao` com data estimada (ritmo) — switch `Criar lembrete` para desativar. Base anterior:

**v0.22.0 — KITS DE REVISÃO + REPETIR ÚLTIMA** (`analyze` limpo, 25 testes). Chip `Repetir última` + 5 kits (`Óleo, Filtros, Freios, Correias, Revisão 10k`) no form de revisão adicionam vários itens de uma vez. Base anterior:

**v0.21.0 — ABASTECIMENTO 1-TOQUE** (`analyze` limpo, 25 testes). Chip `Repetir último: 38L · R$ 5,89 · Shell` no form de abastecimento preenche litros/preço/posto/tanque do último. Base anterior:

**v0.20.0 — ODÔMETRO INTELIGENTE** (`analyze` limpo, 25 testes). **Odômetro sugerido** (`sugestaoOdometro` em `consumo.dart` = último odômetro + `km/dia 12m * dias`): chip `Sugerido: 12.345 km` em `AbastecimentoForm` e `RevisaoForm` quando vazio. Base anterior:

**v0.19.0 — TERRACOTA + DROPDOWNS + OCR PRECISO** (`analyze` limpo, 25 testes). (1) **Blueprint → Terracota** (mesma paleta navy/coral, `TemaApp.terracota` com migração de `blueprint`). (2) **Configurações com seta:** Idioma, Tema e Tamanho da fonte viraram **dropdowns com seta ↓** (`ExpansionTile` com subtítulo = valor atual). (3) **"Ler foto" preciso:** ignora "Autorizo…", "Requisição", "Peças", "Disp/Disponível", "Dt. Fab", cores, "Centro", "LAJEADO", "Validade", "Entrada", "Insc.Estad.", "Previsão Entrega", "Total Geral", "<<Pág", "VALOR TOTAL ESTIMADO", datas isoladas etc. — só peças importam. Base anterior:

**v0.18.0 — OCR MODULAR + FILTROS + BADGE DE LEMBRETE** (`analyze` limpo, 25 testes). (1) **"Ler foto"
reescrito** em `lib/services/ocr/` (motor puro `ocr_engine` + regras em `ocr_filtros` + `ocr_km`); filosofia
= **filtrar por LÓGICA** (não whitelist); doc + log de casos em **`OCR.md`**. Muito mais ruído descartado
(marca/concessionária/cidade/CNPJ/placa/Emissão/Garantia/Ano-Modelo/…); **bug do km corrigido** ("KM:
<espaços> 120973" pegava 130 → agora pega o número com mais dígitos, e o doc fica com a MAIOR leitura).
(2) **Lembretes:** default `nenhuma` (era anual) + **badge** de alerta vencido não lido no botão da home
(`services/alertas.dart`, store local; abrir a tela marca lido). (3) Folha **"O que importar"** com botão
voltar. Base anterior:

**v0.17.0 — NOVO LOGO + HORÁRIO NOS LEMBRETES** (`analyze` limpo, 19 testes). (1) **Logo novo** (carro +
velocímetro + 5 ícones) no ícone do app e no AppBar — arte nova em
`file_00000000c504820e9a8f80e5eafcb52c.png`; `tools/gerar_icone.py` agora aceita a origem por argv e
também emite `carlog_logo.png`; âmbar do adaptive passou a `#E88F00`. (2) **Lembretes com horário:**
`showTimePicker` no form (default 09:00), agendador usa o horário escolhido (`comHoraEfetiva`, não mais
`_as9` fixo em 9h); dado legado com hora 00:00 → tratado como 09:00; `_proximo` (recorrência) preserva
hora. Ver APRENDIZADOS. **Sync JÁ é automático em tempo real** quando logado no Google (Config → Conta):
não há nem é preciso botão "nuvem" (ao contrário do Taskix). Base anterior:

**v0.16.0 — VISUAL BLUEPRINT (hoje TERRACOTA) + BACKUP EM ARQUIVO** (`analyze` limpo, 19 testes). Novo tema **Terracota**
(antes Blueprint — azul-marinho + coral) como **padrão** (os 4 antigos seguem em Config → Aparência; `TemaApp.terracota`
— antes `blueprint` — appendado no fim do enum — ver APRENDIZADOS). **Backup manual** em Config → Backup: *Exportar* (share_plus,
arquivo `.json` com tudo) + *Importar* (file_picker, **mescla por id, nunca apaga** — `BackupService`,
lógica pura testada). Também: **Limpar tudo** (abastecimentos / histórico de revisões), **OCR** ignora
rótulos de OS (regra "todas as palavras são rótulo"), folha "O que importar" com `useSafeArea`, **nome do
carro em 1 linha**, previsão de revisão mostra **"faltam X km"** sem data. ⚠️ 2 plugins nativos novos
(share_plus/file_picker) — validados no build do CI. Base anterior:

**v0.13.0 — TEMAS + FONTE + IDIOMAS (EN/ES)** (`flutter analyze` limpo, 10 testes passando). Config →
**Aparência** (4 temas: Âmbar/Azul/Expresso/Madeira; 4 tamanhos de fonte) e **Idioma** (pt/en/es).
`AppColors` agora é dependente de tema (getters + `aplicarTema`; **categorias/danger/ok/warn seguem
`const`**); i18n em `lib/l10n/strings.dart` (`AppStrings(idioma)` + `stringsProvider`), datas por extenso
localizadas em `util/format.dart` (`localeDatas`). **Regra nova:** com tokens de cor como getters, NÃO
use `const` em widget que referencia `AppColors.text/dim/surface/...` (só nas cores fixas). Detalhe em
APRENDIZADOS. Base anterior:

**v0.12.0 — NUVEM LIGADA + OCR** (7 testes de consumo/previsão). Repositório GitHub
**criado e no ar** (`viniciostristao1/carlog_app`, privado) — o CI compila **só o APK** a cada push
(AAB só no lançamento; ver APRENDIZADOS), assinado pela keystore de upload. **Firebase provisionado**
(projeto `carlog-b4ef3`): `kFirebaseConfigured = true`, **login Google + sync Firestore ativos**,
`firebase_options.dart` real versionado, SHA-1 da keystore registrado. v0.1.0 = base; v0.2.x
**notificações**; v0.3.0 **nuvem/login**; v0.4.0 **ícone âmbar** (logo do usuário) + accent âmbar +
**cadastro do carro pela FIPE** + **Revisões/Programar** (km-alvo, frequência, sugestões) + **previsão
de data** da próxima revisão/itens; v0.5.0 **FIPE dentro do cadastro** + ícone maior; v0.7.0 **OCR do
orçamento** (ML Kit, grátis/offline: foto → item×valor → itens + total).

**Decisões de origem (2026-08-13):** nome **CarLog** (pacote `com.vinyapps.carlog`); armazenamento
**Firebase + login Google** (escolha do usuário) — porém, como o Firebase exige o console Google do
usuário, o código já está **Firebase-ready** e o app roda **100% local** até o flag
`kFirebaseConfigured` (`app/lib/firebase_config.dart`) virar `true`; FIPE via **API pública gratuita**
(parallelum) por marca/modelo/ano + valor manual de reserva.

**O que existe e funciona (offline + nuvem):**
- **Home** — cabeçalho do veículo (SEM desenho do carro) com **6 estatísticas clicáveis** (odômetro,
  km no mês, combustível/mês, FIPE, última calibragem, previsão de revisão) + **6 botões redondos**.
- **Abastecimento** — data, odômetro, litros e **ou preço/L (calcula total) ou valor total (calcula
  preço/L)**, tanque cheio, posto; histórico, excluir (swipe), resumo do mês.
- **Consumo/Média** — média **km/L** por trechos *tanque-cheio→tanque-cheio* (soma parciais),
  melhor/pior, km no mês, **calculadora avulsa** (cidade × rodovia).
- **Revisões** — abas **Programar** (1ª: itens com km-alvo + frequência + **autocomplete** de itens
  comuns + previsão de data) e **Histórico** (**lupa** busca peça/serviço/oficina/OCR) + **previsão da
  próxima revisão** (km ou tempo) + **média km/mês dos últimos 12 meses**. **OCR do orçamento** (foto →
  transcreve → item×valor → importa itens + total; ML Kit, grátis/offline).
- **Minha FIPE** — cascata marca→modelo→ano com **busca (lupa)**; salva no veículo; **valor manual**.
- **Cadastro do carro** — identidade **só pela FIPE** (botão "Pesquisar carro"); manual só apelido,
  placa, tanque, calibragem recomendada, intervalo de revisão.
- **Calibragem** — pressão recomendada + registro/última + histórico.
- **Lembretes** — IPVA/seguro/etc. com "faltam X dias", recorrência, valor.
- **Notificações** — avisa vencimentos e revisão (toggle em Config; fuso America/Sao_Paulo).
- **Nuvem LIGADA** — login Google + sync Firestore (Config → Entrar).
- **Dados locais** (`shared_preferences`) = fonte da verdade; sync espelha cada store no Firestore.

**O que falta / próximos passos:**
1. **Usuário usar de verdade** e iterar pelo feedback ([`IDEIAS.md`](../IDEIAS.md)). App instalável no link
   perene (abaixo).
2. Backlog em [`IDEIAS.md`](../IDEIAS.md): **FIPE por placa** (pago), **multi-veículo**, **tema claro**,
   gráficos, exportar histórico.
3. **Reativar minify/R8** só quando houver runner de CI maior (hoje desligado por OOM — ver
   `APRENDIZADOS`); **AAB** volta na hora do lançamento na Play Store.
4. **Contribuição por IA (DeepSeek):** seguir o [`AGENTS.md`](../AGENTS.md) — DeepSeek implementa em branch,
   Claude audita (`analyze`/`test`/gotchas) e só então mescla + corta release.

## O que o app faz (MVP)
Tela principal = 6 atalhos redondos:
1. **⛽ Abastecimento** — litros, preço, odômetro, posto; histórico e gasto do mês.
2. **📈 Consumo/Média** — média automática (km/L) e calculadora avulsa cidade/rodovia; km do mês.
3. **🔧 Revisões** — histórico buscável + lista "a programar" + estimativa da próxima.
4. **💲 Minha FIPE** — valor do veículo pela tabela FIPE (ou manual).
5. **🛞 Calibragem** — pressão recomendada + quando foi calibrado.
6. **🗓️ Lembretes** — vencimentos (IPVA, seguro, licenciamento…), "faltam X dias".

## Princípios (não violar)
1. **Rápido** — lançar um abastecimento/consulta em poucos toques (a home é toda atalho).
2. **Local primeiro** — funciona 100% offline; a nuvem é um plus opcional (sync sem migração).
3. **Sem dado inventado** — nada de estimativa mágica; média/consumo saem do que o usuário lança.
4. **Tudo editável / excluível.**

## Técnico
- Flutter **3.44.7** / Dart **3.12.2** em `/root/flutter`.
- Estado: **Riverpod** (`flutter_riverpod`); persistência: **shared_preferences** (fonte da verdade,
  offline); nuvem opcional: **Firebase** (Auth Google + Firestore) atrás de `kFirebaseConfigured`.
- FIPE: **http** para a API pública parallelum. Formatação pt-BR: **intl** + `flutter_localizations`.
- Arquitetura **feature-based**: `app/lib/features/<feature>/`.
- Pacote Android: **com.vinyapps.carlog** (applicationId — NÃO mudar). Nome de exibição: **CarLog**.
- `minSdk` **23** (exigência do Firebase Auth). **Build de release: na nuvem (GitHub Actions).**

## Estrutura do código (`app/lib/`)
> Mapa de PADRÕES (como adicionar store/tela/sync) → [`ARQUITETURA.md`](../ARQUITETURA.md).
- `models/` — `veiculo.dart`, `abastecimento.dart`, `media_manual.dart`, `revisao.dart`,
  `programacao.dart` (item com km-alvo/intervalo), `lembrete.dart`, `calibragem.dart` (todos `toJson/fromJson`).
- `services/` — `repositories.dart` (providers Riverpod por store, via `lista_notifier.dart` base),
  `store_keys.dart` (chaves = campos do Firestore + `todosOsStores`), `auth_service.dart`,
  `sync_service.dart` (JSON por store em `users/{uid}`), `notifications.dart` (agenda lembrete/revisão),
  `ocr_service.dart` (cola ML Kit) + **`ocr/`** (motor puro: `ocr_engine`/`ocr_filtros`/`ocr_km`/
  `ocr_models` — regras de "o que NÃO é peça"; ver `OCR.md`).
- `util/` — `consumo.dart` (média km/L, km-mês, `ritmoKmPorDia`, `previsaoData`, **com testes**),
  `format.dart` (pt-BR + `parseNumero`), `ids.dart` (`novoId`), `messenger.dart`.
- `theme/` — `app_colors.dart` (tokens + `accent` âmbar + cor por categoria), `app_theme.dart`.
- `widgets/` — `botao_redondo.dart`, `estado_vazio.dart`, `campo_sugestoes.dart` (campo + chips de
  sugestão, ex.: postos/oficinas).
- `features/` — `home/`, `veiculo/` (cadastro só-FIPE), `abastecimento/`, `media/`, `revisoes/`
  (+ `itens_sugeridos.dart`, OCR no form), `fipe/` (`fipe_service`, `fipe_seletor` c/ busca,
  `fipe_picker_screen`, `fipe_screen`), `calibragem/`, `lembretes/`, `config/`.
- `firebase_config.dart` — flag `kFirebaseConfigured` (=true) + `kGoogleServerClientId`.
- `firebase_options.dart` — config real do projeto `carlog-b4ef3` (valores não são segredo).

## Entrega & Release (como o app chega no celular)
A VPS não compila Android bem → o build sai na **nuvem** (GitHub Actions,
`.github/workflows/build-apk.yml`). O workflow é **tolerante a secrets ausentes**: sem keystore, assina
em **debug** (instala mesmo assim); sem `FIREBASE_OPTIONS_DART`, usa o `firebase_options.dart`
versionado. Ciclo por mudança:
1. Editar o código; `flutter analyze`/`test` limpos; subir a versão no `pubspec.yaml`.
2. `git commit` + `git push origin main` → push em `app/**` dispara o CI → compila APK arm64 + AAB e
   publica no **release rolling `ci-latest`**. Acompanhar: `gh run watch <id> --exit-status`.
3. Com o CI verde: `scripts/release.sh vX.Y.Z "<nota 1 linha>"` → cria o release com o APK de **nome
   fixo** `carlog.apk` → o link `/releases/latest/download/carlog.apk` serve sempre a última.

### 🔗 Link "latest" perene
- **Página:** `https://github.com/viniciostristao1/carlog_app/releases/latest`
- **APK arm64 direto:** `https://github.com/viniciostristao1/carlog_app/releases/latest/download/carlog.apk`
⚠️ Se o repo for **privado**, o download só funciona **logado no GitHub** (curl anônimo dá 404).

> 📲 **Regra do fluxo:** ao cortar nova versão (`scripts/release.sh`), **sempre mande ao usuário o link direto do APK** acima.

> **Assinatura (Play Store):** quando for lançar, gerar a keystore de upload, guardar como secrets
> `KEYSTORE_BASE64`/`KEYSTORE_PASSWORD` (alias `upload`) — o Gradle já lê `key.properties` e o CI já
> injeta condicionalmente. **Guardar backup da keystore.** Mesmo padrão do `lista_app`/`calistenia`.

## Ambiente
VPS: ~1 vCPU, pouca RAM. OK para codar/`flutter analyze`/`flutter test`; **build de APK sai na nuvem**.
