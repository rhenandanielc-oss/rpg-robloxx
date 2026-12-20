"""Chao por clipe e idade: aplica os MESMOS clipes do jogo (JSON, matrix_basis) no esqueleto de cada idade e mede o ponto mais
baixo da malha contra o Adulto. Saida idades/qa_chao.json {idade:{clipe:[dif_media,dif_min,dif_max]}} no modelo normalizado.
Uso: blender -b --factory-startup -P idades/qa_chao.py"""
import bpy, json, os, numpy as np
from mathutils import Quaternion, Matrix, Vector
A = os.path.dirname(os.path.abspath(__file__)); R = os.path.dirname(A); inv = json.load(open(os.path.join(R, "studio", "inventario.json"), encoding="utf8"))
def carga(blend):
    bpy.ops.wm.open_mainfile(filepath=blend)
    arm = [o for o in bpy.data.objects if o.type == "ARMATURE"][0]; ob = [o for o in bpy.data.objects if o.type == "MESH" and "LOW" in o.name and o.find_armature() == arm][0]
    bs = list(arm.data.bones); ix = {b.name: i for i, b in enumerate(bs)}; me = ob.data
    co = np.ones((len(me.vertices), 4)); c = np.empty(len(me.vertices) * 3); me.vertices.foreach_get("co", c); co[:, :3] = c.reshape(-1, 3)
    M = np.array(arm.matrix_world.inverted() @ ob.matrix_world); co = co @ M.T
    W = np.zeros((len(co), len(bs))); gn = {g.index: g.name for g in ob.vertex_groups}
    for v in me.vertices:
        for g in v.groups:
            if gn[g.group] in ix: W[v.index, ix[gn[g.group]]] = g.weight
    W /= np.maximum(W.sum(1, keepdims=True), 1e-9)
    ml = [np.array(b.matrix_local) for b in bs]; par = [ix[b.parent.name] if b.parent else -1 for b in bs]
    return {"nomes": [b.name for b in bs], "ml": ml, "inv": [np.linalg.inv(m) for m in ml], "par": par, "co": co, "W": W}
def baixo(S, basis):
    P = [None] * len(S["ml"]); T = np.zeros((len(P), 4, 4))
    for i, n in enumerate(S["nomes"]):
        p = S["par"][i]; b = basis.get(n, np.eye(4))
        P[i] = (S["ml"][i] if p < 0 else P[p] @ S["inv"][p] @ S["ml"][i]) @ b; T[i] = P[i] @ S["inv"][i]
    z = np.einsum("vb,bj,vj->v", S["W"], T[:, 2, :], S["co"], optimize=True); return float(np.quantile(z, 0.0008))
import sys
def basis_de(d, q):
    r = {}
    for n, c in d["ossos"].items():
        k = c[q * 7:q * 7 + 7] if len(c) >= (q + 1) * 7 else c[-7:]
        m = Quaternion((k[3], k[0], k[1], k[2])).normalized().to_matrix().to_4x4(); m.translation = Vector(k[4:7]); r[n] = np.array(m)
    return r
IDS = sys.argv[sys.argv.index("--") + 1:] if "--" in sys.argv else ["Filhote", "Jovem", "PreAdulto", "Anciao"]
CL = {}
for k, v in inv.items():
    f = os.path.join(R, v["fonte"]) if v.get("fonte") else None
    if not f or not os.path.exists(f): continue
    d = json.load(open(f))
    if "ossos" not in d: continue
    n = d["quadros"]; CL[k] = [basis_de(d, q) for q in sorted({0, n // 4, n // 2, 3 * n // 4})]
def mede(S): return {k: [baixo(S, b) for b in bs] for k, bs in CL.items()}
base = mede(carga(os.path.join(R, "rig18", "Lobo_Ancestral_Anim_v31.blend")))
for i in IDS:
    m = mede(carga(os.path.join(A, "export_r3", "Lobo_Ancestral_%s.blend" % i))); r = {}
    for k in m:
        dif = [a - b for a, b in zip(m[k], base[k])]; r[k] = [round(sum(dif) / len(dif), 3), round(min(dif), 3), round(max(dif), 3)]
    json.dump(r, open(os.path.join(A, "qa_chao_%s.json" % i), "w"), indent=0)
    o = sorted(r.items(), key=lambda t: t[1][0]); print("QA", i, "clipes", len(r), "afunda", o[:6], "flutua", o[-6:])
