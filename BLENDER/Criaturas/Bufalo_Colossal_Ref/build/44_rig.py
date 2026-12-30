"""Rig ungulado do Bufalo Colossal (malha de jogo aprovada E3 + boca R1). Nomes ja sao os do jogo (o Roblox liga
malha a osso pelo NOME). Marcos: cascos (review/fendas.json), colunas das patas medidas em fatias da malha abaixo da
barriga, coluna/pescoco pelo perfil da malha, mandibula pela linha dos labios (rig/boca.json); joelho/jarrete pela
anatomia de bisao (cotovelo/joelho do carpo; joelho do femur a frente, jarrete atras).
Pesos (licao do Urso v2): Raiz nao deforma; heat num PROXY voxel da pele -> Data Transfer; mandibula pela linha dos
labios; interior da boca (atributo Boca) piso -> Mandibula, teto -> Cabeca; pecas rigidas: chifres -> Cabeca (1,0),
cada casco -> Quartela da pata mais proxima (1,0). Maximo 4 influencias, normalizado.
Uso: blender -b rig/Bufalo_R1_boca.blend -P 44_rig.py -- <saida.blend> <boca.json> <fendas.json>"""
import bpy, bmesh, sys, os, math, json
import numpy as np
from mathutils import Vector as V
from mathutils.kdtree import KDTree
A = sys.argv[sys.argv.index("--") + 1:]; SAIDA = os.path.abspath(A[0]); JB = json.load(open(A[1])); JF = json.load(open(A[2]))
sc = bpy.context.scene
def suave(x): x = max(0.0, min(1.0, x)); return x * x * (3 - 2 * x)
def ativar(o):
    for x in sc.objects: x.select_set(False)
    o.select_set(True); bpy.context.view_layer.objects.active = o
for o in list(sc.objects):
    if o.type == "MESH" and o.name not in ("Bufalo_Colossal", "Bufalo_Colossal_Rigidos"): bpy.data.objects.remove(o)   # fonte HIGH fora
PELE = bpy.data.objects["Bufalo_Colossal"]; RIG_P = bpy.data.objects["Bufalo_Colossal_Rigidos"]
for o in (PELE, RIG_P):
    for g in list(o.vertex_groups): o.vertex_groups.remove(g)
me = PELE.data; n = len(me.vertices); co = np.empty(n * 3); me.vertices.foreach_get("co", co); co = co.reshape(-1, 3)
x, y, z = co[:, 0], co[:, 1], co[:, 2]; Y0, Y1 = y.min(), y.max(); X0 = JB["X0"]
def fatia_y(yy, f=0.3, xm=1.2):
    s = (np.abs(y - yy) < f) & (np.abs(x) < xm); return (z[s].min(), z[s].max()) if s.any() else (6.0, 12.0)
def espinha(yy, frac=0.38):
    a, b = fatia_y(yy); return V((0, yy, b - frac * (b - a)))
# ------------------------------------------------------------------ patas (cascos e colunas abaixo da barriga)
RC_ = np.array([tuple(v.co) for v in RIG_P.data.vertices])          # cascos ficam na peca de rigidos
PATAS = {}
for f in JF:
    sx, sy = f["quadrante"]; lado = "E" if sx > 0 else "D"; par = "dian" if sy < 0 else "tras"
    c = np.array(f["centro"]); pts = []; cur = c.copy()
    for zz in np.arange(1.2, 3.01, 0.3):                    # segue a coluna da pata para cima (abaixo da barriga)
        s = (np.abs(z - zz) < 0.15) & (np.hypot(x - cur[0], y - cur[1]) < 1.1)
        if s.sum() > 8: cur = np.array([x[s].mean(), y[s].mean()]); pts.append((zz, cur.copy()))
    frente = RC_[(RC_[:, 2] < 0.5) & (np.hypot(RC_[:, 0] - c[0], RC_[:, 1] - c[1]) < 1.3)][:, 1].min()
    PATAS[(lado, par)] = {"casco": c, "col": pts, "frente_y": float(frente), "sx": sx}
    print("PATA", lado, par, "casco", c.round(2), "coluna z=2,7:", pts[-1][1].round(2) if pts else None, "frente y %.2f" % frente)
def col_em(p, zz):
    pts = p["col"]
    if not pts: return V((p["casco"][0], p["casco"][1], zz))
    best = min(pts, key=lambda t: abs(t[0] - zz)); return V((best[1][0], best[1][1], zz))
# ------------------------------------------------------------------ esqueleto
arm_d = bpy.data.armatures.new("Bufalo_Rig"); arm = bpy.data.objects.new("Bufalo_Rig", arm_d); sc.collection.objects.link(arm)
ativar(arm); bpy.ops.object.mode_set(mode="EDIT"); E = arm_d.edit_bones
def osso(nome, a, b, pai=None, conecta=True):
    o = E.new(nome); o.head = V(a); o.tail = V(b)
    if pai: o.parent = E[pai]; o.use_connect = conecta and (E[pai].tail - V(a)).length < 1e-4
    return o
yq = np.mean([PATAS[(l, "tras")]["casco"][1] for l in "ED"]); yo = np.mean([PATAS[(l, "dian")]["casco"][1] for l in "ED"])
osso("Raiz", (0, (yq + yo) / 2, 0), (0, (yq + yo) / 2 - 1.5, 0))
osso("Pelve", espinha(yq + 2.2), espinha(yq - 0.6), "Raiz", False)
osso("Coluna1", E["Pelve"].tail, espinha(1.5), "Pelve")
osso("Coluna2", E["Coluna1"].tail, espinha(-2.0, 0.42), "Coluna1")
osso("Coluna3", E["Coluna2"].tail, espinha(-5.0, 0.45), "Coluna2")                      # cernelha/corcova
cab_c = V((X0, -11.0, 8.6))                                                               # centro do cranio (entre os chifres)
osso("Pescoco", E["Coluna3"].tail, V((X0 * 0.4, -7.6, 10.4)), "Coluna3")
osso("Pescoco2", E["Pescoco"].tail, V((X0 * 0.8, -9.6, 9.6)), "Pescoco")
osso("Cabeca", E["Pescoco2"].tail, V((X0, Y0 + 0.5, 6.6)), "Pescoco2")
HJ = V((X0, -11.2, 6.05))                                                                  # articulacao da mandibula
osso("Mandibula", HJ, V((X0, JB["YF"] + 0.45, JB["ZF"] - 0.25)), "Cabeca", False)
osso("Barba", V((X0, -12.0, 4.9)), V((X0, -11.6, 3.6)), "Mandibula", False)
osso("Corcova", espinha(-4.0, 0.15), V((0, -4.0, fatia_y(-4.0)[1] + 0.2)), "Coluna3", False)
tb = espinha(Y1 - 2.2, 0.15); osso("Cauda1", tb, tb + V((0, 0.8, -0.6)), "Pelve", False)
osso("Cauda2", E["Cauda1"].tail, E["Cauda1"].tail + V((0, 0.5, -1.6)), "Cauda1")
osso("Cauda3", E["Cauda2"].tail, E["Cauda2"].tail + V((0, 0.2, -1.7)), "Cauda2")
osso("Cauda4", E["Cauda3"].tail, E["Cauda3"].tail + V((0, -0.1, -1.6)), "Cauda3")
for lado in "ED":
    p = PATAS[(lado, "dian")]; c = p["casco"]; sx = p["sx"]
    fet = V((c[0], c[1] + 0.15, 1.15)); car = col_em(p, 2.7) + V((0, 0.05, 0)); cot = V((car.x * 0.92, car.y + 0.55, 5.3))
    omb = V((car.x * 0.80, car.y - 0.9, 8.3)); esc = V((sx * 1.6, car.y + 1.4, 13.0)); toe = V((c[0], p["frente_y"] + 0.15, 0.2))
    osso("Escapula" + lado, esc, omb, "Coluna3", False); osso("Braco" + lado, omb, cot, "Escapula" + lado)
    osso("Antebraco" + lado, cot, car, "Braco" + lado); osso("Canela" + lado, car, fet, "Antebraco" + lado)
    osso("Quartela" + lado, fet, toe, "Canela" + lado)
    p = PATAS[(lado, "tras")]; c = p["casco"]; sx = p["sx"]
    fet = V((c[0], c[1] + 0.2, 1.15)); jar = V((col_em(p, 2.7).x, c[1] + 1.55, 4.1)); joe = V((jar.x * 0.95, c[1] - 0.9, 6.6))
    qua = V((sx * 2.2, c[1] + 1.6, 10.0)); toe = V((c[0], p["frente_y"] + 0.15, 0.2))
    osso("Coxa" + lado, qua, joe, "Pelve", False); osso("Perna" + lado, joe, jar, "Coxa" + lado)
    osso("CanelaTras" + lado, jar, fet, "Perna" + lado); osso("QuartelaTras" + lado, fet, toe, "CanelaTras" + lado)
for b in E: b.roll = 0.0
bpy.ops.object.mode_set(mode="OBJECT")
print("OSSOS", len(arm_d.bones), [b.name for b in arm_d.bones])
arm_d.bones["Raiz"].use_deform = False
# ------------------------------------------------------------------ pesos da pele: heat num proxy voxel -> transferencia
prox = PELE.copy(); prox.data = PELE.data.copy(); prox.name = "tmp_Proxy"; sc.collection.objects.link(prox)
ativar(prox); r_ = prox.modifiers.new("R", "REMESH"); r_.mode = "VOXEL"; r_.voxel_size = 0.12; bpy.ops.object.modifier_apply(modifier=r_.name)
s_ = prox.modifiers.new("S", "SMOOTH"); s_.factor = 0.5; s_.iterations = 3; bpy.ops.object.modifier_apply(modifier=s_.name)
ativar(prox); arm.select_set(True); bpy.context.view_layer.objects.active = arm
try: bpy.ops.object.parent_set(type="ARMATURE_AUTO")
except Exception as e: print("HEAT erro:", e)
sem = sum(1 for v in prox.data.vertices if not v.groups); print("HEAT proxy verts", len(prox.data.vertices), "sem peso", sem)
for g in prox.vertex_groups: PELE.vertex_groups.new(name=g.name)
ativar(PELE); dt = PELE.modifiers.new("DT", "DATA_TRANSFER"); dt.object = prox; dt.use_vert_data = True
dt.data_types_verts = {"VGROUP_WEIGHTS"}; dt.vert_mapping = "POLYINTERP_NEAREST"; dt.layers_vgroup_select_src = "ALL"; dt.layers_vgroup_select_dst = "NAME"
bpy.ops.object.modifier_apply(modifier=dt.name); bpy.data.objects.remove(prox)
ativar(PELE); arm.select_set(True); bpy.context.view_layer.objects.active = arm; bpy.ops.object.parent_set(type="ARMATURE_NAME")
G = {g.name: g for g in PELE.vertex_groups}
def grupo(nm): return G.get(nm) or PELE.vertex_groups.new(name=nm)
vaz = [v.index for v in me.vertices if not v.groups or max(g.weight for g in v.groups) < 1e-3]; svaz = set(vaz)
kd = KDTree(n - len(vaz))
for v in me.vertices:
    if v.index not in svaz: kd.insert(v.co, v.index)
kd.balance()
for i in vaz:
    _, j, _ = kd.find(me.vertices[i].co)
    for g in me.vertices[j].groups: PELE.vertex_groups[g.group].add([i], g.weight, "REPLACE")
print("PESOS sem peso herdados do vizinho:", len(vaz))
# ------------------------------------------------------------------ mandibula / cabeca pela linha dos labios
def lz(yy): t = min(1, max(0, (yy - JB["YF"]) / (JB["YC"] - JB["YF"]))); return JB["ZF"] + (JB["ZC"] - JB["ZF"]) * t
boca_f = np.zeros(len(me.polygons), np.int32); me.attributes["Boca"].data.foreach_get("value", boca_f)
v_boca = set(i for p in me.polygons if boca_f[p.index] for i in p.vertices)
gM, gC = grupo("Mandibula"), grupo("Cabeca"); YJ = -10.9
def w_mand(p):
    if p.y > YJ or abs(p.x - X0) > 2.3: return None
    if p.y < JB["YC"]: return 1.0 if p.z < lz(p.y) else 0.0                   # a frente da comissura: corte nitido (fenda)
    return suave((lz(JB["YC"]) - 0.05 - p.z) / 0.5) * suave((YJ - p.y) / (YJ - JB["YC"]))
cabeca_zona = 0
for v in me.vertices:
    p = v.co
    if p.y < -10.4 and p.z > 3.4 and abs(p.x - X0) < 3.2:                   # cabeca inteira a frente do pescoco: so cabeca/mandibula/barba
        wm = w_mand(p); wm = 0.0 if wm is None else wm
        for g in list(v.groups):
            if PELE.vertex_groups[g.group].name not in ("Barba",): PELE.vertex_groups[g.group].remove([v.index])
        if v.index in v_boca: wm = 1.0 if p.z < lz(min(p.y, JB["YC"])) else 0.0
        gC.add([v.index], 1.0 - wm, "REPLACE")
        if wm > 1e-3: gM.add([v.index], wm, "REPLACE")
        cabeca_zona += 1
    elif p.y < -9.4 and p.z > 3.4 and abs(p.x - X0) < 3.2:                  # transicao pescoco -> cabeca (degrade)
        f = suave((-9.4 - p.y) / 1.0)
        for g in list(v.groups):
            nm = PELE.vertex_groups[g.group].name
            if nm != "Cabeca": PELE.vertex_groups[g.group].add([v.index], g.weight * (1 - f), "REPLACE")
        atual = next((g.weight for g in v.groups if g.group == gC.index), 0.0); gC.add([v.index], atual + f, "REPLACE")
# barba: sob o queixo, abaixo de z 4,9
gB = grupo("Barba")
for v in me.vertices:
    p = v.co
    if -12.6 < p.y < -10.6 and p.z < 4.9 and abs(p.x - X0) < 1.4:
        w = suave((4.9 - p.z) / 0.8) * 0.8
        for g in list(v.groups): PELE.vertex_groups[g.group].add([v.index], g.weight * (1 - w), "REPLACE")
        gB.add([v.index], w, "REPLACE")
print("PESOS cabeca/mandibula verts", cabeca_zona)
# ------------------------------------------------------------------ cascos: a pele abaixo do boleto segue a quartela
for (lado, par), p in PATAS.items():
    nmq = ("Quartela" if par == "dian" else "QuartelaTras") + lado; nmc = ("Canela" if par == "dian" else "CanelaTras") + lado
    gq, gc_ = grupo(nmq), grupo(nmc); c = p["casco"]
    for v in me.vertices:
        q = v.co
        if q.z > 1.6 or math.hypot(q.x - c[0], q.y - c[1]) > 1.8: continue
        f = suave((1.6 - q.z) / 0.6)
        for g in list(v.groups):
            if PELE.vertex_groups[g.group].name != nmq: PELE.vertex_groups[g.group].add([v.index], g.weight * (1 - f), "REPLACE")
        atual = next((g.weight for g in v.groups if g.group == gq.index), 0.0); gq.add([v.index], atual + f, "REPLACE")
ativar(PELE)
travados = {"Mandibula", "Cabeca"}
for g in PELE.vertex_groups: g.lock_weight = g.name in travados
bpy.ops.object.mode_set(mode="WEIGHT_PAINT"); bpy.ops.object.vertex_group_smooth(group_select_mode="ALL", factor=0.5, repeat=3); bpy.ops.object.mode_set(mode="OBJECT")
for g in PELE.vertex_groups: g.lock_weight = False
bpy.ops.object.vertex_group_limit_total(group_select_mode="ALL", limit=4)
bpy.ops.object.vertex_group_normalize_all(group_select_mode="ALL", lock_active=False)
# ------------------------------------------------------------------ pecas rigidas
rm = RIG_P.data; rc = np.array([tuple(v.co) for v in rm.vertices])
bmr = bmesh.new(); bmr.from_mesh(rm); bmr.verts.ensure_lookup_table(); ilha = [-1] * len(bmr.verts); k = 0
for v in bmr.verts:
    if ilha[v.index] >= 0: continue
    pilha = [v]; ilha[v.index] = k
    while pilha:
        a_ = pilha.pop()
        for e in a_.link_edges:
            b_ = e.other_vert(a_)
            if ilha[b_.index] < 0: ilha[b_.index] = k; pilha.append(b_)
    k += 1
bmr.free(); ilha = np.array(ilha); resumo = {}
for i_ in range(k):
    idx = np.nonzero(ilha == i_)[0]; cen = rc[idx].mean(0)
    if cen[2] > 3.0: nm = "Cabeca"
    else:
        (lado, par) = min(PATAS, key=lambda kk: np.hypot(*(PATAS[kk]["casco"] - cen[:2])))
        nm = ("Quartela" if par == "dian" else "QuartelaTras") + lado
    g = RIG_P.vertex_groups.get(nm) or RIG_P.vertex_groups.new(name=nm); g.add([int(j) for j in idx], 1.0, "REPLACE"); resumo[nm] = resumo.get(nm, 0) + len(idx)
ativar(RIG_P); arm.select_set(True); bpy.context.view_layer.objects.active = arm; bpy.ops.object.parent_set(type="ARMATURE_NAME")
for g in list(RIG_P.vertex_groups):
    if g.name not in resumo: RIG_P.vertex_groups.remove(g)
print("RIGIDOS ilhas", k, resumo)
for g in list(PELE.vertex_groups):
    if not any(gg.group == g.index for v in me.vertices for gg in v.groups): PELE.vertex_groups.remove(g)
infl = max(len([g for g in v.groups if g.weight > 1e-4]) for v in me.vertices); semp = sum(1 for v in me.vertices if not v.groups)
print("PESOS pele: grupos", len(PELE.vertex_groups), "max influencias", infl, "verts sem peso", semp)
bpy.ops.wm.save_as_mainfile(filepath=SAIDA); print("RIG_OK", SAIDA)
