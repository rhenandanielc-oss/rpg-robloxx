import bpy, sys, math
from mathutils import Vector
a=sys.argv[sys.argv.index('--')+1:]
bpy.ops.wm.read_factory_settings(use_empty=True)
bpy.ops.import_scene.gltf(filepath=a[0])
sc=bpy.context.scene; sc.render.engine='BLENDER_EEVEE'; sc.render.resolution_x=900; sc.render.resolution_y=600
w=bpy.data.worlds.new('w'); sc.world=w; w.color=(0.5,0.5,0.55)
sun=bpy.data.objects.new('s',bpy.data.lights.new('s','SUN')); sc.collection.objects.link(sun); sun.rotation_euler=(0.7,0.2,0.5); sun.data.energy=3
cam=bpy.data.objects.new('c',bpy.data.cameras.new('c')); sc.collection.objects.link(cam); sc.camera=cam
cam.data.type='ORTHO'; cam.data.ortho_scale=7.5
alvo=Vector((0,-13.3,3.6))
for nome,pos in (('lado',(12,-13.3,3.6)),('cima',(0,-13.3,15)),('frente',(0,-30,4.2))):
    cam.location=alvo+ (Vector(pos)-alvo)
    d=alvo-cam.location; cam.rotation_euler=d.to_track_quat('-Z','Y').to_euler()
    sc.render.filepath=a[1]+'/croc_cab_'+nome+'.png'; bpy.ops.render.render(write_still=True)
