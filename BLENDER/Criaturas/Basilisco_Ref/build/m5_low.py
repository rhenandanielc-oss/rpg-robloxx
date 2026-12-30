"""ALTA -> metade +X, pesos de projecao, LOW simetrica, bake cor/normal/rugosidade. blender -b ../Basilisco_m2_alta.blend -P m5_low.py -- <tex_dir> <saida.blend> [tris] [res]"""
import bpy, bmesh, sys, os, math, time, numpy as np
from mathutils import Vector as V, Matrix
from mathutils.bvhtree import BVHTree
A=sys.argv[sys.argv.index("--")+1:]; TEX,SAI=os.path.abspath(A[0]),os.path.abspath(A[1]); TRIS=int(A[2]) if len(A)>2 else 18400; RES=int(A[3]) if len(A)>3 else 2048
t0=time.time(); sc=bpy.context.scene; hi=bpy.data.objects["Basilisco_ALTA"]; hi.data.name="alta"
def log(*a): print("[%.0fs]"%(time.time()-t0),*a,flush=True)
bv=BVHTree.FromObject(hi,bpy.context.evaluated_depsgraph_get())
# metade
bm=bmesh.new(); bm.from_mesh(hi.data); bmesh.ops.remove_doubles(bm,verts=bm.verts,dist=0.0004)
bmesh.ops.bisect_plane(bm,geom=bm.verts[:]+bm.edges[:]+bm.faces[:],plane_co=(0,0,0),plane_no=(1,0,0),clear_inner=True,dist=0.0005)
bm.to_mesh(hi.data); bm.free(); me=hi.data; n=len(me.vertices); log("metade",n)
co=np.empty(n*3); me.vertices.foreach_get("co",co); co=co.reshape(-1,3); nr=np.empty(n*3); me.vertex_normals.foreach_get("vector",nr); nr=nr.reshape(-1,3)
# cor do Meshy por vertice (para achar as cristas)
im=bpy.data.images["Image_0"]; W,H=im.size; px=np.empty(W*H*4,'f'); im.pixels.foreach_get(px); px=px.reshape(H,W,4)
uv=np.empty(len(me.loops)*2); me.uv_layers[0].data.foreach_get("uv",uv); uv=uv.reshape(-1,2); vi=np.empty(len(me.loops),int); me.loops.foreach_get("vertex_index",vi)
c=np.zeros((n,3)); c[vi]=px[np.clip((uv[:,1]*H).astype(int),0,H-1),np.clip((uv[:,0]*W).astype(int),0,W-1),:3]
lar=(c[:,0]>0.22)&(c[:,0]-c[:,2]>0.16)&(c[:,0]>c[:,1]*1.25)
x,y,z=co.T; PX=(y+17)*64; PY=(11.5-z)*64
topo=np.interp(PX,[380,480,640,812,1000,1110,1268,1345,1435,1535,1640,1724,1793,1908,2036,2110],[222,262,300,312,318,304,346,392,422,448,460,472,482,496,510,530])
barb=((PY<topo-10)&(x>0.42)&(PX>385)&(PX<860))|((PY<topo)&(PX>1105)&(x<0.45)) | (lar&(PX>385)&(PX<870)&(PY<335)) | (lar&(PX>1100)&(PY<topo+14))
log("barbatanas",barb.sum())
# visibilidade
def vis(d):
    d=V(d); o=np.zeros(n,bool); ok=(nr@np.array(d))>0.08
    for i in np.where(ok)[0]: o[i]=bv.ray_cast(V(co[i]+nr[i]*0.03)+d*0.02,d,40)[0] is None
    return o
vL,vF,vC,vT=vis((1,0,0)),vis((0,-1,0)),vis((0,1,0)),vis((0,0,1)); log("visibilidade")
def im_np(p): 
    from PIL import Image
    return np.asarray(Image.open(p).convert("RGB")).astype(float)/255
try: im_np
except Exception: pass
def le(p):
    i=bpy.data.images.load(os.path.join(TEX,p)); w,h=i.size; a=np.empty(w*h*4,'f'); i.pixels.foreach_get(a); return i,a.reshape(h,w,4)[::-1]
iL,aL=le("proj_lado.png"); iF,aF=le("proj_frente.png"); iC,aC=le("proj_costas.png"); temT=os.path.exists(os.path.join(TEX,"proj_topo.png"))
if temT: iT,aT=le("proj_topo.png")
def am(a,u,v): return a[np.clip(v.astype(int),0,a.shape[0]-1),np.clip(u.astype(int),0,a.shape[1]-1),:3]
def eh_lar(k): return (k[:,0]>0.5)&(k[:,0]-k[:,2]>0.33)
cL=am(aL,PX,PY); e=6 
hd=PX<330; ex=6.0
nx,ny,nz=nr.T; f=lambda a:np.maximum(a,0)**ex
wL=f(nx)*vL*1.7; wL=np.where(eh_lar(cL)&~barb,0,wL)
u=(x+6)*64; cF=am(aF,u,PY); wF=f(-ny)*vF*np.where((PX<620),np.where((PX>300)&(PY>330),2.2,1),0.0); wF=np.where((eh_lar(cF))|((y>5.5)&(z<4.5)),0,wF)
cC=am(aC,(-x+6)*64,PY); wC=f(ny)*vC; wC=np.where(eh_lar(cC)|(PX<1000),0,wC)*0.8
wT=f(nz)*vT*(1.0 if temT else 0)
if temT: cT=am(aT,(17-y)*64,(6-x)*64); wT=np.where(eh_lar(cT)&~barb,0,wT)
olho=((PX-238)**2+(PY-269)**2<60**2)&(x>0.6); wF=np.where(olho,wF*0.05,wF); wT=np.where(olho,wT*0.05,wT)
wL=np.where(barb,np.maximum(np.abs(nx),0.25),wL); [None for _ in ()]
for w in (wF,wC,wT): w[barb]*=0.02
g=(np.maximum(np.abs(nx),0)**3, np.abs(ny)**3, np.maximum(-nz,0)**3, np.maximum(nz,0)**3); s=wL+wF+wC+wT; falta=np.clip(1-s*2.2,0,1)
pes=(z<1.0); fyz=g[0]*falta; fxz=g[1]*falta; fxyb=g[2]*falta; fxyc=g[3]*falta
orel=barb&(PX>470)&(PX<610)&(PY>255); P=np.stack([wL,wF,wC,wT,fyz,fxz,fxyb,fxyc],1)+1e-6; P[barb,4:]=0; P[orel]=1e-9
# suaviza os pesos na malha (2 passadas) para nao aparecer emenda
ed=np.empty(len(me.edges)*2,int); me.edges.foreach_get("vertices",ed); ed=ed.reshape(-1,2)
for _ in range(3):
    ac=P.copy(); k=np.ones(n); m=~(barb[ed[:,0]]^barb[ed[:,1]]); E=ed[m]
    np.add.at(ac,E[:,0],P[E[:,1]]); np.add.at(ac,E[:,1],P[E[:,0]]); np.add.at(k,E[:,0],1); np.add.at(k,E[:,1],1); P=ac/k[:,None]
P/=P.sum(1,keepdims=True); log("pesos medios",P.mean(0).round(3))
for nm,q in (("PA",P[:,:4]),("PB",P[:,4:])):
    a=me.attributes.new(nm,"FLOAT_COLOR","POINT"); a.data.foreach_set("color",q.astype('f').ravel())
oo=me.attributes.new("orel","FLOAT","POINT"); oo.data.foreach_set("value",orel.astype('f')); uvn=me.uv_layers[0].name
bb=me.attributes.new("barb","FLOAT","POINT"); bb.data.foreach_set("value",barb.astype('f'))
# material de projecao
mt=bpy.data.materials.new("Proj"); mt.use_nodes=True; nt=mt.node_tree; L=nt.links; nt.nodes.clear()
N=lambda t,**k:(lambda q:[setattr(q,a,b) for a,b in k.items()] and q or q)(nt.nodes.new(t))
def comb(a,b): q=N("ShaderNodeCombineXYZ"); L.new(a,q.inputs[0]); L.new(b,q.inputs[1]); return q.outputs[0]
def mat(op,a,b): 
    q=N("ShaderNodeMath",operation=op); 
    for i,v in ((0,a),(1,b)): 
        if isinstance(v,(int,float)): q.inputs[i].default_value=v
        else: L.new(v,q.inputs[i])
    return q.outputs[0]
geo=N("ShaderNodeNewGeometry"); sp=N("ShaderNodeSeparateXYZ"); L.new(geo.outputs["Position"],sp.inputs[0]); X,Y,Z=sp.outputs
uy=mat("DIVIDE",mat("ADD",Y,17),34); vz=mat("DIVIDE",mat("ADD",Z,0.5),12)
def tile(name,img,box):                 # recorte -> imagem propria com repeticao espelhada
    a=(aL if img=="L" else aF)[box[1]:box[3],box[0]:box[2]][::-1]; h,w=a.shape[:2]; i=bpy.data.images.new(name,w,h); q=np.ones((h,w,4),'f'); q[...,:3]=a[...,:3]; i.pixels.foreach_set(q.ravel()); i.pack(); return i,w,h
def tx(img,vec,ext="EXTEND"): q=N("ShaderNodeTexImage",image=img,extension=ext,interpolation="Cubic"); L.new(vec,q.inputs[0]); return q.outputs[0]
def ttx(t,a,b): return tx(t[0],comb(mat("MULTIPLY",a,64/t[1]),mat("MULTIPLY",b,64/t[2])),"MIRROR")
perna=tile("t_perna","L",(520,430,600,640)); barr=tile("t_barriga","L",(660,505,1010,570)); cost=tile("t_costas","L",(690,345,1000,440))
cores=[tx(iL,comb(uy,vz)),tx(iF,comb(mat("DIVIDE",mat("ADD",X,6),12),vz)),tx(iC,comb(mat("DIVIDE",mat("SUBTRACT",6,X),12),vz)),
       tx(iT,comb(mat("DIVIDE",mat("SUBTRACT",17,Y),34),mat("DIVIDE",mat("ADD",X,6),12))) if temT else ttx(cost,Y,X), ttx(perna,Y,Z),ttx(perna,X,Z),ttx(barr,Y,X),ttx(cost,Y,X)]
at=[]
for nm in ("PA","PB"):
    q=N("ShaderNodeAttribute",attribute_name=nm); s_=N("ShaderNodeSeparateColor"); L.new(q.outputs["Color"],s_.inputs[0]); at+=[s_.outputs[0],s_.outputs[1],s_.outputs[2],q.outputs["Alpha"]]
soma=None
for cc,w in zip(cores,at):
    q=N("ShaderNodeVectorMath",operation="SCALE"); L.new(cc,q.inputs[0]); L.new(w,q.inputs["Scale"])
    if soma is None: soma=q.outputs[0]
    else: r=N("ShaderNodeVectorMath",operation="ADD"); L.new(soma,r.inputs[0]); L.new(q.outputs[0],r.inputs[1]); soma=r.outputs[0]
om=N("ShaderNodeAttribute",attribute_name="orel"); mx=N("ShaderNodeMix",data_type="RGBA"); uvm=N("ShaderNodeUVMap",uv_map=uvn); mi=N("ShaderNodeTexImage",image=im); L.new(uvm.outputs[0],mi.inputs[0]); L.new(om.outputs["Fac"],mx.inputs[0]); L.new(soma,mx.inputs[6]); L.new(mi.outputs[0],mx.inputs[7]); soma=mx.outputs[2]
bw=N("ShaderNodeRGBToBW"); L.new(soma,bw.inputs[0]); hgt=mat("POWER",bw.outputs[0],0.5)
ba=N("ShaderNodeAttribute",attribute_name="barb")
bump=N("ShaderNodeBump"); bump.inputs["Strength"].default_value=0.85; bump.inputs["Distance"].default_value=0.16; L.new(hgt,bump.inputs["Height"])
bs=N("ShaderNodeBsdfPrincipled"); L.new(soma,bs.inputs["Base Color"]); L.new(bump.outputs[0],bs.inputs["Normal"])
ro=mat("SUBTRACT",0.86,mat("MULTIPLY",hgt,0.42)); L.new(ro,bs.inputs["Roughness"])
em=N("ShaderNodeEmission"); L.new(soma,em.inputs[0]); em2=N("ShaderNodeEmission"); L.new(ro,em2.inputs[0]); out=N("ShaderNodeOutputMaterial"); L.new(bs.outputs[0],out.inputs[0])
# LOW
lo=hi.copy(); lo.data=me.copy(); lo.name="Basilisco_Corpo"; sc.collection.objects.link(lo); lm=lo.data
for a in ("PA","PB","barb","orel"): lm.attributes.remove(lm.attributes[a])
bm=bmesh.new(); bm.from_mesh(lm); bmesh.ops.remove_doubles(bm,verts=bm.verts,dist=0.004); bm.to_mesh(lm); bm.free()
nv=len(lm.vertices); q=np.empty(nv*3); lm.vertices.foreach_get("co",q); q=q.reshape(-1,3); py=(q[:,1]+17)*64; pz=(11.5-q[:,2])*64
imp=((py<340)|(q[:,2]<1.3)|(np.interp(py,[380,480,640,812,1000,1110,1268,1435,1640,1793,1908,2036,2110],[222,262,300,312,318,304,346,422,460,482,496,510,530])>pz))
vg=lo.vertex_groups.new(name="fino"); vg.add([int(i) for i in np.where(~imp)[0]],1.0,"REPLACE"); vg.add([int(i) for i in np.where(imp)[0]],0.55,"REPLACE")
hi.data.materials.clear(); hi.data.materials.append(mt)
T=sum(len(p.vertices)-2 for p in lm.polygons); dc=lo.modifiers.new("D","DECIMATE"); dc.ratio=TRIS/2/T; dc.use_collapse_triangulate=True; dc.vertex_group="fino"; dc.vertex_group_factor=1.0
for o in sc.objects: o.select_set(False)
bpy.context.view_layer.objects.active=lo; lo.select_set(True); bpy.ops.object.modifier_apply(modifier="D")
bm=bmesh.new(); bm.from_mesh(lm)
for v in bm.verts:
    if v.is_boundary and abs(v.co.x)<0.12: v.co.x=0
bmesh.ops.dissolve_degenerate(bm,dist=0.002,edges=bm.edges[:]); bmesh.ops.triangulate(bm,faces=[f_ for f_ in bm.faces if len(f_.verts)>3]); bm.to_mesh(lm); bm.free(); lm=lo.data
log("LOW metade tris",len(lm.polygons)); lo.vertex_groups.clear()
while lm.uv_layers: lm.uv_layers.remove(lm.uv_layers[0])
lm.uv_layers.new(name="UV")
# ilhas grandes: cada face vai para uma de 6 direcoes, com votacao dos vizinhos; costuras so entre grupos
bm=bmesh.new(); bm.from_mesh(lm); bm.faces.ensure_lookup_table(); F_=bm.faces; nf=len(F_)
D6=np.array([[1,0,0],[-1,0,0],[0,-1,0],[0,1,0],[0,0,1],[0,0,-1]],float); fn=np.array([f_.normal[:] for f_ in F_]); fa=np.array([f_.calc_area() for f_ in F_]); fc=np.array([f_.calc_center_median()[:] for f_ in F_])
viz=[[g.index for e_ in f_.edges for g in e_.link_faces if g is not f_] for f_ in F_]
sc_=np.maximum(fn@D6.T,0)**1.5*np.array([1.25,1,.8,.8,1,1]); un=sc_*fa[:,None]; lab=un.argmax(1)
for it in range(25):
    sm=un*0.9
    for i in range(nf):
        for j in viz[i]: sm[i,lab[j]]+=fa[j]*0.55+0.004
    sm[(fn@D6.T)<-0.15]=-1; lab=sm.argmax(1)
def comps():
    cp=-np.ones(nf,int); k=0; tam=[]
    for i in range(nf):
        if cp[i]>=0: continue
        st=[i]; cp[i]=k; q=0
        while st:
            a_=st.pop(); q+=1
            for j in viz[a_]:
                if cp[j]<0 and lab[j]==lab[a_]: cp[j]=k; st.append(j)
        tam.append(q); k+=1
    return cp,np.array(tam)
for _ in range(6):
    cp,tam=comps(); mu=0
    for k in np.where(tam<26)[0]:
        fs=np.where(cp==k)[0]; ct={}
        for i in fs:
            for j in viz[i]:
                if cp[j]!=k: ct[lab[j]]=ct.get(lab[j],0)+1
        if ct: lab[fs]=max(ct,key=ct.get); mu+=1
    if not mu: break
lab=lab+10*np.digitize(fc[:,1],[-9.2,-1.2,6.8,11.5])      # corta o comprimento em pedacos: a ilha de 32 studs mandava na escala de tudo
for _ in range(4):
    cp,tam=comps(); mu=0
    for k in np.where(tam<20)[0]:
        fs=np.where(cp==k)[0]; ct={}
        for i in fs:
            for j in viz[i]:
                if cp[j]!=k: ct[lab[j]]=ct.get(lab[j],0)+1
        if ct: lab[fs]=max(ct,key=ct.get); mu+=1
    if not mu: break
cp,tam=comps(); print("ILHAS",len(tam),"menores que 26:",(tam<26).sum())
for e_ in bm.edges: e_.seam=bool(len(e_.link_faces)<2 or cp[e_.link_faces[0].index]!=cp[e_.link_faces[1].index])
bm.to_mesh(lm); bm.free()
bpy.ops.object.mode_set(mode="EDIT"); bpy.ops.mesh.select_all(action="SELECT"); bpy.ops.uv.unwrap(method="ANGLE_BASED",margin=0.001)
bpy.ops.uv.minimize_stretch(iterations=30); bpy.ops.uv.average_islands_scale(); bpy.ops.object.mode_set(mode="OBJECT")
q=np.empty(len(lm.loops)*2); lm.uv_layers[0].data.foreach_get("uv",q); q=q.reshape(-1,3,2); ar=0.5*np.abs(np.cross(q[:,1]-q[:,0],q[:,2]-q[:,0])); ks=len(tam); ra=np.array([ar[cp==k].sum()/max(fa[cp==k].sum(),1e-6) for k in range(ks)]); md=np.median(np.repeat(ra,tam))
for k in range(ks):
    f_=math.sqrt(md/max(ra[k],1e-9))
    if f_<0.85 or f_>1.18: m_=cp==k; c0=q[m_].reshape(-1,2).mean(0); q[m_]=(q[m_]-c0)*f_+c0; print("ilha",k,"escala",round(f_,2))
lm.uv_layers[0].data.foreach_set("uv",q.ravel()); bpy.ops.object.mode_set(mode="EDIT"); bpy.ops.mesh.select_all(action="SELECT"); bpy.ops.uv.select_all(action="SELECT")
bpy.ops.uv.pack_islands(margin=0.0015,rotate=True,rotate_method="ANY",shape_method="CONCAVE",margin_method="FRACTION")
bpy.ops.object.mode_set(mode="OBJECT")
for p in lm.polygons: p.use_smooth=True
uv=np.empty(len(lm.loops)*2); lm.uv_layers[0].data.foreach_get("uv",uv); uv=uv.reshape(-1,3,2); print("UV area usada %.2f"%(0.5*np.abs(np.cross(uv[:,1]-uv[:,0],uv[:,2]-uv[:,0])).sum()))
mm=bpy.data.materials.new("M_Basilisco"); mm.use_nodes=True; lm.materials.clear(); lm.materials.append(mm); k=mm.node_tree; b=k.nodes["Principled BSDF"]; I={}
for nm,cs in (("cor","sRGB"),("normal","Non-Color"),("rug","Non-Color")):
    i=bpy.data.images.new("T_Basilisco_"+nm,RES,RES,float_buffer=nm=="normal"); i.colorspace_settings.name=cs; d=k.nodes.new("ShaderNodeTexImage"); d.image=i; d.name=nm; I[nm]=i
k.links.new(k.nodes["cor"].outputs[0],b.inputs["Base Color"]); k.links.new(k.nodes["rug"].outputs[0],b.inputs["Roughness"]); nm_=k.nodes.new("ShaderNodeNormalMap"); k.links.new(k.nodes["normal"].outputs[0],nm_.inputs["Color"]); k.links.new(nm_.outputs[0],b.inputs["Normal"])
sc.render.engine="CYCLES"; sc.cycles.samples=4; pr=bpy.context.preferences.addons["cycles"].preferences
for t in ("OPTIX","CUDA"):
    try:
        pr.compute_device_type=t; pr.get_devices()
        if any(d.type==t for d in pr.devices): [setattr(d,"use",True) for d in pr.devices]; sc.cycles.device="GPU"; print("GPU",t); break
    except Exception: pass
sc.render.bake.use_selected_to_active=True; sc.render.bake.cage_extrusion=0.07; sc.render.bake.max_ray_distance=0.3; sc.render.bake.margin=6; hi.select_set(True); lo.select_set(True); bpy.context.view_layer.objects.active=lo
def bk(nm,tipo,sh,**kw):
    L.new(sh.outputs[0],out.inputs[0]); [setattr(d,"select",False) for d in k.nodes]; k.nodes[nm].select=True; k.nodes.active=k.nodes[nm]; bpy.ops.object.bake(type=tipo,**kw); i=I[nm]; i.filepath_raw=os.path.join(TEX,f"T_Basilisco_{nm}_{RES}.png"); i.file_format="PNG"; i.save(); log("bake",nm)
bk("cor","EMIT",em); bk("rug","EMIT",em2); bk("normal","NORMAL",bs,normal_space="TANGENT")
bpy.data.objects.remove(hi,do_unlink=True)
# espelha
m=lo.modifiers.new("M","MIRROR"); m.use_axis=(True,False,False); m.use_clip=True; m.merge_threshold=0.004; bpy.ops.object.modifier_apply(modifier="M")
for i in list(bpy.data.images):
    if i.users==0: bpy.data.images.remove(i)
for i in I.values(): i.pack()
bpy.ops.outliner.orphans_purge(do_recursive=True); print("LOW total tris",len(lo.data.polygons),"verts",len(lo.data.vertices)); bpy.ops.wm.save_as_mainfile(filepath=SAI); log("SALVO")
