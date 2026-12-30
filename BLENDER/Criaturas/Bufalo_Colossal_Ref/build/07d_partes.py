import bpy, numpy as np
ob = bpy.data.objects["Bufalo_Meshy"]; bpy.context.view_layer.objects.active = ob; ob.select_set(True)
bpy.ops.object.mode_set(mode="EDIT"); bpy.ops.mesh.select_all(action="SELECT"); bpy.ops.mesh.separate(type="LOOSE"); bpy.ops.object.mode_set(mode="OBJECT")
ps = [o for o in bpy.context.scene.objects if o.type == "MESH"]
print("PARTES", len(ps))
for o in sorted(ps, key=lambda o: -len(o.data.vertices))[:15]:
    C = np.empty(len(o.data.vertices) * 3, np.float32); o.data.vertices.foreach_get("co", C); C = C.reshape(-1, 3)
    print("PARTE", o.name, len(o.data.vertices), C.min(0).round(2), C.max(0).round(2))
