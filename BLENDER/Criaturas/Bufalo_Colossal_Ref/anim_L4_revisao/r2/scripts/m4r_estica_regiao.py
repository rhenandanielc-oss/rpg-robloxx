"""L4 revisao: arestas > 2x por PAR DE OSSOS num quadro (so leitura), para localizar o estiramento. Uso: ... -- <clipe> <quadro>"""
import bpy, sys, numpy as np, collections
A = sys.argv[sys.argv.index("--") + 1:]; sc = bpy.context.scene; arm = bpy.data.objects["Bufalo_Rig"]; P = bpy.data.objects["Bufalo_Colossal"]
g = {x.index: x.name for x in P.vertex_groups}; DOM = np.array([(g[max(v.groups, key=lambda q: q.weight).group] if v.groups else "") for v in P.data.vertices])
ED = np.array([tuple(e.vertices) for e in P.data.edges])
def malha():
    dg = bpy.context.evaluated_depsgraph_get(); ev = P.evaluated_get(dg); m = ev.to_mesh(); c = np.empty(len(m.vertices) * 3); m.vertices.foreach_get("co", c); ev.to_mesh_clear(); return c.reshape(-1, 3)
arm.animation_data_create(); arm.animation_data.action = None
for pb in arm.pose.bones: pb.rotation_quaternion = (1, 0, 0, 0); pb.location = (0, 0, 0)
bpy.context.view_layer.update(); L0 = np.linalg.norm(np.diff(malha()[ED], axis=1)[:, 0], axis=1); ok = L0 >= 0.05
act = bpy.data.actions["Bufalo_" + A[0]]; arm.animation_data.action = act; sc.frame_set(int(act.frame_range[0]) + int(A[1]))
L = np.linalg.norm(np.diff(malha()[ED], axis=1)[:, 0], axis=1); ra = np.where(ok, L / np.maximum(L0, 1e-6), 0)
c = collections.Counter(tuple(sorted((DOM[a], DOM[b]))) for (a, b), r in zip(ED, ra) if r > 2)
print("REGIAO", A[0], A[1], sum(c.values()), c.most_common(10))
