import bpy,math,mathutils,sys
bpy.ops.wm.read_factory_settings(use_empty=True)
bpy.ops.import_scene.gltf(filepath=sys.argv[-1])
sc=bpy.context.scene
for o in bpy.data.objects:
    if o.animation_data: o.animation_data_clear()
ms=[o for o in bpy.data.objects if o.type=='MESH' and not o.name.startswith('Icosphere')]
bpy.context.view_layer.update()
pts=[o.matrix_world@mathutils.Vector(c) for o in ms for c in o.bound_box]
mn=mathutils.Vector([min(p[i] for p in pts) for i in range(3)]); mx=mathutils.Vector([max(p[i] for p in pts) for i in range(3)])
c=(mn+mx)/2; s=max(mx-mn); print('DIM',mx-mn)
w=bpy.data.worlds.new('w'); sc.world=w; w.color=(.35,.38,.4)
cam=bpy.data.objects.new('c',bpy.data.cameras.new('c')); sc.collection.objects.link(cam); sc.camera=cam
l=bpy.data.objects.new('s',bpy.data.lights.new('s','SUN')); l.data.energy=3; l.rotation_euler=(.8,.2,.5); sc.collection.objects.link(l)
sc.render.engine='BLENDER_WORKBENCH'; sc.display.shading.light='STUDIO'; sc.display.shading.color_type='TEXTURE'; sc.display.shading.show_cavity=True; sc.view_settings.view_transform='Standard'
sc.render.resolution_x=900; sc.render.resolution_y=450
for i,d in enumerate([(1,0,.15),(0,1,.15),(.7,-.7,.35),(-.7,.7,.35)]):
    d=mathutils.Vector(d).normalized(); cam.location=c+d*s*1.6; cam.rotation_euler=(-d).to_track_quat('-Z','Y').to_euler(); cam.data.lens=45; cam.data.clip_end=1000
    sc.render.filepath=bpy.path.abspath('//') or ''; sc.render.filepath=f"{sys.argv[-2]}/v5_{i}.png"; bpy.ops.render.render(write_still=True)
