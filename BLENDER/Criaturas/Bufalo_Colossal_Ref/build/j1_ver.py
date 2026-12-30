import bpy
for o in bpy.context.scene.objects:
    if o.type=="MESH": print("OBJ",o.name,len(o.data.vertices),sum(len(p.vertices)-2 for p in o.data.polygons),[m.name for m in o.data.materials],[x.name for x in o.data.uv_layers],[m.type for m in o.modifiers],[round(v,2) for v in o.scale],o.parent and o.parent.name)
    else: print("OUT",o.name,o.type)
for m in bpy.data.materials:
    if m.use_nodes: print("MAT",m.name,[(n.type,n.image.name if n.type=="TEX_IMAGE" and n.image else "") for n in m.node_tree.nodes])
for i in bpy.data.images: print("IMG",i.name,list(i.size),i.packed_file is not None,i.filepath)
