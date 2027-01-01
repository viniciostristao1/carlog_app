#!/usr/bin/env python3
"""CLI local da ponte do CarLog (usado pelo Claude no chat). Datas AAAA-MM-DD; números 45,90 ou 45.9.
CARRO = apelido, placa ou modelo (ou "-" para o carro selecionado no app). ID = referência de 6 letras do
extrato (consulta.py ultimos) ou o id inteiro. Campo vazio ("odometro=") apaga o valor.

  carlog.py abast add CARRO DATA [odometro=N] [litros=N] [preco=N] [total=N] [cheio=sim|nao] [posto=T] [comb=T] [obs=T]
     (dois entre litros, preco e total bastam: o terceiro é calculado)
  carlog.py abast edit ID campo=valor ...   (campos: data odometro litros preco total cheio posto comb obs ignorado)
  carlog.py abast del ID
  carlog.py calib add CARRO DATA [dianteira=N] [traseira=N] [obs=T]
  carlog.py calib edit ID campo=valor ...   (campos: data dianteira traseira obs)
  carlog.py calib del ID
  carlog.py serv add CARRO DATA itens="PEÇA; PEÇA@PREÇO" [odometro=N] [custo=N] [oficina=T] [tipo=revisao|reparo] [titulo=T] [obs=T]
     (histórico: o que já foi feito; tipo=revisao, o padrão, conta para a próxima revisão)
  carlog.py serv edit ID campo=valor ...    (itens= troca a lista inteira)
  carlog.py serv del ID
  carlog.py prog add CARRO peca=T [km=N | daqui=N] [cada=N] [avisar=sim|nao]
     (programar: km = odômetro em que vence; daqui = km a partir do atual; cada = frequência em km)
  carlog.py prog edit ID campo=valor ...    (campos: peca km daqui cada avisar feito)
  carlog.py prog del ID
  carlog.py lemb add CARRO TIPO DATA [hora=HH:MM] [valor=N] [repete=nao|mensal|anual] [titulo=T] [obs=T]
     (TIPO: ipva seguro licenciamento multa revisao pedagio estacionamento outro; outro exige titulo)
  carlog.py lemb edit ID campo=valor ...    (campos: tipo data hora valor repete titulo obs pago; pago=sim = "já paguei")
  carlog.py lemb del ID
     (serv, prog e lemb: só com o app v0.55.0 ou mais novo)
  carlog.py list | resultados
  carlog.py codigo     (imprime o código de conexão que o dono cola no app: SEGREDO, só se ele pedir)"""
import fcntl, json, os, shutil, sys, time, uuid
E = os.environ.get('PONTE_ESTADO', '/var/lib/carlog-ponte/estado.json')
X = os.environ.get('PONTE_EXTRATO', '/var/lib/carlog-ponte/extrato.json')


def trava(fn):
    with open(E + '.lock', 'a') as lk:
        fcntl.flock(lk, fcntl.LOCK_EX)
        try: est = json.load(open(E))
        except Exception: est = {}
        est.setdefault('cmds', []); est.setdefault('resultados', [])
        r = fn(est)
        json.dump(est, open(E + '.tmp', 'w'), ensure_ascii=False)
        os.replace(E + '.tmp', E); os.chmod(E, 0o640)
        try: shutil.chown(E, 'carlogponte', 'carlogponte')
        except Exception: pass
        return r


KM = {'odometro', 'km', 'daqui', 'cada'}  # 12.345 é doze mil
NUM = KM | {'litros', 'preco', 'total', 'dianteira', 'traseira', 'custo', 'valor'}
BOOL = {'cheio', 'ignorado', 'avisar', 'feito', 'pago'}
ALIAS = {'comb': 'combustivel'}


def valor(k, v):
    if v == '': return ''
    if k in KM and __import__('re').fullmatch(r'\d{1,3}(\.\d{3})+', v): return float(v.replace('.', ''))  # 12.345 km
    if k in NUM: return float(v.replace('.', '').replace(',', '.')) if ',' in v else float(v)
    if k in BOOL: return v.lower() in ('sim', 's', 'true', '1') if v.lower() in ('sim', 's', 'true', '1', 'nao', 'não', 'n', 'false', '0') else sys.exit(f'{k}: sim ou nao')
    return v


def kv(lista, permitidos):
    out = {}
    for x in lista:
        k, _, v = x.partition('=')
        k = ALIAS.get(k, k)
        if k not in permitidos: sys.exit(f'campo desconhecido "{k}" (use: {", ".join(sorted(permitidos))})')
        out[k] = valor(k, v)
    return out


a = sys.argv[1:]
if not a: sys.exit(__doc__)
if a[0] == 'codigo':
    env = dict(l.strip().split('=', 1) for l in open('/opt/carlog-ponte/.env') if '=' in l)
    print(f"{env['PONTE_URL']}|{env['PONTE_TOKEN']}"); sys.exit()
if a[0] in ('list', 'resultados'):
    est = trava(lambda e: json.loads(json.dumps(e)))
    print(json.dumps(est['cmds' if a[0] == 'list' else 'resultados'], ensure_ascii=False, indent=1)); sys.exit()
CAMPOS = {
    'abast': {'data', 'odometro', 'litros', 'preco', 'total', 'cheio', 'posto', 'combustivel', 'obs', 'ignorado'},
    'calib': {'data', 'dianteira', 'traseira', 'obs'},
    'serv': {'data', 'odometro', 'titulo', 'itens', 'custo', 'oficina', 'obs', 'tipo'},
    'prog': {'peca', 'km', 'daqui', 'cada', 'avisar', 'feito'},
    'lemb': {'tipo', 'data', 'hora', 'titulo', 'valor', 'repete', 'obs', 'pago'},
}
FIXOS = {'abast': ['data'], 'calib': ['data'], 'serv': ['data'], 'prog': [], 'lemb': ['tipo', 'data']}  # depois do CARRO, no add
if len(a) < 3 or a[0] not in CAMPOS or a[1] not in ('add', 'edit', 'del'): sys.exit(__doc__)
tipo, acao = a[0], a[1]
campos = CAMPOS[tipo]
if tipo in ('serv', 'prog', 'lemb'):  # app antigo consumiria o comando respondendo "comando desconhecido"
    try: novo_app = 'lembretes' in json.load(open(X))
    except Exception: novo_app = False
    if not novo_app: sys.exit('nada foi posto na caixa: a última foto é de um app anterior à v0.55.0. Peça ao dono para atualizar o CarLog e puxar a tela inicial para baixo uma vez')
op = f'{tipo}_{acao}'
if acao == 'add':
    fixos = FIXOS[tipo]
    resto = a[3 + len(fixos):]
    if len(a) < 3 + len(fixos) or any('=' in x for x in a[2:3 + len(fixos)]): sys.exit('faltou ' + ', '.join(['CARRO'] + [f.upper() for f in fixos]))
    cmd = {'op': op, 'veiculo': '' if a[2] == '-' else a[2], **dict(zip(fixos, a[3:])), **kv(resto, campos - set(fixos))}
    if tipo == 'serv' and not (cmd.get('itens') or cmd.get('titulo')): sys.exit('faltou itens= (ou titulo=)')
    if tipo == 'prog' and not cmd.get('peca'): sys.exit('faltou peca=')
elif acao == 'edit':
    novo = kv(a[3:], campos)
    if not novo: sys.exit('faltou campo=valor')
    cmd = {'op': op, 'alvo': a[2], 'novo': novo}
else:
    cmd = {'op': op, 'alvo': a[2]}
cmd.update(id=uuid.uuid4().hex[:12], criado=time.time())
if len(trava(lambda e: e['cmds'])) >= 200: sys.exit('caixa cheia')
trava(lambda e: e['cmds'].append(cmd))
print('na caixa:', cmd['id'])
