"""Deixa simetrico: endireita a linha do meio, guarda a metade boa e espelha. blender -b -P build/espelha.py -- nome   (le low/x_0.blend)"""
import bpy, sys, os, shutil, math, bmesh, numpy as np
R=os.path.abspath(os.path.join(os.path.dirname(__file__),'..')); n=sys.argv[-1]; f=f'{R}/low/{n}.blend'; o=f[:-6]+'_0.blend'
if not os.path.exists(o): shutil.copy(f,o)
S={'besouro_rochoso':dict(l=1,meio=[(-1.2,-.56),(-.8,-.53),(-.4,-.45),(0,-.39),(2.7,-.42)],dy=-.45,arfa=-5.3),
'besouro_luminoso':dict(l=1,meio=[(0,-.03)],tira=lambda c:(c[:,2]<.355)&(c[:,0]>.27)&(c[:,1]>.08)&(c[:,1]<.45+.25*(.36-c[:,2]))),
'besouro_cinzas':dict(l=-1,meio=[(0,0)],tira=lambda c:(c[:,1]<-.84)&(c[:,0]>np.interp(c[:,1],[-1.59,-1.39,-1.19,-.99,-.84],[-.36,-.33,-.26,-.19,-.13]))&(c[:,2]>.35)),
'escaravelho':dict(l=1,meio=[(-.9,0),(-.4,.04),(-.1,.08),(1.2,.08),(1.7,.02)],dy=-.2,arfa=-6),
'caranguejo':dict(l=1,meio=[(.4,-.1),(1.5,-.07),(3,-.05)],arfa=-12.5,dy=-1.2)}[n]
bpy.ops.wm.open_mainfile(filepath=o); C=bpy.data.objects['Corpo']; me=C.data; co=np.empty(len(me.vertices)*3); me.vertices.foreach_get('co',co); co=co.reshape(-1,3)
if 'arfa' in S: a=math.radians(S['arfa']); y,z=co[:,1].copy(),co[:,2].copy(); co[:,1]=y*math.cos(a)-z*math.sin(a); co[:,2]=y*math.sin(a)+z*math.cos(a)
m=np.array(S['meio']); co[:,0]-=np.interp(co[:,1],m[:,0],m[:,1])
fora=S['tira'](co) if 'tira' in S else np.zeros(len(co),bool)
me.vertices.foreach_set('co',co.astype('f').ravel()); me.update(); l=S['l']; T=sum(len(p.vertices)-2 for p in me.polygons)
bm=bmesh.new(); bm.from_mesh(me); bm.verts.ensure_lookup_table()
if fora.any():
    vs=[bm.verts[i] for i in np.flatnonzero(fora)]; bmesh.ops.delete(bm,geom=vs,context='VERTS')
g=bm.verts[:]+bm.edges[:]+bm.faces[:]; bmesh.ops.bisect_plane(bm,geom=g,plane_co=(0,0,0),plane_no=(-l,0,0),clear_outer=True,dist=.004)
for v in bm.verts:
    if abs(v.co.x)<.006: v.co.x=0
if fora.any():
    ed=[e for e in bm.edges if e.is_boundary and not (e.verts[0].co.x==0 and e.verts[1].co.x==0)]
    bmesh.ops.remove_doubles(bm,verts=list({v for e in ed for v in e.verts}),dist=1e-5); ed=[e for e in bm.edges if e.is_boundary and not (e.verts[0].co.x==0 and e.verts[1].co.x==0)]; uv=bm.loops.layers.uv[0]
    r=bmesh.ops.holes_fill(bm,edges=ed,sides=0); print('buracos fechados',len(r['faces']))
    for fc in r['faces']:                                                                # uv da tampa = perto dos vizinhos
        for lo in fc.loops:
            q=[x for x in lo.vert.link_loops if x.face not in r['faces']]
            if q: lo[uv].uv=q[0][uv].uv
        c=fc.loops[0][uv].uv.copy()
        for lo in fc.loops: lo[uv].uv=c+(lo[uv].uv-c)*.02 if (lo[uv].uv-c).length>.05 else lo[uv].uv
    bmesh.ops.triangulate(bm,faces=r['faces'])
bm.to_mesh(me); bm.free(); C.modifiers.clear(); bpy.context.view_layer.objects.active=C; C.select_set(True)
t=sum(len(p.vertices)-2 for p in me.polygons)
if t>4990: d=C.modifiers.new('d','DECIMATE'); d.ratio=4980/t; d.use_collapse_triangulate=True; bpy.ops.object.modifier_apply(modifier='d')
bm=bmesh.new(); bm.from_mesh(me)
for v in bm.verts:
    if abs(v.co.x)<.012 and any(e.is_boundary for e in v.link_edges): v.co.x=0
bm.to_mesh(me); bm.free(); d=C.modifiers.new('e','MIRROR'); d.use_axis=(True,False,False); d.use_mirror_merge=True; d.merge_threshold=.002; bpy.ops.object.modifier_apply(modifier='e')
co=np.empty(len(me.vertices)*3); me.vertices.foreach_get('co',co); co=co.reshape(-1,3); co[:,2]-=co[:,2].min(); co[:,1]+=S.get('dy',0)
if n=='besouro_luminoso':                                                                 # o que sobrou da coxa retirada encosta na barriga (secoes limpas vizinhas)
    zc=.55; q=(abs(co[:,0])>.13)&(co[:,1]>.055)&(co[:,1]<.30)&(co[:,2]<.475); an=np.arctan2(abs(co[:,0]),zc-co[:,2]); ra=np.hypot(co[:,0],zc-co[:,2]); lim=[]
    for a,b in ((-.02,.05),(.31,.40)):
        k=(co[:,1]>a)&(co[:,1]<b)&(co[:,2]<.475); g=np.radians(np.arange(0,86,6)); r_=np.array([np.median(ra[k&(abs(an-t)<np.radians(6))]) if (k&(abs(an-t)<np.radians(6))).sum()>1 else np.nan for t in g]); ok=~np.isnan(r_); print('secao',np.round(r_,2)); lim.append(np.interp(an,g[ok],r_[ok]))
    t=np.clip((co[:,1]-.05)/.25,0,1); lm=lim[0]*(1-t)+lim[1]*t; m=q&(ra>lm); f_=np.where(m,(lm+.012*np.clip((ra-lm)/.1,0,1))/np.maximum(ra,1e-6),1); co[:,0]*=f_; co[:,2]=zc-(zc-co[:,2])*f_; print('achatados',m.sum())
me.vertices.foreach_set('co',co.astype('f').ravel()); me.update()
for p in me.polygons: p.use_smooth=True
if n=='besouro_luminoso':                                                                 # textura da barriga lisa vizinha por cima do resto da coxa
    from mathutils.bvhtree import BVHTree; from mathutils import Vector as V; from mathutils.geometry import barycentric_transform as bt
    uv=me.uv_layers[0].data; alvo=[p for p in me.polygons if sum(m[i] for i in p.vertices)>=1]; si={p.index for p in alvo}; lim_=[p for p in me.polygons if .285<p.center.y<.40 and p.center.z<.475 and p.index not in si and len(p.vertices)==3]; vv=[v.co.copy() for v in me.vertices]; T_=BVHTree.FromPolygons(vv,[tuple(p.vertices) for p in lim_])
    for p in alvo:
        fv=lambda c:V((c.x,.30+(c.y-.055)*.38,c.z)); h=T_.find_nearest(fv(p.center)); t=lim_[h[2]]; a=[vv[i] for i in t.vertices]; b=[V((*uv[i].uv,0)) for i in t.loop_indices]
        for i,l_ in zip(p.vertices,p.loop_indices): uv[l_].uv=bt(fv(vv[i]),*a,*b)[:2]
    print('uv trocadas',len(alvo))
bpy.ops.wm.save_as_mainfile(filepath=f,compress=True); print('ESPELHO',n,'tris',T,'->',sum(len(p.vertices)-2 for p in me.polygons),co.min(0).round(2),co.max(0).round(2))
