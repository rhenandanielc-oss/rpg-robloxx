"""Morte (27/12): as pernas cedem, o corpo tomba de lado, a cabeca cai por ultimo e ele fica deitado de lado, sem vida. blender -b <novos.blend> -P build/k5_morte.py -- <saida.blend> [so_final]
A 1a versao (Leao_Morte) terminava agachada, sem a barriga no chao. Aqui a queda usa o gerador ate as pernas cederem e depois mistura com uma pose final montada osso a osso; a altura e conferida na malha."""
import os,sys
D=os.path.dirname(os.path.abspath(__file__)); P=os.path.join(D,"e5","e5_20_clipes.py"); s=open(P,encoding="utf-8").read(); SAI=os.path.abspath(sys.argv[sys.argv.index("--")+1]); TESTE="so_final" in sys.argv
sys.argv=sys.argv[:sys.argv.index("--")]+["--",os.path.dirname(SAI),"nenhum","0"]; __file__=P
s=s[:s.index("# ------------------------------------------------------------------ principal")]; exec(compile(s,P,"exec"),globals())
arm.animation_data_create(); arm.animation_data.action=None
S=-1                                                                      # cai para x- ; as pernas ficam para x+
ROL=S*R(84); Q0=qy(-ROL)                                                  # qy(+) leva +Z para +X; queremos o dorso para x- : giro negativo em Y
Q0=Quaternion(Y,S*R(84))
def por(nome,extra=Quaternion()): orientar(nome,Q0@extra)                 # orientacao = repouso girado por 'extra' (no leao em pe) e depois deitado de lado
def aponta(nome,d):                                                       # aponta o osso para a direcao d dada no leao EM PE
    pb=PB[nome]; mirar(nome,pb.head+Q0@V(d).normalized()*3)
def final():
    zerar(); PB["Raiz"].location=BD["Raiz"].matrix_local.to_3x3().inverted()@V((-2.0,0.4,0)); upd()
    por("Quadril",qx(R(1))); por("Coluna1",qz(R(2))@qx(R(2))); por("Coluna2",qz(R(3))@qx(R(1))); por("Peito",qy(R(-4))@qx(R(-2)))
    # pescoco e cabeca descem para o chao (no leao em pe = para x-, porque ele esta deitado do lado x-)
    por("Pescoco1",qz(R(-14))@qx(R(10))); por("Pescoco2",qz(R(-26))@qx(R(16))); por("Cabeca",qz(R(-19))@qx(R(9))@qy(R(6)))
    PB["Mandibula"].rotation_quaternion=rot_local("Mandibula",qx(R(9))); PB["Lingua1"].rotation_quaternion=rot_local("Lingua1",qz(R(-14))@qx(R(4))); PB["Lingua2"].rotation_quaternion=rot_local("Lingua2",qz(R(-18))@qx(R(6)))
    for k in("D","E"): PB["Palpebra_"+k].rotation_quaternion=rot_local("Palpebra_"+k,qx(R(-42)*PALP_K)); PB["Orelha_"+k].rotation_quaternion=rot_local("Orelha_"+k,qx(R(10)))
    upd()
    # pernas soltas: de baixo (x-: DE, TE) rentes ao chao; de cima (x+: DD, TD) caem por cima delas. Direcoes no leao em pe (x, y, z)
    q=lambda x,y,z:(x,y,z)
    for p_,c in {"DE":[(-.10,-.55,-1),(-.04,.10,-1),(-.02,.05,-1),(0,-.45,-.8),(0,-.75,-.55)],"DD":[(-.05,-.75,-1),(-.36,-.12,-1),(-.34,.10,-1),(-.10,-.10,-1),(.05,-.5,-.8)],
                 "TE":[(-.05,.02,-1),(-.02,.42,-1),(0,-.02,-1),(0,-.62,-.75)],"TD":[(-.28,-.42,-1),(-.42,.38,-1),(-.32,-.05,-1),(0,-.55,-.8)]}.items():
        for b,d in zip(PERNAS[p_][1],c): aponta(b,d)
    for a_,f_ in AUX.items(): PB[a_].rotation_quaternion=Quaternion().slerp(PB[f_].rotation_quaternion,.5)
    upd()
def cauda_no_chao(k=1.0,z0=0.55):
    """deita a cauda: cada segmento aponta para um ponto rente ao chao, com curva leve para tras"""
    alt=[1.1,.62,.55,.90,1.5,1.35]; ang=[80,62,48,40,44,52]                  # graus a partir de +X para +Y
    for i,b in enumerate(CAUDA):
        pb=PB[b]; h=arm.matrix_world@pb.head; L=LEN[b]; dz=max(-L*.93,min(L*.93,alt[i]-h.z)); r=math.sqrt(L*L-dz*dz); a=R(ang[i]); mirar(b,h+V((math.cos(a)*r,math.sin(a)*r,dz)))
    for b,c in(("Tufo1","Cauda5"),("Tufo2","Cauda6")): PB[b].rotation_quaternion=PB[c].rotation_quaternion.copy()
    upd()
GI={g.index:g.name for g in ob.vertex_groups}; import numpy as np
def grupo(f): return np.array([i for i,v in enumerate(ob.data.vertices) if v.groups and f(max(v.groups,key=lambda g:g.weight))])
nome_=lambda g:GI[g.group]
CORPO=grupo(lambda g:not nome_(g).startswith(("Juba","Cauda","Tufo"))); CAB=grupo(lambda g:nome_(g) in("Cabeca","Mandibula")); TRONCO=grupo(lambda g:nome_(g) in("Quadril","Coluna1","Coluna2","Peito")); PATAS={p_:grupo(lambda g,p_=p_:nome_(g).endswith("_"+p_)) for p_ in PERNAS}; CAU=grupo(lambda g:nome_(g).startswith(("Cauda","Tufo")))
def medir(): Pm=malha(); return {n:round(float(Pm[i,2].min()),2) for n,i in (("corpo",CORPO),("cabeca",CAB),("tronco",TRONCO),("cauda",CAU),*PATAS.items())}
def assenta(alvo=-0.30):
    """poe a altura da Raiz para o tronco encostar no chao"""
    for _ in range(3):
        upd(); z=float(malha()[TRONCO,2].min()); d=alvo-z; PB["Raiz"].location=PB["Raiz"].location+BD["Raiz"].matrix_local.to_3x3().inverted()@V((0,0,d))
        if abs(d)<.01: break
    upd()
final(); assenta(); cauda_no_chao(); print("FINAL",medir())
FIM=({pb.name:pb.rotation_quaternion.copy() for pb in PB},PB["Raiz"].location.copy())
if TESTE:
    act=bpy.data.actions.new("Leao_J_MorteFinal"); act.use_fake_user=True; arm.animation_data.action=act
    for f in(1,2):
        for pb in PB: pb.keyframe_insert("rotation_quaternion",frame=f)
        PB["Raiz"].keyframe_insert("location",frame=f)
    bpy.ops.wm.save_as_mainfile(filepath=SAI); print("FIM_TESTE"); sys.exit(0)
# ---------------------------------------------------------------- queda
DUR=3.6
def c_queda(t,fase):
    c=base_foco(t,fase); b=pulso(t,0.0,0.5); cai=rampa(t,0.28,1.15); fr=rampa(t,0.28,0.95)
    c.update(z=0.12*b-3.3*cai,y=-0.35*b,pitch=R(-2)*b+R(6)*fr*(1-rampa(t,0.9,1.3)),roll=R(3)*math.sin(2*math.pi*2.2*t)*janela(t,0.2,1.0,0.2,0.3)+S*R(16)*rampa(t,0.8,1.3),pesc=R(12)*b-R(30)*cai,cab_pitch=R(14)*b-R(16)*cai,cab_roll=S*R(14)*cai,cab_yaw=R(10)*b,
             mand=R(20)*janela(t,0.0,0.9,0.12,0.4)+R(9)*cai,labio=.2*b,palp=R(-34)*b-R(16)*cai-R(24)*rampa(t,1.0,1.7),orelha=(R(22)*b+R(10)*cai,)*2,meta_dian=R(-20)*rampa(t,0.45,1.1),meta_tras=R(-42)*rampa(t,0.5,1.25),cauda_base=R(10)*b,cauda_amp=R(5)*(1-cai),cauda_f=1.2,cauda_yaw=R(10)*cai)
    c["resp"]=0.0; return c
AG_Q={"DD":[dict(t0=0.40,t1=0.72,alvo=V((0.5,-1.3,0)),h=.45)],"DE":[dict(t0=0.55,t1=0.90,alvo=V((0.3,-1.7,0)),h=.45)],"TD":[dict(t0=0.62,t1=0.95,alvo=V((0.6,-0.7,0)),h=.4)],"TE":[dict(t0=0.78,t1=1.08,alvo=V((0.4,-1.2,0)),h=.4)]}
cl=dict(dur=DUR,loop=False,inicio_repouso=True,agenda=AG_Q,marcha=_P,vel=_0,rumo=_0,corpo=c_queda,piscar_auto=False); quad=simular(cl); N=len(quad)
desce=np.zeros(N)
for i,q in enumerate(quad): posar(q); desce[i]=max(SOBRA[0],0)*1.15
for i,q in enumerate(quad): q["corpo"]["z"]-=float(np.convolve(np.pad(desce,4,mode="edge"),np.ones(9)/9,mode="valid")[i])
def acel(t,a,b,quique=.05,p=2.2):
    """cai acelerando (gravidade), bate e volta um pouco"""
    x=(t-a)/(b-a)
    if x<=0: return 0.0
    if x<1: return x**p
    y=(t-b)/.30; return 1-quique*math.sin(math.pi*min(y,1))*(1-y*.0) if y<1 else 1.0
# tempo de cada parte: (comeca, chega)
TP={"tronco":(0.90,1.62),"pesc":(1.0,1.82),"cabeca":(1.05,1.93),"pernas_c":(1.05,1.90),"pernas_b":(0.90,1.62),"cauda":(0.95,2.15),"rosto":(1.0,2.1)}
def parte(b):
    if b in("Quadril","Raiz"): return "tronco"
    if b.startswith(("Coluna","Peito")): return "tronco"
    if b.startswith("Pescoco"): return "pesc"
    if b=="Cabeca": return "cabeca"
    if b.startswith(("Cauda","Tufo")): return "cauda"
    if b.endswith(("_DD","_TD")): return "pernas_c"
    if b.endswith(("_DE","_TE")): return "pernas_b"
    return "rosto"
act=bpy.data.actions.new("Leao_J_Morte"); act.use_fake_user=True; arm.animation_data.action=act; alt=[]; guarda=[]
for i,q in enumerate(quad):
    t=i/30; posar(q); A=({pb.name:pb.rotation_quaternion.copy() for pb in PB},PB["Raiz"].location.copy())
    for pb in PB:
        k=acel(t,*TP[parte(pb.name)],quique=.045 if parte(pb.name) in("tronco","pernas_c") else .03); a,b=A[0][pb.name],FIM[0][pb.name]
        if a.dot(b)<0: b=-b
        pb.rotation_quaternion=a.slerp(b,min(k,1.0))
    k=acel(t,*TP["tronco"],quique=0); L=A[1].lerp(FIM[1],k); PB["Raiz"].location=L; upd()
    # as patas escorregam para fora antes do corpo tombar (sem isso ele ficava "em pe" em cima delas no meio da queda)
    ex=S*R(84)*max(0.0,min(suave((t-0.72)/.62)-k,.46))
    if abs(ex)>.01:
        for b in("Umero_DD","Umero_DE","Coxa_TD","Coxa_TE"):
            M=PB[b].matrix.copy(); PB[b].matrix=Matrix.LocRotScale(M.translation,(Quaternion(Y,ex)@M.to_quaternion()),None); upd()
    # nada do corpo entra no chao e o tronco nao flutua depois de tombar
    m=medir(); d=0.0; lim=-0.12-0.2*min(k,1)
    if m["corpo"]<lim: d=lim-m["corpo"]
    if k>=1 and m["tronco"]+d>-0.28: d+=-0.28-(m["tronco"]+d)
    alt.append(d); guarda.append(({pb.name:pb.rotation_quaternion.copy() for pb in PB},PB["Raiz"].location.copy(),t,k))
alt=np.array(alt); suav=np.convolve(np.pad(alt,2,mode="edge"),np.array([1,2,3,2,1])/9,mode="valid"); suav[:20]=alt[:20]*0 if abs(alt[:20]).max()<.15 else suav[:20]
inv=BD["Raiz"].matrix_local.to_3x3().inverted(); pior={}
for i,(rot,loc,t,k) in enumerate(guarda):
    f=i+1; sc.frame_set(f)
    for b,q_ in rot.items(): PB[b].rotation_quaternion=q_
    ex=.05*math.sin(math.pi*min(max((t-2.2)/.9,0),1))                      # ultimo suspiro
    PB["Coluna2"].rotation_quaternion=PB["Coluna2"].rotation_quaternion@Quaternion(X,ex*.6)
    PB["Raiz"].location=loc+inv@V((0,0,float(suav[i])))
    upd()
    if k>=.6:                                                             # a cauda acompanha ate deitar no chao
        rq={b:PB[b].rotation_quaternion.copy() for b in CAUDA+["Tufo1","Tufo2"]}; cauda_no_chao(); w=suave((t-1.45)/.7)
        for b,a in rq.items(): c=PB[b].rotation_quaternion.copy(); c=-c if a.dot(c)<0 else c; PB[b].rotation_quaternion=a.slerp(c,w)
        upd()
    if t>.75:                                                              # a cauda nunca entra no chao: cada pedaco que passaria do chao dobra para cima
        for b in CAUDA+["Tufo1","Tufo2"]:
            pb=PB[b]; h=arm.matrix_world@pb.head; e=arm.matrix_world@pb.tail; lim=min({"Cauda4":.90,"Cauda5":1.5,"Cauda6":1.35,"Tufo1":1.5,"Tufo2":1.35}.get(b,.5),max(h.z,.5)); L_=(e-h).length
            if e.z<lim-.01:
                dz=max(-L_*.93,min(L_*.93,lim-h.z)); hz=V((e.x-h.x,e.y-h.y,0)); hz=hz.normalized() if hz.length>.05 else V((.3,1,0)).normalized(); mirar(b,h+hz*math.sqrt(L_*L_-dz*dz)+V((0,0,dz)))
        upd()
    for pb in PB: pb.keyframe_insert("rotation_quaternion",frame=f)
    PB["Raiz"].keyframe_insert("location",frame=f)
    if i%6==0 or i==N-1: print("Q",f,"k%.2f"%k,medir())
sc.frame_start,sc.frame_end=1,N
bpy.ops.wm.save_as_mainfile(filepath=SAI); print("MORTE_OK",N)
