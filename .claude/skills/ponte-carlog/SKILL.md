---
name: ponte-carlog
description: Lança, corrige, apaga ou consulta abastecimentos e calibragens de pneus do app CarLog pelo chat, usando a ponte com a VPS. Usar quando o dono pedir para registrar ou mexer em abastecimento, odômetro, litros, preço ou calibragem ("abasteci 40 litros", "corrige o odômetro", "apaga a calibragem de ontem") ou perguntar quanto gastou. Não usar para revisões, lembretes, FIPE, carros ou configurações (o dono faz no app), nem para mudar o código da ponte.
---

# Ponte do CarLog — pedidos do dono

Fonte da verdade: `/root/carlog_app/ponte/LEIA-ME.md` e `AGENTS.md` §6. Se divergir, vale o AGENTS (e conserte esta skill).

**Portão:** comando enfileirado é **real** e vale na próxima puxada; não há "desfazer" pela caixa. Se o pedido for ambíguo (qual carro? qual abastecimento?), perguntar antes. Nunca mostrar o código de conexão/chave sem o dono pedir.

1. `cd /opt/carlog-ponte && ./consulta.py ultimos 10` (ou `calibragens`, `veiculos`). A foto é da **última puxada**: dizer a data dela.
2. Um comando: `./carlog.py abast add|edit|del …` ou `calib add|edit|del …` (uso completo: `./carlog.py` sem argumentos). Alvo de edit/del = a **ref** de 6 letras da consulta.
3. Dizer o que vai mudar e pedir para **puxar a tela inicial do app para baixo**.
4. Depois: `./carlog.py resultados` (o id impresso no passo 2; `ok` + `msg`). Só então dizer "feito".

**Armadilhas:** app sem a v0.53.0 (ou sem o código de conexão) não aplica nada; comando de edit/del por ref errada falha sem mexer. O dono pode pedir só dois dos três entre litros/preço/total: o terceiro é calculado.
