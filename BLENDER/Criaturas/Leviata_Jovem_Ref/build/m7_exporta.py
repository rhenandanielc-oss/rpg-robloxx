"""exporta uma idade em GLB (todas no TAMANHO DO ADULTO; o jogo aplica o fator). bash b.sh Leviata_baixa.blend -P build/m7_exporta.py -- Filhote -> export/<idade>_cru.glb + review/q/ida_<idade>.blend"""
import bpy, sys, os; sys.path.insert(0,os.path.abspath('build')); from m5_monta import *
i=sys.argv[sys.argv.index('--')+1]; rg,obs=monta(i,materiais(i))
if i=='Adulto':
    with bpy.data.libraries.load(os.path.abspath('sela/Leviata_Sela.blend')) as (a,b): b.objects=['Leviata_Sela']
    s=bpy.data.objects['Leviata_Sela']; bpy.context.scene.collection.objects.link(s); s.data.name=s.name; s.parent=rg; m=s.modifiers.new('Rig','ARMATURE'); m.object=rg; obs.append(s)
bpy.ops.outliner.orphans_purge(do_recursive=True); bpy.ops.wm.save_as_mainfile(filepath=os.path.abspath('review/q/ida_%s.blend'%i),compress=True)
bpy.ops.object.select_all(action='DESELECT'); [o.select_set(True) for o in [rg]+obs]; bpy.context.view_layer.objects.active=rg
bpy.ops.export_scene.gltf(filepath=os.path.abspath('export/%s_cru.glb'%i),export_format='GLB',use_selection=True,export_yup=True,export_apply=False,export_animations=False,export_skins=True,export_influence_nb=4,export_all_influences=False,export_materials='EXPORT',export_image_format='NONE',export_texcoords=True,export_normals=True,export_tangents=False,export_vertex_color='NONE',export_morph=False,export_def_bones=False); print('PRONTO')
