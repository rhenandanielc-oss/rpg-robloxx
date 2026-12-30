"""QA do lote 3: ponto mais baixo do tronco (sem patas/cauda/cabeca) e da cabeca por quadro, para ver se algo entra no chao.
Uso: blender -b <clipes.blend> -P 65_tronco_chao.py -- <clipe> [...]"""
import bpy, sys, numpy as np
A = sys.argv[sys.argv.index("--") + 1:]; sc = bpy.context.scene; arm = bpy.data.objects["Bufalo_Rig"]; P = bpy.data.objects["Bufalo_Colossal"]
gr = {g.index: g.name for g in P.vertex_groups}; dom = [(gr[max(v.groups, key=lambda g: g.weight).group] if v.groups else "") for v in P.data.vertices]
TR = np.array([i for i, n in enumerate(dom) if not any(s in n for s in ("Braco", "Antebraco", "Canela", "Quartela", "Coxa", "Perna", "Cauda", "Cabeca", "Mandibula", "Barba"))])
CB = np.array([i for i, n in enumerate(dom) if n in ("Cabeca", "Mandibula", "Barba")])
arm.animation_data_create()
for c in A:
    act = bpy.data.actions["Bufalo_" + c]; arm.animation_data.action = act; zt = []; zc = []
    for f in range(int(act.frame_range[0]), int(act.frame_range[1]) + 1):
        sc.frame_set(f); dg = bpy.context.evaluated_depsgraph_get(); ev = P.evaluated_get(dg); m = ev.to_mesh()
        co = np.empty(len(m.vertices) * 3); m.vertices.foreach_get("co", co); co = co.reshape(-1, 3); ev.to_mesh_clear()
        zt.append(float(co[TR, 2].min())); zc.append(float(co[CB, 2].min()))
    print("CHAO", c, "tronco_z_min", round(min(zt), 3), "quadro", int(np.argmin(zt)), "cabeca_z_min", round(min(zc), 3), "quadro", int(np.argmin(zc)))
