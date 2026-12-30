import bpy, os, numpy as np
d=np.load('meshy/m1_geo.npz'); co,tri=d['co'],d['tri']; cf=co[tri].mean(1)
for k,(a,b) in {'ferrao':((0,-.2,-.09),(.2,.53,9))}.items():
    m=((cf>np.array(a))&(cf<np.array(b))).all(1); t=tri[m]; u,i=np.unique(t,return_inverse=True); x=bpy.data.meshes.new(k); x.from_pydata(co[u].tolist(),[],i.reshape(-1,3).tolist()); q=bpy.data.objects.new(k,x); bpy.context.scene.collection.objects.link(q)
bpy.ops.wm.save_as_mainfile(filepath=os.path.abspath('meshy/m1_iso2.blend'),compress=True)
