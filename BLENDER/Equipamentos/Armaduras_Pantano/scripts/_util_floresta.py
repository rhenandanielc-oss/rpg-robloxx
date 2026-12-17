# copiado de Armaduras_Floresta/scripts/construir_armaduras_r2.py (mat + utilidades de malha + manequim)
import bpy, bmesh, math, random
from mathutils import Vector, Matrix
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


# ---------------------------------------------------------------- utilidades de malha
def novo_obj(nome, bm, material, col, material2=None):
    # 16/12: normais para fora em cada ilha. O Roblox nao desenha o verso da face (o Blender desenha), entao face virada
    # aparecia como mancha escura no jogo. A cabeca do crocodilo (malha importada com textura) fica como veio.
    if not nome.endswith('_cabeca'): bmesh.ops.recalc_face_normals(bm, faces=bm.faces[:])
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

