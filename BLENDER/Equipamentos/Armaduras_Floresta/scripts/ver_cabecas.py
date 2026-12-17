import bpy, sys, math
from mathutils import Vector
bpy.ops.wm.read_factory_settings(use_empty=True)
bpy.ops.import_scene.gltf(filepath=sys.argv[-2])
bpy.ops.import_scene.gltf(filepath=sys.argv[-1])
out = sys.argv[sys.argv.index('--')+1]
for o in bpy.data.objects:
    if o.type == 'MESH': print(o.name, [ (m.name, [n.type for n in m.node_tree.nodes] if m.use_nodes else None) for m in o.data.materials])
sc = bpy.context.scene; sc.render.engine = 'BLENDER_EEVEE'; sc.render.resolution_x = 900; sc.render.resolution_y = 500
w = bpy.data.worlds.new('w'); w.color = (0.6, 0.6, 0.6); sc.world = w
lobo = bpy.data.objects['Lobo_Ancestral_LOW']; urso = bpy.data.objects['Urso_Cabeca']
for o in bpy.data.objects:
    if o.type == 'MESH' and o not in (lobo, urso): o.hide_render = True
urso.location.x += 6
sun = bpy.data.objects.new('s', bpy.data.lights.new('s', 'SUN')); sun.data.energy = 4; sun.rotation_euler = (0.8, 0.2, 0.5); sc.collection.objects.link(sun)
cam = bpy.data.objects.new('c', bpy.data.cameras.new('c')); sc.collection.objects.link(cam); sc.camera = cam
cam.data.type = 'ORTHO'; cam.data.ortho_scale = 14
for nome, loc, rot in [('lado', (25, -4, 5), (math.pi/2, 0, math.pi/2)), ('frente', (3, -30, 6), (math.pi/2, 0, 0))]:
    cam.location = loc; cam.rotation_euler = rot
    sc.render.filepath = out + nome + '.png'; bpy.ops.render.render(write_still=True)
