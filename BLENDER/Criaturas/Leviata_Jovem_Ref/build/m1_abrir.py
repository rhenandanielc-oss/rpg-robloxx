"""abre o GLB do Meshy, mede e grava meshy/m1.blend com vistas. bash b.sh --factory-startup -P build/m1_abrir.py"""
import bpy, sys, os, numpy as np; sys.path.insert(0,os.path.abspath('build')); from cena import *
bpy.ops.wm.read_factory_settings(use_empty=True); sc=bpy.context.scene; bpy.ops.import_scene.gltf(filepath=os.path.abspath('meshy/m1/modelo.glb'))
o=[x for x in bpy.data.objects if x.type=='MESH'][0]; bpy.context.view_layer.objects.active=o; o.select_set(True); bpy.ops.object.parent_clear(type='CLEAR_KEEP_TRANSFORM'); bpy.ops.object.transform_apply(location=True,rotation=True,scale=True)
me=o.data; n=len(me.vertices); co=np.empty(n*3); me.vertices.foreach_get('co',co); co=co.reshape(-1,3); mn,mx=co.min(0),co.max(0)
print('verts',n,'faces',len(me.polygons),'min',mn.round(3),'max',mx.round(3),'imgs',[(i.name,i.size[:]) for i in bpy.data.images])
# eixo comprido -> Y, frente -Y
d=mx-mn; k=int(d.argmax()); print('eixo comprido',k,d.round(3)); e=60/d[k]; c=(mn+mx)/2; co=(co-c)*e
if k==0: co=np.stack([co[:,1],-co[:,0],co[:,2]],1)
me.vertices.foreach_set('co',co.ravel()); me.update(); o.name='Alta'; print('agora',co.min(0).round(2),co.max(0).round(2))
for i in bpy.data.images: i.pack() if not i.packed_file else None
bpy.ops.wm.save_as_mainfile(filepath=os.path.abspath('meshy/m1.blend'),compress=True)
luz(sc); 
for v in ('tq','lado','frente','cima','tras','cabeca'): vista(sc,v,'review/q/m1_%s.png'%v)
luz(sc,'BLENDER_EEVEE'); sc.eevee.taa_render_samples=8
for v in ('tq','lado','cabeca','baixo'): vista(sc,v,'review/q/m1c_%s.png'%v)
print('PRONTO')
