# Armaduras do Pantano (16/12/2026) - Pele de Crocodilo e Pele de Basilisco.
# Pedido do usuario: "siga o mesmo sentido das armaduras do lobo ancestral e do urso, porem [...] estetica mais dark e que combine
# mais com o pantano, nao precisa ser necessariamente naquele formato".
# Mesmo sistema das Armaduras da Floresta (Armaduras_Floresta/scripts/construir_armaduras_r2.py): corpo quadrado R15 (pes em z=0,
# frente -Y, cabeca 1,16 centrada em z=4,87), 3 pecas por conjunto, cada peca = colecao "<cj>_<peca>" com objetos
# "<cj>_<peca>_E<n>_<camada>[_E|_D]" (n = etapa da formacao na bancada; _E/_D = lado, para seguir braco/perna).
# Estilo "Cacador do Pantano": couro quase preto encharcado, placas de escama/osteodermo, ossos e dentes amarelados, ferro
# enferrujado, musgo pendurado e brilho de bioluminescencia (Crocodilo = verde-agua; Basilisco = veneno verde-amarelo + crista roxa).
# Uso: blender -b --factory-startup -P construir_armaduras_pantano.py -- <raiz BLENDER> <saida .blend>
import bpy, bmesh, sys, os, math, random
from mathutils import Vector, Matrix
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
a = sys.argv[sys.argv.index('--') + 1:]
RAIZ, SAIDA = a[0], a[1]
bpy.ops.wm.read_factory_settings(use_empty=True)
from _util_floresta import *          # mat, caixa, esfera, cilindro, toro, juntar, tufos, pontos_superficie, T, R, colecao, supercaixa, fita, novo_obj, plano, manequim
random.seed(13)

TEMA = {
    'crocodilo': dict(couro=(0.030, 0.034, 0.024), duro=(0.060, 0.066, 0.040), escama=(0.045, 0.055, 0.032), escama2=(0.11, 0.10, 0.05),
                      osso=(0.50, 0.45, 0.30), ferro=(0.20, 0.12, 0.06), musgo=(0.07, 0.12, 0.035), brilho=(0.15, 0.95, 0.65), crista=(0.08, 0.07, 0.04)),
    'basilisco': dict(couro=(0.024, 0.028, 0.030), duro=(0.040, 0.060, 0.042), escama=(0.030, 0.070, 0.040), escama2=(0.07, 0.12, 0.06),
                      osso=(0.42, 0.40, 0.30), ferro=(0.15, 0.10, 0.06), musgo=(0.06, 0.10, 0.04), brilho=(0.75, 1.00, 0.10), crista=(0.16, 0.035, 0.20)),
}
def mats(cj):
    t = TEMA[cj]
    return dict(couro=mat(cj + '_Couro', t['couro'], 0.75, ruido=0.35), duro=mat(cj + '_CouroDuro', t['duro'], 0.55, ruido=0.3),
                escama=mat(cj + '_Escama', t['escama'], 0.5, ruido=0.45), escama2=mat(cj + '_Escama2', t['escama2'], 0.5, ruido=0.4),
                osso=mat(cj + '_Osso', t['osso'], 0.55, ruido=0.25), ferro=mat(cj + '_Ferro', t['ferro'], 0.6, 0.7, ruido=0.4),
                musgo=mat(cj + '_Musgo', t['musgo'], 0.95, ruido=0.4), brilho=mat(cj + '_Brilho', t['brilho'], 0.3, emis=t['brilho']),
                crista=mat(cj + '_Crista', t['crista'], 0.45, ruido=0.3))

# ---------------------------------------------------------------- pecas extras
def escudo(larg, comp, alto, cf):
    """osteodermo: placa ovalada achatada com uma quilha no meio (escama de crocodilo)."""
    base = esfera((larg / 2, comp / 2, alto * 0.45), cf, u=10, v=6, zcorte=-0.05)
    quilha = caixa((larg * 0.18, comp * 0.8, alto), cf @ T(0, 0, alto * 0.35) @ R('X', 0), 0.02)
    return juntar(base, quilha)

def lamina(base, direcao, comp, larg, esp=0.05, curva=0.25):
    """lamina de crista: triangulo curvo achatado saindo de 'base' na 'direcao'."""
    d = direcao.normalized(); up = Vector((0, 0, 1)) if abs(d.z) < 0.9 else Vector((0, 1, 0))
    lado = d.cross(up).normalized(); nrm = lado.cross(d).normalized()
    bm = bmesh.new(); pts = []
    n = 6
    for i in range(n + 1):
        u = i / n; w = larg * (1 - u) ** 0.8
        c = base + d * comp * u + nrm * (curva * comp * u * u)
        pts.append((c + nrm * w * 0.5, c - nrm * w * 0.5))
    vs = []
    for (p1, p2) in pts:
        vs.append([bm.verts.new(p1 + lado * esp / 2), bm.verts.new(p2 + lado * esp / 2), bm.verts.new(p2 - lado * esp / 2), bm.verts.new(p1 - lado * esp / 2)])
    for i in range(n):
        for j in range(4):
            bm.faces.new((vs[i][j], vs[i + 1][j], vs[i + 1][(j + 1) % 4], vs[i][(j + 1) % 4]))
    bm.faces.new(vs[0][::-1]); bm.faces.new(vs[-1])
    return bm

def dente(base, direcao, comp, r):
    d = direcao.normalized(); q = d.to_track_quat('Z', 'Y').to_matrix().to_4x4()
    return cilindro(r, 0.0, comp, Matrix.Translation(base + d * comp / 2) @ q, seg=7)

def musgo(pts_normais, comp, larg):
    """musgo pendurado: fiapos finos e longos caindo quase reto (barba-de-velho do pantano)."""
    return tufos(pts_normais, comp, larg, seg=4, queda=3.2, var=0.5, claro=0.0)

def corrente(p0, p1, n, r=0.06):
    bms = []
    for i in range(n):
        u = (i + 0.5) / n; p = p0.lerp(p1, u) + Vector((0, 0, -0.08 * math.sin(math.pi * u)))
        d = (p1 - p0).normalized(); q = d.to_track_quat('X', 'Z').to_matrix().to_4x4()
        bms.append(toro(r, r * 0.3, Matrix.Translation(p) @ q @ (R('X', 90) if i % 2 else Matrix()), seg=8, seg2=4, esc=(1.5, 1, 1)))
    return juntar(*bms)

def lado(nome, sx): return nome + ('_E' if sx > 0 else '_D')     # +X no Blender = esquerda do personagem (frente -Y)


def placa_curva(x0, yf, z0, z1, hw, curv, esp, nx=12, nz=8, queixo=0.0):
    """mascara: placa curva (frente -Y) cobrindo o rosto; o meio avanca 'curv'; 'queixo' afina a parte de baixo."""
    bm = bmesh.new(); fr, tr = [], []
    for j in range(nz + 1):
        v = j / nz; z = z0 + (z1 - z0) * v
        w = hw * (1 - queixo * (1 - v) ** 2)
        lf, lt = [], []
        for i in range(nx + 1):
            u = -1 + 2 * i / nx; x = x0 + u * w
            y = yf - curv * (1 - u * u) - 0.04 * math.sin(math.pi * v)
            lf.append(bm.verts.new((x, y, z))); lt.append(bm.verts.new((x, y + esp, z)))
        fr.append(lf); tr.append(lt)
    for j in range(nz):
        for i in range(nx):
            bm.faces.new((fr[j][i], fr[j][i + 1], fr[j + 1][i + 1], fr[j + 1][i]))
            bm.faces.new((tr[j][i], tr[j + 1][i], tr[j + 1][i + 1], tr[j][i + 1]))
    for j in range(nz):
        for a, b in ((fr[j][0], tr[j][0]), (fr[j][nx], tr[j][nx])):
            pass
    borda = [(fr[0][i], fr[0][i + 1], tr[0][i + 1], tr[0][i]) for i in range(nx)] + [(fr[nz][i + 1], fr[nz][i], tr[nz][i], tr[nz][i + 1]) for i in range(nx)]
    borda += [(fr[j + 1][0], fr[j][0], tr[j][0], tr[j + 1][0]) for j in range(nz)] + [(fr[j][nx], fr[j + 1][nx], tr[j + 1][nx], tr[j][nx]) for j in range(nz)]
    for q in borda: bm.faces.new(q)
    return bm

def fenda(x, y, z, comp, alt, ang):
    """olho em fenda inclinada (losango achatado), ligeiramente a frente da mascara."""
    return esfera((comp / 2, 0.03, alt / 2), T(x, y, z) @ R('Y', ang), u=10, v=6)

def mascara(cj, x0, M, col, base):
    """16/12 r3 (pedido do usuario: cobrir a cara sem estragar a armadura): ultima camada do capuz (E5), fecha o rosto."""
    croc = cj == 'crocodilo'
    yf = -0.66
    if croc:
        # placa de couro duro com osteodermos, crista do nariz e bochechas de escama
        pl = [placa_curva(x0, yf, 4.3, 5.38, 0.6, 0.12, 0.06, queixo=0.35)]
        pl += [caixa((0.1, 0.1, 0.62), T(x0, yf - 0.14, 4.98) @ R('X', -6), 0.03)]                # crista do nariz
        pl += [escudo(0.22, 0.2, 0.1, T(x0 + sx * 0.34, yf - 0.06, 4.6) @ R('X', 90) @ R('Z', sx * 20)) for sx in (-1, 1)]
        pl += [escudo(0.18, 0.16, 0.08, T(x0 + sx * 0.18, yf - 0.1, 4.44) @ R('X', 90)) for sx in (-1, 1)]
        novo_obj(base + '_E5_mascara', juntar(*pl), M['duro'], col)
        # sobrancelhas de escama sobre os olhos + dentes fechando a boca (mordida do crocodilo)
        sb = [caixa((0.4, 0.1, 0.09), T(x0 + sx * 0.26, yf - 0.13, 5.17) @ R('Y', sx * -16), 0.03) for sx in (-1, 1)]
        novo_obj(base + '_E5_escamas', juntar(*sb), M['escama2'], col)
        ds = [dente(Vector((x0 + k * 0.1, yf - 0.1 + abs(k) * 0.008, 4.58)), Vector((0, -0.15, -1)), 0.13 - abs(k) * 0.012, 0.025) for k in range(-4, 5)]
        ds += [dente(Vector((x0 + k * 0.1 + 0.05, yf - 0.09, 4.36)), Vector((0, -0.15, 1)), 0.1, 0.022) for k in range(-4, 4)]
        ds += [dente(Vector((x0 + sx * 0.5, yf - 0.02, 4.5)), Vector((sx * 0.4, -0.3, -1)), 0.22, 0.04) for sx in (-1, 1)]
        novo_obj(base + '_E5_osso', juntar(*ds), M['osso'], col)
        ol = [fenda(x0 + sx * 0.25, yf - 0.12, 5.02, 0.3, 0.07, sx * -14) for sx in (-1, 1)]
    else:
        # escamas sobrepostas em fileiras (como pele de serpente), presas de veneno e pequenas cristas roxas nas sobrancelhas
        # 17/12 colisoes: base da mascara acima da gola do peitoral (antes entrava nela)
        pl = [placa_curva(x0, yf, 4.48, 5.38, 0.6, 0.12, 0.06, queixo=0.45)]
        for r in range(4):
            for c in range(-2 if r % 2 == 0 else -1, 3 if r % 2 == 0 else 2):
                dx = c * 0.22 + (0.11 if r % 2 else 0) * 0
                if abs(dx) > 0.5 - r * 0.04: continue
                pl.append(esfera((0.13, 0.04, 0.12), T(x0 + c * 0.22 + (0 if r % 2 == 0 else 0), yf - 0.12 + abs(c) * 0.03, 4.62 + r * 0.17) @ R('X', 12), u=8, v=5))
        novo_obj(base + '_E5_mascara', juntar(*pl), M['escama'], col)
        cr = [lamina(Vector((x0 + sx * 0.3, yf - 0.04, 5.2)), Vector((sx * 0.6, 0.35, 0.75)), 0.38, 0.14, curva=0.3) for sx in (-1, 1)]   # 17/12: base dentro da mascara
        novo_obj(base + '_E5_crista', juntar(*cr), M['crista'], col)
        ds = [dente(Vector((x0 + sx * 0.13, yf - 0.07, 4.76)), Vector((0, -0.1, -1)), 0.26, 0.04) for sx in (-1, 1)]   # 17/12: base dentro da mascara
        novo_obj(base + '_E5_osso', juntar(*ds), M['osso'], col)
        ol = [fenda(x0 + sx * 0.25, yf - 0.14, 5.0, 0.32, 0.06, sx * -18) for sx in (-1, 1)]
    novo_obj(base + '_E5_brilho', juntar(*ol), M['brilho'], col)

# ---------------------------------------------------------------- capuz do Crocodilo: cabeca do proprio Crocodilo Primordial
def cabeca_croc(x0, col, nome):
    glb = RAIZ + '/Criaturas/Crocodilo_Primordial_Ref/export/CR_Crocodilo_Primordial.glb'
    antes = set(bpy.data.objects)
    bpy.ops.import_scene.gltf(filepath=glb)
    novos = set(bpy.data.objects) - antes
    o = bpy.data.objects['Crocodilo_Corpo']
    bm = bmesh.new(); bm.from_mesh(o.data); bm.transform(o.matrix_world)
    # so o cranio e a maxila com os dentes de cima (a mandibula e o pescoco saem)
    def zc(y): return 3.72 if y < -14.0 else (4.12 if y > -12.0 else 3.72 + (4.12 - 3.72) * (y + 14.0) / 2.0)
    rm = [v for v in bm.verts if v.co.y > -10.9 or v.co.z < zc(v.co.y)]
    bmesh.ops.delete(bm, geom=rm, context='VERTS')
    p0 = Vector((0, -11.5, 4.9))                                     # entre os olhos
    xs = [v.co.x for v in bm.verts if -11.9 < v.co.y < -11.0]
    larg = (max(xs) - min(xs)) if xs else 3.2
    s = 1.7 / larg
    q0 = Vector((x0, -0.30, 6.23))   # 17/12: +0.45 (usuario: nao colidir com a touca; entrava ate 0,40)                                   # olhos do crocodilo sobre a testa; maxila logo acima do rosto
    for v in bm.verts:
        d = v.co - p0
        if d.y < 0: d.y *= 0.58                                      # focinho um pouco mais curto (nao vira bico comprido)
        v.co = Vector((d.x, d.y, d.z)) * s + q0
    # 17/12 (usuario: "a cabeca do crocodilo esta torta"): o modelo do Crocodilo nao e centrado em x=0; centraliza no meio da cabeca
    xs2 = [v.co.x for v in bm.verts if -1.8 < v.co.y < -0.2]
    dx = x0 - (min(xs2) + max(xs2)) / 2
    for v in bm.verts: v.co.x += dx
    me = bpy.data.meshes.new(nome); bm.to_mesh(me); bm.free()
    novo = bpy.data.objects.new(nome, me); col.objects.link(novo)
    for m in o.data.materials:
        # 17/12 (usuario: cabeca de cor diferente da armadura): troca a textura de cor pela versao tingida com o TEMA da armadura
        for n in m.node_tree.nodes:
            if n.type == 'TEX_IMAGE' and n.image and 'cor' in n.image.name:
                img = bpy.data.images.load(RAIZ + '/Equipamentos/Armaduras_Pantano/tex/CR_Croc_cor_armadura.png'); img.pack(); n.image = img
        me.materials.append(m)
    for ob in novos: bpy.data.objects.remove(ob, do_unlink=True)
    vs = [v.co for v in me.vertices]
    print('crocodilo cabeca: largura', round(larg, 2), 'escala', round(s, 3), 'y', round(min(v.y for v in vs), 2), round(max(v.y for v in vs), 2),
          'z', round(min(v.z for v in vs), 2), round(max(v.z for v in vs), 2), 'tris', sum(len(p.vertices) - 2 for p in me.polygons))
    return novo, s, p0, q0 + Vector((dx, 0, 0))


def curva_pescoco(x0, t):
    """caminho do pescoco: do corte do cranio (y~0, z 5.66) por cima da nuca ate as costas do capuz (y 0.86, z 4.55)."""
    p0, p1, p2 = Vector((x0, -0.05, 6.07)), Vector((x0, 0.82, 6.0)), Vector((x0, 0.95, 4.5))
    c = (1 - t) ** 2 * p0 + 2 * (1 - t) * t * p1 + t * t * p2
    tg = (2 * (1 - t) * (p1 - p0) + 2 * t * (p2 - p1)).normalized()
    lw = 0.84 - 0.22 * t                                             # meia largura (o corte tem 1,7)
    lh = 0.4 - 0.3 * min(1, t * 2.2)                                 # meia altura: entra cheia no corte e logo achata sobre a nuca
    return c, tg, lw, lh

def pescoco_croc(x0, n=14, seg=20, touca=None):
    """tubo eliptico fechado ao longo de curva_pescoco; a boca da frente encaixa no corte do cranio (fica por dentro dele).
    17/12 (usuario: "de costas fica um buraco entre a cabeca e a cabeca do crocodilo"): com a touca, a metade de baixo do tubo
    desce ate encostar nela (um pouco por dentro), e nao sobra vao entre a touca e o pescoco/cranio."""
    from mathutils.bvhtree import BVHTree
    bvh = None
    if touca is not None:
        tb = bmesh.new(); tb.from_mesh(touca.data); tb.transform(touca.matrix_world); bvh = BVHTree.FromBMesh(tb); tb.free()
    bm = bmesh.new(); aneis = []
    for i in range(n + 1):
        t = i / n; c, tg, lw, lh = curva_pescoco(x0, t)
        lado = Vector((1, 0, 0)); cima = lado.cross(tg).normalized() * -1
        if cima.z < 0: cima = -cima
        anel = []
        for k in range(seg):
            a = 2 * math.pi * k / seg
            rug = 1 + 0.04 * math.sin(a * 6 + i * 1.3)               # dobras do couro
            p = c + lado * math.cos(a) * lw * rug + cima * math.sin(a) * lh * rug
            if bvh is not None and math.sin(a) < 0.35:
                h = bvh.ray_cast(p + Vector((0, 0, 0.6)), Vector((0, 0, -1)), 3.0)
                if h[0] is not None and h[0].z < p.z: p = Vector((p.x, p.y, h[0].z - 0.05))
            anel.append(bm.verts.new(p))
        aneis.append(anel)
    for i in range(n):
        for k in range(seg):
            bm.faces.new((aneis[i][k], aneis[i][(k + 1) % seg], aneis[i + 1][(k + 1) % seg], aneis[i + 1][k]))
    bm.faces.new(list(reversed(aneis[0]))); bm.faces.new(aneis[-1])
    return bm

def capuz(cj, x0):
    M = mats(cj); base = cj + '_capuz'; col = colecao(base); croc = cj == 'crocodilo'
    meia = (0.75, 0.75, 0.72); cc = T(x0, 0.03, 4.9)
    def rosto(v): return v.co.y < -0.42 and v.co.z < 5.36 and abs(v.co.x - x0) < 0.5
    # E1 - capuz de couro encharcado (rosto livre) + manto curto rasgado nos ombros
    sh = supercaixa(meia, cc)
    zb = 4.22 if croc else 4.45      # 17/12 colisoes (Basilisco): o couro termina em cima da gola do peitoral
    bmesh.ops.delete(sh, geom=[v for v in sh.verts if rosto(v) or v.co.z < zb], context='VERTS')
    manto = cilindro(1.15, 0.82, 0.62, T(x0, 0.12, 4.34), seg=22, tampa=False)
    bmesh.ops.delete(manto, geom=[v for v in manto.verts if v.co.y < -0.3], context='VERTS')
    franjas = [caixa((0.2, 0.05, 0.42 + random.uniform(-0.1, 0.12)), T(x0 + math.cos(a) * 1.1, 0.12 + math.sin(a) * 1.05, 3.92) @ R('Z', math.degrees(a) + 90), 0.01)
               for a in [math.radians(-20 + k * 22) for k in range(10)]]
    if croc: novo_obj(base + '_E1_couro', juntar(sh, manto, *franjas), M['couro'], col)
    else:   # 17/12 colisoes: manto e franjas atravessavam as ombreiras e a crista das costas; no Basilisco o couro e so o capuz
        manto.free(); [b.free() for b in franjas]
        novo_obj(base + '_E1_couro', sh, M['couro'], col)
    if croc:
        # E2 - cabeca do crocodilo por cima + casca de escamas fechando a nuca
        cab, s, p0, q0 = cabeca_croc(x0, col, base + '_E2_cabeca')
        nu = supercaixa((meia[0] + 0.06, meia[1] + 0.05, meia[2] + 0.04), cc, cortes=6)
        bmesh.ops.delete(nu, geom=[v for v in nu.verts if v.co.y < -0.05 or v.co.z < 4.3], context='VERTS')
        novo_obj(base + '_E2_escamas', nu, M['escama'], col)
        # 17/12 (usuario: "parece que esta flutuando, por nao ter apoio atras da cabeca e ter cortado"): pescoco de couro de
        # crocodilo que sai do corte do cranio e desce pelas costas do capuz, com osteodermos em fileira (como no animal)
        novo_obj(base + '_E2_nuca', pescoco_croc(x0, touca=bpy.data.objects[base + '_E1_couro']), mat('crocodilo_Pescoco', (0.075, 0.07, 0.035), 0.6, ruido=0.55), col)
        esc = []
        for i in range(8):
            t = (i + 0.35) / 8.4; c, tg, lw, lh = curva_pescoco(x0, t)
            ang = math.degrees(math.atan2(tg.z, tg.y))
            for sx in ((-1, 1) if i % 2 == 0 else (-1, 0, 1)):
                esc.append(escudo(0.34 - t * 0.08, 0.3, 0.2, T(c.x + sx * lw * (0.3 if i % 2 == 0 else 0.56), c.y, c.z + lh * (1.0 - abs(sx) * 0.3) + 0.035) @ R('X', ang) @ R('Y', sx * 16)))
        novo_obj(base + '_E2_escamas2', juntar(*esc), M['escama'], col)
        # E3 - musgo pendurado + colar de dentes com fecho de ferro
        pts = pontos_superficie(supercaixa((meia[0] + 0.1, meia[1] + 0.08, meia[2]), cc, cortes=5), 120, lambda c, n: c.y > -0.2 and c.z < 5.3)
        novo_obj(base + '_E3_musgo', musgo(pts, 0.55, 0.05), M['musgo'], col)
        zf = 4.12
        ds = [dente(Vector((x0 + math.sin(t) * 0.55, -0.62 + (1 - math.cos(t)) * 0.25, zf + 0.12 - abs(math.sin(t)) * 0.05)), Vector((0, -0.25, -1)), 0.22 - abs(t) * 0.05, 0.045)
              for t in [(-0.9 + k * 0.3) for k in range(7)]]
        novo_obj(base + '_E3_osso', juntar(*ds), M['osso'], col)
        fe = juntar(cilindro(0.17, 0.17, 0.06, T(x0, -0.66, zf) @ R('X', 90), seg=8),
                    cilindro(0.025, 0.025, 1.0, T(x0, -0.55, zf + 0.14) @ R('Y', 90), seg=6))
        novo_obj(base + '_E3_ferro', fe, M['ferro'], col)
        # E4 - olhos verdes acesos no cranio do crocodilo e runa no fecho
        olhos = []
        for sx in (-1, 1):
            p = (Vector((sx * 0.62, -11.3, 4.95)) - p0) * s + q0
            olhos.append(esfera((0.07, 0.09, 0.05), T(p.x, p.y, p.z)))
        olhos.append(esfera((0.09, 0.04, 0.09), T(x0, -0.7, zf)))
        novo_obj(base + '_E4_brilho', juntar(*olhos), M['brilho'], col)
    else:
        # E2 - cranio de escamas com arcadas pesadas sobre os olhos (sem cabeca de bicho: casca de reptil por cima do capuz)
        # 17/12 colisoes: a cupula antiga (esfera) era mais estreita que a caixa de couro e os cantos escuros saiam por ela.
        # Agora e um superelipsoide mais redondo (p=3) e maior, que envolve a caixa com folga; os enfeites ficam sobre a casca.
        CA, CB, CC = (0.97, 0.99, 0.88)
        cr = supercaixa((CA, CB, CC), T(x0, 0.03, 4.9), p=3, cortes=9)
        bmesh.ops.delete(cr, geom=[v for v in cr.verts if v.co.z < 4.95 or (v.co.z < 5.3 and v.co.y < -0.3)], context='VERTS')
        def casca(dx, dy, folga=0.0):     # altura da casca sobre (x0+dx, 0.03+dy)
            k = 1 - abs(dx / CA) ** 3 - abs(dy / CB) ** 3
            return 4.9 + CC * max(k, 0) ** (1 / 3) + folga
        def frente(z):                     # y da frente da casca na altura z (meio)
            k = 1 - abs((z - 4.9) / CC) ** 3
            return 0.03 - CB * max(k, 0) ** (1 / 3)
        arc = [esfera((0.34, 0.16, 0.12), T(x0 + sx * 0.33, frente(5.42) - 0.02, 5.42) @ R('X', -15) @ R('Y', sx * -14), u=12, v=8) for sx in (-1, 1)]
        nar = [escudo(0.3, 0.34, 0.12, T(x0, frente(5.6) + 0.04, 5.6) @ R('X', -48))]
        esc = [escudo(0.28, 0.3, 0.12, T(x0 + sx * 0.55, 0.1 + i * 0.24, casca(sx * 0.55, 0.07 + i * 0.24, -0.01)) @ R('X', 18 + i * 22) @ R('Y', sx * 38)) for sx in (-1, 1) for i in range(3)]
        novo_obj(base + '_E2_escamas', juntar(cr, *arc, *nar, *esc), M['escama'], col)
        # E3 - crista em laminas roxas da testa a nuca + espinhos dos lados (babado) + musgo
        lm = []
        for i in range(6):
            b = Vector((x0, -0.45 + i * 0.24, 5.74 - max(0, i - 2) * 0.14))
            b.z = min(b.z, casca(0, b.y - 0.03) - 0.07)          # 17/12 espinhos soltos: base afundada na casca
            lm.append(lamina(b, Vector((0, 1.0, 0.75 - i * 0.1)), 0.62 - abs(i - 2) * 0.06, 0.34, curva=0.3))
        for sx in (-1, 1):
            for k in range(3):
                lm.append(lamina(Vector((x0 + sx * 0.78, -0.1 + k * 0.25, 5.15 - k * 0.15)), Vector((sx * 1.0, 0.6, 0.25 - k * 0.1)), 0.55 - k * 0.08, 0.2, curva=0.3))
        novo_obj(base + '_E3_crista', juntar(*lm), M['crista'], col)
        # 17/12 colisoes: musgo so no couro de tras abaixo da casca (antes nascia por dentro dela)
        pts = pontos_superficie(supercaixa((meia[0] + 0.02, meia[1] + 0.02, meia[2]), cc, cortes=5), 70, lambda c, n: c.y > 0.3 and 4.5 < c.z < 4.92)
        novo_obj(base + '_E3_musgo', musgo(pts, 0.42, 0.045), M['musgo'], col)
        # E4 - olhos de veneno nas arcadas + presa pendurada com gota acesa
        ol = []                                                   # r3: os olhos agora sao as fendas da mascara (E5)
        # 17/12 colisoes: a presa ficava dentro da gola do peitoral; agora pende na frente dela (y -1.1), sem a barra que atravessava
        yp = -1.16
        ol.append(esfera((0.06, 0.06, 0.09), T(x0, yp - 0.03, 3.86)))
        novo_obj(base + '_E4_brilho', juntar(*ol), M['brilho'], col)
        zf = 4.12
        # 17/12 espinhos soltos: as presas laterais ficavam fora do disco de ferro (x 0.18 > raio 0.14); agora nascem dentro dele
        novo_obj(base + '_E4_osso', juntar(dente(Vector((x0, yp + 0.02, zf + 0.08)), Vector((0, -0.1, -1)), 0.35, 0.06),
                                           dente(Vector((x0 - 0.09, yp + 0.02, zf + 0.1)), Vector((-0.2, -0.1, -1)), 0.24, 0.04),
                                           dente(Vector((x0 + 0.09, yp + 0.02, zf + 0.1)), Vector((0.2, -0.1, -1)), 0.24, 0.04)), M['osso'], col)
        novo_obj(base + '_E4_ferro', juntar(cilindro(0.14, 0.14, 0.13, T(x0, yp + 0.02, zf + 0.12) @ R('X', 90), seg=6),   # 17/12: disco mais grosso segura as presas
                                            caixa((0.05, 0.05, 0.22), T(x0, yp + 0.04, zf + 0.3), 0.01)), M['ferro'], col)
    mascara(cj, x0, M, col, base)
    return col

# ---------------------------------------------------------------- peitoral
def peitoral(cj, x0):
    M = mats(cj); base = cj + '_peitoral'; col = colecao(base); croc = cj == 'crocodilo'
    # E1 - gibao de couro escuro + saiote de tiras rasgadas
    corpo = caixa((2.18, 1.22, 2.2), T(x0, 0, 3.32), 0.3, 3)
    sai = []
    for fy in (-0.62, 0.62):
        for dx in (-0.78, -0.39, 0.0, 0.39, 0.78):
            sai.append(caixa((0.34, 0.07, 0.62 + random.uniform(-0.12, 0.15)), T(x0 + dx, fy, 2.08) @ R('X', 8 if fy > 0 else -8) @ R('Y', random.uniform(-6, 6)), 0.02))
    novo_obj(base + '_E1_couro', juntar(corpo, *sai), M['couro'], col)
    # E2 - placas: osteodermos em fileiras (Crocodilo) / escamas sobrepostas (Basilisco), na frente e nas costas
    pl = []
    for fy, sgn in ((-0.66, -1), (0.66, 1)):
        for r in range(4):
            for c in range(4 if r < 3 else 3):
                x = x0 + (c - (1.5 if r < 3 else 1.0)) * 0.42
                z = 4.0 - r * 0.42
                if croc: pl.append(escudo(0.36, 0.38, 0.16, T(x, fy, z) @ R('X', sgn * -90) @ R('X', 0)))
                else:
                    # 17/12 colisoes: telhas de serpente. Passo 0.44 com 0.4 de largura (folga na fileira); a fileira de cima fica
                    # mais para fora e a borda de baixo de cada escama inclina para fora, cobrindo o alto da fileira de baixo.
                    xb = x0 + (c - (1.5 if r < 3 else 1.0)) * 0.44
                    if sgn > 0:                                            # costas: canal fino para a crista dorsal (lamina de 0.05)
                        if abs(xb - x0) < 0.1: continue
                        xb += 0.05 if xb > x0 else -0.05
                    zb2 = 3.94 - r * 0.37
                    pl.append(esfera((0.2, 0.06, 0.22), T(xb, fy + sgn * (0.03 + (3 - r) * 0.045), zb2) @ R('X', sgn * 16), u=10, v=6))
    novo_obj(base + '_E2_placas', juntar(*pl), M['escama'], col)
    # E3/E4 - ombreiras (uma por braco): escudo grande de escamas + espinhos / laminas
    for k, sx in enumerate((1, -1)):
        ox = x0 + sx * 1.47
        om = []
        for i in range(3):
            om.append(esfera((0.86 - i * 0.09, 0.8 - i * 0.08, 0.5 - i * 0.04), T(ox + sx * i * 0.05, 0, 4.2 - i * 0.24) @ R('Y', sx * 16), u=14, v=8, zcorte=-0.25))
        if croc:
            for g in range(3): om.append(escudo(0.3, 0.42, 0.2, T(ox + sx * 0.12, -0.32 + g * 0.32, 4.6) @ R('Y', sx * 20)))
        nome = base + '_E%d_ombreira' % (3 + k)
        novo_obj(lado(nome, sx), juntar(*om), M['duro'], col)
        pon = []
        if croc:
            for g in range(4): pon.append(dente(Vector((ox + sx * 0.35, -0.42 + g * 0.28, 4.55)), Vector((sx * 0.8, 0, 0.6)), 0.34 - abs(g - 1.5) * 0.04, 0.07))
        else:
            for g in range(4): pon.append(lamina(Vector((ox + sx * 0.25, -0.4 + g * 0.27, 4.62)), Vector((sx * 0.7, 0.3, 0.8)), 0.6 - abs(g - 1.5) * 0.06, 0.24, curva=0.3))
        novo_obj(lado(base + '_E%d_%s' % (3 + k, 'osso' if croc else 'crista'), sx), juntar(*pon), M['osso'] if croc else M['crista'], col)
        anel = toro(0.74, 0.12, T(ox, 0, 3.9) @ R('Y', sx * 14), seg=18, seg2=6, esc=(1, 0.95, 0.6))
        pts = pontos_superficie(anel, 90, (lambda c, n: n.z < 0.6) if croc else (lambda c, n, ox=ox, sx=sx: n.z < 0.6 and sx * (c.x - ox) > -0.3))
        anel.free()
        novo_obj(lado(base + '_E%d_musgo' % (3 + k), sx), musgo(pts, 0.6, 0.05), M['musgo'], col)
    # E5 - gola de escamas e pele molhada + corrente de ferro cruzada
    if croc:
        gola = toro(0.84, 0.24, T(x0, 0, 4.3), seg=26, seg2=8, esc=(1, 0.8, 0.65))
        gp = [escudo(0.26, 0.3, 0.12, T(x0 + math.cos(t) * 0.9, math.sin(t) * 0.72, 4.42) @ R('Z', math.degrees(t) + 90) @ R('X', -35))
              for t in [math.radians(-160 + k * 28) for k in range(12)]]
    else:   # 17/12 colisoes: gola um pouco mais larga, para o capuz de couro assentar em cima dela (antes atravessava o tubo)
        gola = toro(0.84, 0.24, T(x0, 0, 4.3), seg=26, seg2=8, esc=(1.05, 0.98, 0.65))
        gp = [escudo(0.26, 0.3, 0.12, T(x0 + math.cos(t) * 0.95, math.sin(t) * 0.88, 4.42) @ R('Z', math.degrees(t) + 90) @ R('X', -35))
              for t in [math.radians(-160 + k * 28) for k in range(12)]]
    novo_obj(base + '_E5_gola', juntar(gola, *gp), M['escama2'], col)
    if croc:
        novo_obj(base + '_E5_ferro', juntar(corrente(Vector((x0 - 0.9, -0.66, 4.15)), Vector((x0 + 0.6, -0.66, 2.7)), 9),
                                            corrente(Vector((x0 + 0.9, 0.66, 4.15)), Vector((x0 - 0.6, 0.66, 2.7)), 9)), M['ferro'], col)
    else:   # 17/12 colisoes: corrente da frente por FORA das escamas (passava por dentro); a de tras saiu (cruzava a crista dorsal)
        novo_obj(base + '_E5_ferro', corrente(Vector((x0 - 0.86, -0.99, 4.02)), Vector((x0 + 0.6, -0.86, 2.62)), 9), M['ferro'], col)
    # E6 - cinto largo com fivela de ferro, cranio pequeno pendurado e (Basilisco) frascos de veneno
    cinto = toro(1.04, 0.1, T(x0, 0, 2.4), seg=28, seg2=6, esc=(1.1, 0.64, 1.1))
    novo_obj(base + '_E6_duro', cinto, M['duro'], col)
    fv = [cilindro(0.2, 0.2, 0.07, T(x0, -0.72, 2.4) @ R('X', 90), seg=6), caixa((0.08, 0.05, 0.3), T(x0, -0.76, 2.4), 0.01)]
    fv += [esfera((0.05, 0.035, 0.05), T(x0 + dx, -0.69 if croc else -0.99, 3.95 if croc else 4.04), u=8, v=5) for dx in ((-0.8, 0.8) if croc else (-0.86,))]
    novo_obj(base + '_E6_ferro', juntar(*fv), M['ferro'], col)
    cranio = juntar(esfera((0.15, 0.13, 0.13), T(x0 + 0.55, -0.74, 2.2)), caixa((0.16, 0.1, 0.08), T(x0 + 0.55, -0.8, 2.08), 0.03),
                    dente(Vector((x0 + 0.5, -0.82, 2.06)), Vector((0, 0, -1)), 0.1, 0.02), dente(Vector((x0 + 0.6, -0.82, 2.06)), Vector((0, 0, -1)), 0.1, 0.02))
    novo_obj(base + '_E6_osso', cranio, M['osso'], col)
    # E7 - brilho: Crocodilo = veios verde-agua entre os osteodermos do peito; Basilisco = frascos de veneno no cinto + olho na fivela
    if croc:
        rnd = random.Random(7); gem = []
        for (cx, cz) in ((-0.42, 3.6), (0.21, 3.8), (0.0, 3.2), (-0.21, 2.95), (0.42, 3.38), (0.63, 3.0)):
            gem.append(caixa((0.025, 0.02, 0.34), T(x0 + cx, -0.76, cz) @ R('Y', rnd.uniform(-35, 35)), 0.0))
        gem += [esfera((0.09, 0.05, 0.09), T(x0, -0.8, 2.4))]
    else:
        gem = [cilindro(0.07, 0.06, 0.24, T(x0 + dx, -0.78, 2.2), seg=8) for dx in (-0.35, -0.6)]
        gem += [esfera((0.12, 0.05, 0.08), T(x0, -0.8, 2.4))]
    novo_obj(base + '_E7_brilho', juntar(*gem), M['brilho'], col)
    if not croc:   # crista dorsal roxa nas costas
        lm = [lamina(Vector((x0, 0.63, 3.98 - i * 0.34)), Vector((0, 1.0, 0.35)), 0.55 - abs(i - 1.5) * 0.06, 0.26, curva=0.3) for i in range(5)]
        novo_obj(base + '_E7_crista', juntar(*lm), M['crista'], col)
    else:          # fileira de escudos altos nas costas (dorso do crocodilo)
        lm = [escudo(0.3, 0.36, 0.3, T(x0 + sx * 0.25, 0.72, 4.05 - i * 0.4) @ R('X', 90)) for i in range(5) for sx in (-1, 1)]
        novo_obj(base + '_E7_escamas', juntar(*lm), M['escama2'], col)
    return col

# ---------------------------------------------------------------- botas (uma malha por perna em cada camada)
def botas(cj, x0):
    M = mats(cj); base = cj + '_botas'; col = colecao(base); croc = cj == 'crocodilo'
    for sx in (1, -1):
        px = x0 + sx * 0.5
        if croc: cano = juntar(caixa((1.14, 1.14, 1.25), T(px, 0.0, 0.72), 0.3, 3), caixa((0.98, 1.32, 0.42), T(px, -0.22, 0.21), 0.16, 3))
        else:    # 17/12 colisoes: as duas botas se cruzavam no meio; o lado de dentro agora para em x0 (as pernas se tocam ali)
            cano = juntar(caixa((1.06, 1.14, 1.25), T(px + sx * 0.04, 0.0, 0.72), 0.3, 3), caixa((0.96, 1.32, 0.42), T(px + sx * 0.03, -0.22, 0.21), 0.16, 3))
        novo_obj(lado(base + '_E1_cano', sx), cano, M['couro'], col)
        if croc:
            pl = [escudo(0.4, 0.34, 0.16, T(px, -0.6, 0.55 + i * 0.36) @ R('X', 90)) for i in range(3)]
            pl += [escudo(0.34, 0.3, 0.14, T(px + sx * 0.6, 0.0, 0.7 + i * 0.36) @ R('Y', sx * -90)) for i in range(2)]
        else:
            # 17/12 colisoes: 2x2 escamas entre as tiras de ferro (antes 4 sobrepostas e cortadas pelas tiras)
            pl = [esfera((0.18, 0.06, 0.18), T(px + sx * 0.04 + dx, -0.62, zz) @ R('X', -12), u=10, v=6) for zz in (0.75, 1.24) for dx in (-0.2, 0.2)]
        pl.append(caixa((0.9, 0.12, 0.3), T(px, -0.86, 0.24) @ R('X', 20), 0.06))
        novo_obj(lado(base + '_E2_placas', sx), juntar(*pl), M['escama'], col)
        if croc:
            ti = [caixa((1.2, 1.2, 0.1), T(px, 0.0, zz), 0.04, 1) for zz in (0.5, 1.0)]
            ti += [caixa((0.16, 0.06, 0.16), T(px + sx * 0.3, -0.62, zz), 0.02) for zz in (0.5, 1.0)]
        else:
            ti = [caixa((1.08, 1.2, 0.1), T(px + sx * 0.045, 0.0, zz), 0.04, 1) for zz in (0.5, 1.0)]
            ti += [caixa((0.14, 0.05, 0.14), T(px + sx * 0.46, -0.62, zz), 0.02) for zz in (0.5, 1.0)]
        novo_obj(lado(base + '_E3_ferro', sx), juntar(*ti), M['ferro'], col)
        gs = [dente(Vector((px + (g - 1) * 0.28, -0.92, 0.12)), Vector((0, -1, -0.15)), 0.3 if croc else 0.24, 0.07) for g in range(3)]
        novo_obj(lado(base + '_E4_osso', sx), juntar(*gs), M['osso'], col)
        anel = toro(0.72, 0.1, T(px, 0.0, 1.38), seg=18, seg2=6)
        pts = pontos_superficie(anel, 70, None if croc else (lambda c, n, px=px, sx=sx: sx * (c.x - px) > -0.25 and c.y > -0.3)); anel.free()   # Basilisco: musgo fora da frente (cruzava as escamas)
        novo_obj(lado(base + '_E5_musgo', sx), musgo(pts, 0.45, 0.045), M['musgo'], col)
        if croc:
            el = [caixa((0.03, 0.02, 0.8), T(px, -0.68, 0.9), 0.0), esfera((0.07, 0.04, 0.07), T(px + sx * 0.3, -0.66, 1.0))]
        else:
            el = [lamina(Vector((px + sx * 0.55, 0.1 + k * 0.2, 1.1 + k * 0.08)), Vector((sx * 0.8, 0.5, 0.6)), 0.42 - k * 0.08, 0.18, curva=0.3) for k in range(2)]
        novo_obj(lado(base + '_E5_%s' % ('brilho' if croc else 'crista'), sx), juntar(*el), M['brilho'] if croc else M['crista'], col)
    return col

for cj, x0 in (('crocodilo', -2.4), ('basilisco', 2.4)):
    manequim(x0)
    capuz(cj, x0); peitoral(cj, x0); botas(cj, x0)

# 17/12 espinhos soltos (pedido do usuario): a base de cada espinho/lamina/presa do Basilisco desce ate dentro da peca
# onde nasce (raiz escondida), para nao ficar flutuando. O Crocodilo (aprovado) nao passa por aqui.
import pontas_assentar
pontas_assentar.assentar('basilisco')

for c in bpy.data.collections:
    if c.name.startswith(('crocodilo_', 'basilisco_')):
        tris = sum(sum(len(p.vertices) - 2 for p in o.data.polygons) for o in c.objects)
        print('PECA', c.name, 'objetos', len(c.objects), 'tris', tris)
bpy.ops.wm.save_as_mainfile(filepath=SAIDA)
