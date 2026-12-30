"""a mesma serpente numa pose com outra cor. blender -b assado/adulto.blend -P build/ver_cor.py -- clipe tempo cor vistas... -> review/q/k_<cor>_<vista>.png"""
import bpy, sys, os, json; sys.path.insert(0,os.path.abspath('build')); from cena import *; from mathutils import Matrix as M, Quaternion as Q
a=sys.argv[sys.argv.index('--')+1:]; sc=bpy.context.scene; luz(sc,'BLENDER_EEVEE'); sc.eevee.taa_render_samples=16; [setattr(o.data,'energy',o.data.energy*.72) for o in bpy.data.objects if o.type=='LIGHT']; bpy.data.worlds['w'].node_tree.nodes['Background'].inputs[1].default_value=.55; sc.render.resolution_x,sc.render.resolution_y=760,500; rg=bpy.data.objects['Serpente_Rig']; import m5_monta as M5
d=json.load(open('anim/json/%s.json'%a[0])); f=int(float(a[1])*30)
for b,v in d['ossos'].items(): w=v[f*7:f*7+7]; rg.pose.bones[b].matrix_basis=M.Translation(w[4:])@Q((w[3],w[0],w[1],w[2])).to_matrix().to_4x4()
VIS.update(q34=(40,14,(0,5,2.4),29),cab=(60,12,(0,-8,4.4),11),lado=(90,6,(0,5,3),40),t34=(142,24,(0,8,2.5),34),meio=(60,22,(0,2,2.5),13))
for c in a[2].split(','):
    m=M5.material('k_'+c,'tex/T_%s_cor.png'%c,'tex/T_%s_normal.png'%('filhote' if 'filhote' in c else 'adulto'),'tex/T_azul_rug.png','tex/T_%s_brilho.png'%c if 'lend' in c else None,2.5)
    for o in bpy.data.objects:
        if o.type=='MESH' and o.name.startswith('Serpente_Marinha'): o.data.materials.clear(); o.data.materials.append(m)
    for k in a[3:]: vista(sc,k,'review/q/k_%s_%s.png'%(c,k))
print('PRONTO')
