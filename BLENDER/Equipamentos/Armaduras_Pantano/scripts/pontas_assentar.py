# 17/12 espinhos soltos (pedido do usuario): cada espinho/lamina/presa (componente ligado dos objetos crista/osso)
# precisa nascer DE DENTRO da peca onde esta preso. medir() mostra a folga da base; assentar() empurra cada ponta para
# tras, no proprio eixo, ate a base inteira ficar dentro da superficie (sem mudar tamanho, angulo nem quantidade).
import bpy
from mathutils import Vector
from mathutils.bvhtree import BVHTree

PONTAS = ('crista', 'osso')
FORA = ('musgo', 'brilho')          # fiapos e brilhos nao seguram ponta nenhuma

def _camada(nome):
    return nome[:-2] if nome.endswith(('_E', '_D')) else nome

def _eh(nome, chaves):
    resto = _camada(nome).split('_E')[-1]
    return any(c in resto for c in chaves)

def _componentes(me):
    viz = {i: [] for i in range(len(me.vertices))}
    for e in me.edges:
        a, b = e.vertices; viz[a].append(b); viz[b].append(a)
    visto = set(); comps = []
    for i in range(len(me.vertices)):
        if i in visto: continue
        pilha = [i]; c = []
        while pilha:
            a = pilha.pop()
            if a in visto: continue
            visto.add(a); c.append(a); pilha += viz[a]
        comps.append(sorted(c))
    return comps

def _cena(alvo):
    obs = [o for o in bpy.data.objects if o.type == 'MESH' and o.name.startswith(alvo + '_') and not _eh(o.name, FORA)]
    vs = []; ps = []; dono = []
    info = {}
    for o in obs:
        me = o.data; mw = o.matrix_world
        base = len(vs)
        vs += [mw @ v.co for v in me.vertices]
        comps = _componentes(me)
        cid = {}
        for k, c in enumerate(comps):
            for i in c: cid[i] = k
        info[o.name] = (o, comps)
        for p in me.polygons:
            ps.append([base + i for i in p.vertices]); dono.append((o.name, cid[p.vertices[0]]))
    return obs, vs, ps, dono, info

def _pontas(alvo, info):
    lst = []
    for nome, (o, comps) in info.items():
        if not _eh(nome, PONTAS): continue
        for k, c in enumerate(comps):
            if len(c) > 40: continue                         # cranio/caixas: nao e ponta (serve de apoio)
            lst.append((nome, o, k, c))
    PONTA_IDS.clear(); PONTA_IDS.update((n, k) for n, o, k, c in lst)
    return lst

def _eixo(pts):
    """eixo principal da ponta (PCA); a base e a ponta larga (lamina/presa afinam ate a ponta)."""
    cen = sum(pts, Vector()) / len(pts)
    from mathutils import Matrix
    C = Matrix(((0, 0, 0), (0, 0, 0), (0, 0, 0)))
    for p in pts:
        d = p - cen
        for i in range(3):
            for j in range(3): C[i][j] += d[i] * d[j]
    ax = Vector((0.3, 0.5, 0.8))
    for _ in range(60): ax = (C @ ax).normalized()
    pr = [p.dot(ax) for p in pts]; lo, hi = min(pr), max(pr)
    def lado(sel):
        g = [p for p, t in zip(pts, pr) if sel(t)]
        gc = sum(g, Vector()) / len(g)
        return g, max((p - gc).length for p in g)
    a, ra = lado(lambda t: t < lo + 0.03)
    b, rb = lado(lambda t: t > hi - 0.03)
    return (ax, a) if ra >= rb else (-ax, b)

def _eixo_de(nome, pts):
    """lamina (crista): vertices criados anel a anel -> 4 primeiros = base larga, 4 ultimos = ponta."""
    if _eh(nome, ('crista',)) and len(pts) % 4 == 0:
        b = pts[:4]; t = pts[-4:]
        ax = (sum(t, Vector()) / 4 - sum(b, Vector()) / 4).normalized()
        return ax, b
    return _eixo(pts)

def _sd(bvh, p):
    loc, nrm, idx, d = bvh.find_nearest(p)
    if loc is None: return 9.0
    return d if (p - loc).dot(nrm) > 0 else -d

PONTA_IDS = set()   # (objeto, componente) de todas as pontas: nao servem de apoio para outra ponta (revisao Codex 17/12)

def _bvh_sem(vs, ps, dono, nome, k):
    sel = [p for p, d in zip(ps, dono) if d != (nome, k) and d not in PONTA_IDS]
    return BVHTree.FromPolygons(vs, sel)

def _pares(nome, c, pts):
    """(indice do canto da base, ponto parceiro mais para a ponta) para cada canto da base."""
    if _eh(nome, ('crista',)) and len(pts) % 4 == 0 and len(pts) >= 8:
        return [(c[j], pts[j + 4]) for j in range(4)]
    ax, base = _eixo(pts)
    apice = max(pts, key=lambda p: p.dot(ax))
    return [(c[j], apice) for j, p in enumerate(pts) if any(p is b for b in base)]

def _cruza(bvh, q, b, alem=0.0):
    """distancia, de q rumo a b, ate a primeira superficie da armadura (None se nao cruza ate |b-q|+alem)."""
    d = b - q; L = d.length
    if L < 1e-6: return None
    loc, nrm, idx, h = bvh.ray_cast(q, d / L, L + alem)
    return h

def _linha(nome, c, pts, j):
    """aresta lateral inteira, da ponta ate o canto j da base (lamina: mesmo canto em todos os aneis)."""
    if _eh(nome, ('crista',)) and len(pts) % 4 == 0 and len(pts) >= 8:
        return [pts[r * 4 + j] for r in range(len(pts) // 4 - 1, -1, -1)]
    return None

def _linha_cruza(bvh, linha):
    for a, b in zip(linha, linha[1:]):
        if _cruza(bvh, a, b) is not None: return True
    return False

def medir(alvo, rotulo='ESP'):
    """espinho preso = TODA aresta que desce da ponta para a base atravessa a superficie de alguma peca antes de acabar."""
    obs, vs, ps, dono, info = _cena(alvo)
    soltos = 0
    for nome, o, k, c in _pontas(alvo, info):
        me = o.data
        pts = [me.vertices[i].co.copy() for i in c]
        bvh = _bvh_sem(vs, ps, dono, nome, k)
        fora = []
        for j, (i, q) in enumerate(_pares(nome, c, pts)):
            b = me.vertices[i].co
            ln = _linha(nome, c, pts, j)
            ok = _linha_cruza(bvh, ln) if ln else (_cruza(bvh, q, b) is not None)
            if not ok:
                loc, nrm, idx, d = bvh.find_nearest(b); fora.append(d)
        solto = bool(fora)
        soltos += solto
        print('%s %-34s #%d cantos soltos %d/%d %s' % (rotulo, nome[len(alvo) + 1:], k, len(fora), len(_pares(nome, c, pts)),
              ('SOLTO folga ate %.3f' % max(fora)) if fora else ''))
    print('%s TOTAL pontas soltas: %d' % (rotulo, soltos))
    return soltos

def assentar(alvo, limite=0.3, entra=0.025):
    """cada canto solto da base cresce na propria aresta ate passar 'entra' da superficie da peca (raiz escondida).
    A parte visivel nao muda; canto que ja atravessa a peca fica como esta."""
    obs, vs, ps, dono, info = _cena(alvo)
    feitos = []; sem = []
    for nome, o, k, c in list(_pontas(alvo, info)):
        me = o.data
        pts = [me.vertices[i].co.copy() for i in c]
        bvh = _bvh_sem(vs, ps, dono, nome, k)
        maior = 0.0
        for j, (i, q) in enumerate(_pares(nome, c, pts)):
            b = me.vertices[i].co.copy(); L = (b - q).length
            ln = _linha(nome, c, pts, j)
            if (_linha_cruza(bvh, ln) if ln else _cruza(bvh, q, b) is not None): continue
            h = _cruza(bvh, q, b, limite)
            if h is None: sem.append((nome[len(alvo) + 1:], k)); continue
            me.vertices[i].co = q + (b - q).normalized() * (h + entra)
            maior = max(maior, h + entra - L)
        if maior > 0: feitos.append((nome[len(alvo) + 1:], k, maior))
    for f in feitos: print('ASSENTA %-34s #%d raiz +%.3f' % f)
    for f in sorted(set(sem)): print('ASSENTA SEM APOIO %-26s #%d' % f)
    print('ASSENTA total', len(feitos))
    return feitos
