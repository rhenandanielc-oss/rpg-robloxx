# Close do conjunto do Basilisco vestido no manequim (backface culling, como o Roblox), 4 angulos, para achar colisoes.
import bpy, sys
from mathutils import Vector
out = sys.argv[sys.argv.index('--') + 1]; alvo_nome = sys.argv[sys.argv.index('--') + 2] if len(sys.argv) > sys.argv.index('--') + 2 else 'basilisco'
x0 = 2.4 if alvo_nome == 'basilisco' else -2.4
for o in bpy.data.objects:
    if o.type == 'MESH':
        o.hide_render = not (o.name.startswith(alvo_nome + '_') or (o.name.startswith('Manequim') and (o.location.x > 0) == (x0 > 0)))
for m in bpy.data.materials: m.use_backface_culling = True
sc = bpy.context.scene; sc.render.engine = 'BLENDER_EEVEE'; sc.render.resolution_x = 800; sc.render.resolution_y = 900
w = bpy.data.worlds.new('w'); sc.world = w; w.use_nodes = True; w.node_tree.nodes['Background'].inputs[0].default_value = (0.32, 0.34, 0.36, 1)
for ang, e in ((0.8, 3.0), (-2.2, 1.2), (3.14, 1.5)):
    s = bpy.data.objects.new('s', bpy.data.lights.new('s', 'SUN')); sc.collection.objects.link(s); s.rotation_euler = (0.9, 0, ang); s.data.energy = e
cam = bpy.data.objects.new('c', bpy.data.cameras.new('c')); sc.collection.objects.link(cam); sc.camera = cam; cam.data.type = 'ORTHO'
try: sc.view_settings.view_transform = 'AgX'
except: pass
alvo = Vector((x0, 0, 4.0))
for nome, d in (('frente', (0, -1, 0.12)), ('costas', (0, 1, 0.12)), ('lado', (-1, 0, 0.1)), ('34', (0.7, -0.7, 0.35))):
    cam.location = alvo + Vector(d).normalized() * 20; cam.data.ortho_scale = 4.6
    cam.rotation_euler = (alvo - cam.location).to_track_quat('-Z', 'Y').to_euler()
    sc.render.filepath = out + '_' + nome + '.png'; bpy.ops.render.render(write_still=True)
