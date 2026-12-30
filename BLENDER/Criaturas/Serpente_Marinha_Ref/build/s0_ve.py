import bpy, os, sys, numpy as np; sys.path.insert(0,os.path.abspath('build')); from cena import *; from mathutils import Matrix as M
[bpy.data.objects.remove(o) for o in list(bpy.data.objects)]; bpy.ops.import_scene.gltf(filepath=os.path.abspath('sela/m/modelo.glb')); s=[o for o in bpy.context.selected_objects if o.type=='MESH'][0]; s.data.transform(s.matrix_world); s.parent=None; s.matrix_world=M.Identity(4)
c=np.empty(len(s.data.vertices)*3); s.data.vertices.foreach_get('co',c); c=c.reshape(-1,3); print('verts',len(c),'tris',len(s.data.polygons),c.min(0).round(3),c.max(0).round(3))
for y in np.linspace(c[:,1].min(),c[:,1].max(),9)[:-1]:
    m=abs(c[:,1]-y-.05)<.05; print('y',round(y,2),'x',c[m,0].min().round(2),c[m,0].max().round(2),'z',c[m,2].min().round(2),c[m,2].max().round(2))
sc=bpy.context.scene; luz(sc,'BLENDER_EEVEE'); sc.render.resolution_x,sc.render.resolution_y=600,450; r=2.6
VIS.update(s1=(40,25,(0,0,0),r),s2=(90,0,(0,0,0),r),s3=(0,0,(0,0,0),r),s4=(0,89,(0,0,0),r),s5=(180,10,(0,0,0),r),s6=(40,-40,(0,0,0),r))
for k in ('s1','s2','s3','s4','s5','s6'): vista(sc,k,'review/q/s_%s.png'%k)
print('PRONTO')
