"""Localiza estiramentos da pele por clipe: para cada quadro, arestas com razao (comprimento posado / repouso) > 2;
guarda as piores com comprimento inicial e final, alongamento absoluto, osso dominante e posicao, e marca 'minuscula'
(aresta de repouso < 0,05 stud: razao grande, efeito visual pequeno). Tambem o maior alongamento ABSOLUTO.
Uso: blender -b <clipes.blend> -P 68_estiramento.py -- <saida.json> <clipe> [...]"""
import bpy, sys, json, numpy as np
A = sys.argv[sys.argv.index("--") + 1:]; OUT = A[0]; sc = bpy.context.scene; arm = bpy.data.objects["Bufalo_Rig"]; P = bpy.data.objects["Bufalo_Colossal"]
g = {x.index: x.name for x in P.vertex_groups}; DOM = np.array([(g[max(v.groups, key=lambda q: q.weight).group] if v.groups else "") for v in P.data.vertices])
ED = np.array([tuple(e.vertices) for e in P.data.edges])
def malha():
    dg = bpy.context.evaluated_depsgraph_get(); ev = P.evaluated_get(dg); m = ev.to_mesh(); c = np.empty(len(m.vertices) * 3); m.vertices.foreach_get("co", c); ev.to_mesh_clear(); return c.reshape(-1, 3)
arm.animation_data_create(); arm.animation_data.action = None
for pb in arm.pose.bones: pb.rotation_quaternion = (1, 0, 0, 0); pb.location = (0, 0, 0)
bpy.context.view_layer.update(); C0 = malha(); L0 = np.linalg.norm(C0[ED[:, 0]] - C0[ED[:, 1]], axis=1)
res = {}
for cl in A[1:]:
    act = bpy.data.actions["Bufalo_" + cl]; arm.animation_data.action = act; piores = {}; nmax = 0; absmax = (0, None)
    for f in range(int(act.frame_range[0]), int(act.frame_range[1]) + 1):
        sc.frame_set(f); C = malha(); L = np.linalg.norm(C[ED[:, 0]] - C[ED[:, 1]], axis=1); ra = L / np.maximum(L0, 1e-6)
        nmax = max(nmax, int((ra > 2).sum())); da = L - L0; ia = int(np.argmax(da))
        if da[ia] > absmax[0]: absmax = (float(da[ia]), {"aresta": ia, "quadro": f - 1, "L0": round(float(L0[ia]), 3), "L": round(float(L[ia]), 3), "osso": str(DOM[ED[ia, 0]]), "pos": [round(float(x), 2) for x in C[ED[ia, 0]]]})
        for e in np.where(ra > 2)[0]:
            if e not in piores or ra[e] > piores[e]["razao"]:
                piores[e] = {"razao": round(float(ra[e]), 2), "quadro": f - 1, "L0": round(float(L0[e]), 4), "L": round(float(L[e]), 4), "osso": str(DOM[ED[e, 0]]) + "/" + str(DOM[ED[e, 1]]),
                             "pos": [round(float(x), 2) for x in C[ED[e, 0]]], "minuscula": bool(L0[e] < 0.05)}
    top = sorted(piores.values(), key=lambda x: -x["razao"])[:6]; regs = {}
    for x in piores.values(): regs[x["osso"]] = regs.get(x["osso"], 0) + 1
    res[cl] = {"arestas_>2x_max_quadro": nmax, "arestas_>2x_distintas": len(piores), "minusculas": sum(x["minuscula"] for x in piores.values()),
               "por_regiao": dict(sorted(regs.items(), key=lambda x: -x[1])[:6]), "piores": top, "maior_alongamento_absoluto": {"delta": round(absmax[0], 3), **(absmax[1] or {})}}
    print("ESTICA", cl, res[cl]["arestas_>2x_distintas"], "minusc", res[cl]["minusculas"], "abs", res[cl]["maior_alongamento_absoluto"], "pior", top[:1])
json.dump(res, open(OUT, "w", encoding="utf-8"), indent=1)
