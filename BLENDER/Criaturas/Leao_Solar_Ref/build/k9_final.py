# conferencia final: reabre cada GLB num Blender vazio. blender -b --factory-startup -P build/k9_final.py
import bpy,os,numpy as np
OS=None
for ID in("Adulto","PreAdulto","Jovem","Filhote"):
    bpy.ops.wm.read_factory_settings(use_empty=True); f="export/envio/Leao_%s.glb"%ID; bpy.ops.import_scene.gltf(filepath=os.path.abspath(f),bone_heuristic="BLENDER"); arm=next(o for o in bpy.data.objects if o.type=="ARMATURE"); b=[x.name for x in arm.data.bones]; OS=OS or set(b)
    print("FINAL",ID,"%.2f MB"%(os.path.getsize(f)/1e6),"ossos",len(b),"mesmos nomes" if set(b)==OS else "NOMES DIFERENTES","imagens",[(i.name,tuple(i.size)) for i in bpy.data.images if i.size[0]])
    for o in bpy.data.objects:
        if o.type!="MESH" or o.name.startswith("Icosphere"): continue
        me=o.data; c=np.array([o.matrix_world@v.co for v in me.vertices]); w=[sorted((g.weight for g in v.groups if g.weight>0),reverse=True) for v in me.vertices]; sem=sum(1 for x in w if not x or sum(x)<.5); us={o.vertex_groups[g.group].name for v in me.vertices for g in v.groups if g.weight>0}
        print("   ",o.name,"tris",sum(len(p.vertices)-2 for p in me.polygons),"verts",len(me.vertices),"min",c.min(0).round(2).tolist(),"max",c.max(0).round(2).tolist(),"uv",[u.name for u in me.uv_layers],"cores",len(me.color_attributes),"max pesos",max(map(len,w)),"sem peso",sem,"ossos usados",len(us),"materiais",[m.name for m in me.materials])
