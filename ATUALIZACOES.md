# CarLog — ATUALIZAÇÕES (o que mudou, para o usuário)

Topo = mais recente. Uma linha por mudança visível + data.

- **2027-01-01 — v0.55.0.** **Revisões com ícones e mais coisas pelo chat.** (1) **Programar:** toque no ícone da peça e o app já sugere a quilometragem; ajuste com − e + ou "+ 5.000". Uma barra mostra quanto falta. Marcou como feito? Aparecem "Pôr no histórico" e, se a troca se repete, "De novo aos…"; o aviso ligado a ela também se resolve. (2) **Histórico:** registrar é tocar nos ícones do que foi feito, em Hoje ou Ontem e na oficina; "Fotografar a nota" ficou no topo. Na lista, os ícones filtram e dizem **quando foi a última vez** e quantos km rodou depois. (3) **Ponte com o chat:** além de abastecimento e calibragem, dá para pedir **revisão ou reparo feito, troca programada e lembrete** ("troquei o óleo hoje, 250 reais", "me lembra do IPVA dia 15", "já paguei o seguro"). Depois é puxar a tela inicial para baixo. Re-testar: programar uma troca, registrar um serviço e pedir um lembrete pelo chat.

- **2026-12-23 — v0.54.0.** **Layout novo.** (1) **Tela inicial:** ficaram só os modos **Grade** e **Atenção**, num botão no topo (o app lembra qual você usou). Na Grade, cada assunto é um cartão com o número do momento; o que precisa de atenção fica amarelo. Na Atenção, cada aviso já tem o botão que resolve: **Já paguei**, **Mudar a data**, **Calibrei hoje**, **Lembrar em 7 dias**. Lembrete vencido agora fica avisando até ser pago (antes sumia só de abrir a tela). Toque no nome do carro para trocar ou editar. (2) **Abastecer** com teclado grande: abre direto da tela inicial, calcula o preço do litro e mostra quantos km desde o último. Data, posto, observação e "ignorar no cálculo" ficam nos botões embaixo. (3) **Combustível:** abastecimentos e consumo na mesma tela, com gráfico de consumo, gasto e preço do litro; o km/L aparece em cada abastecimento (toque nele para tirar da média). (4) **Custo do carro:** combustível + revisões e reparos, por mês, por ano, desde o começo e **por km rodado**. (5) **Desfazer:** ao apagar qualquer coisa aparece o botão Desfazer por alguns segundos. (6) **Duas cores:** **Colheita** (claro) e **Mata** (verde bem escuro), em Configurações; os temas antigos saíram. Nenhum dado muda. Re-testar: abastecer com o teclado novo, tocar em Já paguei e em Desfazer, abrir o Custo do carro e trocar para Mata.

- **2026-12-23 — ponte (sem versão nova).** **Um pedido, dois aplicativos.** Diga no chat "abasteci 200 reais, 34 litros, quilometragem 48.690": entra no CarLog com tudo e no Nestwallet como gasto em Carro → Gasolina. Depois é só puxar a tela para baixo nos dois.

- **2026-12-21 — v0.53.1.** **Correção no modo "Atenção".** As linhas de "Em dia" (Revisões, Consumo / Média, Calibragem, Minha FIPE, Lembretes) não abriam nada; agora cada uma é clicável e abre a tela do assunto (com uma setinha à direita). Re-testar: no modo Atenção, tocar em "Calibragem" e ver a tela de Calibragem abrir.

- **2026-12-21 — v0.53.0.** **Ponte com o chat.** Agora dá para pedir no chat do Claude para **lançar, corrigir e apagar abastecimentos** (data, odômetro, litros, preço, total, posto…) e **calibragens dos pneus**. Para ligar: Configurações → "Ponte com o chat" → cole o código de conexão que o chat te passa. Depois de pedir algo no chat, **puxe a tela inicial para baixo** (o app só busca quando você puxa). Re-testar: conectar, pedir um abastecimento de teste no chat, puxar a tela e conferir em Abastecimento; depois pedir para apagar.

- **2026-12-08 — v0.52.0.** **Novo modo de topo: "Atenção".** Mais um layout no botão ao lado da engrenagem (toque para trocar). Mostra só o que pede ação: lembretes vencidos, revisão vencida e calibragem a partir de 30 dias, em cartões próprios; o resto do carro numa lista "em dia"; registro rápido no fim. Com mais de um carro, os chips de veículo ficam no topo. Os outros modos continuam iguais.

- **2026-12-02 — v0.51.1.** **Versão certa em Configurações.** A tela de Configurações mostrava "v0.47.0" mesmo nas versões 0.48 a 0.51; agora mostra a versão real (v0.51.1). Nada mais mudou no app — re-testar: abrir Configurações e ver "v0.51.1" ao lado do nome CarLog.

- **2026-11-20 — v0.51.0.** **"Média por mês" no Consumo.** Nova seção logo abaixo de "Km rodados este mês": uma linha por mês (recente primeiro) com km, litros, média e gasto do mês; **tocar expande os trechos do mês**. Trecho "fora da média" não entra na média do mês, mas continua no gasto do mês.

- **2026-11-20 — v0.50.0.** Trecho "fora da média". Errou a quilometragem de um abastecimento e um trecho ficou falso? Agora, **tocando num trecho** da lista "Trechos (tanque cheio → tanque cheio)" dá para marcar **"Tirar da média"**: ele continua visível (apagado, com o selo "fora da média" e o valor riscado), mas **sai da média geral, do melhor e do pior** na hora (o **Total gasto** continua somando
tudo). Para reverter, toque de novo e escolha **"Voltar para a média"**. A marcação fica salva no aparelho (e vai no backup/sincronização).

- **2026-11-05 — v0.49.0.** **Abastecimento "ignorado no cálculo".** Esqueceu de registrar um abastecimento e ele distorceu sua média? Agora, ao editar um abastecimento, dá para marcar **"Ignorar no cálculo da média"**: ele deixa de servir de âncora (o trecho seguinte passa a ser medido a partir do abastecimento válido anterior, **somando os litros** — o consumo do trecho fica correto), mas **continua contando** no total gasto, litros e km do mês. O ignorado aparece **esmaecido com o selo "ignorado"** na lista, e o trecho que o absorveu mostra "inclui 1 ignorado". Para reverter, é só desmarcar.
- **2026-10-11 — v0.48.0.** **Novo modo de tela inicial: Cartões.** No botão de modo (ao lado da engrenagem), mais uma opção: **Cartões** — um painel com **cartões grandes e coloridos** em duas colunas, um por atalho (abastecimento, consumo, revisões, FIPE, calibragem, lembretes): ícone grande com o brilho da cor da categoria, nome em destaque e o número do momento embaixo (gasto do mês, km/L, próxima revisão, valor FIPE etc.). Lembretes vencidos mostram um selo vermelho no cartão. Funciona em todos os temas; a escolha fica salva.

- **2026-09-21 — v0.47.0.** **Botão "Atualizar FIPE".** Na tela **Minha FIPE**, abaixo de "Informar valor manualmente", entrou o botão **Atualizar FIPE**: com o carro já cadastrado, um toque rebusca o valor na tabela FIPE (sem refazer a escolha de marca/modelo/ano) e atualiza o valor e o mês de referência do cartão. Botão aparece só com carro cadastrado; sem internet, avisa e mantém o valor atual.

- **2026-09-19 — v0.46.0.** **Logo de dentro do app atualizado.** O logo ao lado de "CarLog", no topo da tela inicial, agora é o **mesmo do ícone do aplicativo** (hexágono azul/âmbar com carro e ferramentas).

- **2026-09-19 — v0.45.0.** **Tema Daylight (claro branco/azul) e saída do Expresso.** (1) Em **Configurações → Aparência** entrou o tema **Daylight** — claro, branco/azul, ideal para usar de dia (com o modo **Lista** fica igual à ideia 4 do preview). (2) O tema **Expresso saiu**: quem o usava cai automaticamente no **Terracota** (padrão) — só muda a cor.

- **2026-09-19 — v0.44.0.** **Tema Neon Drift + 3 modos novos na tela inicial.** (1) Em **Configurações → Aparência** entrou o tema **Neon Drift** (preto esverdeado + verde ácido). (2) O **botão de modo** (ao lado da engrenagem) agora também alterna: **Racing** (odômetro em destaque com barra da revisão e atalhos com anel), **Lista** (cada categoria com o resumo no subtítulo) e **Teclas** (painel de teclas grandes + resumo embaixo). Os modos usam as cores do **tema** escolhido — ex.: Lista no tema Madeira fica clara; no Neon Drift, verde.

- **2026-09-19 — v0.43.0.** **Novo ícone do aplicativo.** O ícone na tela do celular agora é a arte nova: hexágono azul/âmbar com carro, ferramentas, checklist e bomba de combustível. O logo de dentro do app (ao lado de "CarLog") continua o carro neon.

- **2026-09-18 — v0.42.0.** **Programar e Lembretes.** (1) O **check** de um item da Programar agora só **marca/desmarca como feito** — não soma mais 10.000 km a cada toque. (2) O item programado passa a **aparecer nos Lembretes como previsão**, com a data estimada pelo km (alvo ou próximo ciclo pelo seu ritmo) — criado/atualizado ao salvar o item (inclusive ao **editar**) e removido junto se você apagar o item ou desligar o "Criar lembrete". (3) No histórico, a **oficina** aparece ao lado do título no formato **"Revisão • Oficina"**.

- **2026-09-18 — v0.41.0.** **Ajustes no histórico.** O **"+N"** agora fica centralizado na caixinha, e o **nome da oficina** subiu para a linha do título (mesmo tamanho/fonte de antes) — a linha de baixo fica só com data e km.

- **2026-09-18 — v0.40.0.** **Histórico com até 8 itens.** A caixa de cada revisão/reparo agora mostra **8 itens** (antes 4), em **3 por linha** com o nome encurtado; se houver mais, o 9º espaço vira **"+N"** com o que sobrou. Ao buscar, o item casado aparece inteiro e destacado.

- **2026-09-18 — v0.39.0.** **Revisão × reparo.** No formulário de serviço entrou a caixinha **Revisão** na barra de cima (ao lado da lixeira): marcada, o serviço conta para a **próxima revisão**; desmarcada, é um **reparo** e não mexe na previsão (mas o km informado continua valendo). O texto fixo "Revisão" acima do campo Título saiu. No histórico, registro sem título aparece como "Revisão" ou "Reparo". Seus registros antigos continuam contando como revisão — desmarque os que forem reparo.

- **2026-09-13 — v0.38.0.** **Previsão pela data no painel + data do serviço no "Ler foto".** (1) No modo **Painel digital** (a caixa escura), a previsão de revisão agora mostra a **data** prevista (como na grade) — o "faltam X km" fica só no modo com a barra. (2) Ao usar **"Ler foto"** numa revisão, além do km, o app agora **lê a data do orçamento/nota** e preenche a data do serviço automaticamente (no lançamento novo).

- **2026-09-13 — v0.37.0.** **Novo símbolo dentro do app + Valor total pré-selecionado.** (1) No topo, o logo ao lado de "CarLog" agora é o **carro neon** (o ícone do aplicativo na tela do celular continua o mesmo). (2) No abastecimento, o formulário abre com **"Valor total"** selecionado (antes era "Preço/Litro"); ao editar um registro, continua abrindo em Preço/Litro para não arredondar o valor salvo.

- **2026-09-13 — v0.36.0.** **Abastecimento mais simples e odômetro esperto.** (1) Saiu o atalho **"Repetir último"**. (2) O **"Sugerido"** do odômetro agora é uma **estimativa pelo seu ritmo** (último km + km/dia desde a última leitura); sem ritmo ainda, ele não aparece — antes repetia o último km. (3) Os botões viraram **"Valor total"** (esquerda) e **"Preço/Litro"** (direita), sem a palavra "Informar". (4) Removida a frase "Necessário para o cálculo…" embaixo de **"Enchi o tanque"**.

- **2026-09-13 — v0.35.0.** **Revisões mais simples + mais peças.** (1) Os **kits sugeridos** saíram do formulário de revisão (menos poluição na tela). (2) Novas sugestões de peças: **articulação da direção, barra axial, bucha da barra estabilizadora, ponteira de direção** e, de embreagem, **rolamento, disco e platô**.

- **2026-09-13 — v0.34.0.** **Logo azul novo + combustível junto do ano.** (1) O ícone do app agora é a arte **neon azul** enviada (carro, velocímetro e 5 atalhos), também no logo do topo. (2) No cartão do veículo, o combustível subiu para a linha da marca: **"2022 · Flex"** à direita, antes da placa.

- **2026-09-12 — v0.33.0.** **Ano na linha da marca.** A primeira linha do cartão do veículo agora é **marca (esquerda) + ano (direita)**, com a placa no canto — ordem marca → ano → placa. O modelo segue logo abaixo.

- **2026-09-12 — v0.32.0.** **Editar pelo nome do carro.** O ícone de lápis saiu do cartão do veículo — agora **toque no nome do carro** para abrir a edição. O nome ganhou o espaço do ícone e fica menos cortado.

- **2026-09-12 — v0.31.0.** **Placa Mercosul compacta.** A placa do cartão do veículo ficou **mais estreita** (cabe melhor ao lado do nome) e os **cantos de cima agora são arredondados** iguais aos de baixo.

- **2026-09-12 — v0.30.0.** **Placa Mercosul.** No cartão do veículo a placa agora aparece no **estilo Mercosul**: faixa azul com logo + "BRASIL" + bandeira do Brasil e o código em preto sobre fundo claro, na proporção real da placa (400×130).

- **2026-09-12 — v0.29.0.** **Botão único dos modos no topo.** O seletor saiu de dentro do cartão do veículo: agora é **um botão ao lado da engrenagem** (ícone do modo atual) que troca a exibição a cada toque — Painel → Grade → Progresso — mantendo a escolha salva.

- **2026-09-12 — v0.28.0.** **Topo da tela inicial com 3 modos.** Um seletor dentro do cartão do veículo (estilo grade × pasta) alterna entre **Painel digital**, **Grade por categoria** e **Progresso da revisão** — e o app lembra da sua escolha.

- **2026-09-12 — v0.27.0.** **Botões da tela inicial preenchidos (fill degradê).** Os 6 atalhos redondos deixaram de ser só contorno e agora são **preenchidos** com um degradê da cor de cada categoria (tom cheio → tom mais escuro), com o **ícone branco** — mais contraste e leitura fácil no fundo escuro.

- **2026-09-05 — v0.26.0.** **Novo logo (fundo preto).** Ícone do app regenerado a partir de `file_000000005e94820e9ffd7d6feec8260a.png` (adaptive `#000000`).

- **2026-08-28 — v0.25.0.** **Desfazer sugestões.** Ao tocar em `Sugerido` ou `Repetir último/última` e `Kits`, aparece botão **Desfazer** (↩) para voltar com 1 clique — além do X para dispensar antes de usar.

- **2026-08-28 — v0.24.0.** **Dispensar sugestões.** Chips `Sugerido: X km` e `Repetir último/última` agora têm um **X** para dispensar — se não quiser o automático, toque no X e eles somem até reabrir o form.

- **2026-08-28 — v0.23.0.** **Lembrete auto.** Ao programar um item (com km-alvo ou a cada X km) o app cria automaticamente um **lembrete de Revisão** com data estimada (último odômetro + ritmo → data) — com opção `Criar lembrete` para desativar.

- **2026-08-28 — v0.22.0.** **Kits de revisão + Repetir última.** Na nova revisão, chip `Repetir última: Revisão 40k (5 itens)` copia itens/oficina da revisão anterior e 5 kits (`Kit Óleo, Filtros, Freios, Correias, Revisão 10k`) adicionam vários itens de uma vez.

- **2026-08-28 — v0.21.0.** **Abastecimento 1-toque.** Ao criar abastecimento, aparece chip `Repetir último: 38L · R$ 5,89 · Shell` que preenche litros/preço/posto/tanque cheio do último abastecimento — só falta o odômetro (que já tem o chip Sugerido).

- **2026-08-28 — v0.20.0.** **Odômetro inteligente.** Ao criar abastecimento ou revisão, se o campo de **odômetro** estiver vazio, o app sugere `último + ritmo` (km/dia dos últimos 12 meses) num chip `Sugerido: 12.345 km` — toque para preencher. Evita digitar e mantém coerência com a previsão de revisão.

- **2026-08-27 — v0.19.0.** **Terracota + Config com setas + Ler foto preciso.** (1) Tema **Blueprint renomeado para Terracota** (mesma cor navy/coral) — quem já usava continua no Terracota automaticamente. (2) **Configurações com seta:** Idioma, Tema e Tamanho da fonte agora são **dropdowns** — toque na seta ↓ para abrir as opções. (3) **Ler foto muito mais preciso:** passa a ignorar "Autorizo a execução", "Requisição", "Peças", "Disp/Disponível", "Dt. Fab", cores ("BRANCO"…), "Centro/Automotivo", nomes de cliente, "N. Pré. S", "Liberada", "Data Ini. Contr", "Impressão" + datas, cidades soltas tipo "LAJEADO", "Validade", "Entrada", "Insc.Estad.", "Previsão de Entrega", "Weiand"/oficinas, data isolada, "Total Geral", "Próxima revisão", "Estou ciente e concordo…", "<<Pág" e "VALOR TOTAL ESTIMADO" — importando só as **peças de verdade**.

- **2026-08-24 — v0.18.0.** **Ler foto mais esperto + lembretes.** (1) O **leitor de orçamento** ficou
  bem melhor: passou a **ignorar** marca do carro (TOYOTA…), concessionária, cidade, CNPJ, placa,
  Emissão, Garantia, Fábrica, Cor externa, Combustível, Ano/Modelo, Documento, Legenda, Sugestão,
  "Serviço"/"Preço Total" e afins — mantendo as **peças de verdade** (inclusive quando têm a marca no
  meio, tipo "Óleo Toyota 5W30"). (2) **Corrigida a leitura do KM** quando vinha com muitos espaços (ex.:
  "KM:      120973" — antes pegava um número errado). (3) **Lembretes:** novos já vêm como **"Sem
  repetição"** (você escolhe se repete) e o botão **Lembretes** na tela inicial mostra um **número** quando
  há aviso vencido não visto (some ao abrir os lembretes). (4) A tela **"O que importar"** ganhou um
  **botão de voltar** no topo.

- **2026-08-24 — v0.17.0.** **Novo logo e horário nos lembretes.** (1) **Ícone/logo novos** — carro com
  velocímetro e os 5 atalhos ao redor (aparece no celular e no topo do app). (2) **Lembretes agora têm
  horário:** ao criar/editar um lembrete você escolhe **a que horas quer ser avisado** (padrão 09:00) —
  antes o aviso era sempre às 9h. O horário aparece no cartão do lembrete. Lembretes antigos seguem
  avisando às 9h até você editá-los.

- **2026-08-22 — v0.16.0.** **Cara nova, backup e faxina.** (1) Novo visual **Blueprint** (azul-marinho
  com destaque coral) já vem como **tema padrão** — os temas antigos (Âmbar, Azul, Expresso, Madeira)
  continuam em **Config → Aparência**. (2) **Backup em arquivo:** em **Config → Backup**, *Exportar* gera
  um arquivo com **todos os seus dados** (salve no Drive, mande pra você…) e *Importar* traz de volta —
  ele **junta** com o que já existe, **sem apagar nada**. Rede de segurança além da nuvem. (3) **Limpar
  tudo:** botão 🧹 em **Abastecimentos** e no **Histórico** de revisões (com confirmação; mexe só no carro
  atual). (4) O **leitor de foto** ignora ainda mais rótulos de ordem de serviço (Item, Cor, ORDEM DE
  SERVIÇO, Consultor, Página, HORA…). (5) A tela **"O que importar"** não fica mais colada na câmera/topo.
  (6) O **nome do carro** ocupa **uma linha só**. (7) A **previsão de revisão** mostra **"faltam X km"**
  quando ainda não dá para estimar a data (antes aparecia um número que confundia).

- **2026-08-16 — v0.15.1.** **Leitor de foto mais esperto.** Agora ele acha a **quilometragem** mesmo
  escrita como "Km/Horas: 166.710" (número mais adiante na linha) e a joga **direto no campo de odômetro**
  (antes não ia). Também **ignora** mais rótulos de cadastro que vinham como peça: **placa, veículo,
  chassi, cidade, quantidade, descrição, desconto, subtotal** — e o **nome do cliente** quando vem logo
  após um rótulo "Cliente/Nome". (Correção: o odômetro salvava errado ao re-editar por causa do ponto de
  milhar.)

- **2026-08-16 — v0.15.0.** **Logo, preço nas peças e OCR mais útil.** (1) O **logo** do app aparece ao
  lado de "CarLog" na tela inicial. (2) Agora dá para **tocar numa peça** (na edição da revisão) para
  editar o nome ou **pôr/alterar o preço** — inclusive nas peças sugeridas e nas que já estavam salvas.
  (3) O **leitor de foto** passou a **ignorar números/preços soltos** (não amarra preço à peça — isso
  você põe tocando na peça), mas **preserva especificações** como "15W40". (4) O leitor também **puxa a
  quilometragem** do orçamento (número perto de "km"/"quilometragem") direto para o **campo de odômetro**.

- **2026-08-16 — v0.14.0.** **Revisões melhores + OCR mais esperto + botões legíveis no bege.**
  (1) Na aba **Histórico**, a caixa de cada revisão mostra só algumas peças + um **"+N"** (não cresce
  mais); ao **buscar** na lupa, a peça que casa aparece na frente e fica **destacada** — e a busca passou
  a ignorar acento/maiúsculas. (2) Ao editar uma revisão: campo **Observações** (abaixo do orçamento),
  botão **Limpar** todas as peças, e um **campo de preço** ao adicionar cada peça. (3) O **leitor de foto**
  agora **descarta** linhas de dado pessoal (nome, endereço, CEP, CPF/CNPJ, telefone, e-mail). (4) No tema
  **bege**, os **botões redondos** (média, calibragem, etc.) agora usam tom escuro para dar contraste.

- **2026-08-16 — v0.13.3.** **Mais contraste no tema bege.** Os **ícones** coloridos (calendário da
  média, tanque do abastecimento, ícones de revisão/FIPE/lembrete, "feito" verde, etc.) e alguns textos
  que ainda ficavam apagados no fundo claro agora escurecem para dar contraste — completa o ajuste da
  v0.13.2. Botões redondos e temas escuros seguem intactos.

- **2026-08-16 — v0.13.2.** **Legibilidade no tema Madeira (bege) + calibragem menor.** (1) Caixa da
  **calibragem recomendada** ficou mais baixa (fonte e espaçamento reduzidos). (2) No tema bege, os
  números coloridos (verde da média, teal da calibragem, roxo da FIPE, etc.) agora **escurecem** para dar
  contraste — antes sumiam no fundo claro. (3) Ainda no bege, a **caixa do carro principal** teve as cores
  invertidas: fundo bege mais escuro e os quadrinhos de info (odômetro, FIPE, previsão…) em bege claro.

- **2026-08-15 — v0.13.1.** **Correção:** os **botões redondos** ("O que você quer registrar?") sumiam
  na tela inicial quando havia carro cadastrado — um erro de layout na faixa de "outros carros" derrubava
  o conteúdo abaixo. Voltaram ao normal (Abastecimento, Consumo, Revisões, FIPE, Calibragem, Lembretes).

- **2026-08-15 — v0.13.0.** **Temas, tamanho de fonte e idiomas.** (1) 4 **temas** (Âmbar, Azul, Expresso,
  Madeira) e **4 tamanhos de fonte** nas Configurações → Aparência. (2) **Inglês e Espanhol** (Config →
  Idioma). (3) Home: os **outros carros** viraram cartões meia-largura abaixo do principal; o carro
  principal mostra **marca em cima e modelo embaixo** (lê o modelo completo); revisão vencida vira um
  **⚠ centralizado**. (4) Revisões: mais itens sugeridos (geometria, balanceamento, cambagem, bieleta,
  bucha, polia, rolamento diant./tras.); em Programar, "a cada km" vem antes de "fazer no km". (5)
  Orçamento: botão **Limpar** e uma **lupa** para achar itens importados por foto. (6) Ajustes finos de
  layout (caixa de calibragem menor, fonte da média geral).

- **2026-08-14 — v0.12.0.** **Até 3 carros!** Na tela inicial, os chips no topo trocam de carro; toque em
  **"+ Carro"** para adicionar. Cada carro tem os **seus** abastecimentos, revisões, lembretes,
  calibragem e estatísticas (odômetro, km/mês, FIPE, previsão) — o carro selecionado é o que aparece.
  Dá para **excluir** um carro no "Meu carro". (Seus dados atuais viram o 1º carro automaticamente.)

- **2026-08-14 — v0.11.0.** (1) Quando a revisão passou da data, o título vira **"Sua revisão pode estar
  vencida"** e o rótulo da data **"estava prevista"**. (2) A **calibragem recomendada** agora é definida
  **na tela de Calibragem** (saiu do cadastro do carro), com botões **− / +** para ajustar a pressão dos
  pneus dianteiros/traseiros. *(Multi-carro — até 3 — vem na próxima.)*

- **2026-08-14 — v0.10.2.** **Previsão de data da revisão refinada** (a seu pedido): a data = **data da
  última revisão + o tempo para rodar um intervalo** no seu **ritmo médio dos últimos 12 meses** (assim
  não erra quando o odômetro está desatualizado). O card mostra **Alvo (km) + Previsão (data) + média/mês**.

- **2026-08-14 — v0.10.1.** (1) **Excluir abastecimento e revisão** por botão (lixeira) na tela de
  edição — além do arrastar. (2) No abastecimento, **todos os campos são opcionais** (odômetro, litros,
  preço). (3) **Data da próxima revisão corrigida**: o **alvo em km** continua sendo a última revisão +
  o intervalo do **cadastro** (fixo); o que melhorou foi a **previsão de data**, agora calculada pelo km
  dos **últimos 12 meses juntando abastecimentos E revisões** (antes usava janela curta e só
  abastecimentos).
- **2026-08-14 — v0.9.0.** (1) No histórico de abastecimento, o **nome do posto** aparece pequeno
  **acima do valor**. (2) Ao lançar abastecimento, o app **sugere os postos** que você já usou; (3) em
  revisões, **sugere a oficina** já usada; (4) no registro de revisão, **sugestões de peças** (como no
  Programar). (5) A **"próxima revisão"** (e a média de 12 meses) foi para a aba **Programar**.
- **2026-08-14 — v0.8.1.** Lista de itens para programar melhorada (**amortecedores dianteiros/
  traseiros**, **lâmpadas**, **filtro pressurizado**). Na tela inicial, os cartões agora são
  **clicáveis**: **Calibragem** abre a tela de calibragem e **Prev. revisão** abre a aba **Programar**
  (os outros também levam à tela relacionada).
- **2026-08-14 — v0.8.0.** (1) No **abastecimento**, escolha **“informar preço/litro”** (calcula o
  total) ou **“informar valor total”** (calcula o preço/litro). (2) Na **próxima revisão**, aparece a
  **média de km/mês dos últimos 12 meses**. (3) Botão do cadastro renomeado para **“Pesquisar carro”**.
  (4) Removido o desenho do carro da tela inicial.
- **2026-08-14 — v0.7.0.** (1) **Ler foto do orçamento (OCR)** — em *Revisões → Registrar → “Ler foto”*,
  fotografe (ou escolha da galeria) e o app **transcreve**, separa **item × valor** e preenche os itens
  + total (grátis, offline, no aparelho). (2) **Cadastro do carro só pela FIPE**, com **busca (lupa)**
  em marca/modelo/ano — sem rolar listas gigantes. (3) **Tela inicial** sem informação repetida: agora
  mostra **odômetro, km no mês, combustível no mês, FIPE, última calibragem e previsão de revisão**.
  (4) **Logo maior** no ícone.
- **2026-08-13 — v0.5.0.** (1) No **Cadastrar veículo** agora tem **“Preencher pela tabela FIPE”** —
  busca marca/modelo/ano/combustível ali dentro do cadastro; (2) **logo/ícone um pouco maior**.
- **2026-08-13 — v0.4.0.** (1) **Ícone novo** (seu logo, âmbar mais forte) e o app ficou **âmbar** como
  os irmãos; (2) em **Minha FIPE**, o botão **“Usar como meu carro”** já cadastra marca/modelo/ano/
  combustível (só a placa é manual); (3) **Revisões** — aba **Programar virou a 1ª**, cada item aceita
  **km-alvo** e **frequência (a cada X km)**, com **sugestões** (digite “óleo” → “Óleo do motor”) e
  **previsão de data**; (4) a **próxima revisão** agora estima a **data provável** pelo seu ritmo de
  rodagem (km dos abastecimentos).
- **2026-08-13 — v0.3.0.** Nuvem ligada: em Configurações, **entre com Google** → seus dados
  (abastecimentos, revisões, lembretes…) passam a **sincronizar** e sobrevivem à troca de celular.
- **2026-08-13 — v0.2.1.** Notificações: em Configurações, ligue "Avisar sobre vencimentos e revisão"
  (pede permissão) → o app te avisa no dia e 3 dias antes de cada lembrete, e quando a próxima
  revisão se aproxima.
- **2026-08-13 — v0.1.0 (primeira versão).** Home com 6 atalhos redondos; Abastecimento (com total
  ao vivo e gasto do mês); Consumo/Média automática (km/L) + calculadora cidade/rodovia + km do mês;
  Revisões (histórico buscável pela lupa + lista "a programar" + estimativa da próxima); Minha FIPE
  (consulta por marca/modelo/ano ou valor manual); Calibragem (pressão recomendada + registro);
  Lembretes (IPVA/seguro/etc. com "faltam X dias"). Tudo salvo no aparelho.
