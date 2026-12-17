# Close do capuz do Crocodilo (so ele + manequim do crocodilo) de frente, lado, costas e cima, com backface culling
# (como o Roblox desenha). Uso: blender -b <blend> -P render_cabeca_croc.py -- <saida_prefixo>
import bpy, sys
from mathutils import Vector
out = sys.argv[sys.argv.index('--') + 1]
for o in bpy.data.objects:
    if o.type == 'MESH':
        o.hide_render = not (o.name.startswith('crocodilo_capuz') or (o.name.startswith('Manequim') and o.location.x < 0) or o.name.startswith('Manequim_crocodilo'))
x0 = -2.4
for m in bpy.data.materials: m.use_backface_culling = True
sc = bpy.context.scene; sc.render.engine = 'BLENDER_EEVEE'; sc.render.resolution_x = 700; sc.render.resolution_y = 700
w = bpy.data.worlds.new('w'); sc.world = w; w.use_nodes = True; w.node_tree.nodes['Background'].inputs[0].default_value = (0.32, 0.34, 0.36, 1)
for ang, e in ((0.8, 3.0), (-2.2, 1.2), (3.14, 1.5)):
    s = bpy.data.objects.new('s', bpy.data.lights.new('s', 'SUN')); sc.collection.objects.link(s); s.rotation_euler = (0.9, 0, ang); s.data.energy = e
cam = bpy.data.objects.new('c', bpy.data.cameras.new('c')); sc.collection.objects.link(cam); sc.camera = cam; cam.data.type = 'ORTHO'
try: sc.view_settings.view_transform = 'AgX'
except: pass
alvo = Vector((x0, -0.3, 5.1))
for nome, d in (('frente', (0, -1, 0)), ('lado', (-1, 0, 0)), ('costas', (0, 1, 0.15)), ('cima', (0.001, -0.05, 1)), ('34', (-0.7, -0.7, 0.35))):
    cam.location = alvo + Vector(d).normalized() * 20; cam.data.ortho_scale = 3.8
    cam.rotation_euler = (alvo - cam.location).to_track_quat('-Z', 'Y').to_euler()
    sc.render.filepath = out + '_' + nome + '.png'; bpy.ops.render.render(write_still=True)
