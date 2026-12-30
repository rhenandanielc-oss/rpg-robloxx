"""Folha de 4 vistas de um GLB + contagem. blender -b -P build/ver_modelo.py -- arq.glb saida.png"""
import bpy, sys, math
from mathutils import Vector as V
arq,sai=sys.argv[sys.argv.index('--')+1:][:2]
bpy.ops.wm.read_factory_settings(use_empty=True); bpy.ops.import_scene.gltf(filepath=arq)
M=[o for o in bpy.data.objects if o.type=='MESH']; tri=sum(len(o.data.loop_triangles) or (o.data.calc_loop_triangles() or len(o.data.loop_triangles)) for o in M)
P=[o.matrix_world@v.co for o in M for v in o.data.vertices]; mn=V([min(p[i] for p in P) for i in range(3)]); mx=V([max(p[i] for p in P) for i in range(3)]); c=(mn+mx)/2; T=max(mx-mn)
print('INFO',arq.split('/')[-1],'tris',tri,'verts',len(P),'dim',[round(x,3) for x in mx-mn],'objs',len(M))
s=bpy.context.scene; s.render.engine='BLENDER_EEVEE' if 'BLENDER_EEVEE' in [e.identifier for e in bpy.types.RenderSettings.bl_rna.properties['engine'].enum_items] else 'BLENDER_WORKBENCH'
w=bpy.data.worlds.new('w'); s.world=w; w.use_nodes=True; w.node_tree.nodes['Background'].inputs[0].default_value=(.75,.78,.8,1); w.node_tree.nodes['Background'].inputs[1].default_value=.8
l=bpy.data.objects.new('S',bpy.data.lights.new('S','SUN')); l.data.energy=3; l.rotation_euler=(.7,.3,.5); s.collection.objects.link(l)
cam=bpy.data.objects.new('C',bpy.data.cameras.new('C')); s.collection.objects.link(cam); s.camera=cam; cam.data.type='ORTHO'; cam.data.ortho_scale=T*1.12
s.render.resolution_x=s.render.resolution_y=420; s.view_settings.view_transform='Standard'
import os
for i,(az,el) in enumerate(((-90,4),(0,4),(-45,20),(-90,88))):   # lado (de -X), frente (-Y), 3/4, cima
    a=math.radians(az-90); e=math.radians(el); d=V((math.cos(a)*math.cos(e),math.sin(a)*math.cos(e),math.sin(e))); cam.location=c+d*T*3; cam.rotation_euler=(-d).to_track_quat('-Z','Y').to_euler(); s.render.filepath=os.path.abspath('%s_%d.png'%(sai[:-4],i)); bpy.ops.render.render(write_still=True)
