import bpy, bmesh, sys, math
from mathutils import Vector
bpy.ops.wm.read_factory_settings(use_empty=True)
a = sys.argv[sys.argv.index('--')+1:]
glb, objnome, ycorte, out = a[0], a[1], float(a[2]), a[3]
bpy.ops.import_scene.gltf(filepath=glb)
o = bpy.data.objects[objnome]
bpy.context.view_layer.objects.active = o
for m in list(o.modifiers): o.modifiers.remove(m)
o.parent = None
me = o.data; bm = bmesh.new(); bm.from_mesh(me); bm.transform(o.matrix_world)
rm = [v for v in bm.verts if v.co.y > ycorte]
bmesh.ops.delete(bm, geom=rm, context='VERTS')
zs = [v.co.z for v in bm.verts]; ys = [v.co.y for v in bm.verts]; xs = [v.co.x for v in bm.verts]
print('BB x', min(xs), max(xs), 'y', min(ys), max(ys), 'z', min(zs), max(zs), 'verts', len(bm.verts))
# histograma de z na frente (focinho) para achar a boca
for yy in [min(ys) + k * 0.3 for k in range(8)]:
    col = sorted(v.co.z for v in bm.verts if abs(v.co.y - yy) < 0.15 and abs(v.co.x) < 0.25)
    print('y %.2f' % yy, ['%.2f' % z for z in col[:: max(1, len(col)//10)]])
bm.to_mesh(me); o.matrix_world.identity()
bpy.ops.wm.save_as_mainfile(filepath=out)
