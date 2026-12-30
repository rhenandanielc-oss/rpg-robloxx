"""texturas naturais do Leviata: cor (3 padroes + filhote), normal e aspereza, uma por malha. python build/t1_pinta.py -> tex/"""
import sys; sys.path.insert(0,__file__.replace('t1_pinta.py','')); from t0_base import *
ROC=ladrilho('ref/t_rocha.png',384); LR=ROC@np.array([.3,.59,.11],'f4'); LR=(LR-LR.mean())/LR.std(); FER=np.clip((ROC[...,0]-ROC[...,2]-.02)/.22,0,1); T3=np.dstack([np.clip(LR*.18+.5,0,1),np.clip((LR-.9)/1.8,0,1),FER]).astype('f4')
# cicatrizes (a,b,largura) e cracas (centro, quantas, raio) na metade E
CIC=[((5.6,-3.4,5.9),(5.9,-.2,4.3),.13),((6.0,-2.6,6.2),(6.1,.0,5.1),.10),((4.3,-19.0,5.2),(4.8,-16.6,3.9),.11),((4.6,5.4,4.4),(4.3,7.0,3.4),.09),((3.0,-25.6,7.9),(3.55,-24.2,7.2),.07)]
CRA=[((14.2,-8.8,None),11,.17),((4.1,-20.0,3.0),12,.15),((9.6,9.4,None),8,.15),((5.6,2.6,3.6),13,.17),((4.9,-14.6,4.6),7,.14)]
def detalhes(c):
    P=c.P; s=np.zeros(P.shape[:2],'f4'); 
    for a,b,l in CIC:
        a,b=np.array(a),np.array(b); d=b-a; t=np.clip(((P-a)@d)/(d@d),0,1); q=P-(a+t[...,None]*d); w=l*(1-.75*np.abs(2*t-1)**2)*(.75+.5*ruido(P,.35)); s=np.maximum(s,su(w-np.linalg.norm(q*np.array([.35,1,1]),axis=2)+.03,0,.06))
    k=np.zeros_like(s); fu=np.zeros_like(s); al=np.zeros_like(s); g=np.random.default_rng(9)
    for ce,n,r in CRA:
        for i in range(n):
            an=i*2.4+g.uniform(0,.5); rr=r*g.uniform(.45,1.15)*(1.2 if i<3 else 1); ra=r*1.55*np.sqrt(i)*g.uniform(.9,1.25); o=np.array([ce[0]+np.cos(an)*ra,ce[1]+np.sin(an)*ra]); 
            if ce[2] is None: d=np.hypot(P[...,0]-o[0],P[...,1]-o[1]); d=np.where(c.R[...,2]>.1,d,9)
            else: d=np.hypot(P[...,1]-o[1],P[...,2]-ce[2]-np.cos(an)*ra); d=np.where(P[...,0]>1.5,d,9)
            e=d/rr; m=su(1.05-e,0,.12); k=np.maximum(k,m); fu=np.maximum(fu,su(.42-e,0,.12)); al=np.maximum(al,m*np.clip(1.15-np.abs(e-.55)*1.6,0,1))
    return s*c.pele,k*c.pele,fu*c.pele,al*c.pele
PAD={ # escuro, medio, claro, borda gasta, veio, ferrugem, ventre, forca ferrugem
 'azul':dict(d=(.054,.080,.112),m=(.168,.232,.300),c=(.290,.375,.450),b=(.62,.68,.72),v=(.51,.59,.65),f=(.55,.29,.12),w=(.43,.49,.52),kf=.95),
 'negro':dict(d=(.020,.024,.032),m=(.068,.080,.100),c=(.135,.155,.185),b=(.46,.52,.58),v=(.33,.39,.46),f=(.33,.17,.13),w=(.23,.255,.285),kf=.45),
 'prata':dict(d=(.120,.160,.205),m=(.395,.450,.500),c=(.600,.655,.700),b=(.90,.93,.95),v=(.80,.85,.89),f=(.44,.38,.33),w=(.76,.79,.80),kf=.35),
 'filhote':dict(d=(.095,.140,.180),m=(.235,.325,.395),c=(.380,.475,.540),b=(.70,.77,.80),v=(.55,.64,.69),f=(.58,.38,.22),w=(.66,.73,.73),kf=.25)}
def pinta(c,pad,det):
    p={k:np.array(v,'f4') if isinstance(v,tuple) else v for k,v in PAD[pad].items()}; P,R=c.P,c.R; y,h=P[...,1],P[...,2]; fil=pad=='filhote'
    t=tri(T3,P*np.array([1,1,1]),R,5.2); tom=t[...,0]; veio=t[...,1]; fer=t[...,2]; gr=fbm(P,5.,3.); me=fbm(P,1.4,1.)
    # relevo: aresta gasta e vao fundo
    are=su(c.r2,.055,.150)*su(c.r1,.004,.030); are=np.maximum(are,.55*su(c.r1,.018,.045)); vao=su(-c.r2,.015,.110); fio=su(-c.r1,.006,.030); ao=np.clip(c.ao,0,1)
    v=.36+.62*(tom-.5)*1.5+.34*(gr-.5)+.26*(me-.5)+.20*np.clip(c.r3,-.4,.5); v-=.26*vao+.16*fio; v=np.clip(v,0,1)
    dor=su(R[...,2],.05,.9)*su(h,5.5,9.5); v=np.clip(v-.10*dor,0,1); cor=np.where((v<.45)[...,None],mix(np.broadcast_to(p['d'],P.shape),p['m'],su(v,0,.45)),mix(np.broadcast_to(p['m'],P.shape),p['c'],su(v,.45,1.)))
    # ventre e garganta: cinza-claro com sulcos escuros
    ve=su(-R[...,2],-.22,.55)*su(6.4-h,0,2.6)*np.where(c.G==1,.35,1.)*np.where(c.G==4,.35,1.)*np.where(c.G==5,.30,1.); vent=np.clip(p['w']*(.62+.45*(tom[...,None]-.2)+.22*(gr[...,None]-.5)),0,1); cor=mix(cor,vent,ve*.90); cor*=(1-.62*np.maximum(vao,fio*.8)*(.55+.45*ve))[...,None]
    cor=mix(cor,p['v'],np.clip(veio*(.60 if not fil else .3)*(1-.6*vao),0,1)); gast=np.clip(are*(.55+1.0*su(me,.28,.58)),0,1); cor=mix(cor,p['b'],gast*(.62 if not fil else .40))
    esp=su(ruido(P,.42,5.),.70,.80)*are; fr=np.clip(np.maximum(fer*1.1*su(gr,.42,.62),esp*.9),0,1)*p['kf']; cor=mix(cor,p['f'],np.clip(fr*(1-.5*ve),0,1)*.85)
    cor*=(.42+.58*su(ao,.05,.85))[...,None]
    s,k,fu,al=det
    if not fil:
        cor=mix(cor,np.array({'azul':(.40,.25,.23),'negro':(.27,.15,.14),'prata':(.52,.38,.36)}[pad],'f4')*(.75+.5*me[...,None]),s*.85); cor=mix(cor,np.array((.47,.46,.41),'f4')*(.55+.35*al[...,None]+.45*(tom[...,None]-.3)+.35*(me[...,None]-.5)),k*.9); cor=mix(cor,np.array((.10,.10,.10),'f4'),fu*.85)
    # labio escuro junto dos dentes
    lab=bl(np.maximum(c.dente,c.carne),7)*c.pele; cor*=(1-.45*np.clip(lab*1.6,0,1))[...,None]
    de=np.linalg.norm(P-EYE[0],axis=2); cor*=(.42+.58*su(de,.62,1.35))[...,None]; dc_=np.linalg.norm((P-np.array([3.1,-22.45,6.45]))*np.array([1.,.75,1.]),axis=2); cor*=(1-.72*np.exp(-(dc_/.48)**2))[...,None]
    # boca
    car=np.array((.30,.115,.135),'f4')*(.62+.55*me[...,None]+.25*(tom[...,None]-.5)); lin=np.array((.47,.225,.250),'f4')*(.72+.45*me[...,None]); car=mix(car,lin,c.lingua); fun=su(-22.3-y,0,3.6); car*=(.28+.72*fun)[...,None]*(.5+.5*su(ao,.05,.7))[...,None]; car*=(1-.35*fio)[...,None]; cor=mix(cor,car,c.carne)
    # dentes: marfim, raiz escura
    if len(DT):
        L=np.full(P.shape[:2],1.,'f4'); 
        for tx,ty,tz,l,cm in DT: d=np.hypot(P[...,0]-tx,P[...,1]-ty); m=(d<.55)&(np.abs(h-tz)<1.6); q=1-np.clip(((h-tz)*(1 if cm else -1)+.5)/(l+.35),0,1); L=np.where(m&(d<.42),np.minimum(L,q),L)
    raiz=su(L,.0,.55); mar=mix(np.broadcast_to(np.array((.27,.225,.175),'f4'),P.shape),np.array((.72,.69,.60),'f4'),raiz)*(.80+.32*tom[...,None])*(.70+.30*su(ao,.1,.8))[...,None]; cor=mix(cor,mar,c.dente)
    # palpebras e olho
    cor=np.where(c.palp[...,None],p['m']*.62*(.75+.5*tom[...,None]),cor); cor=np.where(c.olho[...,None],olho(c,(.80,.42,.07),(.33,.11,.015)),cor); return cor
def olho(c,ir,ex,pup=(.01,.01,.012)):
    r=c.ea/.80; an=np.arctan2(c.ev,c.eu); fib=.5+.5*np.sin(an*38+4*np.sin(an*7)+r*9); q=mix(np.broadcast_to(np.array(ir,'f4'),c.P.shape),np.array(ex,'f4'),su(r,.25,.95))*(.70+.45*fib[...,None]); q=q*(1-.92*su(r,.86,1.02))[...,None]; w=.115*np.sqrt(np.clip(1-(c.ev/.52)**2,0,1)); q=mix(q,np.array(pup,'f4'),su(w-np.abs(c.eu),-.02,.03)*(np.abs(c.ev)<.52)); return q.astype('f4')
DT=json.load(open('build/dentes.json')); DT=[tuple(q) for q in DT]
def normal(c,det,forca=1.,liso=0.):
    """normal assada + relevo fino da rocha, cicatriz e craca"""
    s,k,fu,al=det; t=tri(T3,c.P,c.R,5.2)[...,0]; H=(.030*(t-.5)*c.pele+(-.05*s+.10*al-.05*fu)*(1-liso))*66.*forca; gy,gx=np.gradient(H); n=c.tan*2-1; n[...,:2]*=(1-.35*liso); n[...,0]-=gx; n[...,1]+=gy; f=(np.abs(gx)>3)|(np.abs(gy)>3); n[f]=(c.tan*2-1)[f]; n/=np.maximum(np.linalg.norm(n,axis=2,keepdims=True),1e-6); return n*.5+.5
def aspereza(c,det):
    t=tri(T3,c.P,c.R,5.2); r=.60-.10*(t[...,0]-.5)+.16*su(-c.r2,.01,.1)-.10*su(c.r2,.06,.16)+.06*(fbm(c.P,3.)-.5); r=mix(r,np.full_like(r,.38),c.carne); r=mix(r,np.full_like(r,.46),c.dente); r=mix(r,np.full_like(r,.85),det[1]); r[c.olho]=.10; return np.clip(r,.08,.95)
if __name__=='__main__':
    os.makedirs('tex',exist_ok=True); quais=sys.argv[1:] or list(PAD)
    for i,nm in((1,'L_frente'),(2,'L_corpo')):
        c=campos(nm); d=detalhes(c)
        for p in quais:
            if p in PAD: salva(borda(pinta(c,p,d),c.ok),'tex/T_%s_cor_%d.png'%(p,i)); print(nm,p,flush=True)
        if not sys.argv[1:] or 'normal' in quais:
            n=borda(normal(c,d),c.ok); salva(n,'tex/T_adulto_normal_%d.png'%i); salva(borda(normal(c,d,.5,1.),c.ok),'tex/T_filhote_normal_%d.png'%i); salva(borda(aspereza(c,d),c.ok),'tex/T_rug_%d.png'%i); print(nm,'normal',flush=True)
