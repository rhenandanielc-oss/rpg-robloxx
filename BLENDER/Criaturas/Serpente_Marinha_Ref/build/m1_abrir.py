"""GLB do Meshy -> meshy/m1.blend (malha soldada) + vistas. blender -b --factory-startup -P build/m1_abrir.py"""
import bpy, os, sys, numpy as np; sys.path.insert(0,os.path.abspath('build')); from cena import *
bpy.ops.wm.read_factory_settings(use_empty=True); bpy.ops.import_scene.gltf(filepath=os.path.abspath('meshy/m1/modelo.glb'))
o=[x for x in bpy.data.objects if x.type=='MESH'][0]; bpy.ops.object.select_all(action='DESELECT'); o.select_set(True); bpy.context.view_layer.objects.active=o; bpy.ops.object.parent_clear(type='CLEAR_KEEP_TRANSFORM'); bpy.ops.object.transform_apply(location=True,rotation=True,scale=True); o.name='Alta'
[bpy.data.objects.remove(x) for x in list(bpy.data.objects) if x is not o]
bpy.ops.object.mode_set(mode='EDIT'); bpy.ops.mesh.select_all(action='SELECT'); bpy.ops.mesh.remove_doubles(threshold=1e-6); bpy.ops.object.mode_set(mode='OBJECT')
me=o.data; n=len(me.vertices); co=np.empty(n*3); me.vertices.foreach_get('co',co); co=co.reshape(-1,3); print('verts',n,'faces',len(me.polygons),co.min(0),co.max(0)); 
bpy.ops.wm.save_as_mainfile(filepath=os.path.abspath('meshy/m1.blend'),compress=True)
sc=bpy.context.scene; luz(sc,'BLENDER_EEVEE'); sc.eevee.taa_render_samples=16; sc.render.resolution_x,sc.render.resolution_y=760,560; c=tuple((co.min(0)+co.max(0))/2); s=float(np.ptp(co,axis=0).max())*1.1
VIS.update(a=(38,16,c,s),b=(90,3,c,s),c=(0,5,c,s*.8),d=(180,10,c,s*.8),e=(0,89.9,c,s),f=(-40,-25,c,s))
for k in 'abcdef': vista(sc,k,'review/q/m1_%s.png'%k)
print('PRONTO')
