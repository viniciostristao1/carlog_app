---
name: ponte-carlog
description: Lança, corrige, apaga ou consulta abastecimentos e calibragens de pneus do app CarLog pelo chat, usando a ponte com a VPS. O abastecimento entra de uma vez no CarLog e, como gasto, no Nestwallet. Usar quando o dono pedir para registrar ou mexer em abastecimento, odômetro, litros, preço ou calibragem ("abasteci 200 reais, 34 litros, km 48690", "corrige o odômetro", "apaga a calibragem de ontem") ou perguntar quanto gastou. Não usar para revisões, lembretes, FIPE, carros ou configurações (o dono faz no app), nem para mudar o código da ponte.
---

# Ponte do CarLog — pedidos do dono

Fonte da verdade: `/root/carlog_app/ponte/LEIA-ME.md` e `AGENTS.md` §6. Se divergir, vale o AGENTS (e conserte esta skill).

**Portão:** comando enfileirado é **real** e vale na próxima puxada; não há "desfazer" pela caixa. Se o pedido for ambíguo (qual carro? qual abastecimento?), perguntar antes. Nunca mostrar o código de conexão/chave sem o dono pedir.

1. `cd /opt/carlog-ponte && ./consulta.py ultimos 10` (ou `calibragens`, `veiculos`). A foto é da **última puxada**: dizer a data dela.
2. Um comando: `./carlog.py abast add|edit|del …` ou `calib add|edit|del …` (uso completo: `./carlog.py` sem argumentos). Alvo de edit/del = a **ref** de 6 letras da consulta.
3. Dizer o que vai mudar e pedir para **puxar a tela inicial do app para baixo**.
4. Depois: `./carlog.py resultados` (o id impresso no passo 2; `ok` + `msg`). Só então dizer "feito".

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
