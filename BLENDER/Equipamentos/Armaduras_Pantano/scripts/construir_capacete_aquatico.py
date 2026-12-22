# Capacete aquatico do cavaleiro do Crocodilo (22/12/2026, lote "Mergulho fundo e capacete aquatico").
# Decisoes do usuario 22/12: so para o mergulho fundo; feito na bancada do Pantano; aparece na cabeca so no fundo (o Capuz volta
# ao subir); visual = elmo fechado de placas de metal escuro (estilo das armaduras do Pantano r10) com visor de vidro esverdeado.
# Mesmo referencial das armaduras: corpo R15 quadrado, pes em z=0, frente -Y, cabeca centrada em z 4.87 (1.16 de lado).
# Objetos "aquatico_capacete_E<n>_<camada>" (tudo solda na Head). Uso: blender -b --factory-startup -P este.py -- <saida .blend>
import bpy, bmesh, sys, os, math
from mathutils import Vector, Matrix
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
SAIDA = sys.argv[sys.argv.index('--') + 1]
bpy.ops.wm.read_factory_settings(use_empty=True)
from _util_floresta import mat, caixa, esfera, cilindro, toro, juntar, T, R, colecao, novo_obj, manequim

ZC = 4.87                       # centro da cabeca
BASE = 'aquatico_capacete'

def engrossar(bm, e):
    bm.normal_update(); bmesh.ops.solidify(bm, geom=bm.faces[:], thickness=e)

def concha(meia, cf, p, apagar, esp=0.05, cortes=12):
    bm = bmesh.new(); bmesh.ops.create_uvsphere(bm, u_segments=cortes * 2 + 8, v_segments=cortes + 6, radius=1)   # esfera: sem as quinas do cubo (furo no r2)
    for v in bm.verts:
        x, y, z = v.co; n = (abs(x) ** p + abs(y) ** p + abs(z) ** p) ** (1 / p)
        v.co = Vector((x / n * meia[0], y / n * meia[1], z / n * meia[2]))
    bmesh.ops.delete(bm, geom=[v for v in bm.verts if apagar(v.co)], context='VERTS')
    engrossar(bm, esp); bmesh.ops.transform(bm, matrix=cf, verts=bm.verts)
    return bm

def lamina(base, direcao, comp, larg, esp=0.07, curva=0.2):
    d = direcao.normalized(); up = Vector((0, 0, 1)) if abs(d.z) < 0.9 else Vector((0, 1, 0))
    ld = d.cross(up).normalized(); nrm = ld.cross(d).normalized()
    bm = bmesh.new(); vs = []
    for i in range(7):
        u = i / 6; w = larg * (1 - u) ** 0.8
        c = base + d * comp * u + nrm * (curva * comp * u * u)
        p1, p2 = c + nrm * w * 0.5, c - nrm * w * 0.5
        vs.append([bm.verts.new(p1 + ld * esp / 2), bm.verts.new(p2 + ld * esp / 2), bm.verts.new(p2 - ld * esp / 2), bm.verts.new(p1 - ld * esp / 2)])
    for i in range(6):
        for j in range(4): bm.faces.new((vs[i][j], vs[i + 1][j], vs[i + 1][(j + 1) % 4], vs[i][(j + 1) % 4]))
    bm.faces.new(vs[0][::-1]); bm.faces.new(vs[-1])
    return bm

def vidro():
    m = bpy.data.materials.new('aquatico_Vidro'); m.use_nodes = True
    b = m.node_tree.nodes['Principled BSDF']
    b.inputs['Base Color'].default_value = (0.10, 0.32, 0.20, 1); b.inputs['Roughness'].default_value = 0.08
    b.inputs['Alpha'].default_value = 0.45
    b.inputs['Emission Color'].default_value = (0.05, 0.35, 0.22, 1); b.inputs['Emission Strength'].default_value = 0.25
    try: m.surface_render_method = 'BLENDED'
    except Exception: m.blend_method = 'BLEND'
    return m

def capacete(x0):
    col = colecao(BASE)
    M = dict(ferro=mat('aquatico_Ferro', (0.045, 0.058, 0.040), 0.38, 0.85, ruido=0.15),
             couro=mat('aquatico_Couro', (0.060, 0.044, 0.026), 0.75, ruido=0.25),
             acento=mat('aquatico_Acento', (0.30, 0.24, 0.12), 0.35, 0.9),
             brilho=mat('aquatico_Brilho', (0.15, 0.95, 0.65), 0.3, emis=(0.15, 0.95, 0.65)),
             vidro=vidro())
    # E1 casco redondo de ferro escuro (mais cheio que o elmo do Crocodilo: e um capacete de mergulho), abertura do visor na frente
    def corte(c):
        if c.z < -0.62: return True
        fx, fz = c.x / 0.44, (c.z - 0.02) / 0.35                              # furo eliptico do visor (frente = -Y)
        return c.y < -0.2 and fx * fx + fz * fz < 1.0
    novo_obj(BASE + '_E1_ferro', concha((0.82, 0.84, 0.86), T(x0, 0.02, ZC + 0.05), 2.5, corte, esp=0.06, cortes=16), M['ferro'], col)
    # E1 placas sobrepostas no alto (faixa central) - le como "placas", nao como bolha lisa
    pl = concha((0.86, 0.88, 0.40), T(x0, 0.02, ZC - 0.30), 2.5, lambda c: c.z > 0.05 or c.z < -0.30, esp=0.05, cortes=16)   # cinta baixa sobreposta (placa)
    novo_obj(BASE + '_E1_placa', pl, M['ferro'], col)
    # E2 visor de vidro esverdeado (calota baixa na abertura) + aro grosso de metal em volta
    v = esfera((0.47, 0.14, 0.38), T(x0, -0.70, ZC + 0.07), u=18, v=10)
    bmesh.ops.delete(v, geom=[q for q in v.verts if q.co.y > -0.66], context='VERTS')
    novo_obj(BASE + '_E2_vidro', v, M['vidro'], col)
    aro = toro(0.45, 0.09, T(x0, -0.74, ZC + 0.07) @ R('X', 90), seg=28, seg2=8, esc=(1.0, 0.80, 1.0))
    grade = [caixa((0.06, 0.06, 0.70), T(x0, -0.83, ZC + 0.07), 0.02), caixa((0.86, 0.06, 0.06), T(x0, -0.82, ZC + 0.07), 0.02)]
    novo_obj(BASE + '_E2_aro', juntar(aro, *grade), M['ferro'], col)
    # E3 gola pesada que assenta nos ombros + 2 respiros laterais (tubos curtos para tras)
    gola = toro(0.80, 0.12, T(x0, 0.02, ZC - 0.60), seg=28, seg2=8, esc=(1.0, 0.95, 1.0))
    tubos = []
    for sx in (-1, 1):
        tubos.append(cilindro(0.20, 0.17, 0.16, T(x0 + sx * 0.80, 0.05, ZC - 0.02) @ R('Y', 90), seg=14))   # respiro redondo nos lados
        tubos.append(toro(0.19, 0.04, T(x0 + sx * 0.89, 0.05, ZC - 0.02) @ R('Y', 90), seg=14, seg2=6))
    novo_obj(BASE + '_E3_gola', juntar(gola, *tubos), M['ferro'], col)
    # E3 tira de couro no queixo (junta)
    novo_obj(BASE + '_E3_couro', caixa((1.0, 0.24, 0.14), T(x0, -0.42, ZC - 0.52), 0.04), M['couro'], col)
    # E4 crista baixa de ferro da testa a nuca (agressivo, uma ponta so) + rebites de bronze no aro e na gola
    cr = concha((0.05, 0.92, 0.98), T(x0, 0.02, ZC + 0.05), 2.5, lambda c: c.z < 0.35 or c.y < -0.62, esp=0.05, cortes=14)   # crista que segue o casco
    novo_obj(BASE + '_E4_crista', cr, M['ferro'], col)
    reb = []
    for k in range(10):
        a = 2 * math.pi * k / 10
        reb.append(esfera((0.04, 0.04, 0.04), T(x0 + math.cos(a) * 0.45, -0.83, ZC + 0.07 + math.sin(a) * 0.36), u=6, v=4))
    for k in range(12):
        a = 2 * math.pi * k / 12
        reb.append(esfera((0.04, 0.04, 0.04), T(x0 + math.cos(a) * 0.80, 0.02 + math.sin(a) * 0.76, ZC - 0.48), u=6, v=4))
    novo_obj(BASE + '_E4_acento', juntar(*reb), M['acento'], col)
    # E5 luzes verdes fracas nos respiros (mesma cor dos olhos do elmo do Crocodilo)
    luz = [esfera((0.02, 0.10, 0.10), T(x0 + sx * 0.885, 0.05, ZC - 0.02), u=8, v=5) for sx in (-1, 1)]
    novo_obj(BASE + '_E5_brilho', juntar(*luz), M['brilho'], col)
    return col

manequim(0.0)
capacete(0.0)
tris = sum(sum(len(p.vertices) - 2 for p in o.data.polygons) for o in bpy.data.collections[BASE].objects)
print('PECA', BASE, 'objetos', len(bpy.data.collections[BASE].objects), 'tris', tris)
bpy.ops.wm.save_as_mainfile(filepath=SAIDA)
