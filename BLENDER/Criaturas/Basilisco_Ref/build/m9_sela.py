"""Sela do Meshy vestida no dorso: cada ponto vai para (posicao ao longo das costas, angulo em volta do tronco, espessura) e e refeito sobre o corpo de verdade.
blender -b Basilisco_completo_v2.blend -P build/m9_sela.py -- sela/sela/sela.glb <saida.blend>"""
import bpy, sys, os, math, numpy as np
from mathutils import Vector as V
from mathutils.bvhtree import BVHTree
from mathutils.kdtree import KDTree
A=[os.path.abspath(a) for a in sys.argv[sys.argv.index("--")+1:]]; sc=bpy.context.scene; C=bpy.data.objects["Basilisco_Corpo"]; R=bpy.data.objects["Basilisco_Rig"]; me=C.data
Y0,Y1,ZC=-4.65,-0.35,4.45; ESP=2.55; FOLGA=.10                     # frente e fim da sela no dorso, eixo do tronco, escala da espessura, folga
bv=BVHTree.FromPolygons([v.co[:] for v in me.vertices],[p.vertices[:] for p in me.polygons]); NA,NY=61,41; ang=np.linspace(-math.pi,math.pi,NA); ys=np.linspace(Y0-.8,Y1+.8,NY)
G=np.zeros((NY,NA))
for i,y in enumerate(ys):
    for j,a in enumerate(ang):
        d=V((math.sin(a),0,math.cos(a))); r=0; o=V((0,y,ZC))+d*7; h=bv.ray_cast(o,-d)
        while h[0] is not None:
            rr=(h[0]-V((0,y,ZC))).dot(d)
            if rr<4.2 and abs(h[0].x)<3.1: r=max(r,rr); break        # passa por cima das patas
            h=bv.ray_cast(h[0]-d*.02,-d)
        G[i,j]=r
for j,a in enumerate(ang):
    if abs(a)<1.0: G[:,j]=np.where(G[:,j]*math.cos(a)>2.25,2.25/math.cos(a),G[:,j])
G[G<1]=np.nan
for i in range(NY):
    k=np.isfinite(G[i]); G[i]=np.interp(ang,ang[k],G[i][k])
def alisa(M,n,cresce):
    for _ in range(n):
        P=np.pad(M,1,mode="edge"); viz=np.stack([P[1+a:P.shape[0]-1+a or None,1+b:P.shape[1]-1+b or None] for a in(-1,0,1) for b in(-1,0,1)]); M=np.maximum(M,viz.mean(0)) if cresce else viz.mean(0)
    return M
G=alisa(alisa(G,10,True),4,False)
def rc(y,a):                                                   # raio do tronco (alisado) no ponto
    fi=np.clip((y-ys[0])/(ys[1]-ys[0]),0,NY-1.001); fj=np.clip((a+math.pi)/(ang[1]-ang[0]),0,NA-1.001); i,j=int(fi),int(fj); u,v=fi-i,fj-j
    return G[i,j]*(1-u)*(1-v)+G[i+1,j]*u*(1-v)+G[i,j+1]*(1-u)*v+G[i+1,j+1]*u*v
# ---------------------------------------------------------------- a sela
antes=set(bpy.data.objects); bpy.ops.import_scene.gltf(filepath=A[0]); S=[o for o in bpy.data.objects if o not in antes and o.type=="MESH"][0]; [bpy.data.objects.remove(o) for o in list(bpy.data.objects) if o not in antes and o is not S]
S.parent=None; S.matrix_world.identity(); S.name="Basilisco_Sela"; S.data.name="Basilisco_Sela"; co=np.array([v.co[:] for v in S.data.vertices])
P=np.stack([-co[:,1],co[:,0],co[:,2]],1)                        # frente da sela para -Y
P[:,0]-=(P[:,0].max()+P[:,0].min())/2; zc=-.30; th=np.arctan2(P[:,0],P[:,2]-zc); rr=np.hypot(P[:,0],P[:,2]-zc); ty=(P[:,1]-P[:,1].min())/(P[:,1].max()-P[:,1].min())
bt=np.linspace(-2.2,2.2,45); ri=np.full(45,np.nan); corpo=(ty>.06)&(ty<.96)
for k in range(45):
    q=rr[corpo&(np.abs(th-bt[k])<.075)]
    if len(q)>3: ri[k]=np.percentile(q,2)
k=np.isfinite(ri); ri=np.interp(bt,bt[k],ri[k]); ri=np.convolve(np.pad(ri,3,mode="edge"),np.ones(7)/7,"valid"); print("RAIO DE DENTRO",np.round(ri[::6],2))
lim=1.62; novo=[]
for i in range(len(P)):
    y=Y0+ty[i]*(Y1-Y0); a=th[i]; e=max(0,rr[i]-np.interp(a,bt,ri))*ESP; av=max(-lim,min(lim,a)); r=rc(y,av)+FOLGA+e; p=V((math.sin(av)*r,y,ZC+math.cos(av)*r))
    if abs(a)>lim: p.z-=(abs(a)-lim)*rr[i]*ESP*1.0              # estribo: pende reto, sem entrar na barriga
    novo.append(p)
for v,p in zip(S.data.vertices,novo): v.co=p
# cilhas: duas correias por baixo da barriga, com o couro da propria sela
im=[n.image for n in S.data.materials[0].node_tree.nodes if n.type=="TEX_IMAGE" and n.image and any(l.to_socket.name=="Base Color" for l in n.outputs[0].links)][0]; W,H=im.size; px=np.array(im.pixels[:]).reshape(H,W,4)[::8,::8,:3]
sm=px.copy(); alvo=np.array((.055,.032,.022)); lin=np.where(px<=.04045,px/12.92,((px+.055)/1.055)**2.4); d=np.abs(px-np.array((.26,.17,.13))).sum(2); from_=np.ones((9,9))/81
D=np.pad(d,4,mode="edge"); acc=sum(D[a:a+d.shape[0],b:b+d.shape[1]] for a in range(9) for b in range(9)); j,i=np.unravel_index(acc.argmin(),acc.shape); uv0=((i*8+4)/W,(j*8+4)/H); print("COURO",uv0,px[j,i])
vs=[];fs=[];uvs=[]
for y in (Y0+.95,Y1-1.35):
    n=28; b=len(vs); amax=1.45
    for t in range(n+1):
        a=amax+(2*math.pi-2*amax)*t/n; aa=(a+math.pi)%(2*math.pi)-math.pi; r=rc(y,aa)+.07
        for s_,rrx in ((-1,0),(-1,.10),(1,.10),(1,0)): vs.append(V((math.sin(a)*(r+rrx),y+s_*.24,ZC+math.cos(a)*(r+rrx))))
    for t in range(n):
        for k in range(3): q=b+t*4+k; fs.append((q,q+4,q+5,q+1)); uvs.append([(uv0[0]+.012*x,uv0[1]+.012*z) for x,z in((k/3,t%2),(k/3,1-t%2),((k+1)/3,1-t%2),((k+1)/3,t%2))])
m=bpy.data.meshes.new("cilha"); m.from_pydata(vs,[],fs); m.materials.append(S.data.materials[0]); ul=m.uv_layers.new(name=S.data.uv_layers[0].name)
for p in m.polygons:
    for l,u in zip(p.loop_indices,uvs[p.index]): ul.data[l].uv=u
o=bpy.data.objects.new("cilha",m); sc.collection.objects.link(o); bpy.ops.object.select_all(action="DESELECT"); o.select_set(True); bpy.context.view_layer.objects.active=o; bpy.ops.object.mode_set(mode="EDIT"); bpy.ops.mesh.select_all(action="SELECT"); bpy.ops.mesh.normals_make_consistent(inside=False); bpy.ops.object.mode_set(mode="OBJECT")
S.select_set(True); bpy.context.view_layer.objects.active=S; bpy.ops.object.join()
# pesos: so ossos do tronco, media dos vizinhos do corpo
gn=[g.name for g in C.vertex_groups]; T={"Pelve","Coluna1","Coluna2","Peito"}; L=[v for v in me.vertices if any(gn[g.group] in T and g.weight>.3 for g in v.groups)]; kd=KDTree(len(L)); [kd.insert(v.co,i) for i,v in enumerate(L)]; kd.balance()
g={n:S.vertex_groups.new(name=n) for n in sorted(T)}
for v in S.data.vertices:
    w={}
    for _,i,ds in kd.find_n(v.co,24):
        for q in L[i].groups:
            if gn[q.group] in T: w[gn[q.group]]=w.get(gn[q.group],0)+q.weight/(.3+ds)
    s=sum(w.values()); [g[n].add([v.index],x/s,"REPLACE") for n,x in w.items() if x/s>.01]
S.parent=R; md=S.modifiers.new("Rig","ARMATURE"); md.object=R; S.data.materials[0].name="M_Sela"
# musgo do dorso: o que ficaria embaixo da sela vira peca propria (some quando a sela aparece)
M=bpy.data.objects.get("Basilisco_Musgo")
if M:
    sb=BVHTree.FromPolygons([v.co[:] for v in S.data.vertices],[p.vertices[:] for p in S.data.polygons]); par=list(range(len(M.data.vertices)))
    def ach(a):
        while par[a]!=a: par[a]=par[par[a]]; a=par[a]
        return a
    for p in M.data.polygons:
        a=ach(p.vertices[0]); 
        for b in p.vertices[1:]: par[ach(b)]=a
    ilh={}
    for v in M.data.vertices: ilh.setdefault(ach(v.index),[]).append(v)
    tira=set()
    for k,L2 in ilh.items():
        for v in L2:
            y=v.co.y
            if Y0-.25<y<Y1+.25:
                a=math.atan2(v.co.x,v.co.z-ZC); r=math.hypot(v.co.x,v.co.z-ZC)
                if abs(a)<1.75 and r<rc(y,a)+.9: tira.add(k); break
    bpy.ops.object.select_all(action="DESELECT"); M.select_set(True); bpy.context.view_layer.objects.active=M; print("MUSGO: ilhas",len(ilh),"debaixo da sela",len(tira))
    if tira:
        for p in M.data.polygons: p.select=ach(p.vertices[0]) in tira
        for v in M.data.vertices: v.select=ach(v.index) in tira
        for e in M.data.edges: e.select=ach(e.vertices[0]) in tira
        bpy.ops.object.mode_set(mode="EDIT"); bpy.ops.mesh.separate(type="SELECTED"); bpy.ops.object.mode_set(mode="OBJECT"); n=[o for o in bpy.context.selected_objects if o is not M][0]; n.name="Basilisco_MusgoDorso"; n.data.name="Basilisco_MusgoDorso"
print("SELA tri",sum(len(p.vertices)-2 for p in S.data.polygons),"z do assento",[round(x,2) for x in max((v.co for v in S.data.vertices if abs(v.co.x)<.4 and abs(v.co.y+2.3)<.5),key=lambda c:c.z)])
bpy.ops.wm.save_as_mainfile(filepath=A[1])
