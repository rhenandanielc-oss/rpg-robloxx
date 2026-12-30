"""assa cor e relevo do Meshy na metade E da cabeca. blender -b assado/cabeca.blend -P build/m3_assa.py -> assado/cab_*.npy + cab_malha.npz"""
import bpy, os, numpy as np, time
R=2704; sc=bpy.context.scene; sc.render.engine='CYCLES'; sc.cycles.device='CPU'; sc.render.threads_mode='FIXED'; sc.render.threads=2; sc.cycles.use_denoising=False; sc.view_settings.view_transform='Standard'
A,B=bpy.data.objects['Alta'],bpy.data.objects['Baixa']
def img(n): i=bpy.data.images.new(n,R,R,float_buffer=True,alpha=True); i.colorspace_settings.name='Non-Color'; i.generated_color=(0,0,0,0); return i
mt=A.data.materials[0]; nt=mt.node_tree; bs=[n for n in nt.nodes if n.type=='BSDF_PRINCIPLED'][0]; tc=bs.inputs['Base Color'].links[0].from_node; print('cor',tc.type,[ (n.type,n.image.name if n.type=='TEX_IMAGE' and n.image else '') for n in nt.nodes])
tx=[n for n in nt.nodes if n.type=='TEX_IMAGE' and n.image and n.outputs[0].links and any(l.to_node==bs and l.to_socket.name=='Base Color' for l in n.outputs[0].links)]; tx=tx[0] if tx else tc; tx.image.colorspace_settings.name='Non-Color'; out=[n for n in nt.nodes if n.type=='OUTPUT_MATERIAL'][0]
mb=bpy.data.materials.new('b'); mb.use_nodes=True; tn=mb.node_tree.nodes.new('ShaderNodeTexImage'); mb.node_tree.nodes.active=tn; B.data.materials.clear(); B.data.materials.append(mb)
bk=sc.render.bake; bk.use_selected_to_active=True; bk.margin=10; bk.margin_type='EXTEND'; bk.cage_extrusion=.05; bk.max_ray_distance=.16
A.hide_set(False); B.hide_set(False); A.hide_render=B.hide_render=False; bpy.ops.object.select_all(action='DESELECT'); A.select_set(True); B.select_set(True); bpy.context.view_layer.objects.active=B
t=time.time(); I=img('n'); tn.image=I; sc.cycles.samples=2; bpy.ops.object.bake(type='NORMAL',normal_space='TANGENT',margin=10); print('normal',round(time.time()-t),flush=True)
em=nt.nodes.new('ShaderNodeEmission'); nt.links.new(tx.outputs[0],em.inputs[0]); nt.links.new(em.outputs[0],out.inputs[0]); C=img('c'); tn.image=C; t=time.time(); bpy.ops.object.bake(type='EMIT',margin=10); print('cor',round(time.time()-t),flush=True)
for i,n in((I,'normal'),(C,'cor')): a=np.empty(R*R*4,'f4'); i.pixels.foreach_get(a); a=a.reshape(R,R,4)[::-1]; np.save('assado/cab_%s.npy'%n,a[...,:3].reshape(R//2,2,R//2,2,3).mean((1,3)).astype('f4'))
me=B.data; nl=len(me.loops); uv=np.empty(nl*2); me.uv_layers.active.data.foreach_get('uv',uv); vi=np.empty(nl,int); me.loops.foreach_get('vertex_index',vi); co=np.empty(len(me.vertices)*3); me.vertices.foreach_get('co',co); no=np.empty(len(me.vertices)*3); me.vertices.foreach_get('normal',no)
np.savez_compressed('assado/cab_malha.npz',co=co.reshape(-1,3),no=no.reshape(-1,3),t=vi.reshape(-1,3),uv=uv.reshape(-1,3,2)); print('PRONTO',len(co)//3)
