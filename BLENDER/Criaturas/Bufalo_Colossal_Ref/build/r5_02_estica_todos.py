"""R5: estiramento de TODOS os clipes (so leitura): por clipe, maximo de arestas > 2x (fora as minusculas < 0,05) e p99, a cada 3 quadros.
Uso: blender -b <clipes.blend> -P r5_02_estica_todos.py -- <saida.json>"""
import bpy, sys, json, numpy as np
A = sys.argv[sys.argv.index("--") + 1:]; sc = bpy.context.scene; arm = bpy.data.objects["Bufalo_Rig"]; P = bpy.data.objects["Bufalo_Colossal"]
ED = np.array([tuple(e.vertices) for e in P.data.edges])
def malha():
    dg = bpy.context.evaluated_depsgraph_get(); ev = P.evaluated_get(dg); m = ev.to_mesh(); c = np.empty(len(m.vertices) * 3); m.vertices.foreach_get("co", c); ev.to_mesh_clear(); return c.reshape(-1, 3)
arm.animation_data_create(); arm.animation_data.action = None
for pb in arm.pose.bones: pb.rotation_quaternion = (1, 0, 0, 0); pb.location = (0, 0, 0)
bpy.context.view_layer.update(); L0 = np.linalg.norm(np.diff(malha()[ED], axis=1)[:, 0], axis=1); ok = L0 >= 0.05
res = {}
for act in sorted([a for a in bpy.data.actions if a.name.startswith("Bufalo_")], key=lambda a: a.name):
    arm.animation_data.action = act; n_ = 0; p_ = 0
    for f in range(int(act.frame_range[0]), int(act.frame_range[1]) + 1, 3):
        sc.frame_set(f); L = np.linalg.norm(np.diff(malha()[ED], axis=1)[:, 0], axis=1); ra = L[ok] / L0[ok]
        n_ = max(n_, int((ra > 2).sum())); p_ = max(p_, float(np.percentile(ra, 99)))
    res[act.name[7:]] = {"arestas_2x_max": n_, "p99_max": round(p_, 2)}; print("ESTT", act.name[7:], n_, round(p_, 2), flush=True)
json.dump(res, open(A[0], "w"), indent=1)
