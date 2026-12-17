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
# 17/12 espinhos soltos: closes de cada grupo de espinhos (capuz, ombreira, pingente, costas, bota)
vistas = (('capuz', (0, 0, 5.5), (-1, -0.25, 0.35), 2.0), ('capuz_frente', (0, -0.4, 5.3), (0.35, -1, 0.25), 1.9),
          ('ombreira', (1.6, 0, 4.4), (0.6, -1, 0.5), 1.8), ('pingente', (0, -1.1, 3.95), (0.25, -1, 0.1), 1.0),
          ('costas', (0, 0.6, 3.4), (0.5, 1, 0.15), 2.2), ('bota', (0.9, -0.2, 0.7), (1, -0.6, 0.2), 1.7))
for nome, a, d, esc in vistas:
    alvo = Vector((x0 + a[0], a[1], a[2]))
    cam.location = alvo + Vector(d).normalized() * 20; cam.data.ortho_scale = esc
    cam.rotation_euler = (alvo - cam.location).to_track_quat('-Z', 'Y').to_euler()
    sc.render.resolution_x = 700; sc.render.resolution_y = 700
    sc.render.filepath = out + '_' + nome + '.png'; bpy.ops.render.render(write_still=True)
