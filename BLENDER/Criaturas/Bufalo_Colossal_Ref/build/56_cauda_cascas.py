"""Cascas da CAUDA na fonte HIGH (E1c): cascas soltas do Meshy (atributo 'Casca') cujo centro fica a menos de R da
cadeia da cauda (medida no R3 sobre a cauda real) e atras da garupa. Inclui a haste da raiz (vertices perto da cadeia, de qualquer casca). Grava a lista (JSON), a mascara (npy) e pinta a selecao para
conferencia (vermelho) em 4 vistas. Uso: blender -b Bufalo_Ref_E1c_material.blend -P 56_cauda_cascas.py -- <json> <prefixo_png> [R=0.75]"""
import bpy, sys, os, math, json
import numpy as np
from mathutils import Vector as V
A = sys.argv[sys.argv.index("--") + 1:]; JS, PNG = os.path.abspath(A[0]), os.path.abspath(A[1]); RR = float(A[2]) if len(A) > 2 else 0.75
CADEIA = [(0.0, 10.45, 10.2), (-1.83, 11.11, 9.2), (-2.11, 11.5, 7.6), (-2.42, 11.85, 6.0), (-2.62, 11.93, 4.6)]   # R3 (50_pesos_r3.py)
ob = bpy.data.objects["Bufalo_Meshy"]; me = ob.data; n = len(me.vertices)
C = np.empty(n * 3, np.float32); me.vertices.foreach_get("co", C); C = C.reshape(-1, 3)
cs = np.empty(n, np.int32); me.attributes["Casca"].data.foreach_get("value", cs)
u, inv = np.unique(cs, return_inverse=True); k = len(u); cnt = np.bincount(inv).astype(np.float32)
cen = np.stack([np.bincount(inv, weights=C[:, i]) for i in range(3)], 1) / cnt[:, None]
def dcad(p):
    best = 1e9
    for a, b in zip(CADEIA, CADEIA[1:]):
        a, b = np.array(a), np.array(b); ab = b - a; t = np.clip(np.dot(p - a, ab) / np.dot(ab, ab), 0, 1); best = min(best, np.linalg.norm(p - (a + ab * t)))
    return best
# vertices perto da cadeia (para as cascas grandes, o centro sozinho engana): fracao de vertices dentro do raio
dv = np.array([dcad(p) for p in C[::7]]); perto = np.zeros(n, bool); perto[::7] = dv < RR
frac = np.bincount(inv, weights=perto.astype(np.float32)) / np.maximum(np.bincount(inv, weights=(np.arange(n) % 7 == 0).astype(np.float32)), 1)
sel = np.array([(cen[i, 1] > 10.3 and dcad(cen[i]) < RR) or (frac[i] > 0.3 and cen[i, 1] > 10.0) for i in range(k)])
ids = u[sel].tolist(); nv = int(cnt[sel].sum())
# haste da raiz: na fonte ela faz parte da casca grande do corpo -> vertices a < 0,7 dos 3 segmentos de baixo da cadeia
def dbaixo(p):
    best = 1e9
    for a, b in zip(CADEIA[1:], CADEIA[2:]):
        a, b = np.array(a), np.array(b); ab = b - a; t = np.clip(np.dot(p - a, ab) / np.dot(ab, ab), 0, 1); best = min(best, np.linalg.norm(p - (a + ab * t)))
    return best
cand = np.nonzero((C[:, 1] > 10.6) & (C[:, 2] < 9.6) & (C[:, 0] < -0.5))[0]
haste = cand[np.array([dbaixo(C[i]) < 0.7 for i in cand])] if len(cand) else cand
# segmento da base (sai do alto da garupa): so vertices atras da garupa (y > 10,45) e a < 0,6
a0, b0 = np.array(CADEIA[0]), np.array(CADEIA[1]); ab0 = b0 - a0
c0 = np.nonzero((C[:, 1] > 10.45) & (C[:, 2] > 8.4))[0]
t0 = np.clip(((C[c0] - a0) @ ab0) / ab0.dot(ab0), 0, 1); d0 = np.linalg.norm(C[c0] - (a0 + t0[:, None] * ab0), axis=1)
base = c0[d0 < 0.6]
mascara = np.isin(cs, ids); mascara[haste] = True; mascara[base] = True
print("BASE verts", len(base))
np.save(JS.replace(".json", "_mascara.npy"), mascara)
print("HASTE verts", len(haste))
print("CAUDA cascas", int(sel.sum()), "verts mascara", int(mascara.sum()), "de", n, "caixa", C[mascara].min(0).round(2), C[mascara].max(0).round(2))
json.dump({"cascas": ids, "R": RR, "cadeia": CADEIA}, open(JS, "w"))
col = np.where(mascara[:, None], np.array([1, 0.05, 0.05, 1], np.float32), np.array([0.55, 0.5, 0.45, 1], np.float32))
at = me.color_attributes.new("Diag", "FLOAT_COLOR", "POINT"); at.data.foreach_set("color", col.ravel()); me.color_attributes.active_color = at
sc = bpy.context.scene; sc.render.engine = "BLENDER_WORKBENCH"; sh = sc.display.shading; sh.light = "STUDIO"; sh.color_type = "VERTEX"
w = bpy.data.worlds.new("C"); w.color = (0.2, 0.2, 0.22); sc.world = w
cd = bpy.data.cameras.new("Q"); cam = bpy.data.objects.new("Q", cd); sc.collection.objects.link(cam); sc.camera = cam; cd.type = "ORTHO"; cd.ortho_scale = 10
for nome, loc, rot in (("tras", (-1, 40, 7), (90, 0, 180)), ("lado_d", (-40, 11, 7), (90, 0, -90)), ("lado_e", (40, 11, 7), (90, 0, 90)), ("baixo", (-1, 11, -20), (180, 0, 0))):
    cam.location = loc; cam.rotation_euler = [math.radians(a) for a in rot]; sc.render.resolution_x = sc.render.resolution_y = 500
    sc.render.filepath = PNG + nome + ".png"; bpy.ops.render.render(write_still=True)
print("CAUDA_OK")
