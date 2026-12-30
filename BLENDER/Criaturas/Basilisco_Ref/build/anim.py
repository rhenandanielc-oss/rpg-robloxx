"""Clipes do Basilisco, calculados por formula (sem restricoes do Blender): patas por IK analitica, musgo por pendulo.
blender -b Basilisco_completo.blend -P build/anim.py -- <pasta clipes> [nomes,separados]   -> <pasta>/Basilisco_<nome>.json (matrix_basis: qx qy qz qw tx ty tz por osso e quadro)
Eixos: o bicho olha para -Y; +X = lado E. rx+ = nariz desce; rz+ = vira para o lado E; ry+ = ?rola."""
import bpy, sys, os, math, json
from mathutils import Vector as V, Matrix as M, Quaternion as Q, Euler
A=bpy.data.objects["Basilisco_Rig"]; sc=bpy.context.scene; FPS=30; pi=math.pi
OS=[b.name for b in A.data.bones]; PAI={b.name:(b.parent.name if b.parent else None) for b in A.data.bones}; RM={b.name:b.matrix_local.copy() for b in A.data.bones}
REL={b:(RM[PAI[b]].inverted()@RM[b] if PAI[b] else RM[b]) for b in OS}; HD={b.name:b.head_local.copy() for b in A.data.bones}; TL={b.name:b.tail_local.copy() for b in A.data.bones}
MUS=[b for b in OS if b.startswith("Musgo")]
PATA={"FE":("BracoE","AntebracoE","MaoE","DedosE"),"FD":("BracoD","AntebracoD","MaoD","DedosD"),"TE":("CoxaE","CanelaE","PeE","DedosPeE"),"TD":("CoxaD","CanelaD","PeD","DedosPeD")}
EIXOP={"PalpebraE":V(sc["olho_eixo"]),"PalpebraD":V((sc["olho_eixo"][0],-sc["olho_eixo"][1],-sc["olho_eixo"][2]))}
f_=V((sc["olho_eixo"][1],-sc["olho_eixo"][0],0)).normalized()                                      # frente do olho E (up x f = eixo)
EIXOP={"PalpebraE":V((0,0,1)).cross(f_),"PalpebraD":V((0,0,1)).cross(V((-f_.x,f_.y,f_.z)))}
def su(t): t=min(1,max(0,t)); return t*t*(3-2*t)
def ch(t,pts):                                                                       # curva suave por chaves [(t,v),...]
    if t<=pts[0][0]: return pts[0][1]
    for (a,x),(b,y) in zip(pts,pts[1:]):
        if t<=b: return x+(y-x)*su((t-a)/(b-a))
    return pts[-1][1]
def rot(r): return (M.Rotation(math.radians(r[2]),3,"Z")@M.Rotation(math.radians(r[1]),3,"Y")@M.Rotation(math.radians(r[0]),3,"X"))
def tri(d,n): e=n.cross(d); return M((d,n,e)).transposed()
LEG={}
for k,(u,l,p,d) in PATA.items():
    S,K,N,B=HD[u],HD[l],HD[p],HD[d]; dr=(N-S).normalized(); pol=(K-S)-dr*(K-S).dot(dr); pol.normalize(); LEG[k]=dict(S=S,K=K,N=N,B=B,L1=(K-S).length,L2=(N-K).length,pol=pol,n=dr.cross(pol).normalized())
ERR=[0]
def pose(c):
    """c: corpo=(x,y,z), rot={osso:(rx,ry,rz)}, pes={pata:(dx,dy,dz,pitch,yaw,dedo)}, olho=0..1 fecha. Retorna matrizes P (armature)."""
    P={}; R=c.get("rot",{}); cp=V(c.get("corpo",(0,0,0)))
    donos={b:k for k,v in PATA.items() for b in v}
    for b in OS:
        if b in donos: continue
        base=(P[PAI[b]]@REL[b]) if PAI[b] else REL[b].copy()
        r3=RM[b].to_3x3(); B=M.Identity(4)
        if b in R and any(R[b]): B=(r3.inverted()@rot(R[b])@r3).to_4x4()
        if b in EIXOP and c.get("olho",0): B=(r3.inverted()@M.Rotation(math.radians(62*c["olho"]),3,EIXOP[b])@r3).to_4x4()
        if b=="Pelve": B=M.Translation(r3.inverted()@cp)@B
        P[b]=base@B
    for k,(u,l,p,d) in PATA.items():
        g=LEG[k]; pa=P[PAI[u]]; T=pa@RM[PAI[u]].inverted(); S=T@g["S"]; dx,dy,dz,pit,yaw,ded=(tuple(c.get("pes",{}).get(k,()))+(0,)*6)[:6]; s=1 if k[1]=="E" else -1
        yw=yaw*s; bola=g["B"]+V((dx*s,dy,dz))
        if c.get("segue"):                                                               # pes acompanham o tronco dobrado (Espiral): saem do lugar relativo ao peito/quadril
            h_=T.to_3x3()@V((0,-1,0)); hd=math.degrees(math.atan2(h_.x,-h_.y)); sg=c["segue"]; yw+=hd*sg; b_=T@(g["B"]+V((dx*s,dy,0))); b0=g["B"]+V((dx*s,dy,0)); bola=V((b0.x+(b_.x-b0.x)*sg,b0.y+(b_.y-b0.y)*sg,g["B"].z+dz))
        Rf=M.Rotation(math.radians(yw),3,"Z")@M.Rotation(math.radians(pit),3,"X"); N=bola+Rf@(g["N"]-g["B"]); v=N-S; D=v.length; L1,L2=g["L1"],g["L2"]; Dm=min(max(D,abs(L1-L2)+.05),(L1+L2)*.997); ERR[0]=max(ERR[0],abs(D-Dm)); dr=v.normalized(); N=S+dr*Dm
        pol=T.to_3x3()@g["pol"]; pol=(pol*(1-c.get("fora",0))+V((s,.25,.55)).normalized()*c.get("fora",0)); pol=(pol-dr*pol.dot(dr)).normalized(); a=(L1*L1-L2*L2+Dm*Dm)/(2*Dm); h=math.sqrt(max(L1*L1-a*a,0)); K=S+dr*a+pol*h; n=dr.cross(pol).normalized()
        d1r=(g["K"]-g["S"]).normalized(); d2r=(g["N"]-g["K"]).normalized()
        P[u]=M.Translation(S)@(tri((K-S).normalized(),n)@tri(d1r,g["n"]).transposed()@RM[u].to_3x3()).to_4x4(); P[l]=M.Translation(K)@(tri((N-K).normalized(),n)@tri(d2r,g["n"]).transposed()@RM[l].to_3x3()).to_4x4()
        P[p]=M.Translation(N)@(Rf@RM[p].to_3x3()).to_4x4(); P[d]=M.Translation((P[p]@REL[d]).translation)@(M.Rotation(math.radians(yw),3,"Z")@M.Rotation(math.radians(ded),3,"X")@RM[d].to_3x3()).to_4x4()
    return P
def musgo(qs,loop,vento):
    """pendulo amortecido por osso de musgo; em laco, roda 4 voltas para fechar"""
    n=len(qs); W=2*pi*1.05; Z=.30; dt=1/FPS; sub=4
    for b in MUS:
        hs=[(P[PAI[b]]@REL[b]).translation for P in qs]; l=(TL[b]-HD[b]).length; alvo=lambda i:hs[i%n]+V((vento[0],vento[1],-l)); p=alvo(0).copy(); v=V((0,0,0)); fas=hash(b)%7
        for vt in range(4 if loop else 1):
            for i in range(n):
                j=(i+1)%n if loop else min(i+1,n-1)
                for q in range(sub):
                    h=hs[i].lerp(hs[j],q/sub); w=V((math.sin(2*pi*(i+q/sub)/n*max(1,round(n/FPS*.45))+fas),math.cos(2*pi*(i+q/sub)/n*max(1,round(n/FPS*.35))+fas*2),0))*.05*l
                    a=(h+V((vento[0],vento[1],-l))+w-p)*W*W-v*2*Z*W; v+=a*dt/sub; p+=v*dt/sub
                d=(p-hs[j]).normalized(); ang=d.angle(V((0,0,-1)))
                if ang>math.radians(32): e=V((0,0,-1)).cross(d).normalized(); d=Q(e,math.radians(32))@V((0,0,-1)); p=hs[j]+d*l; v*=.5
                if vt==(3 if loop else 0) or (not loop):
                    dq=(TL[b]-HD[b]).normalized().rotation_difference(d).to_matrix(); qs[j][b]=M.Translation(hs[j])@(dq@RM[b].to_3x3()).to_4x4()
        if not loop: qs[0][b]=qs[1][b].copy(); qs[0][b].translation=hs[0]
def grava(nome,dur,loop,fn,ev=None,vento=(0,0),pasta=None,vel=0):
    n=round(dur*FPS) if loop else math.ceil(dur*FPS-1e-6); N=n if loop else n+1; ERR[0]=0; qs=[pose(fn(i/FPS)) for i in range(N)]; musgo(qs,loop,vento); o={b:[] for b in OS}; ant={}
    for P in qs:
        for b in OS:
            B=(P[PAI[b]]@REL[b]).inverted()@P[b] if PAI[b] else REL[b].inverted()@P[b]; q=B.to_quaternion(); 
            if b in ant and ant[b].dot(q)<0: q.negate()
            ant[b]=q; t=B.translation; o[b]+=[round(x,6) for x in (q.x,q.y,q.z,q.w,t.x,t.y,t.z)]
    fin={}
    for b,a in o.items():
        if any(abs(a[i]-(1 if i%7==3 else 0))>2e-4 for i in range(len(a))): fin[b]=a
    json.dump(dict(nome="Basilisco_"+nome,fps=FPS,loop=loop,duracao=n/FPS,quadros=N,velocidade=vel,ossos=fin,sincronizacao=dict(eventos=ev or {})),open(os.path.join(pasta,"Basilisco_%s.json"%nome),"w"))
    print("CLIPE %-16s %.2fs %d q  %d ossos  erro IK %.3f"%(nome,n/FPS,N,len(fin),ERR[0]))
# ---------------------------------------------------------------- partes comuns
CD=["Cauda%d"%i for i in range(1,9)]
def junta(*ds):
    r={}
    for d in ds:
        for k,v in d.items(): a=r.get(k,(0,0,0)); r[k]=tuple(x+y for x,y in zip(a,v))
    return r
def cauda(f,amp,at=.55,cresce=.25,rx=0,base=0): return {b:(rx*(.6 if i<2 else 1),0,base*(1 if i<3 else .5)+amp*(.6+cresce*i)*math.sin(f-at*i)) for i,b in enumerate(CD)}
def cabeca(rx=0,rz=0,ry=0): return {"Pescoco1":(rx*.35,ry*.2,rz*.32),"Pescoco2":(rx*.33,ry*.3,rz*.33),"Cabeca":(rx*.32,ry*.5,rz*.35)}
def boca(a): return {"Mandibula":(a,0,0)}
def pisca(t,ts,l=.22): return max([0]+[math.sin(pi*(t-x)/l) for x in ts if 0<t-x<l])
AF,AT=HD["DedosE"].y,HD["DedosPeE"].y
def passo(u,beta,A,alt,pit=34,fora=.45,ded=0):
    """u 0..1 a partir do toque no chao. dy: -A/2 (frente) -> +A/2 (tras)"""
    if u<beta:
        s=u/beta; k=su((s-.66)/.34); return (0,A*(s-.5),.16*k,pit*k,0,0)
    s=(u-beta)/(1-beta); vs=A/beta*(1-beta); h00=2*s**3-3*s*s+1; h10=s**3-2*s*s+s; h01=-2*s**3+3*s*s; h11=s**3-s*s; y=h00*A/2+h10*vs+h01*(-A/2)+h11*vs
    return (fora*math.sin(pi*s),y,.16*(1-su(s*1.1))+alt*math.sin(pi*s)**.9*(1-.25*s)+.10*math.sin(pi*s),ch(s,[(0,pit),(.28,pit*1.35),(.8,-14),(1,0)]),0,ch(s,[(0,0),(.25,26),(.7,-10),(1,0)]))
def marcha(T,A,beta,fases,alt,yp,yc,dz,cab,cau,bob,rcab=0,abertura=0,pit=34,pd=0):
    def f(t):
        w=2*pi*t/T; pes={}
        for k,fa in fases.items(): p=list(passo((t/T+fa)%1,beta,A,alt,pit)); p[0]+=abertura; pes[k]=p
        yP=-yp*math.cos(w+2*pi*fases["TE"]-.35); yC=-yc*math.cos(w+2*pi*fases["FE"]-.35); d=(yC-yP)/3; xc=sum(2.7*math.sin(math.radians(yP+d*i)) for i in (0,1,2)); rl=2.0*math.sin(w+2*pi*fases["FE"])
        hz=cab*yC-yC
        return dict(corpo=(-xc*.5,0,dz+bob*math.sin(2*w+.6)),pes=pes,rot=junta({"Pelve":(pd,rl*.5,yP),"Coluna1":(-pd*.5,0,d),"Coluna2":(-pd*.5,0,d),"Peito":(0,-rl*.4,d)},cabeca(rcab-bob*5*math.sin(2*w+1.1),hz,-rl*.4),cauda(w+cau[1],cau[0],base=-yP*.35),boca(1.2+1.2*math.sin(w))),olho=0)
    return f
def respira(t,T,a=1.0): s=math.sin(2*pi*t/T); return {"Coluna1":(-.5*a*s,0,0),"Coluna2":(-.5*a*s,0,0),"Peito":(-.7*a*s,0,0),"Pescoco1":(1.1*a*s,0,0),"Pescoco2":(.6*a*s,0,0)}
DEIT=dict(z=-1.98); PD={"FE":(1.35,-.5,0,0,14,0),"FD":(1.2,.2,0,0,8,0),"TE":(1.25,-.5,0,0,16,0),"TD":(1.35,.3,0,0,20,0)}
def mix(a,b,k):                                                                       # mistura dois controles
    r={}; ks=set(a.get("rot",{}))|set(b.get("rot",{})); m=lambda x,y:tuple(p+(q-p)*k for p,q in zip(x,y)); z3=(0,0,0); z6=(0,)*6
    r["rot"]={x:m(a.get("rot",{}).get(x,z3),b.get("rot",{}).get(x,z3)) for x in ks}; r["corpo"]=m(a.get("corpo",z3),b.get("corpo",z3)); r["pes"]={x:m(tuple(a.get("pes",{}).get(x,z6))+z6[len(a.get("pes",{}).get(x,z6)):],tuple(b.get("pes",{}).get(x,z6))+z6[len(b.get("pes",{}).get(x,z6)):]) for x in PATA}
    r["olho"]=a.get("olho",0)*(1-k)+b.get("olho",0)*k; r["fora"]=a.get("fora",0)*(1-k)+b.get("fora",0)*k; r["segue"]=a.get("segue",0)*(1-k)+b.get("segue",0)*k; return r
def repouso(t,T=4.0):
    w=2*pi*t/T; return dict(corpo=(.10*math.sin(w),0,.05*math.sin(2*w)),rot=junta(respira(t,T/2),cabeca(1.2*math.sin(w+.6),3*math.sin(w)),cauda(w,2.0,at=.5,cresce=.12),{"Pelve":(0,0,.6*math.sin(w))},boca(1+.8*math.sin(2*w))),olho=pisca(t,(2.55,)))
def olhar(t,T=6.0):
    w=2*pi*t/T; yz=ch(t,[(0,0),(.9,34),(2.3,30),(3.2,-32),(4.7,-28),(5.7,0),(6,0)]); rx=ch(t,[(0,0),(.9,-5),(2.3,4),(3.2,-6),(4.7,3),(6,0)])
    return dict(corpo=(.25*yz/34,0,.05*math.sin(2*w)),rot=junta(respira(t,T/3),cabeca(rx,yz,-yz*.12),{"Peito":(0,0,yz*.10),"Coluna2":(0,0,yz*.06)},cauda(w,3.0,at=.6,cresce=.18),boca(1.2+1.5*max(0,math.sin(w*2)))),olho=pisca(t,(.75,3.0,4.9)))
def deitado(t,T=5.0):
    return dict(corpo=(0,.1,DEIT["z"]+.05*math.sin(2*pi*t/T)),pes=PD,fora=.75,rot=junta({"Pelve":(0,0,-3),"Coluna1":(0,0,3),"Coluna2":(1,0,3),"Peito":(2,0,2)},respira(t,T,1.1),cabeca(7,14,4),{b:(-1.15,0,9 if i<5 else 5) for i,b in enumerate(CD)},cauda(2*pi*t/T,.5)),olho=.78+.22*su(math.sin(2*pi*t/T)*2))
def embosca(t,T=4.0):
    w=2*pi*t/T; return dict(corpo=(0,.2,-1.82+.04*math.sin(w)),pes={k:(1.0,-.2 if k[0]=="F" else .3,0,0,10,0) for k in PATA},fora=.7,rot=junta({"Peito":(2,0,0)},respira(t,T,.7),cabeca(-1+.6*math.sin(w),4*math.sin(w)),cauda(w,1.3,cresce=.1,rx=-1.0),boca(.5)),olho=.22+.6*pisca(t,(3.0,),.3))
def mordida(s,desce=26):
    def f(t):
        k=ch(t,[(0,0),(.24,-1),(.40,1.25),(.52,1.1),(.95,0)]); an=max(0,-k); at=max(0,k); tr=ch(t,[(.42,0),(.5,1),(.62,-1),(.72,.5),(.82,0)])
        return dict(corpo=(.25*s*at,.75*an-1.55*at,-.15*an-.55*at),rot=junta({"Peito":(-4*an+4*at,0,6*s*an-5*s*at),"Coluna2":(-2*an+2*at,0,3*s*an-4*s*at),"Pelve":(0,0,-2*s*at)},cabeca(-20*an+desce*at,20*s*an-12*s*at+7*tr*s,-9*s*at+9*tr),boca(ch(t,[(0,0),(.12,8),(.30,36),(.375,34),(.43,2),(.95,0)])),cauda(3*t,1.5,base=-5*s*k)),olho=.35*at)
    return f
def caudada(s):
    def f(t):
        g=ch(t,[(0,0),(.30,-1),(.56,1.15),(.72,.8),(1.15,0)])
        return dict(corpo=(0,-.2*abs(g),-.35*abs(g)),rot=junta({"Pelve":(0,0,-13*s*g),"Coluna1":(0,0,4*s*g),"Coluna2":(0,0,4*s*g)},cabeca(0,30*s*ch(t,[(0,0),(.3,.9),(.9,.7),(1.15,0)]),0),{b:(0,0,s*15*ch(t-.035*i,[(0,0),(.30,-1),(.56,1.2),(.72,.85),(1.0,0)])*(1 if i<6 else .8)) for i,b in enumerate(CD)},boca(8*abs(g))))
    return f
def ameaca(t):
    k=ch(t,[(0,0),(.45,1),(1.75,1),(2.3,0)]); w=2*pi*t
    return dict(corpo=(.35*k*math.sin(w*.9),.5*k,.18*k),rot=junta({"Pelve":(4*k,0,0),"Peito":(-7*k,0,0),"Coluna2":(-3*k,0,0)},cabeca(-4*k,9*k*math.sin(w*.9),4*k*math.sin(w*.9)),boca(33*ch(t,[(.1,0),(.55,1),(1.65,1),(2.0,0)])+1.2*k*math.sin(w*9)),cauda(w*1.1,7*k,cresce=.2,rx=-2.2*k)))
def reacao(s):
    def f(t): k=ch(t,[(0,0),(.09,1),(.55,0)]); return dict(corpo=(-.45*s*k,.35*k,-.2*k),rot=junta({"Peito":(-3*k,3*s*k,-6*s*k),"Coluna2":(0,0,-4*s*k)},cabeca(-9*k,-20*s*k,8*s*k),boca(16*k),cauda(6*t,1.5*k,base=6*s*k)),olho=k)
    return f
def morte(t):
    c0=dict(corpo=(.3,.3,.1),rot=junta(cabeca(-20,-10,8),boca(24),{"Peito":(-5,0,-4)},cauda(1,3))); q=ch(t,[(0,0),(.35,1)]); a=mix(dict(rot={}),c0,q)
    fim=dict(corpo=(.35,.2,-2.0),pes={"FE":(1.9,-1.1,0,0,24,0),"FD":(1.5,1.0,0,0,-6,0),"TE":(1.5,.9,0,0,34,0),"TD":(1.9,-.6,0,0,14,0)},fora=.8,rot=junta({"Pelve":(0,2,-4),"Coluna1":(0,1,4),"Coluna2":(1,1,4),"Peito":(3,1,3)},cabeca(14,20,13),boca(9),{b:(-.95,0,-6 if i<4 else 5) for i,b in enumerate(CD)}),olho=.93)
    r=mix(a,fim,ch(t,[(.4,0),(1.15,1)])); b=math.exp(-5*max(0,t-1.15))*math.sin(14*max(0,t-1.15)); r["corpo"]=tuple(x+y for x,y in zip(r["corpo"],(0,0,.10*b if b>0 else 0))); return r
def emergir(t):
    base=embosca(0); m=mordida(1,22)(min(.95,max(0,t-.12))); r=mix(base,m,ch(t,[(.05,0),(.42,1)])); r["fora"]=.7*(1-ch(t,[(.05,0),(.42,1)])); return r
def nadar(T=1.4):
    def f(t):
        w=2*pi*t/T; y=5*math.sin(w); pes={}
        for k,fa in dict(FE=0,FD=.5,TE=.5,TD=0).items(): a=2*pi*(t/T+fa); pes[k]=(.75+.2*math.sin(a),2.6+.7*math.cos(a),1.9+.45*math.sin(a),62,0,20)
        return dict(corpo=(-.35*math.sin(w),0,0),pes=pes,rot=junta({"Pelve":(0,0,y*.5),"Coluna1":(0,0,-3*math.sin(w+.5)),"Coluna2":(0,0,-3*math.sin(w+.7)),"Peito":(0,0,-3*math.sin(w+.9))},cabeca(-7,8*math.sin(w+1.1)),cauda(w,8.5,at=.62,cresce=.14),boca(.6)))
    return f
def virar(s,T=1.1,ang=34):
    C0=V((0,-3.6)); fs=dict(TE=0,FE=.25,TD=.5,FD=.75) if s>0 else dict(TD=0,FD=.25,TE=.5,FE=.75)
    def f(t):
        w=2*pi*t/T; pes={}
        for k,fa in fs.items():
            sd=1 if k[1]=="E" else -1; p=passo((t/T+fa)%1,.7,1.0,.9,16,.1); al=math.radians(-ang*.7*p[1]*s)            # apoio: o chao gira contra o corpo
            b=LEG[k]["B"]; v=V((b.x,b.y))-C0; q=V((v.x*math.cos(al)-v.y*math.sin(al),v.x*math.sin(al)+v.y*math.cos(al)))+C0; pes[k]=((q.x-b.x)*sd,q.y-b.y,p[2],p[3]*.6,math.degrees(al)*sd,p[5]*.5)
        return dict(corpo=(0,0,-.12+.06*math.sin(2*w)),pes=pes,rot=junta({"Peito":(0,0,4*s),"Coluna2":(0,0,3*s),"Pelve":(0,1.2*math.sin(w),1.5*math.sin(w))},cabeca(1,20*s+2*math.sin(w)),cauda(w,1.6,base=-5*s),boca(1)))
    return f
# ---------------------------------------------------------------- poderes (26/12)
def encarar(t):                                                                      # Olhar Petrificante: recua, ergue a cabeca, crava o olhar e fica imovel
    a=ch(t,[(0,0),(.30,1),(.50,0)]); k=ch(t,[(.18,0),(.50,1),(2.05,1),(2.45,0)]); tr=k*.5*math.sin(2*pi*11*t); w=2*pi*t
    return dict(corpo=(0,.75*a-.45*k,-.10*a-.62*k),fora=.25*k,rot=junta({"Pelve":(2.5*k,0,0),"Coluna2":(-2*k-3*a,0,0),"Peito":(-5*k-5*a,0,0)},cabeca(-9*a+1*k+tr*.3,0,tr*.6),{"Pescoco1":(-22*k,0,0),"Pescoco2":(-9*k,0,0),"Cabeca":(29*k,0,0)},boca(5*a+7*k+.8*k*math.sin(w*3)),cauda(w*.8,4*k,cresce=.2,rx=-1.6*k)),olho=0)
ANEL=(28,26,24,22,21,21,21,21)
def enrolado(t,T=2.0,k=1.0):                                                         # Espiral Defensiva r2 (27/12): bem fechada. Tronco em arco apertado, cauda da a volta por fora e fecha na frente, cabeca erguida no meio
    w=2*pi*t/T; pu=1+.02*math.sin(w)
    return dict(corpo=(CX,CY,-1.95+.05*math.sin(2*w)),segue=1,pes={"FE":(-1.0,.6,0,0,0,0),"FD":(.3,.8,0,0,0,0),"TE":(-1.0,-.4,0,0,0,0),"TD":(.4,-.6,0,0,0,0)},fora=.6,rot=junta({"Pelve":(0,0,-92),"Coluna1":(0,0,46*pu),"Coluna2":(-2,0,50*pu),"Peito":(-5,0,46)},{"Pescoco1":(-44,0,-16),"Pescoco2":(-32,0,-26),"Cabeca":(74+2*math.sin(w),0,-16+5*math.sin(w))},boca(8+3*math.sin(2*w)),{b:(-1.5 if i<3 else -.3,0,-ANEL[i]*pu) for i,b in enumerate(CD)}),olho=.12)
CX,CY=-1.0,.9
def carinho(t):                                                                      # 27/12: abaixa o corpo e a cabeca para o dono, fecha os olhos e balanca a ponta da cauda
    k=ch(t,[(0,0),(.8,1),(2.7,1),(3.4,0)]); w=2*pi*t/1.7
    return dict(corpo=(0,-.35*k,-.75*k),pes={},fora=.25*k,rot=junta(respira(t,1.7,1.3),{"Peito":(5*k,0,0),"Coluna2":(2*k,0,0)},cabeca(24*k+2*k*math.sin(w),5*k*math.sin(w*.5),7*k*math.sin(w*.5)),{"Cabeca":(-10*k,0,0)},boca(1.5*k),cauda(w,2+3*k,cresce=.3)),olho=.92*k)
def enrolar(t): return mix(repouso(0),enrolado(0),ch(t,[(0,0),(.60,1)]))
def desenrolar(t): return mix(enrolado(0),repouso(0),ch(t,[(0,0),(.55,1)]))
LAT=dict(TE=0,FE=.75,TD=.5,FD=.25); DIA=dict(TE=0,FD=.96,TD=.5,FE=.46)
CL={
 "Repouso":(4.0,True,repouso,None),"Olhar":(6.0,True,olhar,None),
 "Andar":(1.2,True,marcha(1.2,7.6*.66,.66,LAT,1.0,10,9,-.38,.25,(3.6,.4),.07),None,(0,.35),7.6/1.2),
 "Corrida":(19/30,True,marcha(19/30,14.2*.42,.42,DIA,1.5,13,12,-.62,.2,(5.2,.4),.16,rcab=-2,pit=46),None,(0,1.2),14.2*30/19),
 "Espreita":(1.7,True,marcha(1.7,5.4*.72,.72,LAT,.7,9,8,-1.75,.1,(2.4,.4),.03,rcab=2,abertura=.75,pit=20),None,(0,.12),5.4/1.7),
 "Emboscado":(4.0,True,embosca,None),"Deitado":(5.0,True,deitado,None),"Nadar":(1.4,True,nadar(),None,(0,1.0),10.0),
 "VirarE":(1.1,True,virar(1),None),"VirarD":(1.1,True,virar(-1),None),
 "MordidaE":(.95,False,mordida(1),dict(dano=.40)),"MordidaD":(.95,False,mordida(-1),dict(dano=.40)),"CaudadaE":(1.15,False,caudada(1),dict(dano=.52)),"CaudadaD":(1.15,False,caudada(-1),dict(dano=.52)),
 "Ameaca":(2.3,False,ameaca,dict(som=.4)),"ReacaoE":(.55,False,reacao(1),None),"ReacaoD":(.55,False,reacao(-1),None),"Morte":(2.4,False,morte,dict(queda=1.1)),
 "Deitar":(1.7,False,lambda t:mix(repouso(0),deitado(0),ch(t,[(.1,0),(1.6,1)])),None),"Levantar":(1.5,False,lambda t:mix(deitado(0),repouso(0),ch(t,[(.05,0),(1.4,1)])),None),"Emergir":(1.1,False,emergir,dict(dano=.52)),
 "Encarar":(2.5,False,encarar,dict(pega=.5)),"Enrolar":(.6,False,enrolar,None),"Espiral":(2.0,True,enrolado,None),"Desenrolar":(.6,False,desenrolar,None),
 "Carinho":(3.4,False,carinho,dict(olho=.8)),
}
if __name__=="__main__":
    ag=sys.argv[sys.argv.index("--")+1:]; pasta=os.path.abspath(ag[0]); so=ag[1].split(",") if len(ag)>1 else None
    for n,c in CL.items():
        if so and n not in so: continue
        grava(n,c[0],c[1],c[2],c[3],c[4] if len(c)>4 else (0,0),pasta,c[5] if len(c)>5 else 0)
