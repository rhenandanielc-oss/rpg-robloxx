# Armaduras do Pantano r10 "medieval" (17/12/2026) - Crocodilo e Basilisco.
# Decisao do usuario 17/12: "quero algo mais medieval, simples e moderno, sem muita decoracao, quero algo agressivo e ofensivo".
# Respostas: so as do Pantano mudam; placas de metal escuro (elmo fechado com viseira, ombreiras em lamina, couro so nas juntas);
# criatura so no elmo e num emblema no peito; poucas pontas grandes. Sai: musgo, franjas, correntes, caveira, escamas redondas.
# Mesmo referencial e nomes do r9 (o jogo solda pelo nome): corpo R15 quadrado, pes em z=0, frente -Y, +X = esquerda;
# objetos "<cj>_<peca>_E<n>_<camada>[_E|_D]" (capuz -> Head; botas -> perna de baixo pelo lado; peitoral com lado -> braco
# de cima; peitoral sem lado -> tronco de baixo se o centro estiver abaixo de z 2.6, senao tronco de cima).
# Uso: blender -b --factory-startup -P construir_pantano_medieval.py -- <saida .blend>
import bpy, bmesh, sys, os, math
from mathutils import Vector, Matrix
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
SAIDA = sys.argv[sys.argv.index('--') + 1]
bpy.ops.wm.read_factory_settings(use_empty=True)
from _util_floresta import mat, caixa, esfera, cilindro, toro, juntar, T, R, colecao, supercaixa, novo_obj, manequim

TEMA = {   # ferro = placa escura; couro = juntas; osso/crista = pontas e presas; brilho = olhos
    'crocodilo': dict(ferro=(0.050, 0.062, 0.038), couro=(0.060, 0.044, 0.026), osso=(0.50, 0.45, 0.30),
                      acento=(0.30, 0.24, 0.12), brilho=(0.15, 0.95, 0.65)),
    'basilisco': dict(ferro=(0.032, 0.050, 0.050), couro=(0.042, 0.034, 0.040), osso=(0.44, 0.42, 0.32),
                      crista=(0.16, 0.035, 0.20), acento=(0.16, 0.035, 0.20), brilho=(0.75, 1.00, 0.10)),
}
def mats(cj):
    t = TEMA[cj]
    m = dict(ferro=mat(cj + '_Ferro', t['ferro'], 0.4, 0.85, ruido=0.15), couro=mat(cj + '_Couro', t['couro'], 0.75, ruido=0.25),
             osso=mat(cj + '_Osso', t['osso'], 0.5, ruido=0.15), acento=mat(cj + '_Acento', t['acento'], 0.35, 0.9),
             brilho=mat(cj + '_Brilho', t['brilho'], 0.3, emis=t['brilho']))
    if 'crista' in t: m['crista'] = mat(cj + '_Crista', t['crista'], 0.4, 0.3)
    return m
def lado(nome, sx): return nome + ('_E' if sx > 0 else '_D')

# ---------------------------------------------------------------- formas (as mesmas da armadura do Lobo/Urso r6)
def engrossar(bm, e):
    bm.normal_update(); bmesh.ops.solidify(bm, geom=bm.faces[:], thickness=e)

def concha(meia, cf, p, apagar, esp=0.045, cortes=11):
    bm = bmesh.new(); bmesh.ops.create_cube(bm, size=2)
    bmesh.ops.subdivide_edges(bm, edges=bm.edges[:], cuts=cortes, use_grid_fill=True)
    for v in bm.verts:
        x, y, z = v.co; n = (abs(x) ** p + abs(y) ** p + abs(z) ** p) ** (1 / p)
        v.co = Vector((x / n * meia[0], y / n * meia[1], z / n * meia[2]))
    bmesh.ops.delete(bm, geom=[v for v in bm.verts if apagar(v.co)], context='VERTS')
    engrossar(bm, esp); bmesh.ops.transform(bm, matrix=cf, verts=bm.verts)
    return bm

def placa(x0, yf, z0, z1, hw, curv, esp, nx=12, nz=6, costas=False, cintura=0.0):
    bm = bmesh.new(); fr, tr = [], []
    for j in range(nz + 1):
        v = j / nz; z = z0 + (z1 - z0) * v; w = hw * (1 - cintura * (1 - v))
        lf, lt = [], []
        for i in range(nx + 1):
            u = -1 + 2 * i / nx; x = x0 + u * w
            y = yf - curv * (1 - u * u) - 0.05 * math.sin(math.pi * v)
            lf.append(bm.verts.new((x, y, z))); lt.append(bm.verts.new((x, y + esp, z)))
        fr.append(lf); tr.append(lt)
    for j in range(nz):
        for i in range(nx):
            bm.faces.new((fr[j][i], fr[j][i + 1], fr[j + 1][i + 1], fr[j + 1][i]))
            bm.faces.new((tr[j][i], tr[j + 1][i], tr[j + 1][i + 1], tr[j][i + 1]))
    bd = [(fr[0][i], fr[0][i + 1], tr[0][i + 1], tr[0][i]) for i in range(nx)] + [(fr[nz][i + 1], fr[nz][i], tr[nz][i], tr[nz][i + 1]) for i in range(nx)]
    bd += [(fr[j + 1][0], fr[j][0], tr[j][0], tr[j + 1][0]) for j in range(nz)] + [(fr[j][nx], fr[j + 1][nx], tr[j + 1][nx], tr[j][nx]) for j in range(nz)]
    for q in bd: bm.faces.new(q)
    if costas: bmesh.ops.transform(bm, matrix=T(x0, 0, 0) @ R('Z', 180) @ T(-x0, 0, 0), verts=bm.verts)
    return bm

def cunha(w0, h0, w1, h1, comp, cf):
    """tronco de piramide ao longo de -Y: base (w0 x h0) em y=0, ponta (w1 x h1) em y=-comp."""
    bm = bmesh.new(); vs = []
    for (w, h, y) in ((w0, h0, 0.0), (w1, h1, -comp)):
        vs.append([bm.verts.new((sx * w / 2, y, sz * h / 2)) for (sx, sz) in ((-1, -1), (1, -1), (1, 1), (-1, 1))])
    a, b = vs
    bm.faces.new(a[::-1]); bm.faces.new(b)
    for i in range(4): bm.faces.new((a[i], a[(i + 1) % 4], b[(i + 1) % 4], b[i]))
    bmesh.ops.transform(bm, matrix=cf, verts=bm.verts)
    return bm

def espinho(base, direcao, comp, r, seg=6, achata=1.0):
    d = direcao.normalized(); q = d.to_track_quat('Z', 'Y').to_matrix().to_4x4()
    return cilindro(r, 0.0, comp, Matrix.Translation(base + d * comp / 2) @ q @ Matrix.Diagonal((1, achata, 1, 1)), seg=seg)

def lamina(base, direcao, comp, larg, esp=0.06, curva=0.25):
    """lamina de crista: triangulo curvo achatado (os 4 primeiros vertices sao a base, os 4 ultimos a ponta)."""
    d = direcao.normalized(); up = Vector((0, 0, 1)) if abs(d.z) < 0.9 else Vector((0, 1, 0))
    ld = d.cross(up).normalized(); nrm = ld.cross(d).normalized()
    bm = bmesh.new(); vs = []
    for i in range(7):
        u = i / 6; w = larg * (1 - u) ** 0.8
        c = base + d * comp * u + nrm * (curva * comp * u * u)
        p1, p2 = c + nrm * w * 0.5, c - nrm * w * 0.5
        vs.append([bm.verts.new(p1 + ld * esp / 2), bm.verts.new(p2 + ld * esp / 2), bm.verts.new(p2 - ld * esp / 2), bm.verts.new(p1 - ld * esp / 2)])
    for i in range(6):
        for j in range(4):
            bm.faces.new((vs[i][j], vs[i + 1][j], vs[i + 1][(j + 1) % 4], vs[i][(j + 1) % 4]))
    bm.faces.new(vs[0][::-1]); bm.faces.new(vs[-1])
    return bm

def fenda(x, y, z, comp, alt, ang):
    return esfera((comp / 2, 0.03, alt / 2), T(x, y, z) @ R('Y', ang), u=10, v=6)

# ---------------------------------------------------------------- elmo
def capuz(cj, x0):
    M = mats(cj); base = cj + '_capuz'; col = colecao(base); croc = cj == 'crocodilo'
    ponta = M['osso'] if croc else M['crista']; camp = 'osso' if croc else 'crista'
    zc = 4.87
    # E1 - casco fechado de ferro escuro, desce ate o tronco (sem camal por baixo: ele atravessava o casco)
    novo_obj(base + '_E1_ferro', concha((0.74, 0.75, 0.71), T(x0, 0.03, zc + 0.07), 4, lambda c: c.z < -0.58), M['ferro'], col)
    # E3 - viseira: placa fechada na frente + focinho da criatura (Crocodilo: mandibula longa e chata; Basilisco: bico estreito de serpente)
    vis = placa(x0, -0.77, 4.48, 5.2, 0.57, 0.10, 0.07, cintura=0.25)
    if croc:
        # focinho de crocodilo: largo e chato (de frente se ve a boca larga), com 2 narinas em cima da ponta
        foc = cunha(0.86, 0.30, 0.62, 0.16, 0.5, T(x0, -0.83, 4.66) @ R('X', 4))
        nar = [esfera((0.07, 0.07, 0.05), T(x0 + sx * 0.12, -1.27, 4.76), u=8, v=5) for sx in (-1, 1)]
        novo_obj(base + '_E2_viseira', juntar(vis, foc, *nar), M['ferro'], col)
    else:
        foc = cunha(0.52, 0.4, 0.12, 0.12, 0.42, T(x0, -0.83, 4.74) @ R('X', 8))
        novo_obj(base + '_E2_viseira', juntar(vis, foc), M['ferro'], col)
    # E4 - pontas grandes (poucas): Crocodilo = presas na mandibula + 2 chifres para tras; Basilisco = 1 crista alta + 2 laminas
    pr = []
    if croc:
        # presas grandes saindo da mandibula (2 por lado, para baixo) + 2 chifres de osso para tras nas temporas
        # presas na borda da boca larga: 3 por lado, a maior na frente
        for sx in (-1, 1):
            for k, (yy, ln, rr) in enumerate(((-1.24, 0.3, 0.05), (-1.06, 0.24, 0.045), (-0.9, 0.2, 0.04))):
                xx = x0 + sx * (0.27 + k * 0.05)
                pr.append(espinho(Vector((xx, yy, 4.64 - 0.005 * k)), Vector((sx * 0.08, -0.1, -1)), ln, rr, seg=5))
        pr += [espinho(Vector((x0 + sx * 0.6, 0.0, 5.25)), Vector((sx * 0.8, 0.9, 0.45)), 0.7, 0.11, seg=6) for sx in (-1, 1)]
        novo_obj(base + '_E3_osso', juntar(*pr), M['osso'], col)
    else:
        pr.append(lamina(Vector((x0, -0.28, 5.35)), Vector((0, 1.0, 0.7)), 1.35, 0.5, esp=0.08, curva=0.25))
        pr += [lamina(Vector((x0 + sx * 0.6, 0.0, 5.2)), Vector((sx * 0.8, 0.8, 0.45)), 0.7, 0.3, esp=0.07, curva=0.25) for sx in (-1, 1)]
        novo_obj(base + '_E3_crista', juntar(*pr), M['crista'], col)
        fang = [espinho(Vector((x0 + sx * 0.08, -1.1, 4.74)), Vector((0, -0.1, -1)), 0.26, 0.04, seg=5) for sx in (-1, 1)]
        novo_obj(base + '_E3_osso', juntar(*fang), M['osso'], col)
    # E5 - olhos em fenda acesos na viseira
    ol = [fenda(x0 + sx * 0.25, -0.89, 5.02, 0.3, 0.06, sx * -18) for sx in (-1, 1)]
    novo_obj(base + '_E4_brilho', juntar(*ol), M['brilho'], col)
    return col

# ---------------------------------------------------------------- emblema no peito (cabeca da criatura em relevo)
def emblema(cj, x0, y, z, M, col, base):
    fundo = cilindro(0.42, 0.42, 0.1, T(x0, y + 0.02, z) @ R('X', 90), seg=6)
    novo_obj(base + '_E5_emblemaFundo', fundo, M['ferro'], col)
    if cj == 'crocodilo':
        # cabeca de crocodilo vista de cima: cranio largo e focinho longo afinando para baixo, olhos saltados
        rel = juntar(cunha(0.34, 0.07, 0.14, 0.05, 0.56, T(x0, y - 0.06, z + 0.24) @ R('X', 90)),
                     *[esfera((0.07, 0.05, 0.06), T(x0 + sx * 0.12, y - 0.09, z + 0.2), u=6, v=4) for sx in (-1, 1)])
        olhos = [esfera((0.035, 0.02, 0.022), T(x0 + sx * 0.12, y - 0.14, z + 0.2), u=6, v=4) for sx in (-1, 1)]
    else:
        # cabeca de serpente em losango com crista
        rel = juntar(cunha(0.36, 0.07, 0.06, 0.05, 0.4, T(x0, y - 0.06, z + 0.06) @ R('X', 90)),
                     cunha(0.36, 0.07, 0.1, 0.05, 0.14, T(x0, y - 0.06, z + 0.06) @ R('X', -90)),
                     espinho(Vector((x0, y - 0.06, z + 0.16)), Vector((0, 0, 1)), 0.24, 0.06, seg=4, achata=0.4))
        olhos = [esfera((0.045, 0.018, 0.016), T(x0 + sx * 0.08, y - 0.11, z + 0.08) @ R('Y', sx * -20), u=6, v=4) for sx in (-1, 1)]
    novo_obj(base + '_E5_emblema', rel, M['acento'], col)
    novo_obj(base + '_E6_brilho', juntar(*olhos), M['brilho'], col)

# ---------------------------------------------------------------- peitoral (tronco + ombreiras)
def peitoral(cj, x0):
    M = mats(cj); base = cj + '_peitoral'; col = colecao(base); croc = cj == 'crocodilo'
    camp = 'osso' if croc else 'crista'; ponta = M['osso'] if croc else M['crista']
    # E1 - gibao de couro (aparece so nas juntas) e cinto
    novo_obj(base + '_E1_couro', caixa((2.10, 1.16, 1.80), T(x0, 0, 3.44), 0.12, 3), M['couro'], col)
    novo_obj(base + '_E1_cinto', toro(1.06, 0.08, T(x0, 0, 2.44), seg=28, seg2=6, esc=(1.03, 0.6, 1.2)), M['couro'], col)
    # E2 - peito e costas em uma placa curva cada + faldas (2 laminas sobrepostas na frente e atras, presas no tronco de baixo)
    pp = [placa(x0, -0.66, 2.95, 4.18, 0.86, 0.10, 0.07, cintura=0.12), placa(x0, -0.66, 2.95, 4.18, 0.86, 0.05, 0.07, costas=True, cintura=0.12)]   # por fora do couro (frente do couro em -0.58)
    novo_obj(base + '_E2_ferro', juntar(*pp), M['ferro'], col)
    fa = []
    for sx in (-1, 1):
        for costas in (False, True):
            fa.append(placa(x0 + sx * 0.45, -0.66, 1.78, 2.33, 0.4, 0.03, 0.06, nx=6, nz=2, costas=costas))   # abaixo do cinto
    novo_obj(base + '_E2_faldas', juntar(*fa), M['ferro'], col)
    # E3 - friso fino de metal de cor (unico enfeite): borda de cima e de baixo da placa do peito
    fr = [placa(x0, -0.725, 4.10, 4.18, 0.85, 0.10, 0.05, nz=1), placa(x0, -0.725, 2.95, 3.03, 0.74, 0.10, 0.05, nz=1)]   # encostado na frente da placa
    novo_obj(base + '_E3_friso', juntar(*fr), M['acento'], col)
    # E3/E4 - ombreiras: cupula facetada + 1 lamina por baixo, com UMA ponta grande cada
    for k, sx in enumerate((1, -1)):
        ox = x0 + sx * 1.5
        cfo = T(ox, 0, 4.28) @ R('Y', sx * 18)   # acima do canto do tronco (antes entrava nele)
        om = [esfera((0.86, 0.76, 0.66), cfo, u=7, v=5, zcorte=-0.62)]
        novo_obj(lado(base + '_E%d_ombreira' % (3 + k), sx), juntar(*om), M['ferro'], col)
        b = cfo @ Vector((0.08, 0.0, 0.6))
        if croc: pt = espinho(b, Vector((sx * 0.5, 0.15, 1.0)), 0.72, 0.12, seg=6)
        else: pt = lamina(b, Vector((sx * 0.55, 0.35, 1.0)), 0.8, 0.36, esp=0.07, curva=0.25)
        novo_obj(lado(base + '_E%d_%s' % (3 + k, camp), sx), pt, ponta, col)
    # E4 - Basilisco: 3 laminas dorsais nas costas (poucas e grandes); Crocodilo: 2 presas grandes saindo da gola nas costas
    if croc:
        pr = [espinho(Vector((x0 + sx * 0.35, 0.62, 3.9)), Vector((sx * 0.25, 1.0, 0.7)), 0.42, 0.09, seg=6) for sx in (-1, 1)]
    else:
        pr = [lamina(Vector((x0, 0.62, 3.95 - i * 0.42)), Vector((0, 1.0, 0.5)), 0.5 - i * 0.06, 0.3, esp=0.06, curva=0.25) for i in range(3)]
    novo_obj(base + '_E4_' + camp, juntar(*pr), ponta, col)
    # E5 - emblema da criatura no peito + fivela
    emblema(cj, x0, -0.86, 3.6, M, col, base)
    novo_obj(base + '_E5_fivela', caixa((0.3, 0.06, 0.24), T(x0, -0.745, 2.44), 0.03), M['acento'], col)
    return col

# ---------------------------------------------------------------- botas (perna de baixo, uma malha por lado em cada camada)
def botas(cj, x0):
    M = mats(cj); base = cj + '_botas'; col = colecao(base); croc = cj == 'crocodilo'
    camp = 'osso' if croc else 'crista'; ponta = M['osso'] if croc else M['crista']
    for sx in (1, -1):
        px = x0 + sx * 0.5 + sx * 0.035          # as duas pernas se tocam em x0: o lado de dentro para ali
        cano = juntar(caixa((1.04, 1.07, 1.22), T(px, 0, 0.75), 0.07), caixa((0.84, 1.2, 0.26), T(px, -0.07, 0.14), 0.06))
        novo_obj(lado(base + '_E1_couro', sx), cano, M['couro'], col)
        # caneleira por fora do couro (folga nos cantos); o lado de dentro para antes do meio das pernas
        ca = concha((0.68, 0.68, 0.7), T(px, 0, 0.8), 4, lambda c, sx=sx: c.y > 0.18 or abs(c.z) > 0.38 or sx * c.x < -0.48)
        # biqueira envolvendo a ponta do pe
        bico = esfera((0.53, 0.34, 0.3), T(px, -0.62, 0.1), u=14, v=8)
        bmesh.ops.delete(bico, geom=[v for v in bico.verts if v.co.y > -0.62 or v.co.z < 0.0], context='VERTS'); engrossar(bico, 0.04)
        novo_obj(lado(base + '_E2_ferro', sx), juntar(ca, bico), M['ferro'], col)
        jo = esfera((0.36, 0.22, 0.2), T(px, -0.55, 1.4), u=6, v=4)
        bmesh.ops.delete(jo, geom=[v for v in jo.verts if v.co.y > -0.55], context='VERTS'); engrossar(jo, 0.045)
        novo_obj(lado(base + '_E3_joelheira', sx), jo, M['ferro'], col)
        if croc: pt = espinho(Vector((px, -0.7, 1.42)), Vector((0, -1, 0.55)), 0.44, 0.09)
        else: pt = espinho(Vector((px, -0.7, 1.42)), Vector((0, -1, 0.7)), 0.46, 0.09)
        novo_obj(lado(base + '_E4_' + camp, sx), pt, ponta, col)
    return col

for cj, x0 in (('crocodilo', -2.4), ('basilisco', 2.4)):
    manequim(x0)
    capuz(cj, x0); peitoral(cj, x0); botas(cj, x0)

# pontas nascem de dentro da peca (regra estrita do lote anterior)
import pontas_assentar
for cj in ('crocodilo', 'basilisco'): pontas_assentar.assentar(cj)

for c in bpy.data.collections:
    if c.name.startswith(('crocodilo_', 'basilisco_')):
        tris = sum(sum(len(p.vertices) - 2 for p in o.data.polygons) for o in c.objects)
        print('PECA', c.name, 'objetos', len(c.objects), 'tris', tris)
bpy.ops.wm.save_as_mainfile(filepath=SAIDA)
