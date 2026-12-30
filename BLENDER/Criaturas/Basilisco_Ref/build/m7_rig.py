"""Esqueleto + pesos. blender -b ../Basilisco_boca.blend -P m7_rig.py -- <saida.blend>"""
import bpy, sys, os, math, numpy as np
from mathutils import Vector as V
SAI=os.path.abspath(sys.argv[-1]); sc=bpy.context.scene; C=bpy.data.objects["Basilisco_Corpo"]; B=bpy.data.objects["Basilisco_Boca"]; O=bpy.data.objects["Basilisco_Olhos"]
ol=V(sc["olho"])
E=[("Raiz",None,(0,0,0),(0,-2,0)),("Pelve","Raiz",(0,1.6,5.1),(0,-0.8,5.1)),("Coluna1","Pelve",(0,-0.8,5.1),(0,-3.2,5.0)),("Coluna2","Coluna1",(0,-3.2,5.0),(0,-5.8,5.0)),("Peito","Coluna2",(0,-5.8,5.0),(0,-8.8,5.4)),
 ("Pescoco1","Peito",(0,-8.8,5.4),(0,-10.2,5.9)),("Pescoco2","Pescoco1",(0,-10.2,5.9),(0,-11.4,6.4)),("Cabeca","Pescoco2",(0,-11.4,6.4),(0,-16,6.8)),("Mandibula","Cabeca",(0,-11.0,6.05),(0,-15.8,6.2))]
ty=[1.6,3.4,5.2,7.0,8.8,10.6,12.4,14.2,16.0]; tz=[5.1,4.85,4.55,4.3,4.08,3.88,3.7,3.52,3.36]
for i in range(8): E.append(("Cauda%d"%(i+1),"Cauda%d"%i if i else "Pelve",(0,ty[i],tz[i]),(0,ty[i+1],tz[i+1])))
for s,l in ((1,"E"),(-1,"D")):
    E+=[("Braco"+l,"Peito",(2.05*s,-8.25,5.3),(3.35*s,-8.0,3.55)),("Antebraco"+l,"Braco"+l,(3.35*s,-8.0,3.55),(3.0*s,-8.62,1.05)),("Mao"+l,"Antebraco"+l,(3.0*s,-8.62,1.05),(2.98*s,-9.5,0.42)),("Dedos"+l,"Mao"+l,(2.98*s,-9.5,0.42),(2.98*s,-10.5,0.18)),
        ("Coxa"+l,"Pelve",(1.95*s,0.75,5.0),(3.3*s,0.25,3.35)),("Canela"+l,"Coxa"+l,(3.3*s,0.25,3.35),(3.0*s,1.12,1.05)),("Pe"+l,"Canela"+l,(3.0*s,1.12,1.05),(2.98*s,0.25,0.42)),("DedosPe"+l,"Pe"+l,(2.98*s,0.25,0.42),(2.98*s,-0.75,0.18)),
        ("Olho"+l,"Cabeca",(ol.x*s,ol.y,ol.z),(ol.x*s+0.4*s,ol.y-0.2,ol.z)),("Palpebra"+l,"Cabeca",(ol.x*s,ol.y,ol.z),(ol.x*s+0.3*s,ol.y-0.15,ol.z+0.25))]
MG=[("MusgoQueixo","Mandibula",(0,-14.6,5.6),(0,-14.6,4.2)),("MusgoBarriga","Coluna2",(0,-3.2,2.6),(0,-3.2,1.8)),("MusgoCauda1","Cauda3",(0,6.2,3.6),(0,6.2,2.6)),("MusgoCauda2","Cauda5",(0,10.0,3.5),(0,10.0,2.8))]
for s,l in ((1,"E"),(-1,"D")): MG+=[("MusgoPescoco"+l,"Pescoco1",(1.7*s,-10.3,5.8),(1.7*s,-10.3,3.6)),("MusgoOmbro"+l,"Peito",(2.6*s,-6.6,5.4),(2.6*s,-6.6,3.2)),("MusgoQuadril"+l,"Pelve",(2.4*s,1.8,5.0),(2.4*s,1.8,3.2))]
E+=MG
ad=bpy.data.armatures.new("Basilisco_Rig"); A=bpy.data.objects.new("Basilisco_Rig",ad); sc.collection.objects.link(A); [o.select_set(False) for o in sc.objects]; bpy.context.view_layer.objects.active=A; A.select_set(True); bpy.ops.object.mode_set(mode="EDIT")
for n,p,h,t in E:
    b=ad.edit_bones.new(n); b.head=h; b.tail=t; b.roll=0
    if p: b.parent=ad.edit_bones[p]
    b.use_deform=not n.startswith(("Raiz","Mandib","Olho","Palp","Musgo"))
    # eixos previsiveis: X local = para o lado do mundo sempre que der
    zl=V((0,0,1)) if abs((b.tail-b.head).normalized().z)<0.9 else V((0,-1,0)); b.align_roll(zl)
bpy.ops.object.mode_set(mode="OBJECT")
[o.select_set(False) for o in sc.objects]; C.select_set(True); A.select_set(True); bpy.context.view_layer.objects.active=A; bpy.ops.object.parent_set(type="ARMATURE_AUTO")
for b_ in ad.bones: b_.use_deform=b_.name!="Raiz"
me=C.data; n=len(me.vertices); co=np.empty(n*3); me.vertices.foreach_get("co",co); co=co.reshape(-1,3); nm=[g.name for g in C.vertex_groups]; W=np.zeros((n,len(E))); ix={e[0]:i for i,e in enumerate(E)}
for v in me.vertices:
    for g in v.groups: W[v.index,ix[nm[g.group]]]=g.weight
print("sem peso (calor):",(W.sum(1)<0.01).sum())
D=np.zeros((n,len(E)))
for i,(nn,p,h,t) in enumerate(E):
    a=np.array(h,float); b=np.array(t,float); d=b-a; u=np.clip(((co-a)@d)/(d@d),0,1); D[:,i]=np.linalg.norm(co-(a+u[:,None]*d),axis=1)
de=[i for i,e in enumerate(E) if not e[0].startswith(("Raiz","Mandib","Olho","Palp","Musgo"))]
z=W.sum(1)<0.01
if z.any(): q=1/np.maximum(D[z][:,de],.05)**6; W[np.ix_(z,de)]=q/q.sum(1,keepdims=True)
su=lambda t:np.clip(t,0,1)**2*(3-2*np.clip(t,0,1))
# cada lado so segue as patas do proprio lado
for nn,i in ix.items():
    if nn.endswith("E") and nn[:4] in ("Brac","Ante","Mao","MaoE","Dedo","Coxa","Cane","PeE"): W[co[:,0]<-0.15,i]=0
    if nn.endswith("D") and nn[:4] in ("Brac","Ante","Mao","MaoD","Dedo","Coxa","Cane","PeD"): W[co[:,0]>0.15,i]=0
# cabeca rigida da nuca para a frente (as pontas do focinho e a testa nao dobram)
k=su((-11.3-co[:,1])/1.0); W*= (1-k)[:,None]; W[:,ix["Cabeca"]]+=k
# maos e pes: do tornozelo para baixo nada do corpo
W/=np.maximum(W.sum(1,keepdims=True),1e-9)
# suaviza na malha (4x) menos na cabeca
ed=np.empty(len(me.edges)*2,int); me.edges.foreach_get("vertices",ed); ed=ed.reshape(-1,2)
for _ in range(4):
    a=W.copy(); q=np.ones(n); np.add.at(a,ed[:,0],W[ed[:,1]]); np.add.at(a,ed[:,1],W[ed[:,0]]); np.add.at(q,ed[:,0],1); np.add.at(q,ed[:,1],1); S=a/q[:,None]; m=(1-k)[:,None]; W=W*(1-m)+S*m
# pe rigido: do tornozelo para baixo a perna nao puxa a sola
kp=su((1.05-co[:,2])/.45)*(np.abs(co[:,0])>1.0)
for l_ in "ED":
    for a_,b_ in (("Antebraco","Mao"),("Canela","Pe")): q_=W[:,ix[a_+l_]]*kp; W[:,ix[a_+l_]]-=q_; W[:,ix[b_+l_]]+=q_
ma=np.empty(n,'f'); me.attributes["mand"].data.foreach_get("value",ma); W*=(1-ma)[:,None]; W[:,ix["Mandibula"]]+=ma
def grava(ob,W):
    ob.vertex_groups.clear(); s=np.argsort(-W,1)[:,:4]; M=np.zeros_like(W); np.put_along_axis(M,s,np.take_along_axis(W,s,1),1); M[M<0.004]=0; M/=np.maximum(M.sum(1,keepdims=True),1e-9)
    for nn,i in ix.items():
        g=ob.vertex_groups.new(name=nn)
        for v in np.flatnonzero(M[:,i]): g.add([int(v)],float(M[v,i]),"REPLACE")
    if not any(m.type=="ARMATURE" for m in ob.modifiers): m=ob.modifiers.new("Rig","ARMATURE"); m.object=A
    ob.parent=A
grava(C,W)
nb=len(B.data.vertices); mb=np.empty(nb,'f'); B.data.attributes["mand"].data.foreach_get("value",mb); w=np.zeros((nb,len(E))); p=mb>=0; w[p,ix["Mandibula"]]=mb[p]; w[p,ix["Cabeca"]]=1-mb[p]; w[mb<-1.5,ix["PalpebraD"]]=1; w[(mb<0)&(mb>-1.5),ix["PalpebraE"]]=1; grava(B,w)
no=len(O.data.vertices); w=np.zeros((no,len(E))); 
for v in O.data.vertices: w[v.index,ix["OlhoE" if v.co.x>0 else "OlhoD"]]=1
grava(O,w)
print("ossos",len(E)); bpy.ops.wm.save_as_mainfile(filepath=SAI); print("OK")
