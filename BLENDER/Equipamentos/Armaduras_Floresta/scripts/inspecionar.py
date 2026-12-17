import bpy, sys
from mathutils import Vector
bpy.ops.wm.read_factory_settings(use_empty=True)
for p in sys.argv[sys.argv.index('--')+1:]:

    n0 = set(bpy.data.objects)
    bpy.ops.import_scene.gltf(filepath=p)
    print('==', p)
    for o in set(bpy.data.objects) - n0:
        if o.type == 'MESH':
            bb = [o.matrix_world @ Vector(c) for c in o.bound_box]
            mn = Vector((min(v.x for v in bb), min(v.y for v in bb), min(v.z for v in bb))); mx = Vector((max(v.x for v in bb), max(v.y for v in bb), max(v.z for v in bb)))
            print(o.name, len(o.data.polygons), 'min', tuple(round(x,2) for x in mn), 'max', tuple(round(x,2) for x in mx), [m.name for m in o.data.materials])
        else: print(o.name, o.type)
    for im in bpy.data.images: print('img', im.name, im.size[:])
