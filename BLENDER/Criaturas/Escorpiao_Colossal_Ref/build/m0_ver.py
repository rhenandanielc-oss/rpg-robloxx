"""Folha de vistas de um GLB. blender -b -P build/m0_ver.py -- arq.glb saida_prefixo tam"""
import bpy, sys, math, os
from mathutils import Vector as V
arq,sai,T_=sys.argv[sys.argv.index('--')+1:][:3]
bpy.ops.wm.read_factory_settings(use_empty=True); bpy.ops.import_scene.gltf(filepath=arq)
M=[o for o in bpy.data.objects if o.type=='MESH']; me=M[0].data; P=[M[0].matrix_world@v.co for v in me.vertices]
mn=V([min(p[i] for p in P) for i in range(3)]); mx=V([max(p[i] for p in P) for i in range(3)]); c=(mn+mx)/2; T=max(mx-mn)
print('INFO',len(M),'polys',len(me.polygons),'verts',len(P),'min',[round(x,3) for x in mn],'max',[round(x,3) for x in mx])
s=bpy.context.scene; s.render.engine='BLENDER_EEVEE'; w=bpy.data.worlds.new('w'); s.world=w; w.use_nodes=True; b=w.node_tree.nodes['Background']; b.inputs[0].default_value=(.8,.8,.8,1); b.inputs[1].default_value=.9
l=bpy.data.objects.new('S',bpy.data.lights.new('S','SUN')); l.data.energy=2.5; l.rotation_euler=(.7,.3,.5); s.collection.objects.link(l)
cam=bpy.data.objects.new('C',bpy.data.cameras.new('C')); s.collection.objects.link(cam); s.camera=cam; cam.data.type='ORTHO'; cam.data.ortho_scale=T*1.1; s.render.resolution_x=int(T_); s.render.resolution_y=int(int(T_)*.72); s.view_settings.view_transform='Standard'
for n,az,el in (('frente',0,4),('esq',90,4),('dir',-90,4),('costas',180,12),('cima',0,89),('baixo',0,-89),('alto',22,38),('tras',150,30)):   # az medido da frente (-Y) para o lado +X
    a=math.radians(az); e=math.radians(el); d=V((math.sin(a)*math.cos(e),-math.cos(a)*math.cos(e),math.sin(e))); cam.location=c+d*T*3; cam.rotation_euler=(-d).to_track_quat('-Z','Y').to_euler(); s.render.filepath=os.path.abspath('%s_%s.png'%(sai,n)); bpy.ops.render.render(write_still=True)
