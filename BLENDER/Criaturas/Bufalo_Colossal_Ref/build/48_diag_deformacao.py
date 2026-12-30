"""Diagnostico de deformacao (R2 e revisoes): para cada pose (as do R2 + espelhadas no outro lado), mede na PELE:
- estiramento das arestas (comprimento posado / repouso) com COMPRIMENTOS ABSOLUTOS, regiao anatomica e pesos dos 2 vertices;
- compressao: arestas < 0,5x e faces cuja area cai < 15% do repouso (colapso/pincamento);
- deslocamento maximo por regiao; grava mapa de calor (atributo de cor 'Estica', max por vertice) e JSON.
Uso: blender -b <rig.blend> -P 48_diag_deformacao.py -- <dir_saida> [poses=r2|todas]"""
import bpy, sys, os, math, json
import numpy as np
from mathutils import Euler
A = sys.argv[sys.argv.index("--") + 1:]; OUT = os.path.abspath(A[0]); os.makedirs(OUT, exist_ok=True); QUAIS = A[1] if len(A) > 1 else "todas"
arm = bpy.data.objects["Bufalo_Rig"]; PELE = bpy.data.objects["Bufalo_Colossal"]; me = PELE.data
X0 = json.load(open(os.path.join(os.path.dirname(bpy.data.filepath), "boca.json")))["X0"]
POSES = {
    "carga_cabeca_baixa": {"Pescoco": (18, 0, 0), "Pescoco2": (15, 0, 0), "Cabeca": (12, 0, 0), "Coluna3": (4, 0, 0)},
    "cabeca_virada": {"Pescoco": (0, 0, 18), "Pescoco2": (0, 0, 16), "Cabeca": (0, 0, 8)},
    "cabeca_virada_outro_lado": {"Pescoco": (0, 0, -18), "Pescoco2": (0, 0, -16), "Cabeca": (0, 0, -8)},
    "boca_aberta": {"Mandibula": (24, 0, 0)},
    "pata_dianteira_erguida": {"BracoE": (-35, 0, 0), "AntebracoE": (75, 0, 0), "CanelaE": (35, 0, 0), "QuartelaE": (20, 0, 0)},
    "pata_dianteira_erguida_D": {"BracoD": (-35, 0, 0), "AntebracoD": (75, 0, 0), "CanelaD": (35, 0, 0), "QuartelaD": (20, 0, 0)},
    "pata_traseira_flexionada": {"CoxaD": (30, 0, 0), "PernaD": (-45, 0, 0), "CanelaTrasD": (40, 0, 0)},
    "pata_traseira_flexionada_E": {"CoxaE": (30, 0, 0), "PernaE": (-45, 0, 0), "CanelaTrasE": (40, 0, 0)},
    "cauda": {"Cauda1": (0, 0, 15), "Cauda2": (0, 0, 20), "Cauda3": (0, 0, 20), "Cauda4": (0, 0, 20)},
}
if QUAIS == "r2": POSES = {k: v for k, v in POSES.items() if not k.endswith(("outro_lado", "_D", "_E"))}
def regiao(p):
    x, y, z = p
    if y < -11.0 and z < 6.3 and abs(x - X0) < 1.6: return "boca/labios"
    if -12.6 < y < -9.0 and z < 5.4: return "garganta/barba"
    if y < -10.4: return "cabeca"
    if -10.4 <= y < -4.0 and z > 7.0: return "pescoco/capa alta"
    if -10.4 <= y < -2.0 and 3.0 < z <= 7.0: return "peito/capa baixa/axila"
    if y < 0 and z <= 3.0: return "pata dianteira"
    if y > 4.0 and z <= 3.5: return "pata traseira"
    if y > 3.0 and 3.5 < z < 8.0 and abs(x) > 1.5: return "virilha/coxa"
    if y > 10.5: return "cauda/garupa"
    return "tronco"
gn = {g.index: g.name for g in PELE.vertex_groups}
def pesos(i): return sorted(((gn[g.group], round(g.weight, 2)) for g in me.vertices[i].groups if g.weight > 0.01), key=lambda t: -t[1])[:3]
def malha():
    dg = bpy.context.evaluated_depsgraph_get(); ev = PELE.evaluated_get(dg); m = ev.to_mesh()
    co = np.array([tuple(v.co) for v in m.vertices]); ev.to_mesh_clear(); return co
ED = np.array([tuple(e.vertices) for e in me.edges]); me.calc_loop_triangles()
TRI = np.array([tuple(t.vertices) for t in me.loop_triangles])
def areas(co): a, b, c = co[TRI[:, 0]], co[TRI[:, 1]], co[TRI[:, 2]]; return 0.5 * np.linalg.norm(np.cross(b - a, c - a), axis=1)
for pb in arm.pose.bones: pb.rotation_mode = "XYZ"; pb.rotation_euler = (0, 0, 0)
bpy.context.view_layer.update(); C0 = malha(); L0 = np.linalg.norm(C0[ED[:, 0]] - C0[ED[:, 1]], axis=1); A0 = areas(C0)
nv = len(C0); rel = {"arestas": len(ED), "comprimento_mediano_repouso": round(float(np.median(L0)), 4), "poses": {}}
calor_total = np.zeros(nv)
for nome, rots in POSES.items():
    for pb in arm.pose.bones: pb.rotation_euler = (0, 0, 0)
    for b, r in rots.items(): arm.pose.bones[b].rotation_euler = Euler([math.radians(a) for a in r], "XYZ")
    bpy.context.view_layer.update(); C = malha(); L = np.linalg.norm(C[ED[:, 0]] - C[ED[:, 1]], axis=1); ra = L / np.maximum(L0, 1e-6)
    Ar = areas(C) / np.maximum(A0, 1e-9)
    ordem = np.argsort(-ra)[:12]; top = []
    for k in ordem:
        i, j = ED[k]; meio = (C0[i] + C0[j]) / 2
        top.append({"razao": round(float(ra[k]), 2), "L_repouso": round(float(L0[k]), 4), "L_posado": round(float(L[k]), 4), "ganho_abs": round(float(L[k] - L0[k]), 3),
                    "regiao": regiao(meio), "ponto": [round(float(c), 2) for c in meio], "pesos_v1": pesos(int(i)), "pesos_v2": pesos(int(j))})
    sel = ra > 2.0; reg = {}
    for k in np.nonzero(sel)[0]:
        r_ = regiao((C0[ED[k, 0]] + C0[ED[k, 1]]) / 2); reg[r_] = reg.get(r_, 0) + 1
    ganho = L - L0; grandes = (sel & (ganho > 0.10))                     # esticao que se ve: > 2x E > 0,10 stud de ganho
    colapso = Ar < 0.15; comp = ra < 0.5
    reg_c = {}
    for t in np.nonzero(colapso)[0]:
        r_ = regiao(C0[TRI[t]].mean(0)); reg_c[r_] = reg_c.get(r_, 0) + 1
    v_est = np.zeros(nv); np.maximum.at(v_est, ED[:, 0], ra); np.maximum.at(v_est, ED[:, 1], ra); calor_total = np.maximum(calor_total, v_est)
    desl = np.linalg.norm(C - C0, axis=1)
    rel["poses"][nome] = {"p99": round(float(np.percentile(ra, 99)), 3), "max": round(float(ra.max()), 3), "arestas_>2x": int(sel.sum()),
                          "arestas_>2x_e_ganho>0,10": int(grandes.sum()), "maior_ganho_absoluto": round(float(ganho.max()), 3),
                          "arestas_<0,5x": int(comp.sum()), "faces_area<15%": int(colapso.sum()), "colapso_por_regiao": reg_c,
                          ">2x_por_regiao": reg, "deslocamento_max": round(float(desl.max()), 3), "piores": top}
    print("POSE", nome, {k: v for k, v in rel["poses"][nome].items() if k not in ("piores",)}, flush=True)
    for t in top[:4]: print("   ", t, flush=True)
for pb in arm.pose.bones: pb.rotation_euler = (0, 0, 0)
bpy.context.view_layer.update(); C1 = malha(); rel["deriva_repouso_apos_poses"] = round(float(np.abs(C1 - C0).max()), 6)
print("DERIVA repouso->poses->repouso", rel["deriva_repouso_apos_poses"])
cor = np.clip((calor_total - 1.0) / 1.5, 0, 1)
at = me.color_attributes.get("Estica") or me.color_attributes.new("Estica", "FLOAT_COLOR", "POINT")
cols = np.stack([cor, 1 - np.abs(cor - 0.5) * 2 * 0 + (1 - cor) * 0.6, 1 - cor, np.ones(nv)], 1)
cols = np.stack([0.15 + 0.85 * cor, 0.55 * (1 - cor) + 0.1, 0.9 * (1 - cor), np.ones(nv)], 1).astype(np.float32)
at.data.foreach_set("color", cols.ravel())
json.dump(rel, open(os.path.join(OUT, "diagnostico.json"), "w"), indent=1, ensure_ascii=False)
np.save(os.path.join(OUT, "calor_vertices.npy"), calor_total)
bpy.ops.wm.save_as_mainfile(filepath=os.path.join(OUT, "_diag_calor.blend")); print("DIAG_OK")
