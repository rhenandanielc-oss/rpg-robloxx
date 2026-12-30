# Inspecao do Leao para o jogo (27/12). So leitura.
import bpy
from collections import defaultdict
sc=bpy.context.scene
for o in sc.objects: print("OBJ",o.name,o.type,(len(o.data.vertices),sum(len(p.vertices)-2 for p in o.data.polygons),[m.name for m in o.data.materials],[x.name for x in o.data.uv_layers],[(m.name,m.type) for m in o.modifiers]) if o.type=="MESH" else "",[round(x,2) for x in o.dimensions],[round(x,2) for x in o.location],[round(x,2) for x in o.scale],o.parent and o.parent.name)
A=[o for o in sc.objects if o.type=="ARMATURE"][0]
for b in A.data.bones: print("OSSO",b.name,b.parent and b.parent.name,[round(x,2) for x in b.head_local],[round(x,2) for x in b.tail_local],b.use_deform)
print("IMAGENS",[(i.name,tuple(i.size),i.filepath) for i in bpy.data.images])
for a in sorted(bpy.data.actions,key=lambda a:a.name): print("ACAO",a.name,[round(x) for x in a.frame_range],a.id_root if hasattr(a,"id_root") else "")
for m in bpy.data.materials:
    if m.use_nodes: print("MAT",m.name,[(n.type,n.image.name if n.type=="TEX_IMAGE" and n.image else "") for n in m.node_tree.nodes][:12])
