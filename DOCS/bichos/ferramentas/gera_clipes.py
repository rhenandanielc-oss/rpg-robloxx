# gera_clipes (28/12): escreve <Id>_Clipes.luau a partir do clipes.json do pacote final e dos numeros publicados.
#   python gera_clipes.py Urso ids.json          escreve o arquivo (ids.json = { "Andar": "123", ... } vindo de _G.PC.feitos.Urso)
#   python gera_clipes.py Urso                   so confere: nomes usados no codigo x nomes do pacote
import json, re, sys, pathlib
R = pathlib.Path(__file__).resolve().parents[3]; an = sys.argv[1]
d = json.load(open(R / f'BLENDER/Criaturas/Envio_2712/{an}/envio/clipes.json', encoding='utf8'))
m = d.get('movimentos') or d['clipes']; alvo = R / f'DOCS/bichos/src/replicado/{an}_Clipes.luau'
velho = alvo.read_text(encoding='utf8'); nomes_velhos = re.findall(r'^\t(\w+) = \{', velho, re.M)
# apelidos que o codigo usa e o pacote nao tem com esse nome
LOBO = {'SentadoParado': 'Sentado', 'Mordida1Mov': 'Mordida1_Corrida', 'Mordida2Mov': 'Mordida2_Corrida'}
for p in ('AndarCurva', 'AndarCurvaFechada', 'TroteCurva', 'TroteCurvaFechada', 'CorridaCurva', 'CorridaCurvaFechada'): LOBO[p + 'D'] = p + 'Direita'; LOBO[p + 'E'] = p + 'Esquerda'
EXTRA = {'Serpente': {'Repouso': 'NadoParado'}, 'Leviata': {'Repouso': 'NadoParado'}, 'LoboArtico': LOBO}.get(an, {})
if len(sys.argv) > 3: EXTRA.update(json.loads(sys.argv[3]))
usa = set()
for f in list((R / f'DOCS/bichos/src/servidor/Bichos_Mundo/Especies/{an}').glob('*.luau')) + list((R / 'DOCS/bichos/src/servidor/Bichos_Mundo/Base').glob('*.luau')):
    t = re.sub(r'--[^\n]*', '', f.read_text(encoding='utf8'))
    for s in re.findall(r'"([A-Z]\w+)"', t):
        if s in nomes_velhos: usa.add(s)
falta = sorted(s for s in usa if s not in m and s not in EXTRA)
print(an, 'pacote', len(m), 'usados no codigo', len(usa), 'FALTAM', falta); print('do pacote, sem uso direto:', sorted(k for k in m if k not in usa and not re.search(r'_(Filhote|Jovem|PreAdulto)$', k)))
if len(sys.argv) < 3: sys.exit()
ids = json.load(open(sys.argv[2], encoding='utf8')); linhas = []; sem = []
def linha(nome, orig):
    v = m[orig]; base = v.get('igual_a') or orig; i = ids.get(base) or ids.get(f'{an}_{base}')
    if not i: sem.append(nome); return
    laco = v.get('laco', v.get('loop')); parcial = 'Mov' in nome or 'Andando' in nome
    linhas.append(f'\t{nome} = {{ id = "rbxassetid://{i}", dur = {v["dur"]:.3f}, loop = {str(bool(laco)).lower()}{", cabeca = true" if parcial else ""} }},')
for k in sorted(m): linha(k, k)
for k, o in EXTRA.items(): linha(k, o)
if sem or falta: print('SEM NUMERO', sem, 'FALTAM', falta); sys.exit(1)
alvo.write_text(f'-- {an}_Clipes: movimentos do pacote final (numero publicado, duracao, se repete). Gerado por DOCS/bichos/ferramentas/gera_clipes.py.\nreturn {{\n' + '\n'.join(sorted(linhas)) + '\n}\n', encoding='utf8', newline='\n'); print('escrito', len(linhas))
