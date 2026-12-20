import bpy
for o in bpy.data.objects: print("OB",o.name,o.type,[round(x,2) for x in o.dimensions],[round(x,3) for x in o.scale],o.parent and o.parent.name,[m.type for m in o.modifiers] if o.type=="MESH" else "", sum(len(p.vertices)-2 for p in o.data.polygons) if o.type=="MESH" else "")
A=[o for o in bpy.data.objects if o.type=="ARMATURE"][0]
M=[o for o in bpy.data.objects if o.type=="MESH" and o.find_armature()==A][0]
gn={g.index:g.name for g in M.vertex_groups}; cont={}
for v in M.data.vertices:
    for g in v.groups:
        if g.weight>.3: cont[gn[g.group]]=cont.get(gn[g.group],0)+1
for b in A.data.bones: print("B",b.name,b.parent and b.parent.name,[round(x,2) for x in b.head_local],[round(x,2) for x in b.tail_local],"conn" if b.use_connect else "",cont.get(b.name,0))
for m in M.data.materials: print("MAT",m.name,[ (n.name,n.image.name,n.image.filepath,tuple(n.image.size)) for n in m.node_tree.nodes if n.type=="TEX_IMAGE" and n.image])
print("ACT",[a.name for a in bpy.data.actions][:80]); print("UV",[u.name for u in M.data.uv_layers],"attr",[a.name for a in M.data.color_attributes],"shape",M.data.shape_keys)
co=[M.matrix_world@v.co for v in M.data.vertices]; print("BB",[(round(min(c[i] for c in co),2),round(max(c[i] for c in co),2)) for i in range(3)])
