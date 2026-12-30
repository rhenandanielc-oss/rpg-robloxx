"""Musgo pendurado (cartoes que caem sobre o corpo) + tufos deitados. blender -b ../Basilisco_rig.blend -P m8_musgo.py -- <tex> <saida.blend>"""
import bpy, sys, os, math, random, numpy as np
from mathutils import Vector as V, Quaternion as Q
from mathutils.bvhtree import BVHTree
from mathutils.kdtree import KDTree
A=sys.argv[sys.argv.index("--")+1:]; TEX,SAI=map(os.path.abspath,A[:2]); sc=bpy.context.scene; C=bpy.data.objects["Basilisco_Corpo"]; R=bpy.data.objects["Basilisco_Rig"]; me=C.data; rd=random.Random(11)
bv=BVHTree.FromPolygons([v.co[:] for v in me.vertices],[p.vertices[:] for p in me.polygons]); kd=KDTree(len(me.vertices)); [kd.insert(v.co,v.index) for v in me.vertices]; kd.balance(); gn=[g.name for g in C.vertex_groups]
TU=[(17,175,1002),(217,367,931),(410,551,1015),(596,743,959),(778,947,664),(983,1139,585),(1161,1336,368),(1362,1518,336)]; LONG,MED,CURT=(0,1,2,3),(4,5),(6,7); DN=V((0,0,-1))
VV,FF,UU,NN,WW=[],[],[],[],[]
def raio(y,z,s):
    for k in range(14):
        h=bv.ray_cast(V((9*s,y,z)),V((-s,0,0)))
        if h[0] is not None and abs(h[0].x)>0.25: return h[0],h[1]
        z-=0.15
    return None,None
def fio(p,n,L,tuf,osso,larg=1.25,deit=0.0,yaw=35,seg=4,giro=0,wm=.9):
    x0,x1,h=TU[tuf]; w=L*(x1-x0+14)/h*larg; raiz=.5 if deit<=0 else .62; t=V((0,0,1)).cross(n); t=t.normalized() if t.length>.15 else V((0,1,0)); t=Q(DN,math.radians(rd.uniform(-yaw,yaw)))@t
    d=(DN-n*DN.dot(n)); d=d.normalized() if d.length>.1 else (n*.4+DN).normalized(); d=Q(n,math.radians(giro))@d
    if deit>0: t=n.cross(d).normalized()
    q=p-n*0.03; b=len(VV); base={}
    for g in me.vertices[kd.find(p)[1]].groups: base[gn[g.group]]=g.weight
    base=dict(sorted(base.items(),key=lambda a:-a[1])[:3]); sm=sum(base.values()); base={k:v/sm for k,v in base.items()}
    for i in range(seg+1):
        f=i/seg; af=raiz if i==0 else 1.0
        for s_ in (-1,1): VV.append(q+t*(s_*w/2*af)); nn=(n*(1-.45*f)+V((0,0,.35))).normalized(); NN.append(nn); k=wm*f*f*(3-2*f)*(1-deit*.8); m={a:c*(1-k) for a,c in base.items()}; m[osso]=m.get(osso,0)+k; WW.append(m)
        if i<seg:
            q=q+d*(L/seg); d=(d*(.35 if deit<=0 else .95)+DN*(.65 if deit<=0 else .05)).normalized(); l,nl,_,ds=bv.find_nearest(q)
            if l is not None and ((q-l).dot(nl)<.05 or (deit>0)): q=l+nl*(.05+.03*i)
    nv=len(VV)-b; g=(VV[b+1]-VV[b]).cross(VV[b+2]-VV[b]); fora=g.dot(n)>0
    if deit<=0:                                            # fio solto: uma face para cada lado, com a normal virada (no Roblox a normal de costas vira reflexo branco)
        for k in range(nv): VV.append(VV[b+k]); nn=NN[b+k]-V((0,0,.35)); NN.append((-nn+V((0,0,.35))).normalized()); WW.append(dict(WW[b+k]))
    for i in range(seg):
        u=lambda k,s_:((x0-7 if s_<0 else x1+7)/1536,1-(k/seg*(h+4))/1024); a=b+i*2; f=[(a,u(i,-1)),(a+1,u(i,1)),(a+3,u(i+1,1)),(a+2,u(i+1,-1))]
        for lado in ((True,False) if deit<=0 else (True,)):
            q_=f if lado==fora else f[::-1]; FF.append(tuple(v+(0 if lado else nv) for v,_ in q_)); UU.append([w_ for _,w_ in q_])
LY=[-16.4,-16,-15.5,-15,-14.5,-14,-13.5,-13,-12.7,-12.4,-12.1,-11.6]; LZ=[6.45,6.45,6.44,6.43,6.42,6.35,6.28,6.22,6.15,6.03,5.97,5.96]; lin=lambda y:float(np.interp(y,LY,LZ))
def linha(pts,passo,fn):                                   # anda numa linha (y,z) e chama fn(y,z,t)
    P=[V((0,a,b)) for a,b in pts]; tot=sum((P[i+1]-P[i]).length for i in range(len(P)-1)); s=0
    while s<tot:
        r=s
        for i in range(len(P)-1):
            l=(P[i+1]-P[i]).length
            if r<=l: q=P[i].lerp(P[i+1],r/l); fn(q.y,q.z,s/tot); break
            r-=l
        s+=passo*rd.uniform(.75,1.25)
for s in (1,-1):
    l="E" if s>0 else "D"
    # barba do queixo: na lateral da mandibula e por baixo
    def queixo(y,z,t):
        p,n=raio(y,lin(y)-.42+rd.uniform(-.16,.1),s)
        if p: fio(p,n,rd.choice((.7,1.0,1.4,1.9))*(0.75+.45*math.sin(math.pi*min(1,t*1.15))),rd.choice(LONG),"MusgoQueixo",1.35)
    linha([(-15.75,0),(-11.9,0)],.15,queixo)
    for i in range(13):
        y=-15.4+i*.29; h=bv.ray_cast(V((s*rd.uniform(.05,.75),y,0)),V((0,0,1)))
        if h[0]: fio(h[0],V((s*.5,0,-.6)).normalized(),rd.uniform(.8,1.5),rd.choice(LONG),"MusgoQueixo",1.35,yaw=80)
    # bochecha e pescoco: manto comprido
    def pesc(y,z,t):
        for zz in (z,z-.8,z-1.5):
            if rd.random()<.24: continue
            p,n=raio(y,zz+rd.uniform(-.45,.35),s)
            if p: fio(p,n,rd.choice((.9,1.3,1.8,2.3,3.1))*rd.uniform(.85,1.15),rd.choice(LONG+MED),"MusgoPescoco"+l,1.35,seg=5)
    linha([(-12.0,6.9),(-11.0,6.6),(-10.2,6.0),(-9.0,5.8)],.30,pesc)
    linha([(-11.9,5.5),(-10.6,5.0),(-9.7,4.7)],.24,lambda y,z,t:(lambda pn: pn[0] and fio(pn[0],pn[1],rd.uniform(1.2,2.2),rd.choice(LONG),"MusgoPescoco"+l,1.3))(raio(y,z,s)))
    # ombro: sai do dorso, passa atras da pata e desce
    def omb(y,z,t):
        p,n=raio(y,z+rd.uniform(-.2,.2),s)
        if p: fio(p,n,rd.uniform(1.4,2.7),rd.choice(LONG+MED),"MusgoOmbro"+l,1.35,seg=5)
    linha([(-7.7,7.2),(-7.2,7.0),(-6.5,6.5),(-6.0,5.6),(-5.6,4.6)],.21,omb); linha([(-7.6,6.6),(-6.6,5.8),(-6.1,4.6)],.34,omb)
    # quadril e lateral da cauda
    def quad(y,z,t):
        p,n=raio(y,z+rd.uniform(-.2,.2),s); L=np.interp(y,[-1.2,1.5,4,8,12,16],[2.3,2.1,1.9,1.35,.8,.4])*rd.uniform(.7,1.15)
        if p: fio(p,n,L,rd.choice(LONG+MED) if y<9 else rd.choice(MED),("MusgoQuadril"+l) if y<3.6 else ("MusgoCauda1" if y<8.6 else "MusgoCauda2"),1.35)
    linha([(-1.25,4.3),(-1.0,5.4),(-.4,6.3),(.7,6.9),(2.0,6.6),(3.5,6.0),(6,5.2),(9,4.6),(12,4.1),(15.3,3.55)],.21,quad); linha([(2.6,5.4),(5,4.6),(8,4.1),(12,3.75)],.34,quad)
    # barriga
    def bar(y,z,t):
        h=bv.ray_cast(V((s*rd.uniform(.5,1.5),y,0)),V((0,0,1)))
        if h[0] and h[0].z<4: fio(h[0],V((s*.6,0,-.6)).normalized(),rd.uniform(.45,1.0),rd.choice(MED+LONG),"MusgoBarriga",1.4,yaw=80,seg=3)
    linha([(-6.8,0),(-.6,0)],.3,bar)
    # tufos deitados (almofada de musgo) nas mesmas regioes
    def tapete(y0,y1,z0,z1,n_,osso,L0,L1,forma=None):
        for _ in range(n_):
            y,z=rd.uniform(y0,y1),rd.uniform(z0,z1)
            if forma and not forma(y,z): continue
            p,n=raio(y,z,s)
            if p and n.x*s>.05: fio(p,n,rd.uniform(L0,L1),rd.choice(CURT),osso,1.25,deit=1,seg=2,giro=rd.uniform(-55,55))
    tapete(-12.2,-8.9,4.9,7.3,64,"MusgoPescoco"+l,.45,.9,lambda y,z:z<7.3-max(0,y+11.2)*.75); tapete(-7.9,-5.7,5.4,7.4,46,"MusgoOmbro"+l,.45,.85,lambda y,z:z>5.4+(-5.7-y)*.45); tapete(-1.2,3.4,5.5,7.0,46,"MusgoQuadril"+l,.45,.8); tapete(3.4,10,4.1,5.7,50,"MusgoCauda1",.35,.65,lambda y,z:z>5.35-(y-3.4)*.2)
m=bpy.data.meshes.new("Basilisco_Musgo"); m.from_pydata([v[:] for v in VV],[],FF); u=m.uv_layers.new(name="UV"); k=0
for f in UU:
    for q in f: u.data[k].uv=q; k+=1
for p in m.polygons: p.use_smooth=True
m.normals_split_custom_set_from_vertices([n[:] for n in NN]); o=bpy.data.objects.new("Basilisco_Musgo",m); sc.collection.objects.link(o)
from collections import defaultdict
gs=defaultdict(list)
for i,w in enumerate(WW):
    for a,b in w.items():
        if b>.004: gs[a].append((i,b))
for b in R.data.bones: g=o.vertex_groups.new(name=b.name); [g.add([i],w,"REPLACE") for i,w in gs.get(b.name,[])]
o.parent=R; md=o.modifiers.new("Rig","ARMATURE"); md.object=R
i=bpy.data.images.load(os.path.join(TEX,"T_Basilisco_musgo.png")); i.pack(); mt=bpy.data.materials.new("M_Musgo"); mt.use_nodes=True; mt.use_backface_culling=True; nt=mt.node_tree; t=nt.nodes.new("ShaderNodeTexImage"); t.image=i; b=nt.nodes["Principled BSDF"]; nt.links.new(t.outputs[0],b.inputs["Base Color"]); nt.links.new(t.outputs[1],b.inputs["Alpha"]); b.inputs["Roughness"].default_value=.85; b.inputs["Specular IOR Level"].default_value=.2; m.materials.append(mt)
ci=bpy.data.images.load(os.path.join(TEX,"T_Basilisco_cor_jogo.png")); ci.pack(); bpy.data.materials["M_Basilisco"].node_tree.nodes["cor"].image=ci
print("FIOS",len(FF)and sum(1 for _ in UU),"tris",len(FF)*2); bpy.ops.wm.save_as_mainfile(filepath=SAI); print("OK")
