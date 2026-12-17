# r2 (15/12): corpo quadrado padrao do Roblox (cabeca 1,16 centrada em z=4,87; tronco 2,59-4,29), Lobo = Ar (vento + penas), Urso = Terra (pedra + ambar), mais brilho.
# Armaduras da Floresta Ancestral (lote 15/12) - Pele de Lobo e Pele de Urso, estilo "Cacador da floresta".
# Uso: blender -b -P construir_armaduras.py -- <raiz BLENDER> <saida .blend>
# Unidade: 1 = 1 stud. Personagem R15 com os pes em z=0, frente para -Y.
# Cada peca = colecao "<conjunto>_<peca>" com objetos "<conjunto>_<peca>_E<n>_<camada>" (n = etapa de formacao na bancada).
import bpy, bmesh, sys, math, random
from mathutils import Vector, Matrix

a = sys.argv[sys.argv.index('--') + 1:]
RAIZ, SAIDA = a[0], a[1]
bpy.ops.wm.read_factory_settings(use_empty=True)
random.seed(7)

# ---------------------------------------------------------------- materiais
def mat(nome, cor, rough=0.6, metal=0.0, emis=None, ruido=0.0):
    m = bpy.data.materials.get(nome)
    if m: return m
    m = bpy.data.materials.new(nome); m.use_nodes = True
    nt = m.node_tree; b = nt.nodes['Principled BSDF']
    b.inputs['Roughness'].default_value = rough; b.inputs['Metallic'].default_value = metal
    if ruido > 0:
        n = nt.nodes.new('ShaderNodeTexNoise'); n.inputs['Scale'].default_value = 18; n.inputs['Detail'].default_value = 6
        r = nt.nodes.new('ShaderNodeValToRGB'); r.color_ramp.elements[0].color = [c * (1 - ruido) for c in cor] + [1]; r.color_ramp.elements[1].color = [min(1, c * (1 + ruido)) for c in cor] + [1]
        nt.links.new(n.outputs['Fac'], r.inputs['Fac']); nt.links.new(r.outputs['Color'], b.inputs['Base Color'])
    else:
        b.inputs['Base Color'].default_value = list(cor) + [1]
    if emis:
        b.inputs['Emission Color'].default_value = list(emis) + [1]; b.inputs['Emission Strength'].default_value = 4
    return m

TEMA = {
    'lobo': dict(couro=(0.07, 0.05, 0.04), duro=(0.17, 0.12, 0.085), pelo=(0.24, 0.245, 0.26), pelo2=(0.70, 0.72, 0.75),
                 metal=(0.80, 0.83, 0.88), brilho=(0.25, 0.95, 1.00), gema=(0.05, 0.75, 0.65)),
    'urso': dict(couro=(0.16, 0.09, 0.05), duro=(0.30, 0.18, 0.09), pelo=(0.33, 0.19, 0.09), pelo2=(0.52, 0.34, 0.18),
                 metal=(0.72, 0.50, 0.22), brilho=(1.00, 0.55, 0.10), gema=(0.95, 0.50, 0.08)),
}
def mats(cj):
    t = TEMA[cj]
    return dict(couro=mat(cj + '_Couro', t['couro'], 0.7, ruido=0.35), duro=mat(cj + '_CouroDuro', t['duro'], 0.5, ruido=0.25),
                pelo=mat(cj + '_Pelo', t['pelo'], 0.9, ruido=0.3), pelo2=mat(cj + '_PeloClaro', t['pelo2'], 0.9, ruido=0.2),
                metal=mat(cj + '_Bronze', t['metal'], 0.18, 1.0), brilho=mat(cj + '_Brilho', t['gema'], 0.3, emis=t['brilho']),
                marfim=mat('Marfim', (0.88, 0.84, 0.72), 0.45), corda=mat('Corda', (0.32, 0.24, 0.15), 0.9),
                vento=mat('lobo_Vento', (0.55, 0.95, 1.0), 0.2, emis=(0.45, 0.95, 1.0)), pena=mat('lobo_Pena', (0.82, 0.86, 0.9), 0.2, 1.0),
                pedra=mat('urso_Pedra', (0.36, 0.32, 0.28), 0.85, ruido=0.4), ambar=mat('urso_Ambar', (1.0, 0.55, 0.08), 0.2, emis=(1.0, 0.5, 0.05)))

# ---------------------------------------------------------------- utilidades de malha
def novo_obj(nome, bm, material, col, material2=None):
    me = bpy.data.meshes.new(nome); bm.to_mesh(me); bm.free()
    o = bpy.data.objects.new(nome, me); col.objects.link(o)
    me.materials.append(material)
    if material2: me.materials.append(material2)
    for p in me.polygons: p.use_smooth = True
    return o

def caixa(tam, cf, bev=0.0, seg=2):
    bm = bmesh.new(); bmesh.ops.create_cube(bm, size=1)
    bmesh.ops.scale(bm, vec=Vector(tam), verts=bm.verts)
    if bev > 0: bmesh.ops.bevel(bm, geom=bm.edges[:] + bm.verts[:], offset=bev, segments=seg, affect='EDGES', profile=0.5)
    bmesh.ops.transform(bm, matrix=cf, verts=bm.verts)
    return bm

def esfera(raios, cf, u=16, v=10, zcorte=None, manter_cima=True):
    bm = bmesh.new(); bmesh.ops.create_uvsphere(bm, u_segments=u, v_segments=v, radius=1)
    if zcorte is not None:
        rm = [x for x in bm.verts if (x.co.z < zcorte - 1e-4 if manter_cima else x.co.z > zcorte + 1e-4)]
        bmesh.ops.delete(bm, geom=rm, context='VERTS')
    bmesh.ops.scale(bm, vec=Vector(raios), verts=bm.verts)
    bmesh.ops.transform(bm, matrix=cf, verts=bm.verts)
    return bm

def cilindro(r1, r2, h, cf, seg=16, tampa=True):
    bm = bmesh.new(); bmesh.ops.create_cone(bm, cap_ends=tampa, segments=seg, radius1=r1, radius2=r2, depth=h)
    bmesh.ops.transform(bm, matrix=cf, verts=bm.verts)
    return bm

def toro(R, r, cf, seg=24, seg2=8, esc=(1, 1, 1)):
    bm = bmesh.new()
    vs = []
    for i in range(seg):
        a1 = 2 * math.pi * i / seg; anel = []
        for j in range(seg2):
            a2 = 2 * math.pi * j / seg2
            p = Vector(((R + r * math.cos(a2)) * math.cos(a1), (R + r * math.cos(a2)) * math.sin(a1), r * math.sin(a2)))
            anel.append(bm.verts.new(Vector((p.x * esc[0], p.y * esc[1], p.z * esc[2]))))
        vs.append(anel)
    for i in range(seg):
        for j in range(seg2):
            bm.faces.new((vs[i][j], vs[(i + 1) % seg][j], vs[(i + 1) % seg][(j + 1) % seg2], vs[i][(j + 1) % seg2]))
    bmesh.ops.transform(bm, matrix=cf, verts=bm.verts)
    return bm

def juntar(*bms):
    out = bmesh.new()
    for b in bms:
        me = bpy.data.meshes.new('t'); b.to_mesh(me); b.free(); out.from_mesh(me); bpy.data.meshes.remove(me)
    return out

def tufos(pts_normais, comp, larg, seg=5, queda=0.55, var=0.35, claro=0.0):
    """pelo em mechas: lamina achatada por ponto, inclinada para baixo (gravidade); 'claro' = fracao com material 1."""
    bm = bmesh.new()
    for p, n in pts_normais:
        L = comp * (1 + random.uniform(-var, var))
        d = (n.normalized() + Vector((0, 0, -queda)) + Vector((random.uniform(-.2, .2), random.uniform(-.2, .2), 0))).normalized()
        base = []
        t1 = d.orthogonal().normalized(); t2 = d.cross(t1)
        w = larg * (1 + random.uniform(-var, var))
        for k in range(seg):
            ang = 2 * math.pi * k / seg
            base.append(bm.verts.new(p + (t1 * math.cos(ang) + t2 * math.sin(ang) * 0.3) * w))
        ponta = bm.verts.new(p + d * L + t1 * random.uniform(-.3, .3) * w)
        mi = 1 if random.random() < claro else 0
        for k in range(seg):
            f = bm.faces.new((base[k], base[(k + 1) % seg], ponta)); f.material_index = mi
    return bm

def pontos_superficie(bm_base, n, filtro=None):
    """amostra n pontos (com normal) sobre as faces de um bmesh (sem consumi-lo)."""
    fs = [f for f in bm_base.faces if (filtro is None or filtro(f.calc_center_median(), f.normal))]
    areas = [f.calc_area() for f in fs]; tot = sum(areas) or 1
    out = []
    for _ in range(n):
        x = random.uniform(0, tot); acc = 0
        for f, ar in zip(fs, areas):
            acc += ar
            if acc >= x:
                vs = [v.co for v in f.verts]; w = [random.random() for _ in vs]; s = sum(w)
                out.append((sum((c * wi for c, wi in zip(vs, w)), Vector()) / s, f.normal.copy()))
                break
    return out

def copia(bm):
    me = bpy.data.meshes.new('t'); bm.to_mesh(me); c = bmesh.new(); c.from_mesh(me); bpy.data.meshes.remove(me); return c

def T(x, y, z): return Matrix.Translation(Vector((x, y, z)))
def R(eixo, graus): return Matrix.Rotation(math.radians(graus), 4, eixo)

def colecao(nome):
    c = bpy.data.collections.new(nome); bpy.context.scene.collection.children.link(c); return c

def supercaixa(meia, cf, p=6, cortes=7):
    """cubo arredondado (superelipsoide) que envolve a cabeca quadrada sem canto atravessando."""
    bm = bmesh.new(); bmesh.ops.create_cube(bm, size=2)
    bmesh.ops.subdivide_edges(bm, edges=bm.edges[:], cuts=cortes, use_grid_fill=True)
    for v in bm.verts:
        x, y, z = v.co; n = (abs(x) ** p + abs(y) ** p + abs(z) ** p) ** (1 / p)
        v.co = Vector((x / n * meia[0], y / n * meia[1], z / n * meia[2]))
    bmesh.ops.transform(bm, matrix=cf, verts=bm.verts)
    return bm

def fita(pts, larg, esp=0.035, afina=True):
    """fita solida ao longo de uma curva (lista de Vector); afina nas pontas."""
    bm = bmesh.new(); aneis = []; n = len(pts)
    for i, p in enumerate(pts):
        t = (pts[min(i + 1, n - 1)] - pts[max(i - 1, 0)]).normalized()
        up = Vector((0, 0, 1)) if abs(t.z) < 0.9 else Vector((1, 0, 0))
        b = t.cross(up).normalized(); nn = b.cross(t).normalized()
        k = math.sin(math.pi * i / (n - 1)) if afina else 1.0
        w = larg * (0.25 + 0.75 * k); e = esp * (0.4 + 0.6 * k)
        aneis.append([bm.verts.new(p + nn * w / 2 + b * e / 2), bm.verts.new(p - nn * w / 2 + b * e / 2),
                      bm.verts.new(p - nn * w / 2 - b * e / 2), bm.verts.new(p + nn * w / 2 - b * e / 2)])
    for i in range(n - 1):
        for j in range(4):
            bm.faces.new((aneis[i][j], aneis[i + 1][j], aneis[i + 1][(j + 1) % 4], aneis[i][(j + 1) % 4]))
    bm.faces.new(aneis[0][::-1]); bm.faces.new(aneis[-1])
    return bm

def espiral(centro, raio, z0, z1, voltas, n=40, fase=0.0, eixo='Z', esc=(1, 1)):
    pts = []
    for i in range(n):
        u = i / (n - 1); a = fase + 2 * math.pi * voltas * u; r = raio * (0.75 + 0.25 * math.sin(math.pi * u))
        d = (r * math.cos(a) * esc[0], r * math.sin(a) * esc[1], z0 + (z1 - z0) * u)
        if eixo == 'Z': pts.append(centro + Vector(d))
        else: pts.append(centro + Vector((d[2], d[0], d[1])))
    return pts

def pena(base, direcao, comp, larg):
    """pena: lamina achatada + haste, apontando em 'direcao'."""
    d = direcao.normalized(); q = d.to_track_quat('Z', 'Y').to_matrix().to_4x4()
    lam = esfera((larg, larg * 0.18, comp / 2), Matrix.Translation(base + d * comp / 2) @ q, u=10, v=8)
    hs = cilindro(0.018, 0.008, comp * 1.08, Matrix.Translation(base + d * comp / 2) @ q, seg=5)
    return juntar(lam, hs)

def rocha(raio, cf, seed, ach=(1, 1, 1)):
    rnd = random.Random(seed); bm = bmesh.new(); bmesh.ops.create_icosphere(bm, subdivisions=1, radius=1)
    for v in bm.verts: v.co *= 1 + rnd.uniform(-0.28, 0.22)
    bmesh.ops.scale(bm, vec=Vector((raio * ach[0], raio * ach[1], raio * ach[2])), verts=bm.verts)
    bmesh.ops.transform(bm, matrix=cf, verts=bm.verts)
    return bm

def cristal(r, h, cf):
    return juntar(cilindro(r, r, h, cf @ T(0, 0, h / 2), seg=6), cilindro(r, 0.0, r * 2.2, cf @ T(0, 0, h + r * 1.1), seg=6))

def plano(obj):
    for p in obj.data.polygons: p.use_smooth = False

# ---------------------------------------------------------------- manequim R15 (so referencia)
def manequim(x0):
    c = colecao('Manequim_%d' % x0); m = mat('Manequim', (0.62, 0.62, 0.64), 0.8)
    partes = [((1.94, 1.0, 1.7), (0, 0, 3.44)), ((1.99, 1.0, 0.4), (0, 0, 2.39)), ((1.16, 1.16, 1.18), (0, 0, 4.87)),
              ((1.0, 1.0, 2.32), (-1.47, 0, 3.33)), ((1.0, 1.0, 2.32), (1.47, 0, 3.33)), ((1.0, 1.0, 2.4), (-0.5, 0, 1.2)), ((1.0, 1.0, 2.4), (0.5, 0, 1.2))]
    for tam, p in partes:
        novo_obj('Manequim', caixa(tam, T(p[0] + x0, p[1], p[2]), 0.06), m, c)
    return c

# ---------------------------------------------------------------- capuz: cabeca do animal
def cabeca_animal(cj, x0, M, col, nome):
    if cj == 'lobo':
        glb = RAIZ + '/Criaturas/Lobo_Ancestral_Ref/export31/Lobo_Ancestral.glb'; obj = 'Lobo_Ancestral_LOW'
        zc = lambda y: 6.22 if y < -6.15 else (5.35 if y > -5.0 else 5.35 + (6.22 - 5.35) * (-5.0 - y) / 1.15)
        ytras, p0 = -3.9, Vector((0, -6.05, 6.24))
    else:
        glb = RAIZ + '/Criaturas/Urso_Silvestre_Ref/v2/low/CR_Urso_Silvestre_v2_LOW.glb'; obj = 'Urso_Cabeca'
        zc = lambda y: 6.32 if y < -5.6 else (5.55 if y > -4.4 else 5.55 + (6.32 - 5.55) * (-4.4 - y) / 1.2)
        ytras, p0 = 99, Vector((0, -5.45, 6.30))
    antes = set(bpy.data.objects)
    bpy.ops.import_scene.gltf(filepath=glb)
    novos = set(bpy.data.objects) - antes
    o = bpy.data.objects[obj]
    bm = bmesh.new(); bm.from_mesh(o.data); bm.transform(o.matrix_world)
    rm = [v for v in bm.verts if v.co.y > ytras or v.co.z < zc(v.co.y)]
    bmesh.ops.delete(bm, geom=rm, context='VERTS')
    # largura do cranio (atras dos olhos) -> escala para caber sobre a cabeca R15 (1,2)
    xs = [v.co.x for v in bm.verts if p0.y + 0.4 < v.co.y < p0.y + 1.2 and v.co.z > p0.z + 0.3]
    larg = (max(xs) - min(xs)) if xs else 1.6
    s = (1.62 if cj == 'lobo' else 1.62) / larg                # r2d: urso um pouco menor, mais justo
    q0 = Vector((x0, -0.55, 4.98))
    for v in bm.verts: v.co = (v.co - p0) * s + q0
    pe = [v.co.z for v in bm.verts if abs(v.co.x - x0) < 0.55 and -0.5 < v.co.y < 0.55]
    alvo = 5.5 if cj == 'lobo' else 5.28                   # r2d: urso encostado na cabeca do jogador (afunda no capuz, que vai a 5,62)
    dz = alvo - min(pe) if pe else 0.3
    for v in bm.verts: v.co.z += dz
    me = bpy.data.meshes.new(nome); bm.to_mesh(me); bm.free()
    novo = bpy.data.objects.new(nome, me); col.objects.link(novo)
    for m in o.data.materials: me.materials.append(m)
    for ob in novos: bpy.data.objects.remove(ob, do_unlink=True)
    print(cj, 'cabeca: largura cranio', round(larg, 2), 'escala', round(s, 3), 'tris', sum(len(p.vertices) - 2 for p in me.polygons))
    return novo, s

def capuz(cj, x0):
    M = mats(cj); base = cj + '_capuz'; col = colecao(base)
    urso = cj == 'urso'
    # cabeca quadrada do Roblox: 1,16 de lado, centro z=4,87 (4,28 a 5,46); o capuz e um cubo arredondado folgado por fora
    meia = (0.75, 0.75, 0.72); cc = T(x0, 0.03, 4.9)
    def rosto(v): return v.co.y < -0.42 and v.co.z < 5.36 and abs(v.co.x - x0) < 0.5
    # E1 - capuz de couro (rosto livre, aberto embaixo para o pescoco) + manto nos ombros
    sh = supercaixa(meia, cc)
    bmesh.ops.delete(sh, geom=[v for v in sh.verts if rosto(v) or v.co.z < 4.22], context='VERTS')
    manto = cilindro(1.08 if not urso else 1.22, 0.8, 0.6, T(x0, 0.12, 4.36), seg=20, tampa=False)
    bmesh.ops.delete(manto, geom=[v for v in manto.verts if v.co.y < -0.32], context='VERTS')
    novo_obj(base + '_E1_couro', juntar(sh, manto), M['couro'], col)
    # E2 - cabeca do animal (sobre o topo) + pele da nuca + pelagem do manto
    cab, s = cabeca_animal(cj, x0, M, col, base + '_E2_cabeca')
    # r2: fecha a parte de tras aberta da cabeca do animal (de costas aparecia o vazio) com uma casca de pelo
    vs = [cab.matrix_world @ v.co for v in cab.data.vertices]
    mn = Vector((min(v.x for v in vs), min(v.y for v in vs), min(v.z for v in vs))); mx = Vector((max(v.x for v in vs), max(v.y for v in vs), max(v.z for v in vs)))
    yc = mn.y + (mx.y - mn.y) * (0.45 if not urso else 0.5)
    ca = esfera(((mx.x - mn.x) * 0.47, (mx.y - yc) * 0.95, (mx.z - mn.z) * 0.47), T(x0, yc, (mn.z + mx.z) / 2 + 0.02), u=20, v=12)
    bmesh.ops.delete(ca, geom=[v for v in ca.verts if v.co.y < yc + 0.02 or v.co.z < 5.42], context='VERTS')
    pts_c = pontos_superficie(ca, 260 if not urso else 300, lambda c, n: n.y > 0.1)
    novo_obj(base + '_E2_nuca2', juntar(ca, tufos(pts_c, 0.24 if not urso else 0.28, 0.11 if not urso else 0.14, queda=0.9, claro=0.3)), M['pelo'], col, M['pelo2'])
    nu = supercaixa((meia[0] + 0.05, meia[1] + 0.04, meia[2] + 0.03), cc, cortes=6)
    bmesh.ops.delete(nu, geom=[v for v in nu.verts if v.co.y < -0.15 or v.co.z < 4.25], context='VERTS')
    pts_n = pontos_superficie(nu, 240 if not urso else 280, lambda c, n: n.y > -0.3)
    novo_obj(base + '_E2_nuca', juntar(nu, tufos(pts_n, 0.26 if not urso else 0.3, 0.12 if not urso else 0.15, queda=1.6, claro=0.3)), M['pelo'], col, M['pelo2'])
    mb = cilindro(1.14 if not urso else 1.32, 0.86, 0.7, T(x0, 0.14, 4.36), seg=20, tampa=False)
    pts = pontos_superficie(mb, 380 if not urso else 440, lambda c, n: c.y > -0.38)
    mb.free()
    novo_obj(base + '_E2_pelagem', tufos(pts, 0.34 if not urso else 0.4, 0.12 if not urso else 0.15, queda=1.4, claro=0.35), M['pelo'], col, M['pelo2'])
    # E3 - fecho de metal no peito com gema, cordas, presa/garras
    zf = 4.12
    fe = juntar(cilindro(0.19, 0.19, 0.06, T(x0, -0.64, zf) @ R('X', 90), seg=20),
                caixa((0.07, 0.04, 0.34), T(x0 - 0.11, -0.66, zf) @ R('Y', 35), 0.01), caixa((0.07, 0.04, 0.34), T(x0 + 0.11, -0.66, zf) @ R('Y', -35), 0.01))
    novo_obj(base + '_E3_bronze', fe, M['metal'], col)
    novo_obj(base + '_E3_gema', esfera((0.11, 0.06, 0.13), T(x0, -0.7, zf)), M['brilho'], col)
    cord = juntar(cilindro(0.025, 0.025, 0.5, T(x0 - 0.36, -0.58, zf + 0.2) @ R('Y', 38) @ R('X', 15), seg=6),
                  cilindro(0.025, 0.025, 0.5, T(x0 + 0.36, -0.58, zf + 0.2) @ R('Y', -38) @ R('X', 15), seg=6))
    novo_obj(base + '_E3_corda', cord, M['corda'], col)
    if not urso:
        novo_obj(base + '_E3_presa', cilindro(0.06, 0.0, 0.3, T(x0, -0.68, zf - 0.27) @ R('X', 180), seg=8), M['marfim'], col)
    else:
        gs = [cilindro(0.06, 0.0, 0.28, T(x0 + sx * 0.82, -0.25, 4.95) @ R('Y', sx * 70) @ R('X', 20), seg=8) for sx in (-1, 1)]
        novo_obj(base + '_E3_garras', juntar(*gs), M['marfim'], col)
    # E4 - o elemento
    if not urso:   # AR: penas de prata para tras dos lados do capuz + duas correntes de vento brilhando em volta da cabeca
        ps = []
        for sx in (-1, 1):
            for k in range(3):
                b = Vector((x0 + sx * 0.78, -0.2 + k * 0.2, 5.3 - k * 0.16))
                ps.append(pena(b, Vector((sx * 0.8, 0.7, 0.55 - k * 0.2)), 0.8 - k * 0.12, 0.13))
        novo_obj(base + '_E4_penas', juntar(*ps), M['pena'], col)
        # so por tras e pelos lados (de -15 a 200 graus; a frente, -90, fica livre para o rosto)
        v1 = fita(espiral(Vector((x0, 0.12, 0)), 1.0, 4.5, 5.7, 0.6, fase=-0.26, esc=(1, 0.95)), 0.12)
        v2 = fita(espiral(Vector((x0, 0.12, 0)), 1.1, 5.35, 4.45, 0.55, fase=-0.1, esc=(1, 0.95)), 0.1)
        novo_obj(base + '_E4_vento', juntar(v1, v2), M['vento'], col)
    else:          # TERRA: tres pedras na coroa do capuz com cristais de ambar entre elas
        rs = [rocha(0.27, T(x0 + dx, 0.32, 5.7 + dz) @ R('Y', dx * 40), 30 + i, ach=(1, 0.9, 0.75)) for i, (dx, dz) in enumerate(((-0.45, -0.04), (0, 0.1), (0.45, -0.04)))]
        rs += [rocha(0.24, T(x0 + sx * 0.82, 0.1, 4.62) @ R('Y', sx * 60), 40 + k, ach=(0.6, 1, 1)) for k, sx in enumerate((-1, 1))]
        o = novo_obj(base + '_E4_pedra', juntar(*rs), M['pedra'], col); plano(o)
        cs = [cristal(0.09, 0.32, T(x0 + dx, 0.38, 5.72) @ R('Y', dx * 50) @ R('X', -15)) for dx in (-0.23, 0.23)]
        cs += [cristal(0.08, 0.26, T(x0 + sx * 0.9, 0.15, 4.82) @ R('Y', sx * 70)) for sx in (-1, 1)]
        o = novo_obj(base + '_E4_ambar', juntar(*cs), M['ambar'], col); plano(o)
    return col

def peitoral(cj, x0):
    M = mats(cj); base = cj + '_peitoral'; col = colecao(base); urso = cj == 'urso'
    # tronco quadrado: 1,94 x 1,0, de z=2,19 (cintura) a 4,29 (ombro); bracos em x=+-1,47 (topo 4,24)
    corpo = caixa((2.16, 1.2, 2.2) if not urso else (2.24, 1.28, 2.2), T(x0, 0, 3.32), 0.32, 3)
    sai = [caixa((0.46, 0.08, 0.7), T(x0 + dx, -0.62, 2.0) @ R('X', -8), 0.03) for dx in (-0.75, -0.25, 0.25, 0.75)]
    sai += [caixa((0.46, 0.08, 0.7), T(x0 + dx, 0.62, 2.0) @ R('X', 8), 0.03) for dx in (-0.75, -0.25, 0.25, 0.75)]
    novo_obj(base + '_E1_couro', juntar(corpo, *sai), M['couro'], col)
    if not urso:
        pl = [caixa((0.82, 0.1, 0.62), T(x0 + sx * 0.46, -0.66, 3.7) @ R('Y', sx * -6) @ R('X', -6), 0.05) for sx in (-1, 1)]
        pl += [caixa((1.5 - k * 0.12, 0.08, 0.2), T(x0, -0.65, 3.18 - k * 0.24), 0.04) for k in range(3)]
        pl += [caixa((0.18, 0.06, 0.42), T(x0, -0.7, 3.75) @ R('Y', 45), 0.02)]
    else:
        pl = [esfera((0.98 - k * 0.04, 0.11, 0.2), T(x0, -0.65, 2.85 + k * 0.36) @ R('X', -12), u=16, v=8) for k in range(4)]
        pl += [caixa((0.22, 0.1, 1.4), T(x0, -0.72, 3.4), 0.06)]
    novo_obj(base + '_E2_placas', juntar(*pl), M['duro'], col)
    for k, sx in enumerate((-1, 1)):
        ox = x0 + sx * 1.47
        lam = []
        for i in range(3):
            r = (0.84 - i * 0.08, 0.8 - i * 0.07, 0.56 - i * 0.04) if not urso else (0.86 - i * 0.1, 0.78 - i * 0.09, 0.56 - i * 0.05)
            lam.append(esfera(r, T(ox + sx * i * 0.05, 0, 4.2 - i * 0.22) @ R('Y', sx * 14), u=14, v=8, zcorte=-0.25))
        if urso:
            for g in range(3): lam.append(cilindro(0.07, 0.0, 0.34, T(ox + sx * 0.15, -0.3 + g * 0.3, 4.63) @ R('Y', sx * 55), seg=8))
        else:
            for g in range(2): lam.append(caixa((0.12, 0.5, 0.06), T(ox + sx * 0.05, -0.18 + g * 0.36, 4.58) @ R('Y', sx * 22), 0.02))
        novo_obj(base + '_E%d_ombreira%s' % (3 + k, 'E' if sx < 0 else 'D'), juntar(*lam), M['duro'], col)
        anel = toro(0.72 if not urso else 0.8, 0.12, T(ox, 0, 3.87) @ R('Y', sx * 14), seg=18, seg2=6, esc=(1, 0.95, 0.6))
        pts = pontos_superficie(anel, 140 if not urso else 190, lambda c, n: n.z < 0.6)
        anel.free()
        novo_obj(base + '_E%d_peloOmbro%s' % (3 + k, 'E' if sx < 0 else 'D'), tufos(pts, 0.22 if not urso else 0.28, 0.1 if not urso else 0.13, queda=1.3, claro=0.3), M['pelo'], col, M['pelo2'])
    gola = toro(0.82 if not urso else 0.9, 0.22 if not urso else 0.34, T(x0, 0, 4.3), seg=28, seg2=8, esc=(1, 0.8, 0.7))
    pts = pontos_superficie(gola, 460 if not urso else 620)
    novo_obj(base + '_E5_gola', juntar(gola, tufos(pts, 0.26 if not urso else 0.34, 0.12 if not urso else 0.16, queda=1.0, claro=0.35)), M['pelo'], col, M['pelo2'])
    cinto = toro(1.02, 0.09, T(x0, 0, 2.4), seg=28, seg2=6, esc=(1.1, 0.64, 1))
    tira = caixa((0.22, 1.34, 2.5), T(x0, 0, 3.35) @ R('Y', 38), 0.03)
    novo_obj(base + '_E6_cinto', juntar(cinto, tira), M['corda'] if urso else M['couro'], col)
    br = [cilindro(0.2, 0.2, 0.06, T(x0, -0.7, 2.4) @ R('X', 90), seg=6 if not urso else 18), caixa((0.08, 0.05, 0.3), T(x0, -0.73, 2.4), 0.01)]
    br += [esfera((0.045, 0.03, 0.045), T(x0 + dx, -0.68, 3.98), u=8, v=5) for dx in (-0.8, -0.1, 0.1, 0.8)]
    br += [toro(0.11, 0.03, T(x0 + 0.42, -0.68, 3.48) @ R('X', 90), seg=12, seg2=5)]
    novo_obj(base + '_E6_bronze', juntar(*br), M['metal'], col)
    novo_obj(base + '_E6_pingente', cilindro(0.07, 0.0, 0.36 if not urso else 0.3, T(x0 + 0.42, -0.71, 3.25) @ R('X', 180), seg=8), M['marfim'], col)
    gem = [esfera((0.11, 0.06, 0.11), T(x0, -0.74, 2.4))]
    if not urso:   # tres riscos de garra + linhas acesas nas bordas das placas
        gem += [caixa((0.04, 0.03, 0.5), T(x0 - 0.46 + k * 0.13, -0.73, 3.7) @ R('Y', 18), 0.0) for k in range(3)]
        gem += [caixa((1.46 - k * 0.12, 0.02, 0.025), T(x0, -0.7, 3.08 - k * 0.24), 0.0) for k in range(3)]
    else:
        gem += [esfera((0.13, 0.04, 0.11), T(x0, -0.82, 3.34), u=10, v=6)]
        gem += [esfera((0.05, 0.035, 0.05), T(x0 + dx, -0.82, 3.52 - abs(dx) * 0.25), u=8, v=5) for dx in (-0.13, -0.045, 0.045, 0.13)]
    novo_obj(base + '_E6_runas', juntar(*gem), M['brilho'], col)
    # E7 - o elemento
    if not urso:   # AR: leque de penas em cada ombreira + correntes de vento em espiral nos ombros e na cintura
        ps, vs = [], []
        for sx in (-1, 1):
            ox = x0 + sx * 1.47
            for k in range(5):
                a = math.radians(15 + k * 22)                                 # de quase horizontal (fora) ate quase vertical
                ps.append(pena(Vector((ox + sx * 0.45, 0.05 + k * 0.06, 4.45)), Vector((sx * math.cos(a), 0.25, math.sin(a))), 1.0 - abs(k - 2) * 0.1, 0.15))
            vs.append(fita(espiral(Vector((ox, 0, 0)), 0.8, 3.3, 4.7, 1.4, fase=1.2 if sx < 0 else 4.3), 0.12))
        vs.append(fita(espiral(Vector((x0, 0, 0)), 1.28, 2.25, 3.1, 0.9, fase=3.6, esc=(1.05, 0.8)), 0.13))
        novo_obj(base + '_E7_penas', juntar(*ps), M['pena'], col)
        novo_obj(base + '_E7_vento', juntar(*vs), M['vento'], col)
    else:          # TERRA: pedras lascadas nas ombreiras e placa de pedra no peito, com cristais de ambar
        rs, cs = [], []
        for sx in (-1, 1):
            ox = x0 + sx * 1.47
            for g, (dx, dy, dz, rr) in enumerate(((0.15, -0.35, 4.6, 0.36), (0.1, 0.3, 4.62, 0.4), (-0.05, -0.02, 4.85, 0.34), (0.45, 0.0, 4.4, 0.3))):
                rs.append(rocha(rr, T(ox + sx * dx, dy, dz) @ R('Y', sx * 25), 50 + g + (10 if sx > 0 else 0), ach=(1, 1, 0.8)))
            cs += [cristal(0.1, 0.4, T(ox + sx * 0.25, -0.2, 4.9) @ R('Y', sx * 35)), cristal(0.08, 0.32, T(ox + sx * 0.05, 0.25, 5.0) @ R('X', 25) @ R('Y', sx * 15)),
                   cristal(0.07, 0.26, T(ox + sx * 0.6, -0.05, 4.55) @ R('Y', sx * 70))]
        rs.append(rocha(0.5, T(x0, -0.86, 3.6), 77, ach=(1.15, 0.3, 0.95)))
        cs += [caixa((0.07, 0.06, 0.75), T(x0 + 0.06, -1.0, 3.6) @ R('Y', 25), 0.0), caixa((0.06, 0.06, 0.48), T(x0 - 0.16, -1.0, 3.72) @ R('Y', -40), 0.0),
               caixa((0.06, 0.06, 0.36), T(x0 + 0.24, -0.99, 3.45) @ R('Y', 70), 0.0), cristal(0.08, 0.22, T(x0 - 0.38, -0.95, 3.85) @ R('Y', -50) @ R('X', -40))]
        o = novo_obj(base + '_E7_pedra', juntar(*rs), M['pedra'], col); plano(o)
        o = novo_obj(base + '_E7_ambar', juntar(*cs), M['ambar'], col); plano(o)
    return col

def botas(cj, x0):
    M = mats(cj); base = cj + '_botas'; col = colecao(base); urso = cj == 'urso'
    cano, pelo, tiras, metal, garras, el1, el2 = [], [], [], [], [], [], []
    for sx in (-1, 1):
        px = x0 + sx * 0.5
        cano.append(caixa((1.14, 1.14, 1.25), T(px, 0.0, 0.72), 0.3, 3))
        cano.append(caixa((0.98, 1.3, 0.42), T(px, -0.22, 0.21), 0.16, 3))
        anel = toro(0.72 if not urso else 0.78, 0.12, T(px, 0.0, 1.38), seg=18, seg2=6)
        pts = pontos_superficie(anel, 150 if not urso else 210)
        pelo.append(juntar(anel, tufos(pts, 0.2 if not urso else 0.27, 0.1 if not urso else 0.13, queda=1.3, claro=0.3)))
        for zz in (0.55, 0.92):
            tiras.append(caixa((1.2, 1.2, 0.1), T(px, 0.0, zz), 0.32, 2))
            metal.append(caixa((0.18, 0.06, 0.16), T(px + sx * 0.28, -0.61, zz), 0.02))
        metal.append(caixa((0.9, 0.12, 0.3), T(px, -0.85, 0.24) @ R('X', 20), 0.06))
        for g in range(3):
            garras.append(cilindro(0.06 if not urso else 0.08, 0.0, 0.22 if not urso else 0.32, T(px + (g - 1) * 0.28, -0.95, 0.12) @ R('X', 100), seg=8))
        if not urso:   # AR: asinhas de pena no tornozelo (lado de fora) + vento em volta da canela
            for k in range(3):
                el1.append(pena(Vector((px + sx * 0.6, -0.1 + k * 0.12, 0.8 + k * 0.12)), Vector((sx * 0.8, 0.55, 0.5 + k * 0.25)), 0.62 - k * 0.08, 0.11))
            el2.append(fita(espiral(Vector((px, 0, 0)), 0.74, 0.35, 1.3, 1.2, fase=0.8 if sx < 0 else 3.9), 0.1))
        else:          # TERRA: joelheira e biqueira de pedra com cristal
            el1.append(rocha(0.38, T(px, -0.66, 1.12), 90 + (1 if sx > 0 else 0), ach=(1, 0.45, 0.9)))
            el1.append(rocha(0.28, T(px, -0.95, 0.32), 95 + (1 if sx > 0 else 0), ach=(1.3, 0.7, 0.55)))
            el2.append(cristal(0.08, 0.28, T(px + sx * 0.15, -0.82, 1.3) @ R('X', -30)))
    novo_obj(base + '_E1_cano', juntar(*cano), M['couro'], col)
    novo_obj(base + '_E2_pelagem', juntar(*pelo), M['pelo'], col, M['pelo2'])
    novo_obj(base + '_E3_tiras', juntar(*tiras), M['duro'], col)
    novo_obj(base + '_E4_bronze', juntar(*metal), M['metal'], col)
    novo_obj(base + '_E4_garras', juntar(*garras), M['marfim'], col)
    if not urso:
        novo_obj(base + '_E5_penas', juntar(*el1), M['pena'], col); novo_obj(base + '_E5_vento', juntar(*el2), M['vento'], col)
    else:
        o = novo_obj(base + '_E5_pedra', juntar(*el1), M['pedra'], col); plano(o)
        o = novo_obj(base + '_E5_ambar', juntar(*el2), M['ambar'], col); plano(o)
    return col

# ---------------------------------------------------------------- monta os dois conjuntos
for cj, x0 in (('lobo', -2.4), ('urso', 2.4)):
    manequim(x0)
    capuz(cj, x0); peitoral(cj, x0); botas(cj, x0)

for c in bpy.data.collections:
    if c.name.startswith(('lobo_', 'urso_')):
        tris = sum(sum(len(p.vertices) - 2 for p in o.data.polygons) for o in c.objects)
        print('PECA', c.name, 'objetos', len(c.objects), 'tris', tris)
bpy.ops.wm.save_as_mainfile(filepath=SAIDA)
