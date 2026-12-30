import bpy
C=bpy.data.objects['Corpo']; g=[x.name for x in C.vertex_groups]
for v in sorted(C.data.vertices,key=lambda v:-v.co.z)[:3]: print('DBG',v.co[:],[(g[x.group],round(x.weight,3)) for x in v.groups])
print('DBG',len(C.data.vertices),sum(1 for v in C.data.vertices if sum(x.weight for x in v.groups)<.5), [m.type for m in C.modifiers])
A=bpy.data.objects['Rig']; print('DBG',[b.name for b in A.data.bones if not b.use_deform])
