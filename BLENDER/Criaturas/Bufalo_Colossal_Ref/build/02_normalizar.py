"""Importa o GLB do Meshy, orienta (frente = -Y, cauda +Y, pes em z=0, centrado em X) e aplica a escala de trabalho:
cernelha (topo do dorso na vertical das patas dianteiras) = OMBRO studs (padrao 16, faixa oficial 14-18).
Nao altera o GLB. Uso: blender -b --factory-startup -P 02_normalizar.py -- <glb> <saida.blend> [ombro] [girar180]"""
import bpy, sys, math, json, os
from mathutils import Vector as V, Matrix
A = sys.argv[sys.argv.index("--") + 1:]
GLB, SAIDA = A[0], A[1]; OMBRO = float(A[2]) if len(A) > 2 else 16.0; GIRAR = len(A) > 3 and A[3] == "girar180"
bpy.ops.wm.read_factory_settings(use_empty=True); sc = bpy.context.scene
bpy.ops.import_scene.gltf(filepath=GLB)
obs = [o for o in sc.objects if o.type == "MESH"]
for o in sc.objects: o.select_set(o in obs)
bpy.context.view_layer.objects.active = obs[0]
if len(obs) > 1: bpy.ops.object.join()
ob = bpy.context.view_layer.objects.active; ob.name = "Bufalo_Meshy"
ob.parent = None; ob.matrix_world = ob.matrix_world.copy()
bpy.ops.object.transform_apply(location=True, rotation=True, scale=True)
for o in list(sc.objects):
    if o.type == "EMPTY": bpy.data.objects.remove(o)
me = ob.data
def pts(): return [v.co.copy() for v in me.vertices]
def caixa(P): return V([min(p[i] for p in P) for i in range(3)]), V([max(p[i] for p in P) for i in range(3)])
P = pts(); mn, mx = caixa(P); d = mx - mn; print("BRUTO dims", tuple(round(x, 3) for x in d))
if d.x >= d.y: me.transform(Matrix.Rotation(math.radians(90), 4, "Z"))      # comprimento em Y
P = pts(); mn, mx = caixa(P); L = mx.y - mn.y
def topo_fatia(a, b):
    s = [p.z for p in P if a <= p.y <= b]; return max(s) if s else 0
# a frente (corcova + cabeca + chifres) e bem mais alta que a garupa: cabeca vai para -Y
alto_ini, alto_fim = topo_fatia(mn.y, mn.y + 0.35 * L), topo_fatia(mx.y - 0.35 * L, mx.y)
print("TOPO 35% inicio", round(alto_ini, 3), "fim", round(alto_fim, 3))
if alto_ini < alto_fim: me.transform(Matrix.Rotation(math.radians(180), 4, "Z"))
if GIRAR: me.transform(Matrix.Rotation(math.radians(180), 4, "Z"))
P = pts(); mn, mx = caixa(P)
me.transform(Matrix.Translation(V((-(mn.x + mx.x) / 2, -(mn.y + mx.y) / 2, -mn.z)))); me.update()
# o Meshy herda o angulo da foto: o corpo fica girado em Z. Alinha a linha media do tronco (meio de cada fatia,
# 20-80% do comprimento, 35-65% da altura) ao eixo Y e centraliza X por essa linha (nao pela caixa, que inclui os chifres)
import numpy as np
for it in range(3):
    C = np.array([tuple(v.co) for v in me.vertices], np.float32); y0, y1 = C[:, 1].min(), C[:, 1].max(); Lc = y1 - y0; Hc = C[:, 2].max()
    ys, xs = [], []
    for f in np.linspace(0.2, 0.8, 13):
        y = y0 + f * Lc; s = C[(np.abs(C[:, 1] - y) < 0.03 * Lc) & (C[:, 2] > 0.35 * Hc) & (C[:, 2] < 0.65 * Hc)]
        if len(s) > 100: ys.append(y); xs.append((s[:, 0].min() + s[:, 0].max()) / 2)
    incl, b = np.polyfit(ys, xs, 1); ang = math.atan(incl)
    print("LINHA_MEDIA it", it, "inclinacao %.4f (%.2f graus) x(0)=%.3f" % (incl, math.degrees(ang), b))
    me.transform(Matrix.Translation(V((-b, 0, 0)))); me.transform(Matrix.Rotation(ang, 4, "Z")); me.update()
P = pts(); mn, mx = caixa(P); me.transform(Matrix.Translation(V((0, -(mn.y + mx.y) / 2, -mn.z)))); me.update()
P = pts(); mn, mx = caixa(P); L = mx.y - mn.y; H = mx.z
# patas: vertices baixos (z < 6% da altura); as dianteiras ficam na metade -Y
baixos = [p for p in P if p.z < 0.06 * H]
frente = [p.y for p in baixos if p.y < 0]; tras = [p.y for p in baixos if p.y >= 0]
y_pf = sum(frente) / len(frente); y_pt = sum(tras) / len(tras)
faixa = 0.04 * L
def topo_em(y): s = [p.z for p in P if abs(p.y - y) < faixa and abs(p.x) < 0.25 * (mx.x - mn.x)]; return max(s) if s else 0
cern = topo_em(y_pf)
k = OMBRO / cern
me.transform(Matrix.Scale(k, 4)); me.update()
P = pts(); mn, mx = caixa(P); y_pf *= k; y_pt *= k; L = mx.y - mn.y; faixa = 0.04 * L
perfil = []
for i in range(21):
    y = mn.y + L * i / 20; perfil.append((round(y, 2), round(topo_em(y), 2)))
pico = max(perfil, key=lambda t: t[1])
med = {"ombro_cernelha": round(topo_em(y_pf), 2), "y_patas_dianteiras": round(y_pf, 2), "y_patas_traseiras": round(y_pt, 2),
       "garupa_topo": round(topo_em(y_pt), 2), "topo_maximo_dorso": pico, "altura_total": round(mx.z, 2),
       "comprimento": round(L, 2), "largura": round(mx.x - mn.x, 2), "escala_aplicada": round(k, 4),
       "tris": sum(len(p.vertices) - 2 for p in me.polygons), "vertices": len(me.vertices),
       "materiais": [m.name for m in me.materials], "imagens": [(i.name, tuple(i.size)) for i in bpy.data.images],
       "perfil_topo_y_z": perfil}
print("MEDIDAS", json.dumps(med, ensure_ascii=False))
json.dump(med, open(os.path.splitext(SAIDA)[0] + "_medidas.json", "w"), indent=1, ensure_ascii=False)
bpy.ops.file.pack_all()
bpy.ops.wm.save_as_mainfile(filepath=SAIDA)
print("NORMALIZADO_OK", SAIDA)
