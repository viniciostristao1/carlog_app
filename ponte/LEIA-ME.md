# Ponte chat → CarLog (manual para qualquer IA)

O dono pede em português no chat ("abasteci 40 litros", "corrige o odômetro de ontem", "apaga a calibragem de segunda") e a IA atende por aqui, **na VPS**. Escopo: **abastecimentos** (data, odômetro, litros, preço, total, tanque cheio, posto, combustível, obs, ignorar no cálculo), **calibragens de pneu** (data, dianteira, traseira, obs) e, com o app v0.55.0 ou mais novo, **histórico de revisões e reparos** (`serv`), **trocas programadas** (`prog`) e **lembretes** (`lemb`). FIPE, cadastro dos carros e configurações ficam fora (o dono faz no app).
Ele é leigo: linguagem simples, faça o pedido e diga o que ele precisa fazer (quase sempre: **puxar a tela inicial para baixo**).

## Como funciona
```
chat (IA) ──carlog.py──▶ caixa na VPS ◀──GET /pendentes── app (só quando o dono puxa a Home)
                                       ◀──POST /feito ──── resultado de cada comando
chat (IA) ◀─consulta.py── extrato.json ◀──POST /extrato── app (a cada puxada, depois de aplicar)
```
Nada roda sozinho (mesma regra do Nestwallet: sem polling, sem envio automático). O chat **não** escreve no celular: só enfileira. O app grava pelos repositórios normais, então a nuvem (Firestore) acompanha.

## Passo a passo de um pedido
1. `cd /opt/carlog-ponte`
2. **Consulta:** `./consulta.py ultimos 10` / `calibragens` / `servicos [busca=óleo]` / `programar` / `lembretes` / `veiculos` / `resumo AAAA-MM [CARRO]` — **diga de quando é a foto** (o que mudou no app depois da última puxada não está nela).
3. **Alteração:** um comando `./carlog.py …` (uso completo: `./carlog.py` sem argumentos). `add|edit|del` de `abast`, `calib`, `serv`, `prog` e `lemb`. Alvo de `edit`/`del` = a **ref** de 6 letras que a consulta mostra. Pedido ambíguo (qual carro? qual abastecimento?) → pergunte.
4. Diga o que vai mudar e peça para **puxar a tela inicial para baixo**.
5. Depois: `./carlog.py resultados` (id impresso no passo 3; `ok` + `msg`). Só então afirme que foi feito.

⚠️ Comando enfileirado é **real** e vale na próxima puxada. Não existe "desfazer" pela caixa (para tirar um comando ainda não aplicado, edite `cmds` em `/var/lib/carlog-ponte/estado.json`, mantendo dono `carlogponte` e modo 640). Não enfileire teste no banco do dono.
Regras do app: dois entre litros, preço e total bastam (o terceiro é calculado); campo vazio (`odometro=`) apaga o valor; pressão entre 5 e 80 psi; data não pode ser futura (+1 dia); "carro" = apelido, placa ou modelo, ou `-` para o carro selecionado no app; repetir um comando já aplicado não duplica.

**Serviço, programar e lembrete (v0.55.0+):**
- Peças em `itens="Óleo do motor; Filtro de óleo@45,90"` (preço opcional após o `@`). Usar os nomes do catálogo (`app/lib/features/revisoes/itens_sugeridos.dart`), que dão o ícone certo no app. `itens=` na edição troca a lista inteira.
- `tipo=revisao` (padrão) conta para a próxima revisão; `tipo=reparo` fica só no histórico (pneu, lâmpada, freio).
- `prog`: `km=` é o odômetro em que vence; `daqui=` soma ao último odômetro registrado. Com `avisar=sim` (padrão) o app cria o lembrete ligado ao item; `feito=sim` resolve esse lembrete. Marcar como feito **não** lança no histórico: são dois comandos (`serv add` e `prog edit ID feito=sim`).
- `lemb edit ID pago=sim` é o "Já paguei": mensal/anual vai para o próximo período. Lembrete "(da Programar)" se muda pelo item, não por ele.
- Com app antigo o `carlog.py` recusa esses comandos (a foto sem `lembretes` denuncia a versão), porque o app responderia "comando desconhecido" e consumiria o pedido.

## Abastecimento também é gasto no Nestwallet
Pedido do dono (23/12/2026): um pedido de abastecimento no chat lança no CarLog (km, litros, valor, posto) **e** no Nestwallet (só o valor, em Carro → Gasolina). São dois comandos em duas caixas; nenhum app fala com o outro. Passo a passo e o que fazer quando faltam os litros: skill `ponte-carlog`. O que ele lança **pelo app** entra só naquele app.

## Peças
- **App** (v0.53.0+): `app/lib/services/ponte.dart` e `ponte_manutencao.dart` (aplicam os comandos; testes em `app/test/ponte_test.dart`), cartão em Configurações → "Ponte com o chat" (`features/config/ponte_card.dart`) e puxar-para-baixo na Home.
- **Servidor** (esta pasta é a fonte; `/opt/carlog-ponte/` é a cópia em uso): `servidor.py` (stdlib), serviço systemd `carlog-ponte` (`carlog-ponte.service`; usuário `carlogponte`, 127.0.0.1:8094, MemoryMax 64M), rota `/carlog/*` no Caddy da VPS (só HTTPS; o mesmo Caddy atende outros apps: não mexa nas outras rotas; backup `Caddyfile.bak-20261221-carlog-ponte`). Rotas: `GET /saude` (sem chave), `GET /pendentes`, `POST /feito`, `POST /extrato` (Bearer). Dados em `/var/lib/carlog-ponte/` (`estado.json`, `extrato.json`).
- **Mudou o servidor?** edite aqui, `cp ponte/*.py /opt/carlog-ponte/`, `systemctl restart carlog-ponte`, confira `curl <endereço>/saude`. Operação nova = `ponte.dart` + teste + `carlog.py` + este manual (app antigo responde "comando desconhecido" e consome o comando).

## Segredos (repo PÚBLICO)
- **O endereço e a chave não estão no repo.** Ficam em `/opt/carlog-ponte/.env` (`PONTE_URL`, `PONTE_TOKEN`) e, no celular, no "código de conexão" (`endereço|chave`) que o dono cola em Configurações; no app ele fica só no aparelho (fora do backup e da nuvem).
- `./carlog.py codigo` imprime o código: **só se o dono pedir** (ex.: celular novo); nunca em arquivo do repo, commit ou memória. Trocar a chave = mudar `PONTE_TOKEN` no `.env`, `systemctl restart carlog-ponte` e colar o código novo no app.
- **Privacidade:** o texto lido da nota fiscal (`textoBruto`) não sobe na foto: pode ter nome, CPF e endereço. A foto tem dado real do carro do dono; não copie valores para arquivo do repo, commit ou memória. Testes do repo usam dados fictícios.
- Desligar: "Desconectar" no app e/ou `systemctl disable --now carlog-ponte`.
