# so leitura: entende a juba na malha (ilhas, pesos, largura por fatia)
import bpy,sys,numpy as np,collections
from mathutils import Vector as V
o=bpy.data.objects["Leao_Solar_E4b"]; me=o.data; nm={g.index:g.name for g in o.vertex_groups}; n=len(me.vertices)
co=np.array([o.matrix_world@v.co for v in me.vertices]); W=[{nm[g.group]:g.weight for g in v.groups if g.weight>0} for v in me.vertices]
jub=np.array([sum(w for k,w in d.items() if k.startswith("Juba")) for d in W]); pes=np.array([sum(w for k,w in d.items() if k.startswith("Pescoco")) for d in W]); cab=np.array([sum(w for k,w in d.items() if k in("Cabeca","Mandibula","Lingua1","Lingua2","Orelha_D","Orelha_E","Labio_D","Labio_E","Palpebra_D","Palpebra_E")) for d in W])
print("verts",n,"juba>.5",(jub>.5).sum(),"juba>.05",(jub>.05).sum(),"pesc>.5",(pes>.5).sum(),"cab>.5",(cab>.5).sum())
pai=list(range(n))
def f(a):
    while pai[a]!=a: pai[a]=pai[pai[a]]; a=pai[a]
    return a
for e in me.edges: a,b=f(e.vertices[0]),f(e.vertices[1]); pai[a]=b
c=collections.Counter(f(i) for i in range(n)); print("ilhas",len(c),c.most_common(12))
for i,(r,k) in enumerate(c.most_common(12)):
    s=[j for j in range(n) if f(j)==r]; print(i,k,co[s].min(0).round(1),co[s].max(0).round(1),"juba",round(float(jub[s].mean()),2),"cab",round(float(cab[s].mean()),2))
print("cor tex",[(m.name,[t.image.name for t in m.node_tree.nodes if t.type=="TEX_IMAGE"]) for m in me.materials])
# cor por vertice (media das loops)
im=next(t.image for t in me.materials[0].node_tree.nodes if t.type=="TEX_IMAGE" and "cor" in t.image.name); w,h=im.size; px=np.empty(w*h*4,np.float32); im.pixels.foreach_get(px); px=px.reshape(h,w,4)
uv=np.empty(len(me.loops)*2,np.float32); me.uv_layers["UV"].data.foreach_get("uv",uv); uv=uv.reshape(-1,2); li=np.array([l.vertex_index for l in me.loops]); C=np.zeros((n,3)); K=np.zeros(n)
p=px[np.clip((uv[:,1]*h).astype(int),0,h-1),np.clip((uv[:,0]*w).astype(int),0,w-1),:3]; np.add.at(C,li,p); np.add.at(K,li,1); C/=K[:,None]
sat=(C.max(1)-C.min(1))/(C.max(1)+1e-6)
for y0 in np.arange(-16,2,1.0):
    s=(co[:,1]>=y0)&(co[:,1]<y0+1)
    for nome,m in(("juba",s&(jub>.3)),("resto",s&(jub<=.3)&(np.array([not any(k.startswith(("Umero","Antebraco","Mao","Dedos","Punho","Cotovelo")) for k in d) for d in W])))):
        if m.sum()>3: q=co[m]; print("y%5.1f"%y0,nome,m.sum(),"x",q[:,0].min().round(1),q[:,0].max().round(1),"z",q[:,2].min().round(1),q[:,2].max().round(1),"sat %.2f R-B %.2f"%(sat[m].mean(),(C[m,0]-C[m,2]).mean()))
np.savez(__import__("os").path.join(__import__("os").path.dirname(bpy.data.filepath),"export","clipes","estudo.npz"),co=co,jub=jub,pes=pes,cab=cab,C=C)
