"""pele lendaria do abismo: agua viva e luz propria correndo nas frestas em ondas. python build/t2_lendaria.py -> tex/T_lend_cor_1/2.png , T_lend_brilho_1/2.png"""
import sys; sys.path.insert(0,__file__.replace('t2_lendaria.py','')); from t0_base import *; import t1_pinta as T1; from t1_pinta import T3,DT
def azula(cor,B):
    """tira o preto das escamas: azul de agua funda no lugar, com um brilho proprio fraco"""
    L=cor@np.array([.30,.59,.11],'f4'); w=np.clip(1-L/.34,0,1); return cor+w[...,None]*np.array([.012,.105,.190],'f4'),(B+w*.20 if B.ndim==2 else B+w[...,None]*.20)
c3=lambda *v:np.array(v,'f4'); G2=lambda a,s:np.exp(-(a/s)**2)
def beira(c,uvz):
    """distancia ate a beira das nadadeiras e do leque (studs)"""
    e=np.full(c.P.shape[:2],9.,'f4'); 
    for reg,x0,x1 in((1,6.4,22.9),(4,5.2,13.1),(5,1.6,12.2)):
        m=np.repeat(uvz['reg']==reg,3); q=uvz['co'].reshape(-1,3)[m]
        if not len(q): continue
        xs=np.linspace(x0,x1,26); a=np.array([q[abs(q[:,0]-v)<.55,1].min() if (abs(q[:,0]-v)<.55).any() else np.nan for v in xs]); b=np.array([q[abs(q[:,0]-v)<.55,1].max() if (abs(q[:,0]-v)<.55).any() else np.nan for v in xs]); ok=~np.isnan(a); a=np.interp(xs,xs[ok],a[ok]); b=np.interp(xs,xs[ok],b[ok]); M=c.G==reg; x,y=c.P[...,0][M],c.P[...,1][M]; e[M]=np.minimum(np.minimum(y-np.interp(x,xs,a)+.12,np.interp(x,xs,b)-y),(q[:,0].max()-x)*.8)
    return np.clip(e,0,9)
for i,nm in((1,'L_frente'),(2,'L_corpo')):
    c=campos(nm); uvz=np.load('assado/%s_uv.npz'%nm); P,R=c.P,c.R; x,y,h=P[...,0],P[...,1],P[...,2]; tom=tri(T3,P,R,5.2)[...,0]; me=fbm(P,1.6,2.); gr=fbm(P,6.,9.); nad=np.maximum(np.maximum(su(x,6.5,9.0)*su(y,-17,-15.5)*su(-y,1,2.5),su(x,5.6,7.6)*su(y,2,3.5)*su(-y,-16,-14)),su(x,1.5,3.6)*su(y,20.2,22.)); be=beira(c,uvz); ao=np.clip(c.ao,0,1)
    # ---- agua por dentro: do abismo (dorso) ao azul-esverdeado claro (ventre, garganta, nadadeiras)
    alt=su(h,2.2,8.6)*.6+.4*su(R[...,2],-.6,.7); f=np.clip(alt+.35*(gr-.5),0,1); f=f*(1-nad)+nad*np.clip(.80-.75*su(-be,-2.6,0)-.25*su(x,8,20)+.3*(gr-.5),0,1)
    fundo,meio,claro=c3(.020,.088,.205),c3(.032,.185,.325),c3(.050,.365,.385); cor=np.where((f<.5)[...,None],mix(np.broadcast_to(claro,P.shape),meio,su(f,0,.5)),mix(np.broadcast_to(meio,P.shape),fundo,su(f,.5,1.)))
    # causticas: rede de luz mole como no fundo do mar
    q=P+1.1*np.dstack([ruido(P,2.6,1.),ruido(P,2.6,5.),ruido(P,2.6,8.)]); ca=np.maximum(np.clip(1-np.abs(ruido(q,1.5,3.)*2-1)*3.6,0,1)**2,.6*np.clip(1-np.abs(ruido(q,.85,7.)*2-1)*3.2,0,1)**2)
    cor=cor*(.70+.55*tom[...,None]+.35*(me[...,None]-.5)); cor=cor*(1+.35*(gr[...,None]-.5))+ca[...,None]*c3(.035,.235,.300)*(1-.30*f)[...,None]
    are=su(c.r2,.055,.150)*su(c.r1,.004,.030); cor=mix(cor,c3(.10,.30,.40),are*.42); vao=su(-c.r2,.012,.095); fio=su(-c.r1,.005,.024); fr=np.maximum(vao,.62*fio); cor*=(1-.45*fr)[...,None]*(.5+.5*su(ao,.05,.8))[...,None]
    # ---- ondas da cabeca a cauda: cristas inclinadas, tortas como agua
    fase=y/8.2+.16*(h-5)/3.+.55*(fbm(P,7.,4.)-.5)+nad*.10*(x-6); o=.5+.5*np.sin(2*np.pi*fase); on=su(o,.38,.98); on2=su(.5+.5*np.sin(2*np.pi*(fase*2.35+.2+.5*gr)),.70,1.)*.45; on=np.maximum(on,on2)
    B=np.maximum(fr*(.16+1.0*on),ca*.24*on*(1-.25*f))*(1-.30*su(h,9.5,13.))
    # filetes de corrente: linhas finas que seguem a onda por cima das escamas, so nas cristas
    li=np.clip(1-np.abs(((ruido(q*c3(1.,.42,1.),1.05,12.)*2)%1)-.5)*9.,0,1)**1.5; B=np.maximum(B,li*on*su(me,.36,.62)*.46*(1-.4*f))
    # sulcos da garganta e do ventre acesos por dentro
    ve=su(-R[...,2],-.15,.5)*su(6.2-h,0,2.4)*(1-nad); B=np.maximum(B,ve*np.maximum(fr,.25*(1-tom))*(.40+.75*on)*(1-.35*su(y,2,18)))
    # beiras translucidas das nadadeiras e do leque + raios por dentro
    bd=np.exp(-be/.55)*nad; ra=np.clip(1-np.abs(((be*.0+(y*.9+x*.25)*.55+.5*ruido(P,2.2,3.))%1)-.5)*7,0,1)*su(x,6,12)*nad; B=np.maximum(B,bd*.95); B=np.maximum(B,.40*np.exp(-be/2.0)*nad*(.55+.45*on)); B=np.maximum(B,ra*.22*(1-f)*(.4+.6*on))
    # pontas das placas do dorso
    pt=su(c.r3,.10,.42)*su(h,9.6,13.2)*(np.abs(x)<2.2); B=np.maximum(B,pt*.75)
    # fotoforos: pontos vivos em fileiras no flanco e no queixo
    fo=np.zeros_like(B); g=np.random.default_rng(4)
    def fileira(ys,zf,r0,cond):
        global fo
        for k,yy in enumerate(ys): rr=r0*(1.35 if k%4==0 else .8+.4*g.random()); zz=zf(yy)+g.uniform(-.10,.10); d=np.hypot(y-yy-g.uniform(-.08,.08),h-zz); n_=np.where(cond,su(rr*1.25-d,0,rr*.55)+.35*np.exp(-(d/(rr*2.1))**2),0); fo=np.maximum(fo,n_)
    lat=(x>2.0)&(nad<.3)&(np.abs(R[...,0])>.25); fileira(np.arange(-19.5,20,.92),lambda v:np.interp(v,[-20,-13,-3,8,20],[5.6,6.9,6.5,5.3,3.4])+.35*np.sin(v*.75),.108,lat); fileira(np.arange(-4,17,1.35),lambda v:np.interp(v,[-4,8,17],[3.9,3.1,2.8])+.25*np.sin(v*.9+1),.085,lat); qx=(x>.6)&(c.G==0)&(R[...,2]<.55); fileira(np.arange(-29.0,-20.2,.62),lambda v:np.interp(v,[-29.2,-25,-21],[2.2,2.7,3.9]),.095,qx); fileira(np.arange(-28,-19.5,.95),lambda v:np.interp(v,[-28,-24,-20],[7.4,7.35,7.2]),.07,(x>1.6)&(c.G==0)); B=np.maximum(B,fo*c.pele)
    B=np.clip(B,0,1)*c.pele; verde=np.clip(.30+.75*(fbm(P,5.,21.)-.35)+.35*ve+.25*nad,0,1); luz_=mix(np.broadcast_to(c3(.10,.80,1.0),P.shape),c3(.12,1.0,.62),verde); quente=mix(luz_,c3(.80,1.,.97),np.clip((B-.72)/.28,0,1)*.6); halo=np.clip(bl(B*c.ok,6)/np.maximum(bl(c.ok.astype('f4'),6),.2),0,1); cor=cor+luz_*halo[...,None]*.13*c.pele[...,None]; cor=mix(cor,quente,np.clip(B*1.15,0,1))
    # boca: carne escura com brilho de fundo; dentes de vidro do mar
    fun=su(-22.3-y,0,3.6); car=mix(np.broadcast_to(c3(.05,.42,.42),P.shape),c3(.055,.075,.13),su(fun,.0,.75))*(.6+.5*me[...,None]); car=mix(car,c3(.10,.22,.30)*(.7+.5*me[...,None]),c.lingua); cor=mix(cor,car,c.carne); B=np.maximum(B,c.carne*((1-fun)*.55+.30*fio*c.lingua))
    L=np.full(P.shape[:2],1.,'f4')
    for tx,ty,tz,l,cm in DT: d=np.hypot(x-tx,y-ty); m=(d<.42)&(np.abs(h-tz)<1.6); w=1-np.clip(((h-tz)*(1 if cm else -1)+.5)/(l+.35),0,1); L=np.where(m,np.minimum(L,w),L)
    den=mix(np.broadcast_to(c3(.10,.34,.38),P.shape),c3(.74,.88,.86),su(L,0,.6))*(.8+.3*tom[...,None]); cor=mix(cor,den,c.dente); B=np.maximum(B,c.dente*(1-su(L,0,.5))*.45)
    cor=np.where(c.palp[...,None],c3(.02,.05,.10)*(.8+.5*tom[...,None]),cor); ol=T1.olho(c,(.55,1.,.92),(.05,.62,.70),(.0,.02,.03)); cor=np.where(c.olho[...,None],ol,cor); B=np.where(c.olho,np.clip(ol.max(-1)*1.05,0,1),B); B=np.where(c.palp,0,B)
    cor,B=azula(np.clip(cor,0,1),B)
    salva(borda(np.clip(cor,0,1).astype('f4'),c.ok),'tex/T_lend_cor_%d.png'%i); b=borda(B.astype('f4'),c.ok); b[~c.ok]=np.where(borda(c.ok.astype('f4'),c.ok)[~c.ok]>2,0,b[~c.ok]); salva(b,'tex/T_lend_brilho_%d.png'%i); print(nm,'brilho medio',float(B[c.ok].mean().round(3)),flush=True)
