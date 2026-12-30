"""assa os campos da malha alta (posicao, normal, relevo, dente, normal tangente, sombra) nas duas malhas. bash b.sh Leviata_baixa.blend -P build/m4_assa.py -- 2048 -> assado/<malha>_<campo>.npy"""
import bpy, sys, os, time, numpy as np
t0=time.time(); log=lambda *a:print('[%.0fs]'%(time.time()-t0),*a,flush=True); RES=int(sys.argv[sys.argv.index('--')+1]); sc=bpy.context.scene
with bpy.data.libraries.load(os.path.abspath('Leviata_alta2.blend')) as (a,b): b.objects=['Alta']
hi=bpy.data.objects['Alta']; sc.collection.objects.link(hi); hi.data.materials.clear(); esp=bpy.data.objects.new('Espelho',hi.data.copy()); sc.collection.objects.link(esp); co=np.empty(len(esp.data.vertices)*3); esp.data.vertices.foreach_get('co',co); co[::3]*=-1; esp.data.vertices.foreach_set('co',co); esp.data.flip_normals()
mt=bpy.data.materials.new('E'); mt.use_nodes=True; nt=mt.node_tree; L=nt.links; nt.nodes.clear(); N=lambda t:nt.nodes.new(t); out=N('ShaderNodeOutputMaterial'); em=N('ShaderNodeEmission'); L.new(em.outputs[0],out.inputs[0]); hi.data.materials.append(mt)
g=N('ShaderNodeNewGeometry'); a1=N('ShaderNodeVectorMath'); a1.operation='ADD'; a1.inputs[1].default_value=(1,32,3); L.new(g.outputs['Position'],a1.inputs[0]); a2=N('ShaderNodeVectorMath'); a2.operation='ADD'; a2.inputs[1].default_value=(2,2,2); L.new(g.outputs['Normal'],a2.inputs[0])
def at(n): q=N('ShaderNodeAttribute'); q.attribute_name=n; return q
cb=N('ShaderNodeCombineXYZ'); cb2=N('ShaderNodeCombineXYZ')
def mais(s,v): q=N('ShaderNodeMath'); q.operation='ADD'; q.inputs[1].default_value=v; L.new(s,q.inputs[0]); return q.outputs[0]
for i,n in enumerate(('r1','r2','r3')): L.new(mais(at(n).outputs['Fac'],4.),cb.inputs[i])
for i,n in enumerate(('dente','ventre')): L.new(at(n).outputs['Fac'],cb2.inputs[i])
cm=at('cm'); F={'pos':a1.outputs[0],'nor':a2.outputs[0],'rel':cb.outputs[0],'mas':cb2.outputs[0],'cm':cm.outputs['Color']}; OFF={'pos':(1,32,3),'nor':(2,2,2),'rel':(4,4,4),'mas':(0,0,0),'cm':(0,0,0)}
sc.render.engine='CYCLES'; sc.cycles.samples=1; pr=bpy.context.preferences.addons['cycles'].preferences
for t in('OPTIX','CUDA'):
    try:
        pr.compute_device_type=t; pr.get_devices()
        if any(d.type==t for d in pr.devices): [setattr(d,'use',d.type==t) for d in pr.devices]; sc.cycles.device='GPU'; print('GPU',t); break
    except Exception: pass
bk=sc.render.bake; bk.use_selected_to_active=True; bk.cage_extrusion=.13; bk.max_ray_distance=.32; bk.margin=0; bk.use_clear=True
if not sc.world: sc.world=bpy.data.worlds.new('w')
sc.world.light_settings.distance=2.2
LO=[bpy.data.objects[n] for n in('L_frente','L_corpo')]
for lo in LO:
    for o in LO: o.hide_render=o!=lo
    m=bpy.data.materials.new('B'); m.use_nodes=True; lo.data.materials.clear(); lo.data.materials.append(m); k=m.node_tree; d=k.nodes.new('ShaderNodeTexImage'); k.nodes.active=d
    for o in sc.objects: o.select_set(False)
    hi.select_set(True); lo.select_set(True); bpy.context.view_layer.objects.active=lo
    def assa(nm,tipo,off=(0,0,0),s=1,**kw):
        i=bpy.data.images.new(nm,RES,RES,float_buffer=True,alpha=True); i.colorspace_settings.name='Non-Color'; d.image=i; sc.cycles.samples=s; bpy.ops.object.bake(type=tipo,**kw); q=np.empty(RES*RES*4,'f'); i.pixels.foreach_get(q); q=q.reshape(RES,RES,4)[::-1]; r=q[...,:3]-np.array(off,'f'); np.save('assado/%s_%s.npy'%(lo.name,nm),np.dstack([r,q[...,3]]).astype('f2' if nm!='pos' else 'f4')); bpy.data.images.remove(i); log(lo.name,nm,'cobertura %.3f'%(q[...,3]>.5).mean())
    for nm,s in F.items(): L.new(s,em.inputs[0]); assa(nm,'EMIT',OFF[nm])
    assa('tan','NORMAL',normal_space='TANGENT'); assa('ao','AO',s=20)
    # posicao/normal/ilha da propria malha baixa (para olho e palpebras)
    me=lo.data; q=np.empty(len(me.loops)*2); me.uv_layers[0].data.foreach_get('uv',q); v=np.empty(len(me.loops),int); me.loops.foreach_get('vertex_index',v); c=np.empty(len(me.vertices)*3); me.vertices.foreach_get('co',c); no=np.empty(len(me.vertices)*3); me.vertices.foreach_get('normal',no); r=np.empty(len(me.polygons),int); me.attributes['reg'].data.foreach_get('value',r); np.savez('assado/%s_uv.npz'%lo.name,uv=q.reshape(-1,3,2),co=c.reshape(-1,3)[v].reshape(-1,3,3),no=no.reshape(-1,3)[v].reshape(-1,3,3),reg=r)
log('PRONTO')
