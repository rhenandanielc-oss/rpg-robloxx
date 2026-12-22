# 22/12: Capacete Aquatico (r3) no lugar do Capuz nas armaduras do Pantano (r10), para comparar. Uso:
# blender -b armaduras_pantano_r10.blend --python render_capacete_com_armaduras.py -- <capacete.blend> <pasta_saida>
import bpy, sys
from mathutils import Vector
a = sys.argv[sys.argv.index('--') + 1:]; cap_blend, out = a[0], a[1]
sc = bpy.context.scene
def centro_x(col):
    xs = [ (o.matrix_world @ Vector(c)).x for o in bpy.data.collections[col].objects for c in o.bound_box ]
    return (min(xs) + max(xs)) / 2
xs = {arm: centro_x(arm + '_capuz') for arm in ('crocodilo', 'basilisco')}
print('capuz x', xs)
with bpy.data.libraries.load(cap_blend) as (src, dst): dst.objects = [n for n in src.objects if n.startswith('aquatico_capacete')]
base = [o for o in dst.objects if o]
caps = {}
for arm, x in xs.items():
    col = bpy.data.collections.new('cap_' + arm); sc.collection.children.link(col); caps[arm] = col
    for o in base:
        c = o.copy(); c.data = o.data; c.location.x += x; col.objects.link(c)
        if arm == 'basilisco' and (o.name.endswith('_aro') or '_acento' in o.name):   # decisao do usuario 22/12: aro e rebites na cor da armadura
            c.data = o.data.copy()
            for i in range(len(c.data.materials)): c.data.materials[i] = bpy.data.materials['basilisco_Crista']   # o mesmo roxo das cristas
for m in bpy.data.materials:
    if not m.name.startswith('aquatico_Vidro'): m.use_backface_culling = True
sc.render.engine = 'BLENDER_EEVEE'; sc.render.resolution_x = 1200; sc.render.resolution_y = 900
w = bpy.data.worlds.new('w'); sc.world = w; w.use_nodes = True; w.node_tree.nodes['Background'].inputs[0].default_value = (0.32, 0.34, 0.36, 1)
for ang, e in ((0.8, 3.0), (-2.2, 1.2)):
    s = bpy.data.objects.new('s', bpy.data.lights.new('s', 'SUN')); sc.collection.objects.link(s); s.rotation_euler = (0.9, 0, ang); s.data.energy = e
cam = bpy.data.objects.new('c', bpy.data.cameras.new('c')); sc.collection.objects.link(cam); sc.camera = cam; cam.data.type = 'ORTHO'
try: sc.view_settings.view_transform = 'AgX'
except: pass
def mostrar(capacete):
    for arm in xs:
        for o in bpy.data.collections[arm + '_capuz'].objects: o.hide_render = capacete
        for o in caps[arm].objects: o.hide_render = not capacete
for modo in (False, True):
    mostrar(modo)
    for nome, pos, alvo, esc in (('frente', (0, -20, 3.2), (0, 0, 3.2), 9.6), ('cab34', (-9, -14, 6.2), (0, 0, 5.0), 6.6), ('lado', (20, -6, 3.6), (0, 0, 3.4), 12.5)):
        cam.location = Vector(pos); cam.data.ortho_scale = esc
        cam.rotation_euler = (Vector(alvo) - cam.location).to_track_quat('-Z', 'Y').to_euler()
        sc.render.filepath = out + '/comb_' + ('capacete' if modo else 'capuz') + '_' + nome + '.png'; bpy.ops.render.render(write_still=True)
