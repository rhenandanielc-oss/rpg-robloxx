# Corpos por idade do Leao Solar (27/12): mesma malha aprovada (E5), mesmos UVs, ossos e clipes. Mudam as proporcoes, a juba e o peso da malha.
# blender -b Leao_Solar_Ref_E5_rig.blend -P build/k2_idades.py -- <Filhote|Jovem|PreAdulto|Adulto> <saida.glb|->
# A juba e a mesma casca do corpo; para diminuir, cada ponto dela e levado para um "corpo sem juba" (cranio, pescoco, peito e ombros feitos por formulas) e guarda so uma parte da altura (jub).
import bpy, sys, os, math, numpy as np
from mathutils import Vector as V
ar=sys.argv[sys.argv.index("--")+1:]; ID,SAI=ar[0],ar[1]
#  jub quanto sobra da altura da juba; bor recuo da borda de tras; cab largura/altura da cabeca; foc comprimento do focinho; ore orelha; tro largura do tronco; ven barriga; per grossura das pernas; pat pata; com comprimento do tronco; tuf tufo da cauda; pes grossura do pescoco sem juba; red triangulos
P={"Filhote":dict(jub=0,bor=0,cab=1.46,foc=1.10,ore=1.0,tro=.84,ven=.90,per=.98,pat=1.20,com=.72,tuf=.30,pes=.98,red=1),
   "Jovem":dict(jub=.40,bor=3.0,cab=1.12,foc=.95,ore=1.0,tro=.82,ven=.84,per=.91,pat=1.04,com=.91,tuf=.62,pes=.90,red=.80),
   "PreAdulto":dict(jub=.72,bor=1.4,cab=1.04,foc=.98,ore=1.06,tro=.92,ven=.93,per=.96,pat=1.01,com=.97,tuf=.85,pes=.96,red=1),
   "Adulto":dict(jub=1,bor=0,cab=1,foc=1,ore=1,tro=1,ven=1,per=1,pat=1,com=1,tuf=1,pes=1,red=1)}[ID]
A=bpy.data.objects["Leao_Solar_Rig"]; C=bpy.data.objects["Leao_Solar_E4b"]; me=C.data; A.animation_data_clear()
for p in A.pose.bones:
    for c in p.constraints: c.mute=True
    p.matrix_basis.identity()
B=A.data.bones; H={b.name:b.head_local.copy() for b in B}; PAI={b.name:b.parent.name if b.parent else None for b in B}; nm={g.index:g.name for g in C.vertex_groups}; n=len(me.vertices)
if ID in("Filhote","Jovem"):
    # orelhas novas (as antigas nascem de dentro da juba e, sem ela, viram pontas): concha arredondada presa no osso da orelha. As cores vem da propria textura do leao (dentro da orelha e pelo do flanco)
    import bmesh
    from mathutils.bvhtree import BVHTree
    from mathutils.interpolate import poly_3d_calc
    bm=bmesh.new(); bm.from_mesh(me); bm.faces.ensure_lookup_table(); uvl=bm.loops.layers.uv["UV"]; dl=bm.verts.layers.deform.verify(); arv=BVHTree.FromBMesh(bm); FS=list(bm.faces); nv0=len(bm.verts)
    def cor_em(o_,d_):
        h_=arv.ray_cast(V(o_),V(d_)); f=FS[h_[2]]; k_=poly_3d_calc([v.co for v in f.verts],h_[0]); u=V((0,0))
        for w_,l in zip(k_,f.loops): u+=l[uvl].uv*w_
        return u
    LG,AT,PO=(.64,.62,(1.26,-12.70,14.80)) if ID=="Filhote" else (.54,.58,(1.50,-13.05,15.06))
    def remendo(o_,d_,ra,ax,bx):                                              # centro e tamanho de um pedaco continuo da textura
        c_=cor_em(o_,d_); q=[(cor_em(V(o_)+V(ax)*ra*math.cos(t)+V(bx)*ra*math.sin(t),d_)-c_).length for t in[i*math.pi/6 for i in range(12)]]; return c_,sorted(q)[2]*.8,max(q)
    PELO=remendo((12,-.5,10.6),(-1,0,0),.32,(0,1,0),(0,0,1)); print("PELO",PELO)
    # miolo: o ponto mais escuro da frente da orelha antiga
    imo=next(t.image for t in me.materials[0].node_tree.nodes if t.type=="TEX_IMAGE" and "cor" in t.image.name); w0,h0=imo.size; px0=np.empty(w0*h0*4,np.float32); imo.pixels.foreach_get(px0); px0=px0.reshape(h0,w0,4); melhor=None
    for i in range(-6,7):
        for j in range(-8,9):
            u=cor_em((1.62+i*.05,-20,15.5+j*.05),(0,1,0)); X_,Y_=int(u.x*w0),int(u.y*h0); R_=13
            if min(X_,Y_)<R_ or max(X_,Y_)>w0-R_-1: continue
            cx_=px0[Y_-R_:Y_+R_+1,X_-R_:X_+R_+1,:3]; nota=cx_.mean()+cx_.std()*1.5
            if melhor is None or nota<melhor[0]: melhor=(nota,u,cx_.mean((0,1)))
    print("MIOLO",melhor); RM=11/w0
    for sg,osso in((1,"Orelha_D"),(-1,"Orelha_E")):
        gi=C.vertex_groups[osso].index; base=V((PO[0]*sg-(.12 if sg<0 else .08),PO[1],PO[2]))
        up=V((sg*.52,.10,.85)).normalized(); fr=V((sg*.48,-1,.12)); fr=(fr-up*fr.dot(up)).normalized(); ri=up.cross(fr).normalized(); NA=16; AN=[0,.38,.70,.88,1.0]; lados={}
        for face_ in("dentro","fora"):
            An=[]
            for r_,q_ in enumerate(AN):
                anel=[]
                for a_ in range(NA if r_ else 1):
                    t=2*math.pi*a_/NA; x_,z_=math.cos(t)*q_,math.sin(t)*q_; larg=LG*(1.0+.10*max(0,-z_)); fundo=.50*(1-q_**2.4)*LG
                    if face_=="fora": fundo+=.22*LG*(1-q_**4)
                    if face_=="fora" and r_==len(AN)-1: anel.append(lados["dentro"][r_][a_]); continue
                    v=bm.verts.new(base+ri*(x_*larg)+up*(AT*(.55+z_))-fr*(fundo-.12)); v[dl][gi]=1.0; anel.append(v)
                An.append(anel)
            lados[face_]=An
            for r_ in range(len(AN)-1):
                for a_ in range(NA):
                    b_=(a_+1)%NA; L=[(0,0),(1,a_),(1,b_)] if r_==0 else [(r_,a_),(r_+1,a_),(r_+1,b_),(r_,b_)]
                    f=bm.faces.new([An[i][j] for i,j in L]); f.smooth=True; f.normal_update()
                    for l in f.loops:
                        i,j=next((i,j) for i,j in L if An[i][j] is l.vert); t=2*math.pi*j/NA; dentro=face_=="dentro" and r_<2; c_,ra=(melhor[1],RM/.70) if dentro else (PELO[0],PELO[1]); l[uvl].uv=c_+V((math.cos(t),math.sin(t)))*ra*AN[i]
                    if f.normal.dot(fr if face_=="dentro" else -fr)<0: f.normal_flip()
    bm.to_mesh(me); bm.free(); me.update(); n=len(me.vertices); NOVA=np.arange(n)>=nv0
else: NOVA=np.zeros(n,bool)
W=[]
for v in me.vertices:
    d={}
    for g in v.groups:
        if g.weight>0 and nm[g.group] in H: d[nm[g.group]]=d.get(nm[g.group],0)+g.weight
    t=sum(d.values()) or 1; W.append({k:w/t for k,w in d.items()})
peso=lambda f:np.array([sum(w for k,w in d.items() if f(k)) for d in W])
co=np.empty(n*3); me.vertices.foreach_get("co",co); co=co.reshape(-1,3); X0=co.copy()
su=lambda x,a,b:(lambda t:t*t*(3-2*t))(np.clip((x-a)/(b-a),0,1))
if ID!="Adulto":
    # ---------------------------------------------------------------- onde e juba: cor forte de juba + peso; fora: rosto, orelhas, pernas, cauda, boca
    im=next(t.image for t in me.materials[0].node_tree.nodes if t.type=="TEX_IMAGE" and "cor" in t.image.name); w,h=im.size; px=np.empty(w*h*4,np.float32); im.pixels.foreach_get(px); px=px.reshape(h,w,4)
    uv=np.empty(len(me.loops)*2,np.float32); me.uv_layers["UV"].data.foreach_get("uv",uv); uv=uv.reshape(-1,2); li=np.array([l.vertex_index for l in me.loops]); cor=np.zeros((n,3)); k=np.zeros(n); q=px[np.clip((uv[:,1]*h).astype(int),0,h-1),np.clip((uv[:,0]*w).astype(int),0,w-1),:3]; np.add.at(cor,li,q); np.add.at(k,li,1); cor/=np.maximum(k,1)[:,None]
    sat=(cor.max(1)-cor.min(1))/(cor.max(1)+1e-6); jb=peso(lambda k:k.startswith("Juba")); perna=peso(lambda k:k.startswith(("Umero","Antebraco","Mao","Dedos","Punho","Cotovelo","Coxa","Canela","Meta"))); ore=peso(lambda k:k.startswith("Orelha"))*(NOVA|(ID=="PreAdulto")); rab=peso(lambda k:k.startswith(("Cauda","Tufo")))
    # rosto: elipse vista de frente (x,z) na parte da frente da cabeca
    e=np.sqrt(((co[:,0]+.18)/1.62)**2+((co[:,2]-13.55)/2.02)**2); rosto=(1-su(e,*((.90,1.12) if ID!='Filhote' else (.84,.99))))*su(-co[:,1],12.3,12.9)
    focinho=su(-co[:,1],13.9,14.3)*(1-su(np.abs(co[:,0]+.18),1.45,1.75))*su(co[:,2],*((10.6,11.0) if ID!='Filhote' else (11.25,11.6))); rosto=np.maximum(rosto,focinho)
    if ID=='Filhote':                                                        # os dois olhos e as palpebras ficam inteiros
        for ex_ in(.65,-1.11): rosto=np.maximum(rosto,(1-su(np.hypot((co[:,0]-ex_)/1.1,co[:,2]-14.32),.60,.80))*su(-co[:,1],12.1,12.6))
    M=np.maximum(su(sat,.60,.80)*su(-co[:,1],1.0,4.0)*su(co[:,2],3.2,4.6),su(jb,.25,.6)); M=np.maximum(M,su(-co[:,1],8.0,9.0)*su(co[:,2],6.0,7.0))
    M*=(1-rosto)*(1-su(ore,.1,.4))*(1-su(rab,.05,.2))*(1-su(perna,.45,.9)*(1-su(co[:,2],*((4.6,6.2) if ID!='Filhote' else (4.3,5.1)))))
    # ilhas soltas (dentes, lingua, olhos) nunca sao juba
    viz=[[] for _ in range(n)]
    for a in me.edges: i,j=a.vertices; viz[i].append(j); viz[j].append(i)
    vis=np.zeros(n,bool); pilha=[int(np.argmax(co[:,1]))]; vis[pilha[0]]=True
    while pilha:
        i=pilha.pop()
        for j in viz[i]:
            if not vis[j]: vis[j]=True; pilha.append(j)
    M[~vis]=0; vis2=vis.copy()
    if ID in('Filhote','Jovem'): M[(peso(lambda k:k.startswith('Orelha'))>.1)&~NOVA]=1
    M[NOVA]=0
    # espalha um pouco a mascara para a emenda ficar macia
    ed=np.array([a.vertices for a in me.edges]); gr=np.bincount(ed.ravel(),minlength=n).astype(float)
    def media(Q): s=np.zeros_like(Q); np.add.at(s,ed[:,0],Q[ed[:,1]]); np.add.at(s,ed[:,1],Q[ed[:,0]]); return s/np.maximum(gr,1).reshape((-1,)+(1,)*(Q.ndim-1))
    for _ in range(2): M=np.where(vis,M*.5+media(M)*.5,0)
    M*=(1-su(rosto,.3,1))
    # ---------------------------------------------------------------- corpo sem juba (distancia ate a pele)
    ps=P["pes"]
    def elip(p,c,r): c,r=np.array(c),np.array(r); d=p-c; k0=np.linalg.norm(d/r,axis=1); k1=np.linalg.norm(d/(r*r),axis=1); return k0*(k0-1)/np.maximum(k1,1e-6)
    def cone(p,a,b,ra,rb,ax=(1,1,1)): a,b,ax=np.array(a),np.array(b),np.array(ax); q=p/ax; a=a/ax; b=b/ax; ab=b-a; t=np.clip(((q-a)@ab)/(ab@ab),0,1); return np.linalg.norm(q-(a+t[:,None]*ab),axis=1)-(ra+(rb-ra)*t)
    def une(a,b,k): h_=np.clip(.5+.5*(b-a)/k,0,1); return b+(a-b)*h_-k*h_*(1-h_)
    TY=np.array([-6.5,-3,-1,0,1,2,3.5]); TB=np.array([(.12,8.85,2.75,2.95),(.30,8.85,2.80,2.75),(.40,8.78,2.70,2.54),(.42,8.84,2.45,2.44),(.50,8.95,2.15,2.36),(.60,9.05,1.98,2.30),(.80,9.05,2.35,2.30)])   # tronco medido na malha: centro x, centro z, meia largura, meia altura
    def tronco(p):
        q=np.stack([np.interp(p[:,1],TY,TB[:,i]) for i in range(4)],1); dx,dz=p[:,0]-q[:,0],p[:,2]-q[:,1]; k0=np.sqrt((dx/q[:,2])**2+(dz/q[:,3])**2); k1=np.sqrt((dx/q[:,2]**2)**2+(dz/q[:,3]**2)**2); return np.maximum(k0*(k0-1)/np.maximum(k1,1e-6),-6.5-p[:,1])
    def pele(p):
        d=elip(p,(-.12,-12.25,13.65),(1.98,2.35,2.05) if ID!='Filhote' else (1.80,2.12,2.00)); d=une(d,elip(p,(-.1,-13.0,12.45),(1.55,1.7,1.25)),.5)
        d=une(d,cone(p,(-.05,-11.6,13.0),(0,-7.2,10.4),1.72*ps,2.55*ps),.9); d=une(d,elip(p,(0,-7.2,8.9),(2.55,2.9,3.1)),1.0)
        if ID!="Filhote":
            d=une(d,cone(p,(0,-5.5,9.0),(0,-1.5,8.9),2.75,2.72),.8)
            for s in(-1,1): d=une(d,cone(p,(s*1.75,-7.2,9.8),(s*1.72,-8.5,6.6),1.35,1.12),.7)
            return d
        d=une(d,tronco(p),.7)
        for a_,b_,c_ in(((1.80,-7.3,9.7,1.45),(2.02,-7.85,6.5,1.30),(1.97,-7.80,3.9,1.07)),((-1.72,-7.3,9.7,1.42),(-1.78,-7.68,6.5,1.26),(-1.72,-7.57,3.9,.98))): d=une(d,np.minimum(cone(p,a_[:3],b_[:3],a_[3],b_[3]),cone(p,b_[:3],c_[:3],b_[3],c_[3])),.55)
        return d
    def grad(p,h_=.03):
        g=np.stack([pele(p+np.eye(3)[i]*h_)-pele(p-np.eye(3)[i]*h_) for i in range(3)],1); return g/np.maximum(np.linalg.norm(g,axis=1),1e-9)[:,None]
    def cola(p,it=14):
        for _ in range(it): p=p-grad(p)*pele(p)[:,None]*.85
        return p
    m=M>.002; Y=co.copy()
    if P["bor"]:                                                             # a borda de tras da juba (e a pele por baixo dela) anda para a frente
        tr=(1-perna)*(1-ore)*vis; y=co[:,1]; f=su(y,-11.0,-3.6)*(1-su(y,-3.6,2.0)); Y[:,1]=y-P["bor"]*f*tr
    alvo=Y.copy(); alvo[m]=cola(Y[m]); alt=np.linalg.norm(Y-alvo,axis=1)
    if ID=="Filhote":
        # a barriga peluda tambem vira pele lisa
        bar=su(-co[:,1],-3.5,-1.5)*(1-su(co[:,2],7.0,7.8))*(1-su(perna,.05,.3))*(1-rab)*vis*(~NOVA); M=np.maximum(M,bar*su(pele(co),.02,.25)); alvo[M>.002]=cola(co[M>.002])
        import bmesh
        from mathutils.bvhtree import BVHTree
        from mathutils.kdtree import KDTree
        M2=su(M,0,.38); co=co*(1-M2[:,None])+alvo*M2[:,None]
        PF=[tuple(p.vertices) for p in me.polygons]; fora=np.array([M[list(f)].mean()>.5 or M[list(f)].max()>.92 for f in PF]); usa=np.zeros(n,bool); usaF=np.zeros(n,bool)
        for f,x_ in zip(PF,fora):
            for i in f: usa[i]|=not x_; usaF[i]|=x_
        borda=usa&usaF; anel=np.where(borda,0,99); viz2=[[] for _ in range(n)]
        for f,x_ in zip(PF,fora):
            if not x_:
                for i in f: viz2[i]+=f
        for k_ in range(1,6):
            for i in np.where(anel==k_-1)[0]:
                for j in viz2[i]: anel[j]=min(anel[j],k_)
        # borda da parte que fica: lisa e colada na pele nova, um fio acima dela
        for _ in range(6):
            q=co.copy()
            for i in np.where(borda)[0]: L=[j for j in viz[i] if borda[j]]; q[i]=co[i]*.4+co[L].mean(0)*.6 if len(L)>1 else co[i]
            co=q
        b1=(anel<=1)&vis&~NOVA; co[b1]=cola(co[b1]); co[b1]+=grad(co[b1])*.016; b2=(anel==2)&vis&~NOVA; co[b2]=co[b2]*.65+(cola(co[b2])+grad(co[b2])*.02)*.35
        # pele nova: malha uniforme tirada direto da forma (cubos de .30 colados na superficie), com ombro, cotovelo e peito numa peca so
        HG=.34; gx,gy,gz=np.arange(-4.2,4.21,HG),np.arange(-15.6,3.41,HG),np.arange(2.7,17.1,HG); GX=np.stack(np.meshgrid(gx,gy,gz,indexing="ij"),-1); sh=GX.shape[:3]; DV=pele(GX.reshape(-1,3)).reshape(sh); ce=tuple(x-1 for x in sh); so=np.zeros(ce+(3,)); ct=np.zeros(ce)
        cz_=lambda a_,o_:a_[o_[0]:o_[0]+ce[0],o_[1]:o_[1]+ce[1],o_[2]:o_[2]+ce[2]]; CA=[(i,j,k_) for i in(0,1) for j in(0,1) for k_ in(0,1)]
        for a_ in CA:
            for e_ in range(3):
                if a_[e_]: continue
                b_=tuple(x+(q==e_) for q,x in enumerate(a_)); d0,d1=cz_(DV,a_),cz_(DV,b_); m_=(d0<0)!=(d1<0); t_=np.where(m_,d0/np.where(m_,d0-d1,1),0)[...,None]; so+=np.where(m_[...,None],cz_(GX,a_)*(1-t_)+cz_(GX,b_)*t_,0); ct+=m_
        idn=np.full(ce,-1); idn[ct>0]=np.arange(int((ct>0).sum())); PT=so[ct>0]/ct[ct>0][:,None]; fp=[]
        for e_ in range(3):
            u_,w_=[q for q in range(3) if q!=e_]; d0=DV.take(range(sh[e_]-1),e_); d1=DV.take(range(1,sh[e_]),e_)
            for c_ in np.argwhere((d0<0)!=(d1<0)):
                if min(c_[u_],c_[w_])<1 or c_[u_]>=ce[u_] or c_[w_]>=ce[w_]: continue
                q=[]
                for du,dw in((1,1),(0,1),(0,0),(1,0)): v_=c_.copy(); v_[u_]-=du; v_[w_]-=dw; q.append(int(idn[tuple(v_)]))
                fp.append(tuple(q))
        ep=np.array(sorted({(min(x,y),max(x,y)) for f in fp for x,y in zip(f,f[1:]+f[:1])})); gp=np.maximum(np.bincount(ep.ravel(),minlength=len(PT)),1)[:,None]
        for _ in range(5): q=np.zeros_like(PT); np.add.at(q,ep[:,0],PT[ep[:,1]]); np.add.at(q,ep[:,1],PT[ep[:,0]]); PT=cola(PT*.5+q/gp*.5,4)
        arvK=BVHTree.FromPolygons([V(c) for c in co],[f for f,x_ in zip(PF,fora) if not x_]); FK=[f for f,x_ in zip(PF,fora) if not x_]; dentro=np.zeros(len(PT),bool)
        for i,p_ in enumerate(PT):
            q=arvK.find_nearest(V(p_)); f=FK[q[2]]
            if q[3]<1.1 and min(anel[j] for j in f)>=1 and vis[f[0]] and not NOVA[f[0]]: dentro[i]=True
        fp=[f for f in fp if not all(dentro[k_] for k_ in f)]; up_=sorted({k_ for f in fp for k_ in f}); PT[dentro]-=grad(PT[dentro])*.14; print("PELE_NOVA",len(up_),"pontos",len(fp)*2,"tris; ficam",sum(len(f)-2 for f in FK),"tris")
        # pesos por lugar do corpo: a mesma conta serve para a pele nova e para a borda do que ficou, entao a emenda nunca abre
        EK=np.array([(-.12,-14.6,13.7),(-.12,-13.0,13.5),(-.06,-11.4,12.8),(0,-9.4,11.2),(0,-7.4,9.7),(0,-5.0,9.1),(0,-2.0,8.95),(0,4.0,8.9)]); BN=["Cabeca","Pescoco2","Pescoco1","Peito","Coluna2","Coluna1","Mandibula","Escapula_DD","Umero_DD","Cotovelo_Aux_DD","Antebraco_DD","Escapula_DE","Umero_DE","Cotovelo_Aux_DE","Antebraco_DE"]
        def pesos(p):
            best=np.full(len(p),1e9); y=np.zeros(len(p))
            for a_,b_ in zip(EK[:-1],EK[1:]): ab=b_-a_; t_=np.clip(((p-a_)@ab)/(ab@ab),0,1); q=a_+t_[:,None]*ab; d=np.linalg.norm(p-q,axis=1); m_=d<best; best=np.where(m_,d,best); y=np.where(m_,q[:,1],y)
            y=y+(np.maximum(y,-5.2)-y)*su(-p[:,2],-11.3,-7.2)*su(p[:,1],-12.3,-9.7); z=p[:,2]; O=np.zeros((len(p),len(BN))); lim=[(-11.9,-9.0),(-9.8,-6.9),(-7.5,-4.6),(-2.6,.2),(1.0,4.2)]; r=np.ones(len(p))
            for i,(a_,b_) in enumerate(lim): k_=su(y,a_,b_); O[:,i]=r*(1-k_); r=r*k_
            O[:,5]=r; jw=su(-p[:,1],12.3,13.2)*su(-z,-12.7,-12.1); O[:,6]=O[:,0]*jw; O[:,0]*=1-jw
            for lado_,s_ in((7,1),(11,-1)):
                x=p[:,0]*s_; L=su(-z,-9.4,-6.4)*np.maximum(su(x,.35,1.25),su(-z,-6.0,-5.5)*(x>0))*su(-p[:,1],4.3,5.9); es=.55*su(x,1.1,2.3)*su(-p[:,1],3.6,5.6)*su(p[:,1],-10.6,-9.2)*su(-z,-11.8,-10.2)*(1-L)
                O[:,:7]*=(1-L-es)[:,None]; O[:,lado_]+=es; co_=.68*su(-z,-6.3,-5.4)*su(z,3.3,4.5); um=su(z,4.7,5.7); O[:,lado_+1]=L*(1-co_)*um; O[:,lado_+2]=L*co_; O[:,lado_+3]=L*(1-co_)*(1-um)
            return O/np.maximum(O.sum(1),1e-9)[:,None]
        def semjuba(d): o={}; [o.__setitem__("Pescoco1" if k.startswith("Juba") else k,o.get("Pescoco1" if k.startswith("Juba") else k,0)+w) for k,w in d.items()]; return o
        WM=pesos(PT); WB=pesos(co)
        # monta a malha final do filhote
        bm=bmesh.new(); bm.from_mesh(me); bm.verts.ensure_lookup_table(); bm.faces.ensure_lookup_table(); bm.verts.layers.float.new("MIST"); velha=bm.loops.layers.uv.new("VELHA"); dl=bm.verts.layers.deform.verify(); pn=bm.faces.layers.int.new("NOVAPELE"); el=bm.faces.layers.int.new("ORELHA"); uvl=bm.loops.layers.uv["UV"]; velha=bm.loops.layers.uv["VELHA"]; mi_=bm.verts.layers.float["MIST"]; gid={g.name:g.index for g in C.vertex_groups}
        for i,v in enumerate(bm.verts): v.co=V(co[i]); v[mi_]=max({0:1.0,1:.80,2:.45,3:.18}.get(int(anel[i]),0),0) if vis[i] and not NOVA[i] else 0.0
        for i,v in enumerate(bm.verts):                                          # a borda do que fica usa a mesma conta de pesos
            if not vis[i] or NOVA[i]: continue
            d=semjuba(W[i]); m_=max({0:1.0,1:.8,2:.5,3:.2}.get(int(anel[i]),0),float(M2[i]) if anel[i]<6 else 0)
            if m_>0: e_={BN[k_]:WB[i,k_] for k_ in np.argsort(-WB[i])[:4]}; d={k_:d.get(k_,0)*(1-m_)+e_.get(k_,0)*m_ for k_ in set(d)|set(e_)}
            dv=v[dl]; dv.clear()
            for k_,w_ in d.items():
                if w_>.01: dv[gid[k_]]=w_
        for f in bm.faces:
            for l in f.loops: l[velha].uv=l[uvl].uv
            f[el]=int(NOVA[f.verts[0].index])
        mortas=[f for f in bm.faces if fora[f.index]]; nv={}
        for i in up_:
            v=bm.verts.new(V(PT[i])); nv[i]=v; dv=v[dl]
            for k_ in np.argsort(-WM[i])[:4]:
                if WM[i,k_]>.01: dv[gid[BN[k_]]]=float(WM[i,k_])
        esc_=.030; NF=[]                                                         # studs -> textura (o pacote acerta a escala depois)
        for f in fp:
            q=bm.faces.new([nv[k_] for k_ in f]); q.smooth=True; q[pn]=1; q.normal_update(); c_=sum((v.co for v in q.verts),V())/4; g_=grad(np.array([c_]))[0]
            if q.normal.dot(V(g_))<0: q.normal_flip()
            NF.append(q)
        # abre a pele em pedacos vistos de lado, de cima e de frente; o pelo (sentido vertical da textura) corre para tras no corpo e para baixo na pata e no peito
        rot={}
        for q in NF: w_=[q.normal.x,-q.normal.x,q.normal.y*.9,-q.normal.y*.9,q.normal.z,-q.normal.z]; rot[q]=int(np.argmax(w_))
        for _ in range(4):
            r2={}
            for q in NF:
                c_=[rot[q]]+[rot[x] for e_ in q.edges for x in e_.link_faces if x is not q and x in rot]; m_=max(set(c_),key=c_.count); r2[q]=m_ if c_.count(m_)>=3 else rot[q]
            rot=r2
        for q in NF:
            r=rot[q]; c_=q.calc_center_median(); pt=c_.z<6.6; k_=r+(10 if pt else 0)
            for l in q.loops: x_,y_,z_=l.vert.co; u_,v_=((x_,z_) if r in(2,3) else (y_,z_) if pt and r<2 else (z_,y_) if r<2 else (x_,y_)); l[uvl].uv=(-5-k_*1.0+u_*esc_,v_*esc_); l[velha].uv=(0,0)
        bmesh.ops.delete(bm,geom=mortas,context="FACES"); bmesh.ops.delete(bm,geom=[v for v in bm.verts if not v.link_faces],context="VERTS")
        # orelhas: ilhas proprias (concha aberta), para nao dividir cor com o corpo
        for lado_ in(0,1):
            fs=[f for f in bm.faces if f[el] and (f.calc_center_median().x>0)==(lado_==0)]
            if not fs: continue
            vs={v for f in fs for v in f.verts}; ce_=sum((v.co for v in vs),V())/len(vs); fr_=V(((1 if lado_==0 else -1)*.48,-1,.12)).normalized(); up2=(V((0,0,1))-fr_*fr_.z).normalized(); ri2=up2.cross(fr_)
            for f in fs:
                costas=f.normal.dot(fr_)<0 or (f.calc_center_median()-ce_).dot(fr_)<-.33
                for l in f.loops: d_=l.vert.co-ce_; l[uvl].uv=(-3+lado_*.2+costas*.1+d_.dot(ri2)*(-1 if costas else 1)*esc_*1.3,d_.dot(up2)*esc_*1.3)
        bm.to_mesh(me); bm.free(); me.update()
        C.data.uv_layers.active=C.data.uv_layers["UV"]; bpy.context.view_layer.objects.active=C; bpy.ops.object.select_all(action="DESELECT"); C.select_set(True); bpy.ops.object.mode_set(mode="EDIT"); bpy.ops.mesh.select_all(action="SELECT"); bpy.ops.uv.select_all(action="SELECT")
        print("PACOTE",bpy.ops.uv.pack_islands(rotate=False,scale=True,margin_method="FRACTION",margin=.006)); bpy.ops.object.mode_set(mode="OBJECT"); me=C.data
        n=len(me.vertices); co=np.empty(n*3); me.vertices.foreach_get("co",co); co=co.reshape(-1,3); PELE0=co.copy(); nm={g.index:g.name for g in C.vertex_groups}; W=[]
        for v in me.vertices:
            d={nm[g.group]:g.weight for g in v.groups if g.weight>0 and nm[g.group] in H}; t_=sum(d.values()) or 1; W.append({k:w/t_ for k,w in d.items()})
        rab=peso(lambda k:k.startswith(("Cauda","Tufo"))); fn=np.array([a_.value for a_ in me.attributes["NOVAPELE"].data]); fo=np.array([a_.value for a_ in me.attributes["ORELHA"].data]); fm=np.array([a_.value for a_ in me.attributes["MIST"].data])
    else:
        k=P["jub"]; dire=(Y-alvo); R=alvo+dire*k
        # pontas em cima da cabeca e do pescoco: curtas; peito e queixo primeiro (como num leao novo)
        co=Y*(1-M[:,None])+R*M[:,None]
        if ID=="Jovem":
            for i in range(2): co=np.where((M>.3)[:,None],co*.7+media(co)*.3,co)
    if ID=="Filhote":
        cz=peso(lambda k:k in("Cabeca","Mandibula") or k.startswith(("Palpebra","Labio","Lingua"))); q_=(co[:,2]<11.75)&(co[:,1]<-12.4)&(cz>.5); co[q_,2]=11.75-(11.75-co[q_,2])*.42
        q_=(co[:,1]<-13.7)&(cz>.3); co[q_,1]=-13.7+(co[q_,1]+13.7)*.70
        for ex_ in(.65,-1.11):
            c0=np.array((ex_-(.0),-14.05,14.30)); d=co-c0; r=np.sqrt(d[:,0]**2+d[:,2]**2+(d[:,1]*.6)**2); f=(1-su(r,.30,.95))*(cz>.5); co=co+d*np.array((1,.25,1))*(.24*f)[:,None]
    # tufo da cauda: encolhe em volta do eixo do rabo
    eixo=[np.array(H["Cauda%d"%i]) for i in range(1,7)]+[np.array(B["Cauda6"].tail_local)]
    for i in np.where(rab>.5)[0]:
        p=co[i]; best=None
        for j,(a,b) in enumerate(zip(eixo[:-1],eixo[1:])):
            t=float(np.clip(((p-a)@(b-a))/((b-a)@(b-a)),0,1.0 if j<5 else 1.35)); c=a+t*(b-a); d=np.linalg.norm(p-c)
            if best is None or d<best[0]: best=(d,c,j+t)
        d,c,s=best; f=float(su(np.array([s]),3.4,4.4)[0]); alvo_r=.30; r=d*(P["tuf"]); r=max(r,min(d,alvo_r*.55)); co[i]=p+(c+(p-c)/max(d,1e-6)*r-p)*f
        if s>5: co[i]=co[i]+(eixo[5]-co[i])*(1-P["tuf"])*.45*float(su(np.array([s]),5,6.2)[0])
# -------------------------------------------------------------------- proporcoes por osso (os clipes continuam valendo: os ossos mudam de lugar, nunca de direcao)
FR=("Umero","Antebraco","Punho","Cotovelo","Coxa","Canela"); PE=("Mao","Dedos","Metatarso"); PERNA=FR+PE; S={}; cb=V((P["cab"],P["foc"]*.5+P["cab"]*.5,P["cab"]))
for k in H:
    v=V((1,1,1))
    if k in("Cabeca","Mandibula") or k.startswith(("Lingua","Palpebra","Labio")): v=V((P["cab"],P["foc"],P["cab"]))
    elif k.startswith("Orelha"): v=V((P["cab"]*P["ore"],P["cab"],P["cab"]*P["ore"]))
    elif k.startswith("Pescoco") or k.startswith("Juba"): v=V((P["cab"]*.45+P["tro"]*.55,P["com"],1.0))
    elif k in("Coluna1","Coluna2","Quadril","Peito") or k.startswith("Escapula"): v=V((P["tro"],P["com"],1))
    elif k.startswith("Cauda") or k.startswith("Tufo"): v=V((P["per"],P["per"],1))
    elif k.startswith(FR): v=V((P["per"],P["per"],1))
    elif k.startswith(PE): v=V((P["pat"],P["pat"],P["pat"]))
    S[k]=v
mul=lambda a,v:V((a.x*v.x,a.y*v.y,a.z*v.z)); N={}
def novo(k):
    if k in N: return N[k]
    p=PAI[k]
    if not p: N[k]=H[k].copy()
    elif k.startswith(PERNA) and p.startswith(PERNA): N[k]=novo(p)+(H[k]-H[p])          # perna: mesmo comprimento de osso
    elif k.startswith(("Cauda2","Cauda3","Cauda4","Cauda5","Cauda6","Tufo")): N[k]=novo(p)+(H[k]-H[p])
    else: N[k]=novo(p)+mul(S[p],H[k]-H[p])
    if k.startswith(PERNA): N[k].z=H[k].z
    return N[k]
for k in H: novo(k)
if ID!="Adulto":
    out=np.empty_like(co); rostoZ=peso(lambda k:k in("Cabeca","Mandibula")); per_=peso(lambda k:k.startswith(PERNA))
    c=co.copy(); f=(1-rostoZ)*np.clip(1-per_*1.4,0,1); b=c[:,2]<8.6; c[b,2]=c[b,2]+((8.6-(8.6-c[b,2])*P["ven"])-c[b,2])*f[b]
    for i in range(n):
        r=V(); p=V(c[i])
        for k,w_ in W[i].items():
            h_,q=H[k].copy(),N[k].copy()
            if k.startswith(PE): h_.z=0; q.z=0
            elif k.startswith(PERNA): h_.z=0; q.z=0
            r+=(q+mul(S[k],p-h_))*w_
        out[i]=r
    # patas nunca abaixo do chao nem boiando
    pz=np.minimum(out[:,2],1e9); chao=float(X0[:,2].min()); out[:,2]=np.maximum(out[:,2],chao); co=out
    me.vertices.foreach_set("co",co.ravel()); me.update()
    if SAI!="-":                                                             # dados para pintar a pele desta idade (k3_filhote.py)
        me.calc_loop_triangles(); alt_=alt; lt=np.array([t.loops for t in me.loop_triangles]); lv=np.array([t.vertices for t in me.loop_triangles]); uu=np.empty(len(me.loops)*2,np.float32); me.uv_layers["UV"].data.foreach_get("uv",uu); nn=np.empty(n*3,np.float32); me.vertices.foreach_get("normal",nn)
        dd=dict(uv=uu.reshape(-1,2)[lt],v=lv,co=co,no=nn.reshape(-1,3))
        if ID=="Filhote": vv=np.empty(len(me.loops)*2,np.float32); me.uv_layers["VELHA"].data.foreach_get("uv",vv); pi=np.array([t.polygon_index for t in me.loop_triangles]); dd.update(velha=vv.reshape(-1,2)[lt],nova=fn[pi],orelha=fo[pi],pele0=PELE0,mist=fm)
        else: dd.update(M=M,co0=X0,alt=alt,vis=vis,rosto=rosto,rab=rab,perna=perna)
        np.savez_compressed(os.path.join(os.path.dirname(os.path.abspath(bpy.data.filepath)),"export","clipes","idade_%s.npz"%ID),**dd)
    bpy.context.view_layer.objects.active=A; bpy.ops.object.mode_set(mode="EDIT"); T={b.name:b.tail_local.copy()-b.head_local for b in B}
    for e in A.data.edit_bones: e.use_connect=False
    for e in A.data.edit_bones: rol=e.roll; d=T[e.name]; e.head=N[e.name]; e.tail=N[e.name]+d; e.roll=rol
    bpy.ops.object.mode_set(mode="OBJECT")
if P["red"]<1:
    # o rosto fica inteiro; o corpo perde triangulos
    g=C.vertex_groups.new(name="_leve"); r_=peso(lambda k:k in("Cabeca","Mandibula") or k.startswith(("Labio","Palpebra","Lingua","Orelha")))
    for i in range(n): g.add([i],float(1-.85*(r_[i]*(X0[i,1]<-12.6))),"REPLACE")
    m_=C.modifiers.new("Leve","DECIMATE"); m_.ratio=P["red"]; m_.use_collapse_triangulate=True; m_.vertex_group="_leve"; bpy.context.view_layer.objects.active=C
    while C.modifiers[0].name!="Leve": bpy.ops.object.modifier_move_up(modifier="Leve")
    bpy.ops.object.modifier_apply(modifier="Leve"); C.vertex_groups.remove(C.vertex_groups["_leve"])
for f in me.polygons: f.use_smooth=True
if ID in("Filhote","Jovem") and me.has_custom_normals:
    bpy.context.view_layer.objects.active=C; bpy.ops.mesh.customdata_custom_splitnormals_clear()
tri=sum(len(p.vertices)-2 for p in me.polygons); zs=np.array([v.co.z for v in me.vertices]); print("IDADE",ID,"z %.2f a %.2f"%(zs.min(),zs.max()),"dim",[round(x,2) for x in C.dimensions],"tris",tri,"verts",len(me.vertices)); print("OSSOS_POS",{k:[round(x,2) for x in N[k]] for k in("Quadril","Coluna1","Pescoco1","Cabeca","Cauda1","Mao_DD","Metatarso_TD")})
if SAI!="-":
    mt=bpy.data.materials.new("M_Liso")
    for a_ in("VELHA",):
        if a_ in me.uv_layers: me.uv_layers.remove(me.uv_layers[a_])
    for a_ in("NOVAPELE","ORELHA","MIST"):
        if a_ in me.attributes: me.attributes.remove(me.attributes[a_])
    for a_ in list(me.color_attributes): me.color_attributes.remove(a_)            # cor por vertice (CorBoca) mancharia a textura no Roblox
    for i in range(len(C.material_slots)): C.material_slots[i].material=mt
    for v in me.vertices:
        for g in sorted(v.groups,key=lambda g:-g.weight)[4:]: C.vertex_groups[g.group].remove([v.index])
        t=sum(g.weight for g in v.groups)
        for g in v.groups: g.weight/=t or 1
    nm={g.index:g.name for g in C.vertex_groups}; us={nm[g.group] for v in me.vertices for g in v.groups if g.weight>.001}
    for b in A.data.bones:
        if b.name in us: continue
        v=min(me.vertices,key=lambda v:(v.co-b.head_local).length)
        if b.name not in C.vertex_groups: C.vertex_groups.new(name=b.name)
        if len(v.groups)>=4: C.vertex_groups[min(v.groups,key=lambda g:g.weight).group].remove([v.index])
        C.vertex_groups[b.name].add([v.index],.02,"REPLACE"); t=sum(g.weight for g in v.groups)
        for g in v.groups: g.weight/=t
        print("GARANTIDO",b.name)
    for o in bpy.context.scene.objects: o.select_set(o is C or o is A)
    bpy.context.view_layer.objects.active=A; bpy.ops.export_scene.gltf(filepath=os.path.abspath(SAI),export_format="GLB",use_selection=True,export_animations=False,export_skins=True,export_all_influences=False,export_tangents=False); print("EXPORT",round(os.path.getsize(SAI)/1e6,2),"MB")
