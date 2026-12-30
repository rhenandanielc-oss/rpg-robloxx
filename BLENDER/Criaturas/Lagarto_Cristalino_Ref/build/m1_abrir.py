"""GLB do Meshy -> meshy/m1.blend: solda, frente -Y, cauda +Y, comprimento do corpo 21.83 (22 com os cristais), pes em z=0; componentes soltos.
blender -b --factory-startup -P build/m1_abrir.py -- meshy/m1/modelo.glb meshy/m1.blend"""
import bpy, sys, os, math, numpy as np
from mathutils import Matrix, Vector as V
A=sys.argv[sys.argv.index('--')+1:]; COMP=21.83
bpy.ops.wm.read_factory_settings(use_empty=True); sc=bpy.context.scene; bpy.ops.import_scene.gltf(filepath=os.path.abspath(A[0])); ob=[o for o in sc.objects if o.type=='MESH']
bpy.ops.object.select_all(action='DESELECT'); [o.select_set(True) for o in ob]; bpy.context.view_layer.objects.active=ob[0]
if len(ob)>1: bpy.ops.object.join()
o=bpy.context.view_layer.objects.active; mw=o.matrix_world.copy(); o.parent=None; o.data.transform(mw); o.matrix_world=Matrix(); o.name='Alta'
[bpy.data.objects.remove(x) for x in list(bpy.data.objects) if x is not o]; me=o.data
bpy.ops.object.mode_set(mode='EDIT'); bpy.ops.mesh.select_all(action='SELECT'); bpy.ops.mesh.remove_doubles(threshold=1e-6); bpy.ops.object.mode_set(mode='OBJECT')
def P(): a=np.empty(len(me.vertices)*3); me.vertices.foreach_get('co',a); return a.reshape(-1,3)
p=P(); d=np.ptp(p,axis=0); print('BRUTO',d.round(3),'verts',len(p),'tris',len(me.polygons))
if d[0]>d[1]: me.transform(Matrix.Rotation(math.radians(90),4,'Z')); p=P()
y0,y1=p[:,1].min(),p[:,1].max(); L=y1-y0; ar=lambda a,b:(lambda s:np.ptp(s[:,0])*np.ptp(s[:,2]))(p[(p[:,1]>=a)&(p[:,1]<=b)])
if ar(y0,y0+.08*L)<ar(y1-.08*L,y1): me.transform(Matrix.Rotation(math.pi,4,'Z')); p=P()
k=COMP/np.ptp(p[:,1]); me.transform(Matrix.Scale(k,4)@Matrix.Translation(V((-(p[:,0].min()+p[:,0].max())/2,-(p[:,1].min()+p[:,1].max())/2,-p[:,2].min())))); me.update(); p=P()
print('FINAL',np.ptp(p,axis=0).round(2),p.min(0).round(2),p.max(0).round(2),'imgs',[(i.name,tuple(i.size)) for i in bpy.data.images])
n=len(p); E=np.empty(len(me.edges)*2,int); me.edges.foreach_get('vertices',E); E=E.reshape(-1,2); r=np.arange(n)
while True:
    a=np.minimum(r[E[:,0]],r[E[:,1]]); r2=r.copy(); np.minimum.at(r2,E[:,0],a); np.minimum.at(r2,E[:,1],a); r2=r2[r2]
    if (r2==r).all(): break
    r=r2
u,c=np.unique(r,return_counts=True); i=np.argsort(-c); print('PECAS',len(u),[(int(c[j]),p[r==u[j]].min(0).round(1).tolist(),p[r==u[j]].max(0).round(1).tolist()) for j in i[:10]])
bpy.ops.wm.save_as_mainfile(filepath=os.path.abspath(A[1]),compress=True); print('PRONTO')
