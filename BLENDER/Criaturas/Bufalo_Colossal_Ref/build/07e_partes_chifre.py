import bpy, numpy as np, json
ob = bpy.data.objects["Bufalo_Meshy"]; bpy.context.view_layer.objects.active = ob; ob.select_set(True)
bpy.ops.object.mode_set(mode="EDIT"); bpy.ops.mesh.select_all(action="SELECT"); bpy.ops.mesh.separate(type="LOOSE"); bpy.ops.object.mode_set(mode="OBJECT")
res = []
for o in bpy.context.scene.objects:
    if o.type != "MESH": continue
    C = np.empty(len(o.data.vertices) * 3, np.float32); o.data.vertices.foreach_get("co", C); C = C.reshape(-1, 3)
    a, b = C.min(0), C.max(0)
    if b[1] < -6.5 and a[2] > 6.0 and (b[0] > 3.2 or a[0] < -3.2): res.append((o.name, len(C), a.round(2).tolist(), b.round(2).tolist()))
for r in sorted(res, key=lambda r: -r[1])[:25]: print("CAND", r)
