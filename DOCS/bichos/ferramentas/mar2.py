# mar2 (28/12): poe os movimentos novos do mar em <Id>_Clipes.luau (os antigos ficam com outro nome para uso na praia / subida calma) e escreve Mar_Batidas.luau (quando cada parte do corpo sai e bate na agua).
import json, re, pathlib
R = pathlib.Path(__file__).resolve().parents[3]; ids = json.load(open(R / 'DOCS/bichos/ids/Mar2_clipes.json')); saida = {}
GUARDA = {'Serpente': {k: k + 'T' for k in ('EspiralEntra', 'EspiralAperta', 'EspiralSolta', 'Correnteza', 'InvestidaFim')}, 'Leviata': {'Emergir': 'EmergirCalmo'}}
for an, L in ids.items():
    f = R / f'DOCS/bichos/src/replicado/{an}_Clipes.luau'; t = f.read_text(encoding='utf8'); linhas = dict((m.group(1), m.group(0)) for m in re.finditer(r'^\t(\w+) = \{.*$', t, re.M)); d = json.load(open(R / f'BLENDER/Criaturas/Envio_2712/{an}/envio/clipes_mar2.json', encoding='utf8')); d = d.get('clipes', d)
    for a, b in GUARDA[an].items():
        if b not in linhas: linhas[b] = linhas[a].replace(f'\t{a} =', f'\t{b} =')
    for n, i in L.items(): linhas[n] = f'\t{n} = {{ id = "rbxassetid://{i}", dur = {d[n]["dur"]:.3f}, loop = {str(bool(d[n]["loop"])).lower()} }},'
    f.write_text(t[:t.index('return {')] + 'return {\n' + '\n'.join(linhas[k] for k in sorted(linhas)) + '\n}\n', encoding='utf8', newline='\n')
    B = {}
    for n in L:
        c = d[n]; ev = []; imp = c.get('impacto')
        for b in c.get('batidas', []):
            if imp is not None and abs(b['t'] - imp) < 0.17: continue      # o poder ja desenha o proprio impacto
            ev.append((b['t'], b['frente'], -b['lado'], round(b['forca'], 2), False))
        for x in c.get('cruza_a_agua', []):
            if x['tipo'] == 'sai' and abs(x['vel_vertical']) > 9: ev.append((x['t'], x['frente'], -x['lado'], round(min(1, abs(x['vel_vertical']) / 60), 2), True))
        ev.sort(); fica = []
        for e in ev:
            if any(abs(e[0] - q[0]) < 0.08 and abs(e[1] - q[1]) < 7 and abs(e[2] - q[2]) < 9 and e[4] == q[4] for q in fica): continue
            fica.append(e)
        if fica and not c['loop']: B[n] = fica
    saida[an] = B; print(an, len(linhas), {k: len(v) for k, v in B.items()})
o = ['-- Mar_Batidas (28/12): quando e onde cada parte do corpo sai (sai = true) ou bate na agua em cada movimento do mar. t = segundos do movimento; f = studs a frente do meio do corpo, l = para a direita (adulto); g = forca 0 a 1. Gerado por DOCS/bichos/ferramentas/mar2.py.', 'return {']
for an, B in saida.items():
    o.append(f'\t{an} = {{')
    for n in sorted(B): o.append(f'\t\t{n} = {{ ' + ', '.join(f'{{ t = {t:g}, f = {a:g}, l = {l:g}, g = {g:g}{", sai = true" if s else ""} }}' for t, a, l, g, s in B[n]) + ' },')
    o.append('\t},')
(R / 'DOCS/bichos/src/replicado/Mar_Batidas.luau').write_text('\n'.join(o) + '\n}\n', encoding='utf8', newline='\n')
