"""exporta uma idade em GLB sem imagens (todas no TAMANHO DO ADULTO). blender -b --factory-startup -P build/m7_exporta.py -- Adulto -> export/<idade>_cru.glb"""
import bpy, sys, os; sys.path.insert(0,os.path.abspath('build')); from m6_monta import *
i=sys.argv[sys.argv.index('--')+1]; bpy.ops.wm.read_factory_settings(use_empty=True); t=tex(i); t.pop('bri'); rg,obs=monta(i,material('M_Lagarto_'+i,**t),material('M_Lagarto_Cristal_'+i,**t))
if i=='Adulto':
    with bpy.data.libraries.load(os.path.abspath('sela/Lagarto_Sela.blend')) as (a,b): b.objects=['Lagarto_Sela']
    s=bpy.data.objects['Lagarto_Sela']; bpy.context.scene.collection.objects.link(s); s.data.name=s.name; s.parent=rg; m=s.modifiers.new('Rig','ARMATURE'); m.object=rg; s.data.materials[0].name='M_Lagarto_Sela'; obs.append(s)
bpy.ops.object.select_all(action='DESELECT'); [o.select_set(True) for o in [rg]+obs]; bpy.context.view_layer.objects.active=rg
bpy.ops.export_scene.gltf(filepath=os.path.abspath('export/%s_cru.glb'%i),export_format='GLB',use_selection=True,export_yup=True,export_apply=False,export_animations=False,export_skins=True,export_influence_nb=4,export_all_influences=False,export_materials='EXPORT',export_image_format='NONE',export_texcoords=True,export_normals=True,export_tangents=False,export_vertex_color='NONE',export_morph=False,export_def_bones=False); print('PRONTO',[ (o.name,len(o.data.polygons)) for o in obs])
