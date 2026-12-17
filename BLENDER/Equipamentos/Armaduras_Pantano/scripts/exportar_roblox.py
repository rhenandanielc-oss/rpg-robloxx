# Exporta as armaduras do Pantano: um GLB por conjunto, cada camada um objeto (vira um MeshPart no Roblox).
# Uso: blender -b armaduras_pantano_rN.blend -P exportar_roblox.py -- <pasta saida>
# Referencial do personagem R15 (pes em z=0, frente -Y); o Studio monta pelo nome <cj>_<peca>_E<n>_<camada>[_E|_D].
import bpy, sys, os, json
out = sys.argv[sys.argv.index('--') + 1]; os.makedirs(out, exist_ok=True)
for o in list(bpy.data.objects):
    if o.name.startswith('Manequim'): bpy.data.objects.remove(o, do_unlink=True)
resumo = {}
for cj in ('crocodilo', 'basilisco'):
    bpy.ops.object.select_all(action='DESELECT')
    objs = [o for o in bpy.data.objects if o.type == 'MESH' and o.name.startswith(cj + '_')]
    for o in objs:
        o.select_set(True)
        resumo[o.name] = {'tris': sum(len(p.vertices) - 2 for p in o.data.polygons), 'material': o.data.materials[0].name if o.data.materials else ''}
    bpy.context.view_layer.objects.active = objs[0]
    bpy.ops.export_scene.gltf(filepath=os.path.join(out, 'Armadura_%s.glb' % cj.capitalize()), use_selection=True, export_format='GLB',
                              export_apply=True, export_yup=True, export_image_format='AUTO', export_materials='EXPORT')
json.dump(resumo, open(os.path.join(out, 'resumo.json'), 'w'), indent=1)
print('EXPORT ok', len(resumo), 'objetos; maior', max(v['tris'] for v in resumo.values()))
