"""folha de quadros. blender -b assado/adulto.blend -P anim/ver.py -- clipe:vista:t1/t2/t3[:opcoes] ... -> review/q/f_<clipe>_<vista>_<i>.png. opcoes: c=cavaleiro a=agua f=fundo do mar v=alvo da espiral n=ninho s=sela"""
import bpy, sys, os, json, math; sys.path.insert(0,os.path.abspath('build')); from cena import *; from mathutils import Matrix as M, Quaternion as Q, Vector as V
a=sys.argv[sys.argv.index('--')+1:]; sc=bpy.context.scene; luz(sc,'BLENDER_EEVEE'); sc.eevee.taa_render_samples=8; sc.render.resolution_x,sc.render.resolution_y=[int(x) for x in os.environ.get('RES','460x320').split('x')]; [setattr(o.data,'energy',o.data.energy*.72) for o in bpy.data.objects if o.type=='LIGHT']; bpy.data.worlds['w'].node_tree.nodes['Background'].inputs[1].default_value=.55; rg=bpy.data.objects['Serpente_Rig']
def mat(n,c,al=1.,r=.8):
    m=bpy.data.materials.new(n); m.use_nodes=True; b=m.node_tree.nodes['Principled BSDF']; b.inputs['Base Color'].default_value=(*c,1); b.inputs['Alpha'].default_value=al; b.inputs['Roughness'].default_value=r; m.surface_render_method='BLENDED' if al<1 else 'DITHERED'; return m
S='Serpente_Sela'
if S not in bpy.data.objects and os.path.exists('sela/Serpente_Sela.blend'):
    with bpy.data.libraries.load(os.path.abspath('sela/Serpente_Sela.blend')) as (x,y): y.objects=[S]
    s=bpy.data.objects[S]; sc.collection.objects.link(s); s.parent=rg; m=s.modifiers.new('R','ARMATURE'); m.object=rg
s=bpy.data.objects.get(S); mc=mat('cav',(.10,.22,.42)); mp=mat('pele',(.55,.38,.28)); cav=[]
def caixa(c,t,rx=0,m=mc):
    bpy.ops.mesh.primitive_cube_add(size=1,location=c,rotation=(math.radians(rx),0,0)); o=bpy.context.object; o.scale=t; o.data.materials.append(m); cav.append(o); b=o.modifiers.new('b','BEVEL'); b.width=.12; b.segments=3
y=.42; z=3.77; caixa((0,y,z+1.02),(1.9,.95,2.0)); caixa((0,y,z+2.65),(1.05,1.05,1.15),0,mp)
for l in(1,-1): caixa((l*1.12,y-.75,z+1.25),(.55,2.0,.55),25,mp); caixa((l*1.35,y-.55,z+.05),(.85,1.7,.85),20); caixa((l*1.95,y-1.0,z-.80),(.62,.75,1.7))
for o in cav: 
    mw=M.Translation(o.location)@o.rotation_euler.to_matrix().to_4x4()@M.Diagonal((*o.scale,1)); o.parent=rg; o.parent_type='BONE'; o.parent_bone='Corpo'; bpy.context.view_layer.update(); o.matrix_world=mw
def plano(n,z,m): bpy.ops.mesh.primitive_plane_add(size=120,location=(0,0,z)); o=bpy.context.object; o.name=n; o.data.materials.append(m); return o
mg=mat('chao',(.6,.5,.35),1,1); n=mg.node_tree; t=n.nodes.new('ShaderNodeTexChecker'); t.inputs[1].default_value=(.62,.52,.36,1); t.inputs[2].default_value=(.56,.46,.31,1); t.inputs['Scale'].default_value=.5; g=n.nodes.new('ShaderNodeNewGeometry'); n.links.new(g.outputs['Position'],t.inputs[0]); n.links.new(t.outputs[0],n.nodes['Principled BSDF'].inputs[0]); ch=plano('chao',0,mg); ag=plano('agua',2.40,mat('agua',(.05,.30,.38),.55,.15)); fd=plano('fundo',-9,mat('fundo',(.10,.22,.24),1,1))
bpy.ops.mesh.primitive_cylinder_add(radius=1.5,depth=5.2,location=(0,-11,2.6)); alv=bpy.context.object; alv.data.materials.append(mat('alvo',(.5,.2,.15)))
bpy.ops.mesh.primitive_torus_add(major_radius=3.0,minor_radius=.8,location=(-6.05,0,.4)); nin=bpy.context.object; nin.data.materials.append(mat('ninho',(.35,.26,.16)))
VIS.update(q34=(40,20,(0,4,2.4),33),lado=(90,6,(0,5,3),41),frente34=(35,14,(0,-3,3),20),fr=(0,10,(0,0,3.5),18),t34=(142,24,(0,8,2.5),36),top=(90,88,(0,6,0),42),topf=(90,88,(0,-4,0),30),esp=(55,28,(0,-7,3),24),espd=(-60,20,(0,-9,3.5),20),espt=(0,75,(0,-7,3),26),espb=(170,24,(0,-7,3),24),nin=(40,42,(0,0,1),24),salto=(80,6,(0,3,3),44),cab=(60,12,(0,-8,5),13),perto=(65,14,(0,-3,4),18),mont=(65,16,(0,-1,3),17),montf=(10,14,(0,-1,3),17))
for e in a:
    p=e.split(':'); d=json.load(open('anim/json/%s.json'%p[0])); q=d['quadros']; op=p[3] if len(p)>3 else ''
    for o in cav: o.hide_render='c' not in op
    if s: s.hide_render=not('c' in op or 's' in op)
    ag.hide_render='a' not in op; fd.hide_render=not('a' in op or 'f' in op); ch.hide_render='a' in op or 'f' in op; alv.hide_render='v' not in op; nin.hide_render='n' not in op
    for i,t in enumerate(p[2].split('/')):
        f=min(q-1,int(round(float(t)*30)))
        for b,v in d['ossos'].items(): w=v[f*7:f*7+7]; pb=rg.pose.bones[b]; pb.matrix_basis=M.Translation(w[4:])@Q((w[3],w[0],w[1],w[2])).to_matrix().to_4x4()
        bpy.context.view_layer.update(); vista(sc,p[1],'review/q/f_%s_%s_%d.png'%(p[0],p[1],i))
print('PRONTO')
