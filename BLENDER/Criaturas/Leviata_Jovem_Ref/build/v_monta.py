"""renders de um .blend montado. bash b.sh review/q/adulto.blend -P build/v_monta.py -- prefixo vista:Osso=ang,... ..."""
import bpy, sys, os, math; sys.path.insert(0,os.path.abspath('build')); from cena import *; from mathutils import Matrix as M
a=sys.argv[sys.argv.index('--')+1:]; sc=bpy.context.scene; luz(sc,'BLENDER_EEVEE'); sc.eevee.taa_render_samples=16; sc.render.resolution_x,sc.render.resolution_y=1000,600; rg=bpy.data.objects['Leviata_Rig']; rg.hide_render=True

if os.path.exists('sela/Leviata_Sela.blend') and 'sela' in a[0]:
    with bpy.data.libraries.load(os.path.abspath('sela/Leviata_Sela.blend')) as (x_,y_): y_.objects=['Leviata_Sela']
    s=bpy.data.objects['Leviata_Sela']; sc.collection.objects.link(s); m=s.modifiers.new('R','ARMATURE'); m.object=rg
    mc=bpy.data.materials.new('cav'); mc.use_nodes=True; mc.node_tree.nodes['Principled BSDF'].inputs[0].default_value=(.10,.22,.42,1)
    import cavaleiro; cavaleiro.poe(rg,mc) if 'cav' in a[0] else None
VIS.update(cto=(70,0,(3,-23,6.8),7),ombL=(90,3,(6,-6,4),20),cabE=(70,8,(0,-22,6),20),cabq=(38,12,(0,-22,6),18),bocaE=(40,5,(0,-24,5),14),dorsoE=(75,40,(0,-4,8),26),lado=(90,0,(0,0,6),66),face=(12,5,(0,-24,6),17),olho=(65,6,(2.8,-23,8.2),4),ref=(62,12,(0,0,6),64),selaE=(60,32,(0,-10,9),18),fr=(0,6,(0,0,6),48),tras=(145,30,(0,0,5),62),bx=(60,-35,(0,-4,2),60),ombro=(55,20,(6,-9,4),20))
for e in a[1:]:
    p=e.split(':')
    for b in rg.pose.bones: b.matrix_basis=M.Identity(4)
    if len(p)>1:
        for q in p[1].split(','): k,v=q.split('='); ax=k.split('.')[1] if '.' in k else 'X'; k=k.split('.')[0]; b=rg.pose.bones[k]; R=M.Rotation(math.radians(float(v)),4,ax); L=b.bone.matrix_local; b.matrix_basis=L.inverted()@M.Translation(L.translation)@R@M.Translation(-L.translation)@L
    bpy.context.view_layer.update(); vista(sc,p[0],'review/q/%s_%s%s.png'%(a[0],p[0],'_p' if len(p)>1 else ''))
