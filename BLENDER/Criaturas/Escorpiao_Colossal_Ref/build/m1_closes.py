import bpy, sys, math, os
from mathutils import Vector as V
bpy.ops.wm.open_mainfile(filepath='meshy/m1.blend'); s=bpy.context.scene; s.render.engine='BLENDER_EEVEE'; w=bpy.data.worlds.new('w'); s.world=w; w.use_nodes=True; b=w.node_tree.nodes['Background']; b.inputs[0].default_value=(.8,.8,.8,1); b.inputs[1].default_value=.8
l=bpy.data.objects.new('S',bpy.data.lights.new('S','SUN')); l.data.energy=3; l.rotation_euler=(.9,.2,.6); s.collection.objects.link(l)
cam=bpy.data.objects.new('C',bpy.data.cameras.new('C')); s.collection.objects.link(cam); s.camera=cam; cam.data.type='ORTHO'; s.render.resolution_x=900; s.render.resolution_y=700; s.view_settings.view_transform='Standard'
for n,al,az,el,es in (('cabeca',(0,-.33,-.27),20,12,.5),('garraE',(.40,-.72,-.22),20,55,.55),('garraEl',(.40,-.72,-.22),90,8,.6),('pernas',(.42,.0,-.25),60,30,.7),('cauda',(0,.6,.1),110,15,.75),('dorso',(0,.05,-.2),30,45,.75),('perna3',(.45,.03,-.27),20,10,.42),('barriga',(0,0,-.35),0,-80,.9)):
    a=math.radians(az); e=math.radians(el); d=V((math.sin(a)*math.cos(e),-math.cos(a)*math.cos(e),math.sin(e))); c=V(al); cam.location=c+d*4; cam.rotation_euler=(-d).to_track_quat('-Z','Y').to_euler(); cam.data.ortho_scale=es; s.render.filepath=os.path.abspath('review/q/c_%s.png'%n); bpy.ops.render.render(write_still=True)
