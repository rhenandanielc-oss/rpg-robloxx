"""quadros dos movimentos. blender -b review/q/adulto.blend -P anim/ver.py -- clipe:vista:t1/t2/t3[:cav] ... -> review/q/f_<clipe>_<vista>_<i>.png"""
import bpy, sys, os, json, math; sys.path.insert(0,os.path.abspath('build')); from cena import *; from mathutils import Matrix as M, Quaternion as Q, Vector as V
a=sys.argv[sys.argv.index('--')+1:]; sc=bpy.context.scene; luz(sc,'BLENDER_EEVEE'); sc.eevee.taa_render_samples=8; sc.render.resolution_x,sc.render.resolution_y=(760,540) if "G" in a else (460,330); a=[x for x in a if x!="G"]; rg=bpy.data.objects['Lagarto_Rig']; sela=None
if any(e.endswith(':cav') for e in a):
    import cavaleiro; cav=cavaleiro.poe(rg)
else: cav=[]
bpy.ops.mesh.primitive_plane_add(size=90); ch=bpy.context.object; mg=bpy.data.materials.new('chao'); mg.use_nodes=True; n=mg.node_tree; t=n.nodes.new('ShaderNodeTexChecker'); t.inputs[1].default_value=(.62,.47,.30,1); t.inputs[2].default_value=(.55,.41,.26,1); n.links.new(t.outputs[0],n.nodes['Principled BSDF'].inputs[0]); n.nodes['Principled BSDF'].inputs['Roughness'].default_value=1; ch.data.materials.append(mg); g=n.nodes.new('ShaderNodeNewGeometry'); n.links.new(g.outputs['Position'],t.inputs[0]); t.inputs['Scale'].default_value=.5
VIS.update(q34=(42,16,(0,0,3.6),25),lado=(90,5,(0,0,4.2),25),fr=(0,8,(0,0,4.5),20),t34=(140,24,(0,0,3),25),top=(90,88,(0,-1,0),29),cab=(50,12,(0,-8.5,3),11),g34=(42,30,(0,-2.7,2),34),cavv=(48,14,(0,-1,5),20),cavf=(0,8,(0,0,5.5),17))
for e in a:
    p=e.split(':'); d=json.load(open('anim/json/%s.json'%p[0])); q=d['quadros']; com=len(p)>3; agua=p[0].startswith('Nado'); ch.hide_render=agua
    for o in cav: o.hide_render=not com
    for i,t in enumerate(p[2].split('/')):
        f=min(q-1,int(round(float(t)*30)))
        for b,v in d['ossos'].items(): w=v[f*7:f*7+7]; rg.pose.bones[b].matrix_basis=M.Translation(w[4:])@Q((w[3],w[0],w[1],w[2])).to_matrix().to_4x4()
        bpy.context.view_layer.update(); vista(sc,p[1],'review/q/%s_%s_%s_%d.png'%(os.environ.get('PRE','f'),p[0],p[1],i))
print('PRONTO')
