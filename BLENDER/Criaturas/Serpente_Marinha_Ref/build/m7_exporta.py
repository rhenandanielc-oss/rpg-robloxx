"""exporta uma idade em GLB (tamanho do adulto; o jogo aplica o fator). blender -b --factory-startup -P build/m7_exporta.py -- Filhote -> export/<idade>_cru.glb"""
import bpy, sys, os; sys.path.insert(0,os.path.abspath('build')); from m5_monta import *
i=sys.argv[sys.argv.index('--')+1]; pr='filhote' if i=='Filhote' else 'azul'; [bpy.data.objects.remove(o) for o in list(bpy.data.objects)]
rg,obs=monta(i,material('M_Serpente_'+i,'tex/T_%s_cor.png'%pr,'tex/T_%s_normal.png'%('filhote' if i=='Filhote' else 'adulto'),'tex/T_azul_rug.png'))
if i=='Adulto':
    with bpy.data.libraries.load(os.path.abspath('sela/Serpente_Sela.blend')) as (a,b): b.objects=['Serpente_Sela']
    s=bpy.data.objects['Serpente_Sela']; bpy.context.scene.collection.objects.link(s); s.data.name=s.name; s.parent=rg; m=s.modifiers.new('Rig','ARMATURE'); m.object=rg; s.data.materials[0].name='M_Serpente_Sela_Jogo'; obs.append(s)
bpy.ops.object.select_all(action='DESELECT'); [o.select_set(True) for o in [rg]+obs]; bpy.context.view_layer.objects.active=rg
bpy.ops.export_scene.gltf(filepath=os.path.abspath('export/%s_cru.glb'%i),export_format='GLB',use_selection=True,export_yup=True,export_apply=False,export_animations=False,export_skins=True,export_influence_nb=4,export_all_influences=False,export_materials='EXPORT',export_image_format='NONE',export_texcoords=True,export_normals=True,export_tangents=False,export_vertex_color='NONE',export_morph=False,export_def_bones=False); print('PRONTO')
