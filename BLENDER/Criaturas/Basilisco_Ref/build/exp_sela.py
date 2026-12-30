import bpy,sys,os
sc=bpy.context.scene; A=bpy.data.objects["Basilisco_Rig"]; ms=[bpy.data.objects[n] for n in("Basilisco_Sela","Basilisco_Musgo","Basilisco_MusgoDorso")]
for p in A.pose.bones: p.matrix_basis.identity()
A.location=(0,0,0)
for o in ms:
    for v in o.data.vertices:
        gs=sorted(v.groups,key=lambda g:-g.weight)
        for g in gs[4:]: o.vertex_groups[g.group].remove([v.index])
for o in sc.objects: o.select_set(o in ms or o is A)
bpy.context.view_layer.objects.active=A
T=os.path.join(os.path.dirname(sys.argv[-1]),"tex"); m=bpy.data.materials["M_Sela"]
for n in m.node_tree.nodes:
    if n.type=="TEX_IMAGE" and n.image: n.image.scale(64,64)
bpy.ops.export_scene.gltf(filepath=sys.argv[-1],export_format="GLB",use_selection=True,export_animations=False,export_skins=True,export_all_influences=False,export_tangents=False)
print("EXPORT",os.path.getsize(sys.argv[-1])//1024,"KB",{o.name:sum(len(p.vertices)-2 for p in o.data.polygons) for o in ms})
