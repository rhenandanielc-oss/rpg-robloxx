import bpy, sys, math, mathutils
a=sys.argv[sys.argv.index('--')+1:]; bpy.ops.wm.read_factory_settings(use_empty=True); bpy.ops.import_scene.gltf(filepath=a[0])
ms=[o for o in bpy.data.objects if o.type=='MESH']; lo=mathutils.Vector((1e9,)*3); hi=-lo
for o in ms:
    print('MALHA',o.name,len(o.data.vertices),sum(len(p.vertices)-2 for p in o.data.polygons),[m.name for m in o.data.materials],[round(x,3) for x in o.matrix_world.to_euler()])
    for v in o.data.vertices: w=o.matrix_world@v.co; lo=mathutils.Vector(map(min,lo,w)); hi=mathutils.Vector(map(max,hi,w))
print('CAIXA',[round(x,3) for x in lo],[round(x,3) for x in hi]); c=(lo+hi)/2; r=(hi-lo).length
s=bpy.context.scene; s.render.engine='BLENDER_WORKBENCH'; s.display.shading.light='STUDIO'; s.display.shading.color_type='TEXTURE'; s.render.resolution_x=s.render.resolution_y=420; cam=bpy.data.objects.new('c',bpy.data.cameras.new('c')); s.collection.objects.link(cam); s.camera=cam; cam.data.type='ORTHO'; cam.data.ortho_scale=r*.82
for n,d in {'frente':(0,-1,.0),'lado':(1,0,.0),'tresq':(.8,-1,.6),'topo':(0,-.01,1),'baixo':(0,-.4,-1),'tras':(0,1,.1)}.items():
    d=mathutils.Vector(d).normalized(); cam.location=c+d*r*2; cam.rotation_euler=(-d).to_track_quat('-Z','Y').to_euler(); s.render.filepath=a[1]+'/v_'+n+'.png'; bpy.ops.render.render(write_still=True)
