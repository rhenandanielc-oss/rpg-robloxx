import bpy,sys,math,os
from mathutils import Vector as V
s=bpy.context.scene; s.render.engine='BLENDER_EEVEE'; w=bpy.data.worlds.new('w'); s.world=w; w.use_nodes=True; w.node_tree.nodes['Background'].inputs[0].default_value=(.6,.65,.62,1)
for o in list(bpy.data.objects):
    if o.type=='LIGHT': bpy.data.objects.remove(o)
l=bpy.data.objects.new('S',bpy.data.lights.new('S','SUN')); l.data.energy=4; l.rotation_euler=(.6,.35,.5); s.collection.objects.link(l)
cam=bpy.data.objects.new('C',bpy.data.cameras.new('C')); s.collection.objects.link(cam); s.camera=cam; cam.data.type='ORTHO'; cam.data.ortho_scale=12; s.render.resolution_x=640; s.render.resolution_y=480; s.view_settings.view_transform='Standard'
for o in bpy.data.objects:
    if o.type=='MESH': o.hide_render=not o.name.startswith('Basilisco_') or o.name=='Basilisco_MusgoDorso'
sai=os.path.abspath(sys.argv[-1])
for n,d in {'lado':(1,0,.12),'tresq':(.9,-1,.75),'topo':(0.02,-.05,1),'frente':(.12,-1,.45),'tras':(.6,1,.6),'baixo':(.7,-.3,-.7)}.items():
    d=V(d).normalized(); cam.location=V((0,-3.2,4.8))+d*30; cam.rotation_euler=(-d).to_track_quat('-Z','Y').to_euler(); s.render.filepath='%s/w_%s.png'%(sai,n); bpy.ops.render.render(write_still=True)
