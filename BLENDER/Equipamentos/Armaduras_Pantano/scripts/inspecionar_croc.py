import bpy, sys
bpy.ops.wm.read_factory_settings(use_empty=True)
bpy.ops.import_scene.gltf(filepath=sys.argv[sys.argv.index('--')+1])
for o in bpy.data.objects:
    if o.type=='MESH':
        vs=[o.matrix_world@v.co for v in o.data.vertices]
        mn=[min(v[i] for v in vs) for i in range(3)]; mx=[max(v[i] for v in vs) for i in range(3)]
        print('OBJ',o.name,len(o.data.polygons),[round(x,2) for x in mn],[round(x,2) for x in mx],[m.name for m in o.data.materials])
