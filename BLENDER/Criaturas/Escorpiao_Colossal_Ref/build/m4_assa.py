"""assa das altas para o atlas (2048): normal de tangente e (quina fina, quina larga, sombra). Tambem grava posicao/normal da baixa em npz.
blender -b Escorpiao_baixa.blend -P build/m4_assa.py"""
import bpy, os, sys, math, time, numpy as np
R=2048; sc=bpy.context.scene; sc.render.engine='CYCLES'; sc.cycles.device='CPU'; sc.render.threads_mode='FIXED'; sc.render.threads=2; sc.cycles.use_denoising=False; sc.view_settings.view_transform='Raw' if 'Raw' in [x.name for x in type(sc.view_settings).bl_rna.properties['view_transform'].enum_items] else 'Standard'
ob={o.name:o for o in sc.objects if o.type=='MESH'}; pcs=[n[2:] for n in ob if n.startswith('B_')]; so=os.environ.get('SO'); pcs=[p for p in pcs if not so or p in so.split(',')]
os.makedirs('assado',exist_ok=True)
for o in ob.values(): o.hide_render=True; o.hide_set(False)
def img(n): i=bpy.data.images.new(n,R,R,float_buffer=True,alpha=True); i.colorspace_settings.name='Non-Color'; i.generated_color=(0,0,0,0); return i
IN,IM=img('nor'),img('mas')
ma=bpy.data.materials.new('alta'); ma.use_nodes=True; nt=ma.node_tree; nt.nodes.clear(); out=nt.nodes.new('ShaderNodeOutputMaterial'); em=nt.nodes.new('ShaderNodeEmission'); cb=nt.nodes.new('ShaderNodeCombineColor')
for i,(nm,k) in enumerate((('conv1',20.0),('conv2',6.0))):                 # 0.5 + valor*k
    a=nt.nodes.new('ShaderNodeAttribute'); a.attribute_name=nm; m=nt.nodes.new('ShaderNodeMath'); m.operation='MULTIPLY_ADD'; m.inputs[1].default_value=k; m.inputs[2].default_value=.5; nt.links.new(a.outputs['Fac'],m.inputs[0]); nt.links.new(m.outputs[0],cb.inputs[i])
ao=nt.nodes.new('ShaderNodeAmbientOcclusion'); ao.samples=8; ao.inputs['Distance'].default_value=1.0; nt.links.new(ao.outputs['AO'],cb.inputs[2]); nt.links.new(cb.outputs[0],em.inputs[0]); nt.links.new(em.outputs[0],out.inputs[0])
mb=bpy.data.materials.new('baixa'); mb.use_nodes=True; tn=mb.node_tree.nodes.new('ShaderNodeTexImage'); mb.node_tree.nodes.active=tn
bk=sc.render.bake; bk.use_selected_to_active=True; bk.margin=6; bk.margin_type='EXTEND'; bk.use_clear=False
# cor do Meshy nas altas (dentes e olhos)
from mathutils.kdtree import KDTree
cv=np.load('assado/corvert.npz'); K=np.round(cv['co']*20000).astype(np.int64)+100000; ky=K[:,0]*10**12+K[:,1]*10**6+K[:,2]; od=np.argsort(ky); ky=ky[od]; cc=cv['cor'][od]/255.
def corde(c):
    best=np.full(len(c),-1)
    for dx in (0,-1,1):
        for dy in (0,-1,1):
            for dz in (0,-1,1):
                k=np.round(c*20000).astype(np.int64)+100000+np.array((dx,dy,dz)); q=k[:,0]*10**12+k[:,1]*10**6+k[:,2]; i=np.searchsorted(ky,q).clip(0,len(ky)-1); ok=(ky[i]==q)&(best<0); best[ok]=i[ok]
    r=np.zeros((len(c),4)); r[:,3]=1; r[best>=0,:3]=cc[best[best>=0]]; return r,(best>=0).mean()
IC=img('cor'); mc=bpy.data.materials.new('altac'); mc.use_nodes=True; n2=mc.node_tree; n2.nodes.clear(); o2=n2.nodes.new('ShaderNodeOutputMaterial'); e2=n2.nodes.new('ShaderNodeEmission'); a2=n2.nodes.new('ShaderNodeAttribute'); a2.attribute_name='cor'; n2.links.new(a2.outputs['Color'],e2.inputs[0]); n2.links.new(e2.outputs[0],o2.inputs[0])
G={}
for p in pcs:
    t0=time.time(); a,b=ob['A_'+p],ob['B_'+p]
    for o,m in ((a,ma),(b,mb)): o.data.materials.clear(); o.data.materials.append(m)
    a.hide_render=b.hide_render=False; bpy.ops.object.select_all(action='DESELECT'); a.select_set(True); b.select_set(True); bpy.context.view_layer.objects.active=b
    ext=.03 if p in('Chifre','Bola','BolaP') else .22; bk.cage_extrusion=ext; bk.max_ray_distance=0 if p in('Chifre','Bola','BolaP') else .75
    if p in('Bola','Chifre','BolaP'): bk.cage_extrusion=.15
    tn.image=IN; sc.cycles.samples=4; bpy.ops.object.bake(type='NORMAL',normal_space='TANGENT',use_clear=False,margin=6)
    tn.image=IM; sc.cycles.samples=12; bpy.ops.object.bake(type='EMIT',use_clear=False,margin=6)
    if 'cru' in a.data.attributes:
        nv=len(a.data.vertices); c=np.empty(nv*3); a.data.attributes['cru'].data.foreach_get('vector',c); r,ac_=corde(c.reshape(-1,3)); at=a.data.attributes.new('cor','FLOAT_COLOR','POINT'); at.data.foreach_set('color',r.astype('f').ravel()); a.data.materials[0]=mc; tn.image=IC; sc.cycles.samples=4; bpy.ops.object.bake(type='EMIT',use_clear=False,margin=6); print('achou cor',round(float(ac_),3))
    a.hide_render=b.hide_render=True; me=b.data; nl=len(me.loops); uv=np.empty(nl*2); me.uv_layers.active.data.foreach_get('uv',uv); vi=np.empty(nl,int); me.loops.foreach_get('vertex_index',vi); co=np.empty(len(me.vertices)*3); me.vertices.foreach_get('co',co); no=np.empty(len(me.vertices)*3); me.vertices.foreach_get('normal',no)
    G[p+'_uv']=uv.reshape(-1,3,2); G[p+'_co']=co.reshape(-1,3)[vi].reshape(-1,3,3); G[p+'_no']=no.reshape(-1,3)[vi].reshape(-1,3,3); print(p,round(time.time()-t0,1),'s',flush=True)
np.savez_compressed('assado/baixa.npz',**G)
for i,n in ((IN,'normal'),(IM,'mascara'),(IC,'meshy')): a=np.empty(R*R*4,'f'); i.pixels.foreach_get(a); np.save('assado/%s.npy'%n,a.reshape(R,R,4)[::-1].astype('f2'))
print('PRONTO')
