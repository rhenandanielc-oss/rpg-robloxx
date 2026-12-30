"""L4 revisao: estiramento da pele numa janela de quadros (so leitura): por quadro, arestas > 2x (fora as minusculas, < 0,05) e
as 3 piores com osso e posicao. Uso: blender -b <clipes.blend> -P m4r_estica_janela.py -- <clipe> <q0> <q1>"""
import bpy, sys, numpy as np
A = sys.argv[sys.argv.index("--") + 1:]; sc = bpy.context.scene; arm = bpy.data.objects["Bufalo_Rig"]; P = bpy.data.objects["Bufalo_Colossal"]
g = {x.index: x.name for x in P.vertex_groups}; DOM = np.array([(g[max(v.groups, key=lambda q: q.weight).group] if v.groups else "") for v in P.data.vertices])
ED = np.array([tuple(e.vertices) for e in P.data.edges])
def malha():
    dg = bpy.context.evaluated_depsgraph_get(); ev = P.evaluated_get(dg); m = ev.to_mesh(); c = np.empty(len(m.vertices) * 3); m.vertices.foreach_get("co", c); ev.to_mesh_clear(); return c.reshape(-1, 3)
arm.animation_data_create(); arm.animation_data.action = None
for pb in arm.pose.bones: pb.rotation_quaternion = (1, 0, 0, 0); pb.location = (0, 0, 0)
bpy.context.view_layer.update(); L0 = np.linalg.norm(np.diff(malha()[ED], axis=1)[:, 0], axis=1); ok = L0 >= 0.05
act = bpy.data.actions["Bufalo_" + A[0]]; arm.animation_data.action = act
for q in range(int(A[1]), int(A[2]) + 1, 2):
    sc.frame_set(int(act.frame_range[0]) + q); L = np.linalg.norm(np.diff(malha()[ED], axis=1)[:, 0], axis=1); ra = np.where(ok, L / np.maximum(L0, 1e-6), 0)
    top = np.argsort(ra)[::-1][:3]
    print("ESTICA", q, "arestas>2x", int((ra > 2).sum()), "p99", round(float(np.percentile(ra[ok], 99)), 2), [(round(float(ra[i]), 2), DOM[ED[i, 0]] + "/" + DOM[ED[i, 1]], round(float(L0[i]), 2), round(float(L[i]), 2)) for i in top])
