"""GLB para envio. blender -b rig/x.blend -P build/exportar.py -> export/x.glb + review/q/ficha_x.json (convencao igual a do Basilisco: raiz Raiz com peso, 4 influencias, sem imagens)"""
import bpy, os, json, numpy as np
R=os.path.abspath(os.path.join(os.path.dirname(__file__),'..')); n=os.path.basename(bpy.data.filepath)[:-6]; sc=bpy.context.scene; A=bpy.data.objects['Rig']; C=bpy.data.objects['Corpo']; me=C.data
for p in A.pose.bones: p.matrix_basis.identity()
us=set(); nm={g.index:g.name for g in C.vertex_groups}
for v in me.vertices:
    for g in v.groups:
        if g.weight>.001: us.add(nm[g.group])
for b in A.data.bones:
    if b.name in us: continue
    v=min(me.vertices,key=lambda v:(v.co-(b.head_local if b.name!='Raiz' else A.data.bones[1].head_local)).length); g0=C.vertex_groups.get(b.name) or C.vertex_groups.new(name=b.name)
    if len(v.groups)>=4: m=min(v.groups,key=lambda g:g.weight); C.vertex_groups[m.group].remove([v.index])
    g0.add([v.index],.02,'REPLACE'); s=sum(g.weight for g in v.groups)
    for g in v.groups: g.weight/=s
    print('GARANTIDO',b.name)
me.materials.clear(); mt=bpy.data.materials.new('M_'+n); mt.use_nodes=True; me.materials.append(mt)
for a in list(me.color_attributes): me.color_attributes.remove(a)
for o in sc.objects: o.select_set(o in (A,C))
bpy.context.view_layer.objects.active=A; f=f'{R}/export/{n}.glb'
bpy.ops.export_scene.gltf(filepath=f,export_format='GLB',use_selection=True,export_animations=False,export_image_format='NONE',export_skins=True,export_all_influences=False,export_tangents=False)
co=np.empty(len(me.vertices)*3); me.vertices.foreach_get('co',co); co=co.reshape(-1,3); mn,mx=co.min(0),co.max(0); g=[x.name for x in C.vertex_groups]
dom=np.array([g[max(v.groups,key=lambda q:q.weight).group] for v in me.vertices]); tr=np.isin(dom,['Pelve','Coluna1','Coluna2','Peito','Corpo','Abdome','Torax']); t=co[tr] if tr.any() else co; bn={b.name:b for b in A.data.bones}; cab=co[np.isin(dom,['Cabeca'])] if (dom=='Cabeca').any() else co; bo=cab[cab[:,1].argmin()]
omb=max((co[tr&(abs(co[:,1]-bn[k].head_local.y)<.12*np.ptp(t[:,1])),2].max() for k in ('BracoE',) if k in bn and (tr&(abs(co[:,1]-bn[k].head_local.y)<.12*np.ptp(t[:,1]))).any()),default=float(t[:,2].max()))
r=lambda x:[round(float(y),3) for y in x] if hasattr(x,'__len__') else round(float(x),3)
json.dump({n:dict(altura_total=r(mx[2]-mn[2]),altura_ombro=r(omb),comprimento=r(mx[1]-mn[1]),largura=r(mx[0]-mn[0]),raio_corpo=r(np.percentile(abs(t[:,0]),97)),meio_comprimento_corpo=r(np.ptp(t[:,1])/2),centro_corpo=dict(frente=r(-(t[:,1].min()+t[:,1].max())/2),altura=r((t[:,2].min()+t[:,2].max())/2)),barriga=r(np.percentile(t[:,2],2)),boca=dict(frente=r(-bo[1]),altura=r(bo[2]),lado=r(bo[0])),caixa=dict(min=r(mn),max=r(mx),centro=r((mn+mx)/2)),tris=sum(len(p.vertices)-2 for p in me.polygons),ossos=[b.name for b in A.data.bones])},open(f'{R}/review/q/ficha_{n}.json','w'))
print('EXPORT',n,round(os.path.getsize(f)/1e6,2),'MB tris',sum(len(p.vertices)-2 for p in me.polygons),'ossos',len(A.data.bones),'mats',len(me.materials))
