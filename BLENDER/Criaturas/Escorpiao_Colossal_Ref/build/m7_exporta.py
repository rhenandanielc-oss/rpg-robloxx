"""exporta as 4 idades em GLB (mesmo formato do Bufalo: todas no TAMANHO DO ADULTO; o jogo aplica o fator da idade).
blender -b Escorpiao_baixa.blend -P build/m7_exporta.py -- Filhote  -> export/<idade>_cru.glb + review/q/ida_<idade>.blend"""
import bpy, sys, os; sys.path.insert(0,os.path.abspath('build')); import m5_monta as M5; from m5_monta import *
i=sys.argv[sys.argv.index('--')+1]; IDADES[i]=dict(IDADES[i],f=1.0); pr='filhote' if i=='Filhote' else 'bronze'
rg,obs=monta(i,material('M_Escorpiao_'+i,'tex/T_%s_cor.png'%pr,'tex/T_%s_normal.png'%('filhote' if i=='Filhote' else 'adulto'),'tex/T_%s_rug.png'%pr))
if i=='Adulto':
    with bpy.data.libraries.load(os.path.abspath('sela/Escorpiao_Sela.blend')) as (a,b): b.objects=['Escorpiao_Colossal_Sela']
    s=bpy.data.objects['Escorpiao_Colossal_Sela']; bpy.context.scene.collection.objects.link(s); s.data.name=s.name; s.vertex_groups.clear(); s.vertex_groups.new(name='Corpo').add(range(len(s.data.vertices)),1.0,'REPLACE'); s.parent=rg
    while len(s.modifiers): s.modifiers.remove(s.modifiers[0])
    m=s.modifiers.new('Rig','ARMATURE'); m.object=rg; s.data.materials[0].name='M_Escorpiao_Sela_Jogo'; obs.append(s)
bpy.ops.outliner.orphans_purge(do_recursive=True); bpy.ops.wm.save_as_mainfile(filepath=os.path.abspath('review/q/ida_%s.blend'%i),compress=True)
bpy.ops.object.select_all(action='DESELECT'); [o.select_set(True) for o in [rg]+obs]; bpy.context.view_layer.objects.active=rg
bpy.ops.export_scene.gltf(filepath=os.path.abspath('export/%s_cru.glb'%i),export_format='GLB',use_selection=True,export_yup=True,export_apply=False,export_animations=False,export_skins=True,export_influence_nb=4,export_all_influences=False,export_materials='EXPORT',export_image_format='NONE',export_texcoords=True,export_normals=True,export_tangents=False,export_vertex_color='NONE',export_morph=False,export_def_bones=False); print('PRONTO')
