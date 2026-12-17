import bpy, sys
bpy.ops.wm.read_factory_settings(use_empty=True)
bpy.ops.import_scene.gltf(filepath=sys.argv[sys.argv.index('--')+1])
o=bpy.data.objects['Crocodilo_Corpo']; vs=[o.matrix_world@v.co for v in o.data.vertices]
for y0 in range(-16,17,1):
    s=[v for v in vs if y0<=v.y<y0+1]
    if s: print('Y',y0,'larg %.2f'%(max(v.x for v in s)-min(v.x for v in s)),'z %.2f-%.2f'%(min(v.z for v in s),max(v.z for v in s)))
