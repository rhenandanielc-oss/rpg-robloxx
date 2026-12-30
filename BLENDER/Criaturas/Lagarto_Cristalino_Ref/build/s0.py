import bpy,sys,os,numpy as np; sys.path.insert(0,os.path.abspath('build')); from cena import *; from mathutils import Vector as V, Matrix as M; from mathutils.bvhtree import BVHTree
D=np.load('assado/corpo.npz'); bv=BVHTree.FromPolygons(D['CO'].tolist(),D['T'].tolist())
for y in (-2,-1.5,-1,-.5,0,.5,1): print('dorso y%.1f'%y,[round(h[0].z,2) if (h:=bv.ray_cast(V((x,y,12)),V((0,0,-1))))[0] else None for x in np.arange(0,3.4,.3)])
for y in(-1,0): print('barriga',y,[round(h[0].z,2) if (h:=bv.ray_cast(V((x,y,-5)),V((0,0,1))))[0] else None for x in np.arange(0,3.4,.5)])
bpy.ops.wm.read_factory_settings(use_empty=True); bpy.ops.import_scene.gltf(filepath=os.path.abspath('sela/m/modelo.glb')); s=[o for o in bpy.context.selected_objects if o.type=='MESH'][0]; s.data.transform(s.matrix_world); s.matrix_world=M.Identity(4); s.parent=None; c=np.array([v.co[:] for v in s.data.vertices]); print('SELA',c.min(0).round(3),c.max(0).round(3),len(s.data.polygons))
sc=bpy.context.scene; luz(sc,'BLENDER_WORKBENCH',tex=True); VIS['a']=(0,0,(0,0,0),2.4); VIS['b']=(90,0,(0,0,0),2.4); VIS['c']=(0,89.9,(0,0,0),2.4); VIS['d']=(40,30,(0,0,0),2.4)
for v in 'abcd': vista(sc,v,'review/q/s_%s.png'%v,(700,520))
