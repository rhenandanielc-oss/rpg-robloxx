"""poe a UV empacotada na baixa e assa 2048: normal, curvaturas, sombra, cor do Meshy. blender -b Lagarto_metades.blend -P build/m4_assa.py -> assado/*.npy, Lagarto_assado.blend"""
import bpy, os, time, numpy as np
R=2048; sc=bpy.context.scene; a,b=bpy.data.objects['A_Corpo'],bpy.data.objects['B_Corpo']; U=np.load('assado/uv1.npz')['U']; me=b.data; me.uv_layers.active.data.foreach_set('uv',U.reshape(-1).astype('f')); me.update(); me.polygons.foreach_set('use_smooth',np.ones(len(me.polygons),bool)); a.data.polygons.foreach_set('use_smooth',np.ones(len(a.data.polygons),bool))
sc.render.engine='CYCLES'; sc.cycles.device='CPU'; sc.render.threads_mode='FIXED'; sc.render.threads=2; sc.cycles.use_denoising=False; sc.view_settings.view_transform='Standard'
for o in (a,b): m=o.modifiers.new('E','MIRROR'); m.use_axis=(True,False,False); m.use_clip=True; m.merge_threshold=.002; m.use_mirror_u=False; m.offset_u=2.0
def img(n): i=bpy.data.images.new(n,R,R,float_buffer=True,alpha=True); i.colorspace_settings.name='Non-Color'; i.generated_color=(0,0,0,0); return i
im0=[n.image for n in a.data.materials[0].node_tree.nodes if n.type=='TEX_IMAGE' and n.image and n.image.name.startswith('Image_0')][0]; uvn=a.data.uv_layers.active.name
def mat(nome): m=bpy.data.materials.new(nome); m.use_nodes=True; nt=m.node_tree; nt.nodes.clear(); o=nt.nodes.new('ShaderNodeOutputMaterial'); e=nt.nodes.new('ShaderNodeEmission'); nt.links.new(e.outputs[0],o.inputs[0]); return m,nt,e
m1,nt,e=mat('masc'); cb=nt.nodes.new('ShaderNodeCombineColor')
for i,(nm,k) in enumerate((('conv1',16.0),('conv2',4.0),('conv3',2.0))): q=nt.nodes.new('ShaderNodeAttribute'); q.attribute_name=nm; w=nt.nodes.new('ShaderNodeMath'); w.operation='MULTIPLY_ADD'; w.inputs[1].default_value=k; w.inputs[2].default_value=.5; nt.links.new(q.outputs['Fac'],w.inputs[0]); nt.links.new(w.outputs[0],cb.inputs[i])
nt.links.new(cb.outputs[0],e.inputs[0])
m2,nt,e=mat('sombra'); cb=nt.nodes.new('ShaderNodeCombineColor')
for i,(d,loc) in enumerate(((.5,True),(2.2,True))): ao=nt.nodes.new('ShaderNodeAmbientOcclusion'); ao.samples=8; ao.only_local=loc; ao.inputs['Distance'].default_value=d; nt.links.new(ao.outputs['AO'],cb.inputs[i])
nt.links.new(cb.outputs[0],e.inputs[0])
m3,nt,e=mat('cor'); t=nt.nodes.new('ShaderNodeTexImage'); t.image=im0; u=nt.nodes.new('ShaderNodeUVMap'); u.uv_map=uvn; nt.links.new(u.outputs[0],t.inputs[0]); nt.links.new(t.outputs[0],e.inputs[0])
mb=bpy.data.materials.new('baixa'); mb.use_nodes=True; tn=mb.node_tree.nodes.new('ShaderNodeTexImage'); mb.node_tree.nodes.active=tn; b.data.materials.clear(); b.data.materials.append(mb)
bk=sc.render.bake; bk.use_selected_to_active=True; bk.margin=6; bk.margin_type='EXTEND'; bk.use_clear=False; bk.cage_extrusion=.10; bk.max_ray_distance=.35; bpy.ops.object.select_all(action='DESELECT'); a.select_set(True); b.select_set(True); bpy.context.view_layer.objects.active=b; a.hide_render=b.hide_render=False
for n,m,s,tp in (('normal',m1,4,'NORMAL'),('curva',m1,4,'EMIT'),('sombra',m2,16,'EMIT'),('meshy',m3,4,'EMIT')):
    t0=time.time(); I=img(n); tn.image=I; a.data.materials.clear(); a.data.materials.append(m); sc.cycles.samples=s
    if tp=='NORMAL': bpy.ops.object.bake(type='NORMAL',normal_space='TANGENT',use_clear=False,margin=6)
    else: bpy.ops.object.bake(type='EMIT',use_clear=False,margin=6)
    q=np.empty(R*R*4,'f'); I.pixels.foreach_get(q); np.save('assado/%s.npy'%n,q.reshape(R,R,4)[::-1].astype('f2')); print(n,round(time.time()-t0),'s',flush=True)
nv=len(me.vertices); co=np.empty(nv*3); me.vertices.foreach_get('co',co); no=np.empty(nv*3); me.vertices.foreach_get('normal',no); vi=np.empty(len(me.loops),int); me.loops.foreach_get('vertex_index',vi)
np.savez_compressed('assado/baixa.npz',uv=U,co=co.reshape(-1,3)[vi].reshape(-1,3,3),no=no.reshape(-1,3)[vi].reshape(-1,3,3))
for o in (a,b): o.modifiers.remove(o.modifiers['E'])
bpy.data.objects.remove(a); bpy.ops.outliner.orphans_purge(do_recursive=True); bpy.ops.wm.save_as_mainfile(filepath=os.path.abspath('Lagarto_assado.blend'),compress=True); print('PRONTO')
