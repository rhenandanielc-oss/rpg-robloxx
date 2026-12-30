import bpy, sys, os, numpy as np; sys.path.insert(0,os.path.abspath('build')); from cena import *
bpy.ops.wm.read_factory_settings(use_empty=True); sc=bpy.context.scene; bpy.ops.import_scene.gltf(filepath=os.path.abspath('sela/m/modelo.glb')); o=[x for x in bpy.data.objects if x.type=='MESH'][0]; bpy.context.view_layer.objects.active=o; o.select_set(True); bpy.ops.object.parent_clear(type='CLEAR_KEEP_TRANSFORM'); bpy.ops.object.transform_apply(location=True,rotation=True,scale=True)
co=np.array([v.co[:] for v in o.data.vertices]); print('sela tris',len(o.data.polygons),'verts',len(co),co.min(0).round(3),co.max(0).round(3),[(i.name,i.size[:]) for i in bpy.data.images])
luz(sc,'BLENDER_EEVEE'); sc.eevee.taa_render_samples=8; sc.render.resolution_x,sc.render.resolution_y=800,600; W=float(np.ptp(co,0).max())*1.25; m=tuple((co.min(0)+co.max(0))/2)
VIS.update(s1=(35,30,m,W),s2=(90,5,m,W),s3=(0,10,m,W),s4=(180,25,m,W),s5=(0,89,m,W),s6=(0,-89,m,W)); [vista(sc,v,'review/q/%s.png'%v) for v in('s1','s2','s3','s4','s5','s6')]
bpy.ops.wm.save_as_mainfile(filepath=os.path.abspath('sela/m.blend'),compress=True)
