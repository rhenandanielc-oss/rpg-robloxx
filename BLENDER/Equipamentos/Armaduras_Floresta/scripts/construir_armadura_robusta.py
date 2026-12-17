# Armadura robusta da Floresta (17/12/2026) - Lobo e Urso.
# Pedido do usuario: "tente fazer outro tipo de armadura, sem usar cabeca etc, tente fazer uma armadura bonita e robusta, que
# pareca ser de qualidade, com base nos itens usados, e tambem deixe um aspecto do lobo". Respostas: elmo de metal (frente aberta,
# orelhas pequenas de lobo, friso de pelo na nuca); couro grosso com placas de ferro escuro, pele de lobo na gola/ombros e insignia
# de cabeca de lobo no peito; modelado no Blender; urso = mesmas pecas com cores de urso e insignia de urso.
# Corpo R15 quadrado: pes em z=0, frente -Y, +X do Blender = ESQUERDA do personagem (no Roblox o X inverte).
# Cada objeto: "<cj>_<peca>_E<n>_<camada>__<Membro R15>" (E = etapa da bancada; Membro = parte do corpo onde e soldado).
# Uso: blender -b --factory-startup -P construir_armadura_robusta.py -- <saida .blend>
import bpy, bmesh, sys, os, math, random
from mathutils import Vector, Matrix
AQUI = os.path.dirname(os.path.abspath(__file__))
sys.path.insert(0, os.path.join(AQUI, '..', '..', 'Armaduras_Pantano', 'scripts'))
SAIDA = sys.argv[sys.argv.index('--') + 1]
bpy.ops.wm.read_factory_settings(use_empty=True)
from _util_floresta import mat, caixa, esfera, cilindro, toro, juntar, tufos, pontos_superficie, T, R, colecao, supercaixa, fita, novo_obj, manequim
random.seed(7)

TEMA = {
    'lobo': dict(couro=(0.055, 0.032, 0.020), tira=(0.13, 0.075, 0.040), ferro=(0.040, 0.044, 0.050), prata=(0.42, 0.43, 0.45),
                 pelo=(0.20, 0.20, 0.21), pelo2=(0.55, 0.53, 0.50), osso=(0.62, 0.58, 0.48), brilho=(0.35, 0.85, 1.0)),
    'urso': dict(couro=(0.080, 0.040, 0.018), tira=(0.17, 0.090, 0.040), ferro=(0.050, 0.042, 0.038), prata=(0.50, 0.30, 0.10),
                 pelo=(0.090, 0.048, 0.022), pelo2=(0.26, 0.15, 0.07), osso=(0.62, 0.56, 0.44), brilho=(1.0, 0.55, 0.08)),
}
def mats(cj):
    t = TEMA[cj]
    return dict(couro=mat(cj + '_Couro', t['couro'], 0.7, ruido=0.3), tira=mat(cj + '_Tira', t['tira'], 0.6, ruido=0.25),
                ferro=mat(cj + '_Ferro', t['ferro'], 0.38, 0.85, ruido=0.2), prata=mat(cj + '_Prata', t['prata'], 0.3, 1.0),
                pelo=mat(cj + '_Pelo', t['pelo'], 0.95, ruido=0.3), pelo2=mat(cj + '_Pelo2', t['pelo2'], 0.95, ruido=0.2),
                osso=mat(cj + '_Osso', t['osso'], 0.5, ruido=0.2), brilho=mat(cj + '_Brilho', t['brilho'], 0.3, emis=t['brilho']))

def lado(sx): return 'Left' if sx > 0 else 'Right'
def obj(cj, peca, etapa, camada, membro, bm, m, col, m2=None):
    return novo_obj('%s_%s_E%d_%s__%s' % (cj, peca, etapa, camada, membro), bm, m, col, m2)

def concha(meia, cf, p, apagar):
    """casca arredondada (superelipsoide) sem as partes que 'apagar(co local)' marca. Fina; serve para placas por cima do couro."""
    bm = bmesh.new(); bmesh.ops.create_cube(bm, size=2)
    bmesh.ops.subdivide_edges(bm, edges=bm.edges[:], cuts=11, use_grid_fill=True)
    for v in bm.verts:
        x, y, z = v.co; n = (abs(x) ** p + abs(y) ** p + abs(z) ** p) ** (1 / p)
        v.co = Vector((x / n * meia[0], y / n * meia[1], z / n * meia[2]))
    bmesh.ops.delete(bm, geom=[v for v in bm.verts if apagar(v.co)], context='VERTS')
    engrossar(bm, 0.045)
    bmesh.ops.transform(bm, matrix=cf, verts=bm.verts)
    return bm

def engrossar(bm, e):
    """da espessura a uma casca aberta (placa de metal de verdade, borda visivel), para dentro."""
    bm.normal_update()
    r = bmesh.ops.solidify(bm, geom=bm.faces[:], thickness=e)

def placa(x0, yf, z0, z1, hw, curv, esp, nx=12, nz=6, costas=False, cintura=0.0):
    """placa curva de peito/costas: o meio avanca 'curv'; 'cintura' estreita a parte de baixo."""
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
    bordas = [(fr[0][i], fr[0][i + 1], tr[0][i + 1], tr[0][i]) for i in range(nx)] + [(fr[nz][i + 1], fr[nz][i], tr[nz][i], tr[nz][i + 1]) for i in range(nx)]
    bordas += [(fr[j + 1][0], fr[j][0], tr[j][0], tr[j + 1][0]) for j in range(nz)] + [(fr[j][nx], fr[j + 1][nx], tr[j + 1][nx], tr[j][nx]) for j in range(nz)]
    for q in bordas: bm.faces.new(q)
    if costas: bmesh.ops.transform(bm, matrix=T(x0, 0, 0) @ R('Z', 180) @ T(-x0, 0, 0), verts=bm.verts)
    return bm

def borda_placa(x0, yf, z, hw, curv, larg=0.07, esp=0.05, costas=False, cintura_w=None):
    w = hw if cintura_w is None else cintura_w
    pts = [Vector((x0 + u * w, yf - curv * (1 - u * u) - 0.01, z)) for u in [-1 + 2 * i / 16 for i in range(17)]]
    bm = fita(pts, larg, esp, afina=False)
    if costas: bmesh.ops.transform(bm, matrix=T(x0, 0, 0) @ R('Z', 180) @ T(-x0, 0, 0), verts=bm.verts)
    return bm

def rebites(pts, r=0.035):
    return juntar(*[esfera((r, r, r), T(*p), u=8, v=5) for p in pts])

def cone_achatado(r, h, cf, achata=0.45, seg=8):
    bm = cilindro(r, 0.0, h, cf @ Matrix.Diagonal((1, achata, 1, 1)) @ T(0, 0, h / 2), seg=seg)
    return bm

def garra(base, direcao, comp, r):
    d = direcao.normalized(); q = d.to_track_quat('Z', 'Y').to_matrix().to_4x4()
    return cilindro(r, 0.0, comp, Matrix.Translation(base + d * comp / 2) @ q @ Matrix.Diagonal((1, 0.55, 1, 1)), seg=8)

def cunha(w0, h0, w1, h1, comp, cf):
    """tronco de piramide ao longo de -Y: base (w0 x h0) em y=0, ponta (w1 x h1) em y=-comp (focinho da viseira)."""
    bm = bmesh.new(); vs = []
    for (w, h, y) in ((w0, h0, 0.0), (w1, h1, -comp)):
        vs.append([bm.verts.new((sx * w / 2, y, sz * h / 2)) for (sx, sz) in ((-1, -1), (1, -1), (1, 1), (-1, 1))])
    a, b = vs
    bm.faces.new(a[::-1]); bm.faces.new(b)
    for i in range(4): bm.faces.new((a[i], a[(i + 1) % 4], b[(i + 1) % 4], b[i]))
    bmesh.ops.transform(bm, matrix=cf, verts=bm.verts)
    return bm

def espinho(base, direcao, comp, r, seg=6):
    d = direcao.normalized(); q = d.to_track_quat('Z', 'Y').to_matrix().to_4x4()
    return cilindro(r, 0.0, comp, Matrix.Translation(base + d * comp / 2) @ q, seg=seg)

def dente_serra(base, direcao, comp, r, plano):
    """dente achatado (serrilha): triangulo grosso apontando em 'direcao', achatado na direcao 'plano'."""
    d = direcao.normalized(); q = d.to_track_quat('Z', 'Y').to_matrix().to_4x4()
    pl = plano.normalized()
    bm = cilindro(r, 0.0, comp, Matrix.Translation(Vector((0, 0, 0))), seg=4)
    # achata no eixo 'plano' (em coordenadas do mundo, depois de girar)
    bmesh.ops.transform(bm, matrix=Matrix.Translation(Vector((0, 0, comp / 2))), verts=bm.verts)
    bmesh.ops.transform(bm, matrix=q, verts=bm.verts)
    for v in bm.verts:
        k = v.co.dot(pl); v.co -= pl * k * 0.7
    bmesh.ops.transform(bm, matrix=Matrix.Translation(base), verts=bm.verts)
    return bm

def pelagem(anel_bm, n, comp, larg, filtro=None, claro=0.25, queda=0.9):
    # r2: pelo denso de mechas largas e curtas caindo (antes parecia espinho): 2,5x mais mechas, 1,8x mais largas, 0,7x o comprimento
    pts = pontos_superficie(anel_bm, int(n * 2.5), filtro); anel_bm.free()
    return tufos(pts, comp * 0.7, larg * 1.8, seg=5, queda=queda + 0.6, var=0.3, claro=claro)

# ---------------------------------------------------------------- insignia (cabeca de lobo / de urso) em relevo
def insignia(cj, x0, y, z, M, col, peca, membro, etapa, esc=1.0):
    s = esc
    fundo = juntar(cilindro(0.30 * s, 0.30 * s, 0.05, T(x0, y + 0.01, z) @ R('X', 90), seg=6),
                   toro(0.30 * s, 0.03 * s, T(x0, y - 0.015, z) @ R('X', 90), seg=6, seg2=5))
    obj(cj, peca, etapa, 'insigniaFundo', membro, fundo, M['ferro'], col)
    if cj == 'lobo':
        cab = esfera((0.15 * s, 0.05, 0.13 * s), T(x0, y - 0.05, z + 0.03 * s), u=12, v=8)
        foc = garra(Vector((x0, y - 0.06, z - 0.02 * s)), Vector((0, -0.25, -1)), 0.17 * s, 0.075 * s)
        orel = [cone_achatado(0.06 * s, 0.15 * s, T(x0 + sx * 0.09 * s, y - 0.05, z + 0.11 * s) @ R('Y', -sx * 22), achata=0.5, seg=4) for sx in (-1, 1)]
        rel = juntar(cab, foc, *orel)
    else:
        cab = esfera((0.16 * s, 0.05, 0.14 * s), T(x0, y - 0.05, z + 0.02 * s), u=12, v=8)
        foc = esfera((0.08 * s, 0.05, 0.065 * s), T(x0, y - 0.09, z - 0.07 * s), u=10, v=6)
        orel = [esfera((0.055 * s, 0.03, 0.055 * s), T(x0 + sx * 0.12 * s, y - 0.04, z + 0.13 * s), u=8, v=5) for sx in (-1, 1)]
        rel = juntar(cab, foc, *orel)
    obj(cj, peca, etapa, 'insignia', membro, rel, M['prata'], col)
    olhos = juntar(*[esfera((0.022 * s, 0.015, 0.016 * s), T(x0 + sx * 0.055 * s, y - 0.1, z + 0.05 * s), u=6, v=4) for sx in (-1, 1)])
    obj(cj, peca, 6, 'brilho', membro, olhos, M['brilho'], col)

# ---------------------------------------------------------------- elmo
def capuz(cj, x0):
    M = mats(cj); col = colecao(cj + '_capuz'); P = 'capuz'; H = 'Head'
    zc = 4.87
    # E1 - touca de couro por baixo (lados e nuca, rosto aberto)
    touca = concha((0.66, 0.66, 0.66), T(x0, 0.01, zc), 6, lambda c: c.z < -0.52 or c.z > 0.2)   # r5: sem abertura do rosto
    obj(cj, P, 1, 'couro', H, touca, M['couro'], col)
    # E2 - casco de ferro: cupula + protecao das faces + nuca; frente aberta com nasal
    def corte(c):
        return c.z < -0.55       # r5 (usuario: "nao quero que o rosto apareca"): casco fechado, desce ate a gola
    casco = concha((0.73, 0.74, 0.70), T(x0, 0.02, zc + 0.07), 4, corte)
    obj(cj, P, 2, 'cabeca', H, casco, M['ferro'], col)
    # r5 E3 - VISEIRA DE PRESAS (pedido do usuario 17/12: rosto escondido e mais agressivo): placa fechada na frente, focinho de
    # lobo rosnando, sobrancelhas em angulo, olhos em fenda acesos e presas de metal. O nome "mascaraPlaca" vira
    # "<cj>_capuz_E3_mascara_placa" no Studio: o cliente esconde a cabeca quadrada e os acessorios do rosto.
    vis = [placa(x0, -0.76, 4.50, 5.18, 0.56, 0.10, 0.07, cintura=0.3)]
    obj(cj, P, 3, 'mascaraPlaca', H, juntar(*vis), M['ferro'], col)
    foc = cunha(0.50, 0.36, 0.30 if cj == 'lobo' else 0.38, 0.20, 0.30 if cj == 'lobo' else 0.2, T(x0, -0.84, 4.76) @ R('X', 10))
    obj(cj, P, 3, 'focinho', H, foc, M['ferro'], col)
    sob = [caixa((0.40, 0.10, 0.09), T(x0 + sx * 0.25, -0.88, 5.13) @ R('Y', -sx * 26), 0.02) for sx in (-1, 1)]
    obj(cj, P, 3, 'sobrancelha', H, juntar(*sob), M['ferro'], col)
    yb = -1.08 if cj == 'lobo' else -0.99
    pr = [espinho(Vector((x0 + dx, yb + 0.03, 4.66)), Vector((0, -0.1, -1)), ln, 0.055 if abs(dx) > 0.1 else 0.03, seg=5) for dx, ln in ((-0.13, 0.32), (-0.045, 0.15), (0.045, 0.15), (0.13, 0.32))]
    pr += [espinho(Vector((x0 + dx, yb + 0.12, 4.47)), Vector((0, -0.15, 1)), 0.2, 0.045, seg=5) for dx in (-0.13, 0.13)]
    pr += [espinho(Vector((x0 + sx * 0.36, -0.86, 4.55)), Vector((sx * 0.3, -0.4, -1)), 0.32, 0.055, seg=5) for sx in (-1, 1)]
    obj(cj, P, 4, 'presas', H, juntar(*pr), M['prata'], col)
    # crista de espinhos de la frente para tras no alto do casco
    def topo(y): return zc + 0.07 + 0.70 * max(0.0, 1 - (abs(y - 0.02) / 0.74) ** 4) ** 0.25
    cr = []
    for k in range(5):
        y = -0.36 + k * 0.2
        cr.append(cilindro(0.09, 0.0, 0.34 - abs(k - 1.5) * 0.04, T(x0, y, topo(y) - 0.02) @ R('X', 25) @ Matrix.Diagonal((0.35, 1, 1, 1)) @ T(0, 0, (0.34 - abs(k - 1.5) * 0.04) / 2), seg=4))
    obj(cj, P, 4, 'espinhos', H, juntar(*cr), M['prata'], col)
    if cj == 'lobo':
        # r4 (Codex): orelhas mais altas, com a base na superficie do casco (antes 0,13 enterradas) e um pouco mais compridas
        # r5: orelhas mais altas e pontudas (4 faces, angulo agressivo para tras)
        orel = [cone_achatado(0.19, 0.55, T(x0 + sx * 0.42, 0.06, zc + 0.68) @ R('Y', -sx * 20) @ R('X', 14), achata=0.4, seg=4) for sx in (-1, 1)]
        dentro = [cone_achatado(0.10, 0.34, T(x0 + sx * 0.415, -0.0, zc + 0.73) @ R('Y', -sx * 20) @ R('X', 14), achata=0.3, seg=4) for sx in (-1, 1)]
    else:
        orel = [esfera((0.16, 0.07, 0.15), T(x0 + sx * 0.46, 0.06, zc + 0.78) @ R('Y', -sx * 20), u=10, v=6) for sx in (-1, 1)]
        dentro = [esfera((0.09, 0.03, 0.08), T(x0 + sx * 0.455, -0.005, zc + 0.79) @ R('Y', -sx * 20), u=8, v=5) for sx in (-1, 1)]
    obj(cj, P, 3, 'orelhas', H, juntar(*orel), M['ferro'], col)
    obj(cj, P, 4, 'orelhasPelo', H, juntar(*dentro), M['pelo2'], col)
    # E4 - friso de pelo na nuca e na borda de baixo (atras e dos lados)
    anel = toro(0.66, 0.09, T(x0, 0.06, zc - 0.36), seg=24, seg2=6, esc=(1.08, 1.05, 1))
    obj(cj, P, 4, 'pelo', H, pelagem(anel, 70, 0.30, 0.06, lambda c, n: c.y > -0.25 - 0.0 and n.z < 0.7, claro=0.3, queda=1.4), M['pelo'], col, M['pelo2'])
    # E5 - rebites no aro e nas laterais
    rb = [(x0 + sx * 0.75, 0.0 + k * 0.25, zc - 0.05) for sx in (-1, 1) for k in (-1, 0, 1)]
    obj(cj, P, 5, 'rebites', H, rebites(rb, 0.035), M['prata'], col)
    # E6 - gema do elemento na testa
    gm = juntar(*[esfera((0.15, 0.03, 0.028), T(x0 + sx * 0.24, -0.86, 5.01) @ R('Y', -sx * 22), u=10, v=6) for sx in (-1, 1)])   # r5: olhos em fenda
    obj(cj, P, 6, 'brilho', H, gm, M['brilho'], col)
    return col

# ---------------------------------------------------------------- peitoral (com ombreiras, bracadeiras e luvas)
def peitoral(cj, x0):
    M = mats(cj); col = colecao(cj + '_peitoral'); P = 'peitoral'
    # E1 - gibao de couro grosso + faixa de baixo + saiote de couro em tiras
    obj(cj, P, 1, 'couro', 'UpperTorso', caixa((2.10, 1.16, 1.80), T(x0, 0, 3.44), 0.12, 3), M['couro'], col)
    sai = [caixa((2.16, 1.20, 0.50), T(x0, 0, 2.38), 0.1, 2)]
    for fy in (-1, 1):
        for i, dx in enumerate((-0.74, -0.25, 0.25, 0.74)):
            sai.append(caixa((0.46, 0.07, 0.55), T(x0 + dx, fy * 0.62, 1.98) @ R('X', fy * 6), 0.025))
    for sx in (-1, 1):
        sai.append(caixa((0.07, 0.5, 0.5), T(x0 + sx * 1.1, 0, 2.0) @ R('Y', -sx * 6), 0.025))
    obj(cj, P, 1, 'couroBaixo', 'LowerTorso', juntar(*sai), M['couro'], col)
    # E2 - placas de ferro: peito (curvo) + 2 laminas de barriga; costas
    pp = [placa(x0, -0.60, 3.05, 4.18, 0.86, 0.09, 0.07, cintura=0.1)]
    # r6: sem a lamina separada da barriga (uma placa so, mais limpa)
    pp += [placa(x0, -0.60, 3.0, 4.18, 0.86, 0.05, 0.07, costas=True, cintura=0.1)]
    obj(cj, P, 2, 'ferro', 'UpperTorso', juntar(*pp), M['ferro'], col)
    bar = [placa(x0, -0.65, 2.42, 2.66, 0.84, 0.05, 0.06)]
    obj(cj, P, 2, 'ferroBaixo', 'LowerTorso', juntar(*bar), M['ferro'], col)
    # E3 - bordas de prata nas placas + tiras de couro nos ombros e cinto com fivela
    bd = [borda_placa(x0, -0.665, 4.17, 0.86, 0.09), borda_placa(x0, -0.665, 3.06, 0.86, 0.09, cintura_w=0.78),
          borda_placa(x0, -0.62, 4.17, 0.86, 0.05, costas=True)]      # r6: sem a borda da lamina da barriga e sem as verticais
    obj(cj, P, 3, 'prata', 'UpperTorso', juntar(*bd), M['prata'], col)
    obj(cj, P, 3, 'prataBaixo', 'LowerTorso', juntar(borda_placa(x0, -0.7, 2.43, 0.84, 0.05), borda_placa(x0, -0.7, 2.65, 0.84, 0.05)), M['prata'], col)
    tiras = []
    for sx in (-1, 1):
        tiras.append(fita([Vector((x0 + sx * 0.6, -0.62 + 1.24 * k / 8, 4.18 + 0.16 * math.sin(math.pi * k / 8))) for k in range(9)], 0.2, 0.05, afina=False))
    obj(cj, P, 3, 'tira', 'UpperTorso', juntar(*tiras), M['tira'], col)
    cinto = toro(1.06, 0.075, T(x0, 0, 2.2), seg=28, seg2=6, esc=(1.03, 0.6, 1.4))
    bolsa = juntar(caixa((0.34, 0.2, 0.3), T(x0 + 0.72, -0.62, 2.05), 0.04), caixa((0.37, 0.22, 0.1), T(x0 + 0.72, -0.63, 2.2), 0.03))
    obj(cj, P, 3, 'cinto', 'LowerTorso', juntar(cinto, bolsa), M['tira'], col)
    fiv = juntar(caixa((0.3, 0.05, 0.24), T(x0, -0.69, 2.2), 0.03), caixa((0.04, 0.05, 0.2), T(x0 + 0.02, -0.72, 2.2), 0.0))
    obj(cj, P, 4, 'fivela', 'LowerTorso', fiv, M['prata'], col)
    # E4 - insignia no peito + rebites
    insignia(cj, x0, -0.72, 3.62, M, col, P, 'UpperTorso', 4, esc=1.25)
    # r5: serrilha na borda de baixo da placa do peito + espinhos curtos nos cantos
    se = [dente_serra(Vector((x0 + u * 0.76, -0.74 + 0.07 * (1 - u * u), 3.08)), Vector((0, -0.35, -1)), 0.28, 0.10, Vector((0, 1, 0))) for u in [-1 + 2 * i / 7 for i in range(8)]]   # r5b (Codex): dentes maiores e para fora
    obj(cj, P, 3, 'serra', 'UpperTorso', juntar(*se), M['prata'], col)
    ep = [espinho(Vector((x0 + sx * 0.72, -0.68, zz)), Vector((sx * 0.25, -1, 0.15)), 0.2, 0.05) for sx in (-1, 1) for zz in (3.95, 3.3)]
    obj(cj, P, 4, 'espinhosPeito', 'UpperTorso', juntar(*ep), M['prata'], col)
    rb = [(x0 + u * 0.78, -0.69 + 0.09 * (1 - (u * 0.9) ** 2), 4.02) for u in (-1, -0.55, 0.55, 1)]
    rb += [(x0 + u * 0.72, -0.69 + 0.09 * (1 - (u * 0.84) ** 2), 3.2) for u in (-1, -0.5, 0.5, 1)]
    obj(cj, P, 4, 'rebites', 'UpperTorso', rebites(rb), M['prata'], col)
    # E5 - gola de pele larga sobre os ombros
    gola = toro(0.8, 0.2, T(x0, 0.02, 4.33), seg=26, seg2=8, esc=(1.12, 0.86, 0.7))
    base_g = toro(0.8, 0.2, T(x0, 0.02, 4.33), seg=26, seg2=8, esc=(1.12, 0.86, 0.7))
    obj(cj, P, 5, 'gola', 'UpperTorso', base_g, M['pelo'], col)
    obj(cj, P, 5, 'golaPelo', 'UpperTorso', pelagem(gola, 160, 0.34, 0.07, lambda c, n: n.z > -0.3, claro=0.3, queda=0.5), M['pelo'], col, M['pelo2'])
    # ombreiras, bracadeiras e luvas (por lado)
    for sx in (-1, 1):
        L = lado(sx); ox = x0 + sx * 1.47
        UA, LA, HD = L + 'UpperArm', L + 'LowerArm', L + 'Hand'
        # E1 manga curta de couro
        obj(cj, P, 1, 'manga', UA, caixa((1.08, 1.08, 0.92), T(ox, 0, 3.78), 0.06), M['couro'], col)   # r2: sobe ate a ombreira (havia vao)
        # E3 ombreira em 3 laminas de ferro com borda de prata
        om, bo = [], []
        # r3: cupula + 2 laminas em volta do braco, uma abaixo da outra (antes as laminas ficavam escondidas e apareciam como riscos)
        cfo = T(ox, 0, 4.18) @ R('Y', sx * 18)
        om.append(esfera((0.86, 0.76, 0.66), cfo, u=7, v=5, zcorte=-0.62))      # r6: desce e cobre o alto do braco (sem aneis)      # r5: facetada e mais erguida (angular, agressiva)
        # r6: sem as 2 laminas em anel (linhas demais); so a cupula facetada
        bo += [supercaixa((0.645, 0.645, 0.022), T(ox, 0, 3.885 - k * 0.2), p=6, cortes=5) for k in range(2)]
        obj(cj, P, 3, 'ombreira', UA, juntar(*om), M['ferro'], col)
        obj(cj, P, 3, 'ombreiraBorda', UA, juntar(*bo), M['prata'], col); bo = []
        for b in bo: b.free()      # r2: argolas de borda sairam (pareciam fios soltos em volta da ombreira)
        # r5: serrilha na borda da ombreira (lado de fora) e na lamina de baixo
        se = []
        for k in range(11):
            t = math.radians(-100 + k * 20)
            lp = Vector((0.88 * 0.97 * math.cos(t), 0.78 * 0.97 * math.sin(t), -0.2 * 0.50))
            if lp.x < -0.2: continue
            pw = cfo @ lp; dw = (cfo.to_3x3() @ Vector((math.cos(t) * 0.5, math.sin(t) * 0.5, -1))).normalized()
            se.append(dente_serra(pw, dw, 0.2, 0.08, (cfo.to_3x3() @ Vector((math.cos(t), math.sin(t), 0)))))
        for k in range(7):
            t = math.radians(-90 + k * 30)
            pw = Vector((ox + sx * 0.6 * math.cos(t), 0.62 * math.sin(t) * 0.98, 3.69))
            if sx * (pw.x - ox) < -0.05: continue
            se.append(dente_serra(pw, Vector((sx * 0.3 * math.cos(t), 0.3 * math.sin(t), -1)), 0.14, 0.06, Vector((math.cos(t) * sx, math.sin(t), 0))))
        obj(cj, P, 3, 'serraOmbro', UA, juntar(*se), M['prata'], col)
        # E4 garras de lobo saindo da ombreira (urso: garras mais curtas e grossas) + rebites
        # r5: 3 espinhos grandes de ferro no alto da ombreira (antes garras pequenas)
        gl = []
        for g in range(3):
            b = cfo @ Vector((0.12 + abs(g - 1) * 0.05, -0.30 + g * 0.30, 0.58 - abs(g - 1) * 0.06))   # r6: na superficie da cupula maior
            gl.append(espinho(b, Vector((sx * 0.45, (g - 1) * 0.25, 1.0)), (0.62 if cj == 'lobo' else 0.5) - abs(g - 1) * 0.14, 0.095, seg=6))
        obj(cj, P, 4, 'espinhos', UA, juntar(*gl), M['prata'], col)
        obj(cj, P, 4, 'rebitesOmbro', UA, rebites([(ox + sx * 0.18, k * 0.5, 4.62) for k in (-1, 0, 1)], 0.04), M['prata'], col)
        # E5 pelo saindo por baixo da ombreira
        # r3: o pelo do ombro agora vem so da gola larga (o anel por baixo das laminas ficava ralo e espetado)
        # E2 bracadeira: couro + placa curva de ferro por fora, faixas de prata e garras
        obj(cj, P, 2, 'bracadeira', LA, caixa((1.10, 1.10, 0.92), T(ox, 0, 2.96), 0.08), M['couro'], col)
        pl = concha((0.64, 0.64, 0.44), T(ox, 0, 2.98), 4, lambda c, sx=sx: sx * c.x < -0.12 or abs(c.z) > 0.42)
        obj(cj, P, 2, 'placaBraco', LA, pl, M['ferro'], col)
        fx = [supercaixa((0.66, 0.66, 0.045), T(ox, 0, zz), p=6, cortes=5) for zz in (3.38, 2.58)]
        obj(cj, P, 3, 'faixaBraco', LA, juntar(*fx), M['prata'], col)
        # r5: laminas grandes por fora do antebraco + espinho no cotovelo
        gb = [garra(Vector((ox + sx * 0.64, -0.25 + g * 0.25, 3.05 - g * 0.05)), Vector((sx * 0.7, 0.55, 0.45)), 0.42 - abs(g - 1) * 0.08, 0.085) for g in range(3)]
        obj(cj, P, 4, 'garrasBraco', LA, juntar(*gb), M['osso'], col)
        obj(cj, P, 4, 'espinhoCotovelo', LA, espinho(Vector((ox, 0.6, 3.4)), Vector((sx * 0.2, 1, 0.35)), 0.42, 0.085), M['prata'], col)
        obj(cj, P, 4, 'espinhosMao', HD, juntar(*[espinho(Vector((ox + d, -0.56, 2.36)), Vector((0, -1, 0.1)), 0.13, 0.035, seg=5) for d in (-0.3, 0.0, 0.3)]), M['prata'], col)
        # luva de couro com placa nos dedos
        obj(cj, P, 2, 'luva', HD, caixa((1.06, 1.10, 0.38), T(ox, 0, 2.33), 0.06), M['tira'], col)
        obj(cj, P, 3, 'placaMao', HD, caixa((0.08, 0.8, 0.26), T(ox + sx * 0.55, 0, 2.33), 0.025), M['ferro'], col)
    return col

# ---------------------------------------------------------------- pernas e botas
def botas(cj, x0):
    M = mats(cj); col = colecao(cj + '_botas'); P = 'botas'
    for sx in (-1, 1):
        L = lado(sx); px = x0 + sx * 0.5
        UL, LL, FT = L + 'UpperLeg', L + 'LowerLeg', L + 'Foot'
        # E1 calca de couro grosso + bota (cano e pe) + sola
        obj(cj, P, 1, 'calca', UL, caixa((1.05, 1.03, 1.34), T(px, 0, 1.73), 0.06), M['couro'], col)
        obj(cj, P, 1, 'bota', LL, caixa((1.08, 1.07, 1.12), T(px, 0, 0.82), 0.07), M['couro'], col)
        pe = juntar(caixa((1.10, 1.22, 0.34), T(px, -0.07, 0.18), 0.08), caixa((1.14, 1.26, 0.08), T(px, -0.07, 0.04), 0.03))
        obj(cj, P, 1, 'pe', FT, pe, M['tira'], col)
        # E2 joelheira (cupula) e caneleira (placa curva na frente e lados), bico de ferro
        jo = esfera((0.34, 0.18, 0.30), T(px, -0.5, 1.22), u=6, v=4, zcorte=None)      # r5: facetada (angular)
        bmesh.ops.delete(jo, geom=[v for v in jo.verts if v.co.y > -0.47], context='VERTS'); engrossar(jo, 0.04)
        obj(cj, P, 2, 'joelheira', UL, jo, M['ferro'], col)
        ca = concha((0.62, 0.62, 0.44), T(px, 0, 0.78), 4, lambda c: c.y > 0.18 or abs(c.z) > 0.42)
        obj(cj, P, 2, 'caneleira', LL, ca, M['ferro'], col)
        bico = esfera((0.5, 0.3, 0.2), T(px, -0.55, 0.2), u=14, v=8, zcorte=0.0)
        bmesh.ops.delete(bico, geom=[v for v in bico.verts if v.co.y > -0.5], context='VERTS'); engrossar(bico, 0.04)
        obj(cj, P, 2, 'bico', FT, bico, M['ferro'], col)
        # E3 bordas de prata, tiras de couro na coxa
        fx = [supercaixa((0.64, 0.64, 0.04), T(px, 0, zz), p=6, cortes=5) for zz in (1.2, 0.37)]
        obj(cj, P, 3, 'faixaPerna', LL, juntar(*fx), M['prata'], col)
        tr = [supercaixa((0.56, 0.56, 0.06), T(px, 0, zz), p=6, cortes=5) for zz in (1.95, 1.62)]
        obj(cj, P, 3, 'tiraCoxa', UL, juntar(*tr), M['tira'], col)
        # E4 garra no joelho + rebites
        obj(cj, P, 4, 'espinhoJoelho', UL, espinho(Vector((px, -0.66, 1.26)), Vector((0, -1, 0.55)), 0.42, 0.085), M['prata'], col)   # r5: espinho grande
        se = [dente_serra(Vector((px + d, -0.62, 1.2)), Vector((0, -0.2, 1)), 0.14, 0.06, Vector((0, 1, 0))) for d in (-0.36, -0.18, 0.0, 0.18, 0.36)]
        se += [espinho(Vector((px, -0.78, 0.2)), Vector((0, -1, 0.15)), 0.18, 0.05, seg=5)]
        obj(cj, P, 3, 'serraPerna', LL, juntar(*se[:-1]), M['prata'], col)
        obj(cj, P, 4, 'espinhoBota', FT, se[-1], M['prata'], col)
        obj(cj, P, 4, 'rebitesPerna', LL, rebites([(px + d, -0.64, 0.95) for d in (-0.3, 0.3)] + [(px + d, -0.64, 0.6) for d in (-0.3, 0.3)], 0.035), M['prata'], col)
        # E5 pelo no alto da bota
        anel = toro(0.6, 0.08, T(px, 0, 1.33), seg=20, seg2=6, esc=(1, 1, 1))
        obj(cj, P, 5, 'peloCanela', LL, pelagem(anel, 60, 0.22, 0.055, lambda c, n: n.z < 0.6, claro=0.25, queda=1.6), M['pelo'], col, M['pelo2'])
    return col

for cj, x0 in (('lobo', -2.4), ('urso', 2.4)):
    manequim(x0)
    capuz(cj, x0); peitoral(cj, x0); botas(cj, x0)
# r6 (usuario 17/12: "Nao precisa dessa sobrancelha ... mais simplicidade e modernidade, esta com muitos riscos e linhas"):
# tira sobrancelha, faixas finas de prata, rebites, serrilhas, aneis das ombreiras e o pelo da canela; ficam placas lisas e poucos espinhos grandes.
REMOVER = {'sobrancelha', 'rebites', 'rebitesOmbro', 'rebitesPerna', 'ombreiraBorda', 'faixaBraco', 'faixaPerna', 'tiraCoxa',
           'serra', 'serraOmbro', 'serraPerna', 'prataBaixo', 'peloCanela', 'espinhosPeito', 'espinhosMao', 'tira'}
for o in list(bpy.data.objects):
    if o.type == 'MESH' and not o.name.startswith('Manequim'):
        cam = o.name.split('__')[0].split('_', 3)[-1]
        if cam in REMOVER: bpy.data.objects.remove(o, do_unlink=True)
tot = {}
for o in bpy.data.objects:
    if o.type == 'MESH' and not o.name.startswith('Manequim'):
        cj = o.name.split('_')[0]; tot[cj] = tot.get(cj, 0) + sum(len(p.vertices) - 2 for p in o.data.polygons)
print('TRIS', tot, 'objetos', len([o for o in bpy.data.objects if o.type == 'MESH']))
bpy.ops.wm.save_as_mainfile(filepath=SAIDA)
