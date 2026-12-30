"""GLB do Meshy -> meshy/m1.blend (malha soldada, frente -Y) e pecas soltas. blender -b -P build/m1_abrir.py"""
import bpy, os, numpy as np
from collections import Counter
bpy.ops.wm.read_factory_settings(use_empty=True); bpy.ops.import_scene.gltf(filepath='meshy/m1/modelo.glb')
o=[x for x in bpy.data.objects if x.type=='MESH'][0]; bpy.ops.object.select_all(action='DESELECT'); o.select_set(True); bpy.context.view_layer.objects.active=o; bpy.ops.object.parent_clear(type='CLEAR_KEEP_TRANSFORM'); bpy.ops.object.transform_apply(location=True,rotation=True,scale=True); o.name='Alta'
[bpy.data.objects.remove(x) for x in list(bpy.data.objects) if x is not o]
bpy.ops.object.mode_set(mode='EDIT'); bpy.ops.mesh.select_all(action='SELECT'); bpy.ops.mesh.remove_doubles(threshold=1e-6); bpy.ops.object.mode_set(mode='OBJECT')
me=o.data; n=len(me.vertices); E=np.empty(len(me.edges)*2,int); me.edges.foreach_get('vertices',E); E=E.reshape(-1,2); co=np.empty(n*3); me.vertices.foreach_get('co',co); co=co.reshape(-1,3)
r=np.arange(n)
while True:                                                          # componentes por propagacao do menor indice
    a=np.minimum(r[E[:,0]],r[E[:,1]]); r2=r.copy(); np.minimum.at(r2,E[:,0],a); np.minimum.at(r2,E[:,1],a); r2=r2[r2]
    if (r2==r).all(): break
    r=r2
c=Counter(r.tolist()); print('PECAS',len(c),'verts',n)
for k,q in c.most_common(60): p=co[r==k]; print('PECA',k,q,np.round(p.min(0),3),np.round(p.max(0),3))
np.save('meshy/m1_pecas.npy',r); bpy.ops.wm.save_as_mainfile(filepath=os.path.abspath('meshy/m1.blend'),compress=True)
