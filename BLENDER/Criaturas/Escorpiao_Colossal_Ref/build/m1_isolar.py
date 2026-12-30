"""recorta caixas da malha alta em blends leves. blender -b meshy/m1.blend -P build/m1_isolar.py"""
import bpy, os, numpy as np
o=bpy.data.objects['Alta']; me=o.data; n=len(me.vertices); co=np.empty(n*3); me.vertices.foreach_get('co',co); co=co.reshape(-1,3)
nf=len(me.polygons); tri=np.empty(nf*3,int); me.polygons.foreach_get('vertices',tri) if all(True for _ in [0]) else 0; tri=tri.reshape(-1,3); cf=co[tri].mean(1)
np.savez_compressed('meshy/m1_geo.npz',co=co.astype('f'),tri=tri.astype('i4'))
C={'pernaB':((.17,-.0,-9),(.7,.15,9)),'pernaC':((.17,.14,-9),(.7,.30,9)),'braco':((.09,-.40,-9),(.7,-.10,9)),'garra':((.1,-9,-9),(.7,-.33,9)),'quel':((-.0,-9,-9),(.12,-.15,9)),'corpo':((0,-.33,-9),(.25,.62,-.1)),'cauda':((0,.44,-9),(.2,9,9))}
for k,(a,b) in C.items():
    m=((cf>np.array(a))&(cf<np.array(b))).all(1); t=tri[m]; u,i=np.unique(t,return_inverse=True); x=bpy.data.meshes.new(k); x.from_pydata(co[u].tolist(),[],i.reshape(-1,3).tolist()); q=bpy.data.objects.new(k,x); bpy.context.scene.collection.objects.link(q); print('CORTE',k,m.sum())
bpy.data.objects.remove(o); bpy.ops.outliner.orphans_purge(do_recursive=True); bpy.ops.wm.save_as_mainfile(filepath=os.path.abspath('meshy/m1_iso.blend'),compress=True)
