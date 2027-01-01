---
name: ponte-carlog
description: Lança, corrige, apaga ou consulta no app CarLog, pelo chat, abastecimentos, calibragens, revisões e reparos feitos (histórico), trocas programadas e lembretes (IPVA, seguro, licenciamento, multa), usando a ponte com a VPS. O abastecimento entra de uma vez no CarLog e, como gasto, no Nestwallet. Usar quando o dono pedir para registrar ou mexer nisso ("abasteci 200 reais, 34 litros, km 48690", "troquei o óleo hoje, 250 reais", "programa a correia para daqui a 10 mil km", "me lembra do IPVA dia 15", "já paguei o seguro") ou perguntar quanto gastou, quando foi a última troca ou o que vence. Não usar para FIPE, cadastro de carros ou configurações (o dono faz no app), nem para mudar o código da ponte.
---

# Ponte do CarLog — pedidos do dono

Fonte da verdade: `/root/carlog_app/ponte/LEIA-ME.md` e `AGENTS.md` §6. Se divergir, vale o AGENTS (e conserte esta skill).

**Portão:** comando enfileirado é **real** e vale na próxima puxada; não há "desfazer" pela caixa. Se o pedido for ambíguo (qual carro? qual abastecimento?), perguntar antes. Nunca mostrar o código de conexão/chave sem o dono pedir.

1. `cd /opt/carlog-ponte && ./consulta.py ultimos 10` (ou `calibragens`, `servicos [busca=óleo]`, `programar`, `lembretes`, `veiculos`). A foto é da **última puxada**: dizer a data dela.
2. Um comando: `./carlog.py TIPO add|edit|del …`, com TIPO = `abast`, `calib`, `serv` (histórico), `prog` (programar) ou `lemb` (uso completo: `./carlog.py` sem argumentos). Alvo de edit/del = a **ref** de 6 letras da consulta.
3. Dizer o que vai mudar e pedir para **puxar a tela inicial do app para baixo**.
4. Depois: `./carlog.py resultados` (o id impresso no passo 2; `ok` + `msg`). Só então dizer "feito".

## Revisão, programar e lembrete (app v0.55.0+; pedido do dono, 01/01/2027)
- **"Troquei o óleo hoje, 250 reais"** → `./carlog.py serv add - DATA itens="Óleo do motor" custo=250 [odometro=…] [oficina=…]`. Peça com preço: `itens="Óleo do motor; Filtro de óleo@45,90"`. Usar os nomes do catálogo do app (`app/lib/features/revisoes/itens_sugeridos.dart`).
  Quilometragem: se ele não disser, lançar sem e dizer que faltou; é dela que sai a próxima revisão. `tipo=reparo` quando não é revisão (pneu, lâmpada, freio, bateria); na dúvida, perguntar.
  Ver antes em `programar` se havia essa troca programada: se sim, também `prog edit REF feito=sim`.
  O valor do serviço vai **só para o CarLog**: ele ainda não decidiu se também entra no Nestwallet.
- **"Programa a correia para daqui a 10 mil km"** → `./carlog.py prog add - peca="Correia dentada" daqui=10000` (ou `km=` exato; `cada=` se repete). O aviso vem ligado.
- **"Me lembra do IPVA dia 15, 900 reais"** → `./carlog.py lemb add - ipva DATA valor=900 [repete=anual]`. **"Já paguei"** → `lemb edit REF pago=sim`.
- "nada foi posto na caixa: … app anterior à v0.55.0" = ele precisa atualizar o CarLog e puxar a tela uma vez.

## Abastecimento = dois aplicativos (pedido do dono, 23/12/2026)
"Abasteci 200 reais, 34 litros, km 48.690" → o valor vai para os **dois**; quilometragem, litros e posto, só para o CarLog.
1. Data = hoje em Brasília, se ele não disser. Carro `-` (o selecionado), se ele não disser.
2. CarLog precisa de **dois** entre litros, preço do litro e total. Veio só o valor? Uma pergunta curta: "quantos litros, ou qual o preço do litro?". Não estimar. Se ele não souber: lançar o valor só no Nestwallet e a quilometragem (se veio) no CarLog, e dizer isso.
3. Conferir se já não está lançado: `cd /opt/nestwallet-ponte && ./consulta.py busca gasolina` e `./consulta.py ultimos 3` do CarLog (mesma data e valor = perguntar).
4. `cd /opt/carlog-ponte && ./carlog.py abast add - DATA odometro=48690 litros=34 total=200 [posto=…]`
5. `cd /opt/nestwallet-ponte && ./nest.py add despesa Carro Gasolina 200,00 DATA "Posto"` (categoria onde ele sempre lança; conferir com a busca do passo 3).
6. Responder numa mensagem só, com o que entrou em cada um, e pedir para **puxar a tela para baixo nos dois aplicativos**.
Corrigir ou apagar um abastecimento: se mudar valor ou data (ou apagar), fazer nos dois; só litros, km ou posto, apenas no CarLog. No fim, `resultados` nos dois.

**Armadilhas:** app sem a v0.53.0 (ou sem o código de conexão) não aplica nada; comando de edit/del por ref errada falha sem mexer. O dono pode pedir só dois dos três entre litros/preço/total: o terceiro é calculado.
