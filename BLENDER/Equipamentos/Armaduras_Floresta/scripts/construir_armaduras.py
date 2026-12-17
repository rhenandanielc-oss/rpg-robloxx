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
                 metal=(0.62, 0.42, 0.20), brilho=(0.10, 0.95, 0.80), gema=(0.05, 0.75, 0.65)),
    'urso': dict(couro=(0.16, 0.09, 0.05), duro=(0.30, 0.18, 0.09), pelo=(0.33, 0.19, 0.09), pelo2=(0.52, 0.34, 0.18),
                 metal=(0.42, 0.34, 0.18), brilho=(1.00, 0.55, 0.10), gema=(0.95, 0.50, 0.08)),
}
def mats(cj):
    t = TEMA[cj]
    return dict(couro=mat(cj + '_Couro', t['couro'], 0.7, ruido=0.35), duro=mat(cj + '_CouroDuro', t['duro'], 0.5, ruido=0.25),
                pelo=mat(cj + '_Pelo', t['pelo'], 0.9, ruido=0.3), pelo2=mat(cj + '_PeloClaro', t['pelo2'], 0.9, ruido=0.2),
                metal=mat(cj + '_Bronze', t['metal'], 0.35, 1.0), brilho=mat(cj + '_Brilho', t['gema'], 0.3, emis=t['brilho']),
                marfim=mat('Marfim', (0.88, 0.84, 0.72), 0.45), corda=mat('Corda', (0.32, 0.24, 0.15), 0.9))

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

# ---------------------------------------------------------------- manequim R15 (so referencia)
def manequim(x0):
    c = colecao('Manequim_%d' % x0); m = mat('Manequim', (0.62, 0.62, 0.64), 0.8)
    partes = [((2.0, 1.0, 1.6), (0, 0, 3.2)), ((2.0, 1.0, 0.4), (0, 0, 2.2)), ((1.2, 1.2, 1.2), (0, 0, 4.6)),
              ((1.0, 1.0, 2.0), (-1.5, 0, 3.0)), ((1.0, 1.0, 2.0), (1.5, 0, 3.0)), ((1.0, 1.0, 2.0), (-0.5, 0, 1.0)), ((1.0, 1.0, 2.0), (0.5, 0, 1.0))]
    for tam, p in partes:
        novo_obj('Manequim', caixa(tam, T(p[0] + x0, p[1], p[2]), 0.12), m, c)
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
    s = (1.62 if cj == 'lobo' else 1.75) / larg
    q0 = Vector((x0, -0.55, 4.98))
    for v in bm.verts: v.co = (v.co - p0) * s + q0
    me = bpy.data.meshes.new(nome); bm.to_mesh(me); bm.free()
    novo = bpy.data.objects.new(nome, me); col.objects.link(novo)
    for m in o.data.materials: me.materials.append(m)
    for ob in novos: bpy.data.objects.remove(ob, do_unlink=True)
    print(cj, 'cabeca: largura cranio', round(larg, 2), 'escala', round(s, 3), 'tris', sum(len(p.vertices) - 2 for p in me.polygons))
    return novo, s

def capuz(cj, x0):
    M = mats(cj); base = cj + '_capuz'; col = colecao(base); t = TEMA[cj]
    urso = cj == 'urso'
    # E1 - capuz de couro (forro que cobre nuca e lados, rosto livre)
    sh = esfera((0.78, 0.8, 0.82), T(x0, 0.05, 4.62))
    rm = [v for v in sh.verts if (v.co.y < -0.25 and v.co.z < 5.05 and abs(v.co.x - x0) < 0.62)]
    bmesh.ops.delete(sh, geom=rm, context='VERTS')
    manto = cilindro(1.05 if not urso else 1.2, 0.78, 0.75, T(x0, 0.12, 4.1), seg=20, tampa=False)
    rm = [v for v in manto.verts if v.co.y < -0.3]
    bmesh.ops.delete(manto, geom=rm, context='VERTS')
    novo_obj(base + '_E1_couro', juntar(sh, manto), M['couro'], col)
    # E2 - cabeca do animal + pelagem do manto
    cab, s = cabeca_animal(cj, x0, M, col, base + '_E2_cabeca')
    # nuca: a pele continua por tras da cabeca (fecha a parte de tras aberta da cabeca do animal)
    nu = esfera((0.86 if not urso else 0.95, 0.72, 0.8 if not urso else 0.86), T(x0, 0.08, 5.0), u=18, v=12)
    rm = [v for v in nu.verts if v.co.y < -0.2]
    bmesh.ops.delete(nu, geom=rm, context='VERTS')
    pts_n = pontos_superficie(nu, 220 if not urso else 260, lambda c, n: n.y > -0.2)
    novo_obj(base + '_E2_nuca', juntar(nu, tufos(pts_n, 0.26 if not urso else 0.3, 0.12 if not urso else 0.15, queda=1.6, claro=0.3)), M['pelo'], col, M['pelo2'])
    mb = cilindro(1.12 if not urso else 1.3, 0.84, 0.8, T(x0, 0.14, 4.1), seg=20, tampa=False)
    pts = pontos_superficie(mb, 380 if not urso else 440, lambda c, n: c.y > -0.35)
    mb.free()
    novo_obj(base + '_E2_pelagem', tufos(pts, 0.34 if not urso else 0.4, 0.12 if not urso else 0.15, queda=1.4, claro=0.35), M['pelo'], col, M['pelo2'])
    # E3 - fecho de bronze no peito com gema, cordas e runas
    fe = juntar(cilindro(0.17, 0.17, 0.06, T(x0, -0.62, 3.95) @ R('X', 90), seg=20),
                caixa((0.07, 0.04, 0.32), T(x0 - 0.1, -0.64, 3.95) @ R('Y', 35), 0.01), caixa((0.07, 0.04, 0.32), T(x0 + 0.1, -0.64, 3.95) @ R('Y', -35), 0.01))
    novo_obj(base + '_E3_bronze', fe, M['metal'], col)
    novo_obj(base + '_E3_gema', esfera((0.085, 0.05, 0.11), T(x0, -0.67, 3.95)), M['brilho'], col)
    cord = juntar(cilindro(0.025, 0.025, 0.55, T(x0 - 0.35, -0.55, 4.15) @ R('Y', 35) @ R('X', 15), seg=6),
                  cilindro(0.025, 0.025, 0.55, T(x0 + 0.35, -0.55, 4.15) @ R('Y', -35) @ R('X', 15), seg=6))
    novo_obj(base + '_E3_corda', cord, M['corda'], col)
    if not urso:   # presa pendurada (marfim)
        novo_obj(base + '_E3_presa', cilindro(0.06, 0.0, 0.3, T(x0, -0.66, 3.7) @ R('X', 180), seg=8), M['marfim'], col)
    else:          # garras de urso nas laterais da cabeca
        gs = [cilindro(0.06, 0.0, 0.28, T(x0 + sx * 0.72, -0.25, 4.45) @ R('Y', sx * 70) @ R('X', 20), seg=8) for sx in (-1, 1)]
        novo_obj(base + '_E3_garras', juntar(*gs), M['marfim'], col)
    return col

def peitoral(cj, x0):
    M = mats(cj); base = cj + '_peitoral'; col = colecao(base); urso = cj == 'urso'
    # E1 - gibao de couro + saiote em tiras
    corpo = caixa((2.18, 1.18, 1.95) if not urso else (2.26, 1.26, 1.95), T(x0, 0, 3.08), 0.32, 3)
    sai = [caixa((0.46, 0.08, 0.7), T(x0 + dx, -0.6, 1.95) @ R('X', -8), 0.03) for dx in (-0.75, -0.25, 0.25, 0.75)]
    sai += [caixa((0.46, 0.08, 0.7), T(x0 + dx, 0.6, 1.95) @ R('X', 8), 0.03) for dx in (-0.75, -0.25, 0.25, 0.75)]
    novo_obj(base + '_E1_couro', juntar(corpo, *sai), M['couro'], col)
    # E2 - placas de couro endurecido (lobo angular / urso arredondado)
    if not urso:
        pl = [caixa((0.82, 0.1, 0.62), T(x0 + sx * 0.46, -0.64, 3.45) @ R('Y', sx * -6) @ R('X', -6), 0.05) for sx in (-1, 1)]
        pl += [caixa((1.5 - k * 0.12, 0.08, 0.2), T(x0, -0.63, 2.95 - k * 0.24), 0.04) for k in range(3)]
        pl += [caixa((0.18, 0.06, 0.42), T(x0, -0.68, 3.5) @ R('Y', 45), 0.02)]
    else:
        pl = []
        for k in range(4):                                                   # 4 faixas curvas sobrepostas (de baixo para cima)
            zz = 2.7 + k * 0.33
            pl.append(esfera((0.98 - k * 0.04, 0.11, 0.2), T(x0, -0.62, zz) @ R('X', -12), u=16, v=8))
        pl += [caixa((0.22, 0.1, 1.25), T(x0, -0.7, 3.2), 0.06)]
    novo_obj(base + '_E2_placas', juntar(*pl), M['duro'], col)
    # E3/E4 - ombreiras (uma por etapa), laminas de couro duro + borda de pelo
    for k, sx in enumerate((-1, 1)):
        ox = x0 + sx * (1.5 if not urso else 1.52)          # centro do braco R15 (cobre os cantos do braco)
        lam = []
        for i in range(3):
            r = (0.84 - i * 0.08, 0.8 - i * 0.07, 0.56 - i * 0.04) if not urso else (0.86 - i * 0.1, 0.78 - i * 0.09, 0.56 - i * 0.05)
            lam.append(esfera(r, T(ox + sx * i * 0.05, 0, 3.95 - i * 0.22) @ R('Y', sx * 14), u=14, v=8, zcorte=-0.25))
        if urso:
            for g in range(3):
                lam.append(cilindro(0.07, 0.0, 0.34, T(ox + sx * 0.15, -0.3 + g * 0.3, 4.38) @ R('Y', sx * 55), seg=8))
        else:
            for g in range(2):
                lam.append(caixa((0.12, 0.5, 0.06), T(ox + sx * 0.05, -0.18 + g * 0.36, 4.33) @ R('Y', sx * 22), 0.02))
        novo_obj(base + '_E%d_ombreira%s' % (3 + k, 'E' if sx < 0 else 'D'), juntar(*lam), M['duro'], col)
        anel = toro(0.72 if not urso else 0.8, 0.12, T(ox, 0, 3.62) @ R('Y', sx * 14), seg=18, seg2=6, esc=(1, 0.95, 0.6))
        pts = pontos_superficie(anel, 140 if not urso else 190, lambda c, n: n.z < 0.6)
        anel.free()
        novo_obj(base + '_E%d_peloOmbro%s' % (3 + k, 'E' if sx < 0 else 'D'), tufos(pts, 0.22 if not urso else 0.28, 0.1 if not urso else 0.13, queda=1.3, claro=0.3), M['pelo'], col, M['pelo2'])
    # E5 - gola de pelo (grossa no urso)
    gola = toro(0.82 if not urso else 0.9, 0.22 if not urso else 0.34, T(x0, 0, 4.02), seg=28, seg2=8, esc=(1, 0.8, 0.7))
    pts = pontos_superficie(gola, 460 if not urso else 620)
    novo_obj(base + '_E5_gola', juntar(gola, tufos(pts, 0.26 if not urso else 0.34, 0.12 if not urso else 0.16, queda=1.0, claro=0.35)), M['pelo'], col, M['pelo2'])
    # E6 - cinto, fivela de folha, rebites, tiracolo, pingente e runas
    cinto = toro(1.02, 0.09, T(x0, 0, 2.38), seg=28, seg2=6, esc=(1.1, 0.62, 1))
    tira = caixa((0.22, 1.32, 2.4), T(x0, 0, 3.2) @ R('Y', 38), 0.03)
    # tiracolo: so a casca externa (escala para fora do gibao)
    novo_obj(base + '_E6_cinto', juntar(cinto, tira), M['corda'] if urso else M['couro'], col)
    br = [cilindro(0.2, 0.2, 0.06, T(x0, -0.68, 2.38) @ R('X', 90), seg=6 if not urso else 18)]
    br += [caixa((0.08, 0.05, 0.3), T(x0, -0.71, 2.38), 0.01)]                                       # nervura da folha
    br += [esfera((0.045, 0.03, 0.045), T(x0 + dx, -0.66, 3.75), u=8, v=5) for dx in (-0.8, -0.1, 0.1, 0.8)]   # rebites
    br += [toro(0.11, 0.03, T(x0 + 0.42, -0.66, 3.25) @ R('X', 90), seg=12, seg2=5)]
    novo_obj(base + '_E6_bronze', juntar(*br), M['metal'], col)
    novo_obj(base + '_E6_pingente', cilindro(0.07, 0.0, 0.36 if not urso else 0.3, T(x0 + 0.42, -0.69, 3.02) @ R('X', 180), seg=8), M['marfim'], col)
    gem = [esfera((0.09, 0.05, 0.09), T(x0, -0.72, 2.38))]
    if not urso:
        gem += [caixa((0.035, 0.03, 0.46), T(x0 - 0.46 + k * 0.13, -0.71, 3.45) @ R('Y', 18), 0.0) for k in range(3)]
    else:
        gem += [esfera((0.13, 0.04, 0.11), T(x0, -0.8, 3.12), u=10, v=6)]                     # pata de urso: almofada
        gem += [esfera((0.05, 0.035, 0.05), T(x0 + dx, -0.8, 3.3 + abs(dx) * -0.25 + 0.02), u=8, v=5) for dx in (-0.13, -0.045, 0.045, 0.13)]
    novo_obj(base + '_E6_runas', juntar(*gem), M['brilho'], col)
    return col

def botas(cj, x0):
    M = mats(cj); base = cj + '_botas'; col = colecao(base); urso = cj == 'urso'
    cano, pelo, tiras, metal, garras = [], [], [], [], []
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
        metal.append(caixa((0.9, 0.12, 0.3), T(px, -0.85, 0.24) @ R('X', 20), 0.06))           # biqueira
        n = 3
        for g in range(n):
            gx = px + (g - 1) * 0.28
            garras.append(cilindro(0.06 if not urso else 0.08, 0.0, 0.22 if not urso else 0.32, T(gx, -0.95, 0.12) @ R('X', 100), seg=8))
    novo_obj(base + '_E1_cano', juntar(*cano), M['couro'], col)
    novo_obj(base + '_E2_pelagem', juntar(*pelo), M['pelo'], col, M['pelo2'])
    novo_obj(base + '_E3_tiras', juntar(*tiras), M['duro'], col)
    novo_obj(base + '_E4_bronze', juntar(*metal), M['metal'], col)
    novo_obj(base + '_E4_garras', juntar(*garras), M['marfim'], col)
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
