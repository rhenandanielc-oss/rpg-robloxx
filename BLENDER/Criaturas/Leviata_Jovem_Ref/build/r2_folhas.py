"""vistas finais a partir do GLB entregue: 4 lados, cores, lendaria, sela. bash b.sh --factory-startup -P build/r2_folhas.py"""
import bpy, os, sys; sys.path.insert(0,os.path.abspath('build')); from cena import *; import cavaleiro
bpy.ops.wm.read_factory_settings(use_empty=True); sc=bpy.context.scene; bpy.ops.import_scene.gltf(filepath=os.path.abspath('export/envio/Leviata_Adulto.glb')); sela=[]
rg=[o for o in bpy.data.objects if o.type=='ARMATURE'][0]
for o in bpy.data.objects:
    if 'Sela' in o.name and o.type=='MESH': sela.append(o)
    if 'Sela' in o.name or not o.name.startswith('Leviata'): o.hide_render=True
luz(sc,'BLENDER_EEVEE'); sc.eevee.taa_render_samples=32; sc.render.resolution_x,sc.render.resolution_y=1000,520
VIS.update(ref=(58,7,(0,0,6),62),fr=(0,6,(0,0,6),50),ld=(90,2,(0,0,6),66),tr=(180,14,(0,0,6),50),cm=(90,89.9,(0,0,0),66),rosto=(48,8,(0,-22,6.5),22),perto=(70,14,(0,-22,6),24),dorso=(70,35,(0,2,8),34)); [vista(sc,k,'review/q/final_%s.png'%k) for k in('ref','fr','ld','tr','cm','rosto')]
# arreio com cavaleiro
for o in sela: o.hide_render=False
mc=bpy.data.materials.new('cav'); mc.use_nodes=True; mc.node_tree.nodes['Principled BSDF'].inputs[0].default_value=(.55,.10,.06,1); cav=cavaleiro.poe(rg,mc); VIS.update(s1=(62,28,(0,-10,8.5),20),s2=(8,24,(0,-9,8),24),s3=(90,4,(0,-9,7.5),24),s4=(150,30,(0,-9,8.5),20),s5=(70,8,(0,0,6),66),s6=(55,-30,(0,-8,3),34)); [vista(sc,k,'review/q/final_%s.png'%k) for k in('s1','s2','s3','s4','s5','s6')]
for o in sela+cav: o.hide_render=True
nos=[]
for i in(1,2):
    nt=bpy.data.materials['M_Leviata_Adulto_%d'%i].node_tree; nos.append((i,nt,nt.nodes['Principled BSDF'],[x for x in nt.nodes if x.type=='TEX_IMAGE' and 'cor' in x.image.name.lower()][0]))
for n in('negro','prata','lend'):
    for i,nt,b,tx in nos:
        tx.image=bpy.data.images.load(os.path.abspath('tex/T_%s_cor_%d.png'%(n,i)))
        if n=='lend': e=nt.nodes.new('ShaderNodeTexImage'); e.image=bpy.data.images.load(os.path.abspath('tex/T_lend_brilho_%d.png'%i)); e.image.colorspace_settings.name='Non-Color'; mx=nt.nodes.new('ShaderNodeMix'); mx.data_type='RGBA'; mx.blend_type='MULTIPLY'; mx.inputs[0].default_value=1; nt.links.new(e.outputs[0],mx.inputs[6]); nt.links.new(tx.outputs[0],mx.inputs[7]); nt.links.new(mx.outputs[2],b.inputs['Emission Color']); b.inputs['Emission Strength'].default_value=1.0
    vista(sc,'ref','review/q/final_%s.png'%n); vista(sc,'rosto','review/q/final_%s_r.png'%n)
w=sc.world.node_tree.nodes; bg=[x for x in w if x.type=='BACKGROUND'][0]; bg.inputs['Color'].default_value=(.02,.06,.10,1); bg.inputs['Strength'].default_value=.9
for l in bpy.data.lights: l.energy*=.30
[vista(sc,k,'review/q/final_lendn_%s.png'%k) for k in('ref','rosto','cm','dorso')]; print('PRONTO')
