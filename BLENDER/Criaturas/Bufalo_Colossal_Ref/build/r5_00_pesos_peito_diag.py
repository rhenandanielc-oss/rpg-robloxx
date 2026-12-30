"""R5 (11/11): diagnostico dos vertices do peito/ventre que esticam no Espojar (so leitura): para as arestas > 2x num quadro,
lista os vertices envolvidos com posicao de repouso e pesos (osso: peso). Uso: blender -b <clipes.blend> -P ... -- <clipe> <quadro>"""
import bpy, sys, numpy as np, collections, json
A = sys.argv[sys.argv.index("--") + 1:]; sc = bpy.context.scene; arm = bpy.data.objects["Bufalo_Rig"]; P = bpy.data.objects["Bufalo_Colossal"]
g = {x.index: x.name for x in P.vertex_groups}
W = [{g[q.group]: round(q.weight, 2) for q in v.groups if q.weight > 0.02} for v in P.data.vertices]
DOM = [max(w, key=w.get) if w else "" for w in W]; ED = np.array([tuple(e.vertices) for e in P.data.edges]); C0 = np.array([v.co[:] for v in P.data.vertices])
def malha():
    dg = bpy.context.evaluated_depsgraph_get(); ev = P.evaluated_get(dg); m = ev.to_mesh(); c = np.empty(len(m.vertices) * 3); m.vertices.foreach_get("co", c); ev.to_mesh_clear(); return c.reshape(-1, 3)
arm.animation_data_create(); arm.animation_data.action = None
for pb in arm.pose.bones: pb.rotation_quaternion = (1, 0, 0, 0); pb.location = (0, 0, 0)
bpy.context.view_layer.update(); L0 = np.linalg.norm(np.diff(malha()[ED], axis=1)[:, 0], axis=1)
act = bpy.data.actions["Bufalo_" + A[0]]; arm.animation_data.action = act; sc.frame_set(int(act.frame_range[0]) + int(A[1]))
L = np.linalg.norm(np.diff(malha()[ED], axis=1)[:, 0], axis=1); ra = np.where(L0 >= 0.05, L / np.maximum(L0, 1e-6), 0)
vs = sorted({int(v) for e in np.where(ra > 2)[0] for v in ED[e] if DOM[v] in ("Coluna2", "Coluna3")})
mix = collections.Counter(); box = C0[vs]
for v in vs:
    for b in W[v]:
        if b not in ("Coluna2", "Coluna3", "Coluna1"): mix[b] += 1
print("PEITO verts", len(vs), "bbox repouso min", box.min(0).round(2).tolist(), "max", box.max(0).round(2).tolist())
print("PEITO ossos secundarios", mix.most_common(10))
for v in vs[:: max(1, len(vs) // 12)]: print("PEITO v", v, C0[v].round(2).tolist(), W[v])
