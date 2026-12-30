import bpy, sys, os
SAI=os.path.abspath(sys.argv[-1]); sc=bpy.context.scene; A=bpy.data.objects["Basilisco_Rig"]; T=os.path.join(os.path.dirname(os.path.dirname(SAI)),"tex")
for p in A.pose.bones: p.matrix_basis.identity()
A.location=(0,0,0); us=set(); ms=[o for o in sc.objects if o.type=="MESH" and o.name.startswith("Basilisco_")]
for o in ms:
    nm={g.index:g.name for g in o.vertex_groups}
    for v in o.data.vertices:
        gs=sorted(v.groups,key=lambda g:-g.weight)
        for g in gs[4:]: o.vertex_groups[g.group].remove([v.index])
        for g in gs[:4]:
            if g.weight>.001: us.add(nm[g.group])
C=bpy.data.objects["Basilisco_Corpo"]
for b in A.data.bones:
    if b.name in us: continue
    v=min(C.data.vertices,key=lambda v:(v.co-b.head_local).length); C.vertex_groups[b.name].add([v.index],.02,"REPLACE"); s=sum(g.weight for g in v.groups)
    for g in v.groups: g.weight/=s
    print("GARANTIDO",b.name)
im=bpy.data.materials["M_Basilisco"].node_tree.nodes
for n in ("normal","rug"):
    i=im[n].image
    if i.size[0]>1024: i.scale(1024,1024); i.pack()
for o in sc.objects: o.select_set(o in ms or o is A)
bpy.context.view_layer.objects.active=A
bpy.ops.export_scene.gltf(filepath=SAI,export_format="GLB",use_selection=True,export_animations=False,export_image_format="AUTO",export_skins=True,export_all_influences=False,export_tangents=False)
print("EXPORT",round(os.path.getsize(SAI)/1e6,2),"MB",{o.name:sum(len(p.vertices)-2 for p in o.data.polygons) for o in ms},"ossos",len(A.data.bones))
