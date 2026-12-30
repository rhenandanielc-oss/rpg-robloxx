"""folha de quadros. bash b.sh review/q/adulto.blend -P anim/ver.py -- clipe:vista:t1/t2/t3[:opcoes] ...  opcoes: c=cavaleiro a=agua(z=5,2) s=areia -> review/q/f_<clipe>_<vista>_<i>.png"""
import bpy, sys, os, json, math; sys.path.insert(0,os.path.abspath('build')); from cena import *; from mathutils import Matrix as M, Quaternion as Q; import cavaleiro
a=sys.argv[sys.argv.index('--')+1:]; sc=bpy.context.scene; luz(sc,'BLENDER_EEVEE'); sc.eevee.taa_render_samples=8; sc.render.resolution_x,sc.render.resolution_y=560,340; rg=bpy.data.objects['Leviata_Rig']; rg.hide_render=True; LA=float(os.environ.get('AGUA','5.2'))
def mat(n,c,r=.5,al=1.):
    m=bpy.data.materials.new(n); m.use_nodes=True; b=m.node_tree.nodes['Principled BSDF']; b.inputs[0].default_value=(*c,1); b.inputs['Roughness'].default_value=r; b.inputs['Alpha'].default_value=al; m.surface_render_method='BLENDED' if al<1 else 'DITHERED'; return m
with bpy.data.libraries.load(os.path.abspath('sela/Leviata_Sela.blend')) as (x,y): y.objects=['Leviata_Sela']
s=bpy.data.objects['Leviata_Sela']; sc.collection.objects.link(s); m=s.modifiers.new('R','ARMATURE'); m.object=rg; cav=cavaleiro.poe(rg,mat('cav',(.55,.10,.06)))
bpy.ops.mesh.primitive_plane_add(size=300,location=(0,0,LA)); ag=bpy.context.object; ag.data.materials.append(mat('agua',(.04,.25,.33),.15,.42)); bpy.ops.mesh.primitive_plane_add(size=300,location=(0,0,0)); ch=bpy.context.object; ch.data.materials.append(mat('areia',(.62,.50,.34),1.))
VIS.update(longe=(60,38,(0,0,4),96),omb=(75,5,(6,-9,4),18),omb2=(50,10,(6,-4,5),20),ombf=(20,5,(6,-12,4),16),ant=(80,10,(5,6,4),18),lado=(90,3,(0,-1,6),68),q34=(48,14,(0,-3,6),62),fr=(0,8,(0,0,8),56),t34=(138,22,(0,2,5),64),top=(90,88,(0,0,0),70),cab=(58,8,(0,-21,8),30),alto=(48,16,(0,-4,9),70),cima34=(70,42,(0,-2,4),66),monE=(28,18,(6,-9,5),36),fundo34=(50,-14,(0,-2,4),64),mer=(90,3,(0,-1,-3),84),eme=(90,3,(0,-3,8),84))
for e in a:
    p=e.split(':'); d=json.load(open('anim/json/%s.json'%p[0])); q=d['quadros']; op=p[3] if len(p)>3 else ''; rz=d.get('extra',{}).get('raiz_z') if 'r' in op else None
    for o in cav+[s]: o.hide_render='c' not in op
    ag.hide_render='a' not in op; ch.hide_render='s' not in op
    for i,t in enumerate(p[2].split('/')):
        t=float(t); f=int(round(t*30)); f=f%q if d['loop'] else min(q-1,f)
        for b,v in d['ossos'].items(): w=v[f*7:f*7+7]; pb=rg.pose.bones[b]; pb.matrix_basis=M.Translation(w[4:])@Q((w[3],w[0],w[1],w[2])).to_matrix().to_4x4()
        h=0
        if rz:
            for (t0,z0),(t1,z1) in zip(rz,rz[1:]):
                if t>=t0: h=z0+(z1-z0)*min(1,(t-t0)/(t1-t0))
        rg.location.z=h; bpy.context.view_layer.update(); vista(sc,p[1],'review/q/f_%s_%s_%d.png'%(p[0],p[1],i))
print('PRONTO')
