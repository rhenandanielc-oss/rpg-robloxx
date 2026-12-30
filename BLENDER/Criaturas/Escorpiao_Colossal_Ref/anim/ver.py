"""folha de quadros. blender -b review/q/adulto.blend -P anim/ver.py -- clipe:vista:t1/t2/t3[:cav] ... -> review/q/f_<clipe>_<i>.png"""
import bpy, sys, os, json, math; sys.path.insert(0,os.path.abspath('build')); from cena import *; from mathutils import Matrix as M, Quaternion as Q, Vector as V
a=sys.argv[sys.argv.index('--')+1:]; sc=bpy.context.scene; luz(sc,'BLENDER_EEVEE'); sc.eevee.taa_render_samples=8; sc.render.resolution_x,sc.render.resolution_y=460,360; rg=bpy.data.objects['Escorpiao_Rig']
with bpy.data.libraries.load(os.path.abspath('sela/Escorpiao_Sela.blend')) as (x,y): y.objects=['Escorpiao_Colossal_Sela']
s=bpy.data.objects['Escorpiao_Colossal_Sela']; sc.collection.objects.link(s); s.vertex_groups.new(name='Corpo').add(range(len(s.data.vertices)),1,'REPLACE'); m=s.modifiers.new('R','ARMATURE'); m.object=rg
mc=bpy.data.materials.new('cav'); mc.use_nodes=True; mc.node_tree.nodes['Principled BSDF'].inputs[0].default_value=(.10,.22,.42,1); cav=[]
def caixa(c,t,rx=0):
    bpy.ops.mesh.primitive_cube_add(size=1,location=c,rotation=(math.radians(rx),0,0)); o=bpy.context.object; o.scale=t; o.data.materials.append(mc); cav.append(o)
y=-.55; z=6.40; caixa((0,y,z+1.05),(1.9,.95,2.0)); caixa((0,y,z+2.75),(1.05,1.05,1.15))
for l in(1,-1): caixa((l*1.15,y-.75,z+1.25),(.6,2.0,.6),25); caixa((l*1.05,y-.8,z+.05),(.85,1.9,.85),20); caixa((l*1.75,y-1.35,z-.75),(.7,.8,1.5))
for o in cav: 
    for k in ('BEVEL',): b=o.modifiers.new('b',k); b.width=.12; b.segments=3
    mw=M.Translation(o.location)@o.rotation_euler.to_matrix().to_4x4()@M.Diagonal((*o.scale,1)); o.parent=rg; o.parent_type='BONE'; o.parent_bone='Corpo'; bpy.context.view_layer.update(); o.matrix_world=mw
bpy.ops.mesh.primitive_plane_add(size=80); ch=bpy.context.object; mg=bpy.data.materials.new('chao'); mg.use_nodes=True; n=mg.node_tree; t=n.nodes.new('ShaderNodeTexChecker'); t.inputs['Scale'].default_value=40; t.inputs[1].default_value=(.62,.47,.30,1); t.inputs[2].default_value=(.56,.42,.27,1); n.links.new(t.outputs[0],n.nodes['Principled BSDF'].inputs[0]); n.nodes['Principled BSDF'].inputs['Roughness'].default_value=1; ch.data.materials.append(mg); g=n.nodes.new('ShaderNodeNewGeometry'); n.links.new(g.outputs['Position'],t.inputs[0]); t.inputs['Scale'].default_value=.5
VIS.update(q34=(38,16,(0,-2,5),29),lado=(90,5,(0,-2,5.5),31),ladoc=(90,3,(0,-3.5,6.5),35),fr=(0,8,(0,0,6),27),t34=(140,24,(0,2,5),32),top=(0,85,(0,-1,0),30),baixo34=(50,8,(0,-1,2),27),longe=(48,16,(1,2,5),38))
for e in a:
    p=e.split(':'); d=json.load(open('anim/json/%s.json'%p[0])); q=d['quadros']; comcav=len(p)>3
    for o in cav: o.hide_render=not comcav
    s.hide_render=not comcav
    for i,t in enumerate(p[2].split('/')):
        f=min(q-1,int(round(float(t)*30)))
        for b,v in d['ossos'].items(): w=v[f*7:f*7+7]; pb=rg.pose.bones[b]; pb.matrix_basis=M.Translation(w[4:])@Q((w[3],w[0],w[1],w[2])).to_matrix().to_4x4()
        bpy.context.view_layer.update(); vista(sc,p[1],'review/q/f_%s_%s_%d.png'%(p[0],p[1],i))
print('PRONTO')
