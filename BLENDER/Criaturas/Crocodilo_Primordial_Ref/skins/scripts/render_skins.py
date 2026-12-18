# Previa das skins no corpo do Crocodilo (GLB do jogo), 3/4 de cima, uma imagem por skin.
import bpy, os, sys, math
from mathutils import Vector
AQUI = os.path.dirname(os.path.abspath(__file__)); RAIZ = os.path.dirname(os.path.dirname(AQUI))
out = sys.argv[sys.argv.index('--') + 1]
bpy.ops.wm.read_factory_settings(use_empty=True)
bpy.ops.import_scene.gltf(filepath=os.path.join(RAIZ, 'export', 'CR_Crocodilo_Primordial.glb'))
corpo = bpy.data.objects['Crocodilo_Corpo']
for o in list(bpy.data.objects):
    if o.type == 'MESH' and o != corpo and 'Olho' not in o.name: o.hide_render = True
nos = [n for m in corpo.data.materials for n in m.node_tree.nodes if n.type == 'TEX_IMAGE' and n.image and 'cor' in n.image.name.lower()]
print('nos de cor', len(nos), [n.image.name for n in nos])
sc = bpy.context.scene; sc.render.engine = 'BLENDER_EEVEE'; sc.render.resolution_x = 900; sc.render.resolution_y = 560
w = bpy.data.worlds.new('w'); sc.world = w; w.use_nodes = True; w.node_tree.nodes['Background'].inputs[0].default_value = (0.32, 0.34, 0.36, 1)
for ang, e in ((0.8, 3.5), (-2.2, 1.3)):
    s = bpy.data.objects.new('s', bpy.data.lights.new('s', 'SUN')); sc.collection.objects.link(s); s.rotation_euler = (0.9, 0, ang); s.data.energy = e
dg = bpy.context.evaluated_depsgraph_get(); ev = corpo.evaluated_get(dg)
pts = [ev.matrix_world @ v.co for v in ev.data.vertices]
mn = Vector([min(p[i] for p in pts) for i in range(3)]); mx = Vector([max(p[i] for p in pts) for i in range(3)]); c = (mn + mx) / 2; r = (mx - mn).length / 2
cam = bpy.data.objects.new('c', bpy.data.cameras.new('c')); sc.collection.objects.link(cam); sc.camera = cam; cam.data.lens = 50
cam.location = c + Vector((r * 1.5, -r * 1.6, r * 1.1)); cam.rotation_euler = (c - cam.location).to_track_quat('-Z', 'Y').to_euler()
try: sc.view_settings.view_transform = 'Standard'
except: pass
for nome in ('base', 'albino', 'pantano_escuro', 'bronze_rio'):
    f = os.path.join(RAIZ, 'tex', 'CR_Croc_cor_1024.png') if nome == 'base' else os.path.join(RAIZ, 'skins', 'tex', 'CR_Croc_cor_%s.png' % nome)
    img = bpy.data.images.load(f)
    for n in nos: n.image = img
    sc.render.filepath = os.path.join(out, 'skin_%s.png' % nome); bpy.ops.render.render(write_still=True)
