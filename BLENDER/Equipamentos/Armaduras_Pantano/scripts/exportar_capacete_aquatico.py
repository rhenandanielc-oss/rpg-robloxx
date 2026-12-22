# Exporta o capacete aquatico: um GLB, cada camada um objeto (vira um MeshPart). Uso: blender -b capacete_aquatico_rN.blend -P este.py -- <pasta>
import bpy, sys, os, json
out = sys.argv[sys.argv.index('--') + 1]; os.makedirs(out, exist_ok=True)
for o in list(bpy.data.objects):
    if o.name.startswith('Manequim'): bpy.data.objects.remove(o, do_unlink=True)
bpy.ops.object.select_all(action='DESELECT')
objs = [o for o in bpy.data.objects if o.type == 'MESH' and o.name.startswith('aquatico_')]
resumo = {}
for o in objs:
    o.select_set(True); resumo[o.name] = {'tris': sum(len(p.vertices) - 2 for p in o.data.polygons), 'material': o.data.materials[0].name}
bpy.context.view_layer.objects.active = objs[0]
bpy.ops.export_scene.gltf(filepath=os.path.join(out, 'Capacete_Aquatico.glb'), use_selection=True, export_format='GLB', export_apply=True, export_yup=True)
json.dump(resumo, open(os.path.join(out, 'resumo.json'), 'w'), indent=1)
print('EXPORT ok', len(resumo), sum(v['tris'] for v in resumo.values()))
