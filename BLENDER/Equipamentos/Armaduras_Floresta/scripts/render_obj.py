import bpy, sys, math
from mathutils import Vector
a = sys.argv[sys.argv.index('--')+1:]
out = a[0]; vistas = a[1].split(',') if len(a) > 1 else ['lado', 'frente']
sc = bpy.context.scene; sc.render.engine = 'BLENDER_EEVEE'; sc.render.resolution_x = int(a[2]) if len(a) > 2 else 800; sc.render.resolution_y = int(a[3]) if len(a) > 3 else 800
w = bpy.data.worlds.new('w'); w.use_nodes = False; w.color = (0.35, 0.37, 0.4); sc.world = w
sc.view_settings.view_transform = 'Standard'
ms = [o for o in bpy.data.objects if o.type == 'MESH' and not o.hide_render]
pts = [o.matrix_world @ Vector(c) for o in ms for c in o.bound_box]
mn = Vector((min(p.x for p in pts), min(p.y for p in pts), min(p.z for p in pts))); mx = Vector((max(p.x for p in pts), max(p.y for p in pts), max(p.z for p in pts)))
c = (mn + mx) / 2; tam = max(mx - mn) * 1.15
for nm, rot, e in [('k', (0.9, 0, 0.6), 3.5), ('f', (2.2, 0, -2.4), 1.5)]:
    L = bpy.data.objects.new(nm, bpy.data.lights.new(nm, 'SUN')); L.data.energy = e; L.rotation_euler = rot; sc.collection.objects.link(L)
cam = bpy.data.objects.new('cam', bpy.data.cameras.new('cam')); sc.collection.objects.link(cam); sc.camera = cam
cam.data.type = 'ORTHO'; cam.data.ortho_scale = tam; cam.data.clip_end = 500
dirs = {'lado': Vector((1, 0, 0)), 'ladoE': Vector((-1, 0, 0)), 'frente': Vector((0, -1, 0)), 'costas': Vector((0, 1, 0)), 'tres': Vector((0.7, -1, 0.35)), 'cima': Vector((0, -0.2, 1)), 'baixo': Vector((0, -0.3, -1))}
for v in vistas:
    d = dirs[v].normalized(); cam.location = c + d * 60
    cam.rotation_euler = (-d).to_track_quat('-Z', 'Y').to_euler()
    sc.render.filepath = out + v + '.png'; bpy.ops.render.render(write_still=True)
