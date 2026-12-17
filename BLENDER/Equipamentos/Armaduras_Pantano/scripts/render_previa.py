import bpy, sys, math
from mathutils import Vector
a=sys.argv[sys.argv.index('--')+1:]; out=a[0]
sc=bpy.context.scene; sc.render.engine='BLENDER_EEVEE'; sc.render.resolution_x=1200; sc.render.resolution_y=900
w=bpy.data.worlds.new('w'); sc.world=w; w.use_nodes=True
w.node_tree.nodes['Background'].inputs[0].default_value=(0.32,0.34,0.36,1)
for ang,e in ((0.8,3.0),(-2.2,1.2)):
    s=bpy.data.objects.new('s',bpy.data.lights.new('s','SUN')); sc.collection.objects.link(s); s.rotation_euler=(0.9,0,ang); s.data.energy=e
cam=bpy.data.objects.new('c',bpy.data.cameras.new('c')); sc.collection.objects.link(cam); sc.camera=cam
cam.data.type='ORTHO'
try: sc.view_settings.view_transform='AgX'
except: pass
for nome,pos,alvo,esc in (('frente',(0,-20,3.2),(0,0,3.2),9.6),('costas',(0,20,3.2),(0,0,3.2),9.6),('lado',(20,-6,3.6),(0,0,3.4),12.5),('cabecas',(0,-20,5.1),(0,0,5.1),6.2),('cab34',(-9,-14,6.2),(0,0,5.0),6.6)):
    cam.location=Vector(pos); cam.data.ortho_scale=esc
    cam.rotation_euler=(Vector(alvo)-cam.location).to_track_quat('-Z','Y').to_euler()
    sc.render.filepath=out+'/previa_'+nome+'.png'; bpy.ops.render.render(write_still=True)
