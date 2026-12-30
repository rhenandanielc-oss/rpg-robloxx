# junta_ids (28/12): le os resultados desta conversa e guarda os numeros dos arquivos enviados em DOCS/bichos/ids/ (modelos.json, <Id>_tex.json, <Id>_clipes.json)
import json, re, sys, pathlib
R = pathlib.Path(__file__).resolve().parents[3]; D = R / 'DOCS/bichos/ids'; f = open(sys.argv[1], 'rb'); f.seek(0, 2); f.seek(max(0, f.tell() - 12_000_000)); linhas = f.read().decode('utf8', 'ignore').split('\n')[1:]
txt = []
def anda(x):
    if isinstance(x, str): txt.append(x)
    elif isinstance(x, dict): [anda(v) for v in x.values()]
    elif isinstance(x, list): [anda(v) for v in x]
for l in linhas:
    if '"tool_result"' in l:
        try: anda(json.loads(l).get('message'))
        except Exception: pass
T = '\n'.join(txt); mod = json.loads((D / 'modelos.json').read_text()) if (D / 'modelos.json').exists() else {}
for i, n in re.findall(r'"assetId":"(\d+)","displayName":"(\w+)"', T):
    if '_' in n and n.split('_')[0] in ('Urso', 'LoboArtico', 'Cerbero', 'Lagarto', 'Serpente', 'Leviata', 'Wyvern', 'Dragoes', 'Glacial', 'Montanhas', 'Sombrio'): a, k = n.split('_', 1); mod.setdefault(a, {})[k] = int(i)
(D / 'modelos.json').write_text(json.dumps(mod, indent=1))
for a, tipo, corpo in re.findall(r'#(\w+) (tex|clipes) (\{[^}]*\})', T):
    p = D / f'{a}_{tipo}.json'; v = json.loads(p.read_text()) if p.exists() else {}; v.update(json.loads(corpo)); p.write_text(json.dumps(v, indent=0)); print(a, tipo, len(v))
print({a: len(v) for a, v in mod.items()})
