import bpy, numpy as np, sys
o=bpy.data.objects["Basilisco_Corpo"]; me=o.data; me.calc_loop_triangles(); n=len(me.loop_triangles); lt=np.empty(n*3,int); me.loop_triangles.foreach_get("loops",lt); vt=np.empty(n*3,int); me.loop_triangles.foreach_get("vertices",vt)
uv=np.empty(len(me.loops)*2,'f'); me.uv_layers.active.data.foreach_get("uv",uv); co=np.empty(len(me.vertices)*3,'f'); me.vertices.foreach_get("co",co); no=np.empty(len(me.vertices)*3,'f'); me.vertices.foreach_get("normal",no)
np.savez(sys.argv[-1],uv=uv.reshape(-1,2)[lt].reshape(-1,3,2),co=co.reshape(-1,3)[vt].reshape(-1,3,3),no=no.reshape(-1,3)[vt].reshape(-1,3,3))
for x in bpy.data.objects:
    if x.type=="MESH" and x.name.startswith("Basilisco_"):
        for m in x.data.materials: print("MAT",x.name,m.name,[(k.name,k.image.name,tuple(k.image.size),k.image.filepath) for k in m.node_tree.nodes if k.type=="TEX_IMAGE"])
