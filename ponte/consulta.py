#!/usr/bin/env python3
"""Consulta (só leitura) à foto que o app mandou na última puxada. Diga sempre DE QUANDO é a foto.
  consulta.py info
  consulta.py veiculos
  consulta.py ultimos [N] [CARRO]        (abastecimentos, com a REF para editar/apagar)
  consulta.py calibragens [N] [CARRO]
  consulta.py resumo [AAAA-MM|AAAA] [CARRO]   (gasto, litros, preço médio, km/L aproximado)"""
import json, os, sys, time
os.environ['TZ'] = 'America/Sao_Paulo'; time.tzset()  # a VPS está em UTC
X = os.environ.get('PONTE_EXTRATO', '/var/lib/carlog-ponte/extrato.json')
try: d = json.load(open(X))
except Exception: sys.exit('ainda não há foto: peça ao dono para puxar a tela inicial do app para baixo')
quando = time.strftime('%d/%m/%Y %H:%M', time.localtime(d.get('atualizado', 0)))
V = {v['id']: v for v in d['veiculos']}
primeiro = d['veiculos'][0]['id'] if d['veiculos'] else None


def dono(x): return x.get('veiculoId') or primeiro


def carro(q):
    if not q: return None
    q = q.lower()
    r = [v for v in d['veiculos'] if q in f"{v['apelido']} {v.get('modelo', '')} {v.get('marca', '')}".lower()]
    if len(r) != 1: sys.exit(f'carro "{q}": ' + ('nenhum' if not r else 'mais de um'))
    return r[0]['id']


def filtra(itens, cid): return [x for x in itens if cid is None or dono(x) == cid]
def br(x, c=2): return '—' if x is None else f'{x:,.{c}f}'.replace(',', 'X').replace('.', ',').replace('X', '.')


a = sys.argv[1:] or ['info']
cmd, rest = a[0], a[1:]
if cmd == 'info':
    print(f"foto de {quando}; {len(d['veiculos'])} carro(s); {len(d['abastecimentos'])} abastecimentos; {len(d['calibragens'])} calibragens")
elif cmd == 'veiculos':
    for v in d['veiculos']:
        print(f"{v['apelido']} ({v.get('marca', '')} {v.get('modelo', '')}) pressão recomendada D {br(v.get('pressaoDianteira'), 1)} / T {br(v.get('pressaoTraseira'), 1)} psi{'  [selecionado]' if v.get('selecionado') else ''}")
elif cmd in ('ultimos', 'calibragens'):
    n = int(rest[0]) if rest and rest[0].isdigit() else 10
    cid = carro(next((x for x in rest if not x.isdigit()), None))
    itens = sorted(filtra(d['abastecimentos' if cmd == 'ultimos' else 'calibragens'], cid), key=lambda x: x['data'], reverse=True)[:n]
    for x in itens:
        nome = V.get(dono(x), {}).get('apelido', '?')
        if cmd == 'ultimos':
            print(f"{x['data'][:10]} ref {x['ref']} {nome}: odômetro {br(x.get('odometro'), 0)}, {br(x.get('litros'))} L a R$ {br(x.get('precoLitro'), 3)} = R$ {br(x['total'])}"
                  f"{'' if x.get('tanqueCheio', True) else ' (parcial)'}{' [ignorado]' if x.get('ignorado') else ''} {x.get('posto', '')} {x.get('observacao', '')}".rstrip())
        else:
            print(f"{x['data'][:10]} ref {x['ref']} {nome}: D {br(x.get('pressaoDianteira'), 1)} / T {br(x.get('pressaoTraseira'), 1)} psi {x.get('observacao', '')}".rstrip())
elif cmd == 'resumo':
    per = next((x for x in rest if x[:2] == '20'), '')
    cid = carro(next((x for x in rest if x[:2] != '20'), None))
    its = [x for x in filtra(d['abastecimentos'], cid) if x['data'].startswith(per)]
    tot = sum(x['total'] for x in its); lit = sum(x.get('litros') or 0 for x in its)
    print(f"{per or 'tudo'}: {len(its)} abastecimento(s), R$ {br(tot)}, {br(lit)} L, preço médio R$ {br(tot / lit if lit else None, 3)}")
    cheios = sorted([x for x in filtra(d['abastecimentos'], cid) if x.get('odometro') and x.get('tanqueCheio', True) and not x.get('ignorado') and x.get('litros')], key=lambda x: x['odometro'])
    seg = [(b['odometro'] - a_['odometro'], b['litros']) for a_, b in zip(cheios, cheios[1:]) if b['odometro'] > a_['odometro']]
    if seg: print(f"km/L aproximado (tanque cheio a tanque cheio, todo o histórico): {br(sum(k for k, _ in seg) / sum(l for _, l in seg))}")
else: sys.exit(__doc__)
print(f'(foto de {quando})')
