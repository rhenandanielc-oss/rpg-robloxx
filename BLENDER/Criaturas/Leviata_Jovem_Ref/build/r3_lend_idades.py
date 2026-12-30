"""lendaria aplicada nas idades menores (mesma UV). bash b.sh --factory-startup -P build/r3_lend_idades.py"""
import bpy, os, sys; sys.path.insert(0,os.path.abspath('build')); from cena import *
for n in('Jovem','Filhote'):
    bpy.ops.wm.read_factory_settings(use_empty=True); sc=bpy.context.scene; bpy.ops.import_scene.gltf(filepath=os.path.abspath('export/envio/Leviata_%s.glb'%n))
    for o in bpy.data.objects:
        if not o.name.startswith('Leviata'): o.hide_render=True
    for i in(1,2):
        nt=bpy.data.materials['M_Leviata_%s_%d'%(n,i)].node_tree; b=nt.nodes['Principled BSDF']; tx=[x for x in nt.nodes if x.type=='TEX_IMAGE' and 'cor' in x.image.name.lower()][0]; tx.image=bpy.data.images.load(os.path.abspath('tex/T_lend_cor_%d.png'%i))
        e=nt.nodes.new('ShaderNodeTexImage'); e.image=bpy.data.images.load(os.path.abspath('tex/T_lend_brilho_%d.png'%i)); e.image.colorspace_settings.name='Non-Color'; mx=nt.nodes.new('ShaderNodeMix'); mx.data_type='RGBA'; mx.blend_type='MULTIPLY'; mx.inputs[0].default_value=1; nt.links.new(e.outputs[0],mx.inputs[6]); nt.links.new(tx.outputs[0],mx.inputs[7]); nt.links.new(mx.outputs[2],b.inputs['Emission Color']); b.inputs['Emission Strength'].default_value=1.0
    luz(sc,'BLENDER_EEVEE'); sc.eevee.taa_render_samples=32; sc.render.resolution_x,sc.render.resolution_y=1000,520; VIS.update(ref=(58,7,(0,0,6),66)); vista(sc,'ref','review/q/final_lend_%s.png'%n)
print('PRONTO')
