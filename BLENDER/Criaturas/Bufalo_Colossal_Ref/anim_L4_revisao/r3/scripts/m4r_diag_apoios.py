"""L4 revisao (11/11): diagnostico de apoios por quadro (so leitura). Unidade: stud (1 unidade do Blender = 1 stud). Quadro = indice
0-based dentro do clipe (como em contatos.json; quadro do Blender = indice + 1). Malha DEFORMADA do quadro.
Para cada quadro: z minimo por regiao -- tronco (sem patas/cabeca/cauda), cada pata (pele com osso dominante da pata), cabeca,
cascos/chifres (peca rigida) -- e o "vao do tronco" (z min do tronco: > 0,3 com as patas no chao = corpo suspenso pelas patas).
Opcional: lista os vertices abaixo de -0,05 de uma regiao num quadro (posicao de repouso, profundidade, osso, distancia ao eixo
do osso: comparada ao raio tipico da secao -> 'ponta de pelo' quando o vertice esta bem mais longe do eixo que a mediana).
Uso: blender -b <clipes.blend> -P m4r_diag_apoios.py -- <saida.json> <clipe> <q0> <q1> [regiao_detalhe quadro_detalhe]"""
import bpy, sys, json
import numpy as np
from mathutils import Vector as V
A = sys.argv[sys.argv.index("--") + 1:]; OUT = A[0]; CL = A[1]; Q0, Q1 = int(A[2]), int(A[3])
DET = (A[4], int(A[5])) if len(A) > 5 else None
sc = bpy.context.scene; arm = bpy.data.objects["Bufalo_Rig"]; P = bpy.data.objects["Bufalo_Colossal"]; RG = bpy.data.objects["Bufalo_Colossal_Rigidos"]
arm.animation_data_create(); act = bpy.data.actions["Bufalo_" + CL]; arm.animation_data.action = act
def dom(o):
    g = {x.index: x.name for x in o.vertex_groups}; return np.array([(g[max(v.groups, key=lambda q: q.weight).group] if v.groups else "") for v in o.data.vertices])
DP, DR = dom(P), dom(RG); C0 = np.array([v.co[:] for v in P.data.vertices])
PERNAS = {"dianE": ("BracoE", "AntebracoE", "CanelaE", "QuartelaE"), "dianD": ("BracoD", "AntebracoD", "CanelaD", "QuartelaD"),
          "trasE": ("CoxaE", "PernaE", "CanelaTrasE", "QuartelaTrasE"), "trasD": ("CoxaD", "PernaD", "CanelaTrasD", "QuartelaTrasD")}
fora = set(sum(PERNAS.values(), ())) | {"Cabeca", "Mandibula", "Barba", "Cauda1", "Cauda2", "Cauda3", "Cauda4"}
REG = {"tronco": np.where(~np.isin(DP, list(fora)))[0], "cabeca": np.where(np.isin(DP, ["Cabeca", "Mandibula", "Barba"]))[0]}
for k, v in PERNAS.items(): REG["pata_" + k] = np.where(np.isin(DP, v))[0]
REGR = {"cascos": np.where(np.array(["Quartela" in n for n in DR]))[0], "chifres": np.where(DR == "Cabeca")[0]}
def malha(o):
    dg = bpy.context.evaluated_depsgraph_get(); ev = o.evaluated_get(dg); m = ev.to_mesh(); c = np.empty(len(m.vertices) * 3); m.vertices.foreach_get("co", c); ev.to_mesh_clear(); return c.reshape(-1, 3)
f0 = int(act.frame_range[0]); res = {"clipe": CL, "unidade": "stud", "quadros": []}
for q in range(Q0, Q1 + 1):
    sc.frame_set(f0 + q); cp, cr = malha(P), malha(RG)
    row = {"q": q, "t": round(q / 30, 3)}
    for nm, idx in REG.items(): row[nm] = round(float(cp[idx, 2].min()), 3)
    for nm, idx in REGR.items(): row[nm] = round(float(cr[idx, 2].min()), 3)
    pat = [row["pata_" + k] for k in PERNAS] + [row["cascos"]]
    row["vao_tronco"] = round(row["tronco"] - max(0.0, min(min(pat), row["cabeca"])), 3) if min(pat) < 0.3 else None
    res["quadros"].append(row)
    if DET and DET[1] == q:
        idx = REG[DET[0]] if DET[0] in REG else REGR[DET[0]]; c = cp if DET[0] in REG else cr; d = DP if DET[0] in REG else DR
        sel = idx[c[idx, 2] < -0.05]; det = []
        for i in sel:
            b = arm.pose.bones[d[i]]; h = arm.matrix_world @ b.head; tl = arm.matrix_world @ b.tail; ax = (tl - h).normalized()
            p = V(c[i]); dist = (p - h - ax * (p - h).dot(ax)).length
            det.append({"v": int(i), "z": round(float(c[i, 2]), 3), "osso": str(d[i]), "repouso": [round(float(x), 2) for x in C0[i]] if d is DP else None, "dist_eixo": round(dist, 2)})
        todos = [i for i in idx if d[i] == (det[0]["osso"] if det else "")]
        if det:
            b = arm.pose.bones[det[0]["osso"]]; h = arm.matrix_world @ b.head; tl = arm.matrix_world @ b.tail; ax = (tl - h).normalized()
            ds = [((V(c[i]) - h) - ax * (V(c[i]) - h).dot(ax)).length for i in todos]
            res["detalhe_raio_mediano_osso"] = round(float(np.median(ds)), 2); res["detalhe_raio_p90_osso"] = round(float(np.percentile(ds, 90)), 2)
        res["detalhe"] = det
for r in res["quadros"]: print("APOIO", json.dumps(r))
if "detalhe" in res: print("DETALHE", len(res["detalhe"]), res.get("detalhe_raio_mediano_osso"), res.get("detalhe_raio_p90_osso"), res["detalhe"][:12])
json.dump(res, open(OUT, "w"), indent=1); print("OK")
