"""Esqueleto e medidas da Serpente Marinha (numpy puro; usado no Blender e no motor). Blender: frente -Y, +X = lado E, Z cima, 1 = 1 stud.
u = distancia ao longo do corpo a partir do assento (u<0 frente, u>0 cauda). Corpo reto em repouso, eixo em z=Z0. Focinho em u=-12.2, ponta da cauda em u=25.8 (38 studs)."""
import numpy as np
Z0=1.68; DZ0=Z0-1.86; FOC=-12.2; FIM=25.8
# raio do corpo (meia largura) e fatores de altura por u
_R=np.array([(-9.2,.86),(-8.6,.89),(-7.4,.93),(-6,1.00),(-4.5,1.13),(-3,1.30),(-1.5,1.47),(0,1.61),(2,1.70),(4,1.68),(7,1.55),(10,1.37),(13,1.16),(16,.92),(18.5,.70),(20.5,.53),(22,.42),(23.5,.26),(25.8,.1)])
def _suave(x,y):
    """interpolador cubico monotono (Fritsch-Carlson simples)"""
    h=np.diff(x); d=np.diff(y)/h; m=np.zeros(len(x)); m[1:-1]=np.where(d[:-1]*d[1:]>0,2*d[:-1]*d[1:]/(d[:-1]+d[1:]+1e-12*np.sign(d[:-1]+d[1:]+1e-30)),0); m[0]=d[0]; m[-1]=d[-1]
    def f(q):
        q=np.asarray(q,float); i=np.clip(np.searchsorted(x,q)-1,0,len(h)-1); s=np.clip((q-x[i])/h[i],0,1); return y[i]*(2*s**3-3*s**2+1)+m[i]*h[i]*(s**3-2*s**2+s)+y[i+1]*(-2*s**3+3*s**2)+m[i+1]*h[i]*(s**3-s**2)
    return f
raio=_suave(_R[:,0],_R[:,1])                                                 # meia largura
alt_cima=lambda u:raio(u)*np.interp(u,[-9,0,14,21,25],[1.02,1.04,1.10,1.30,1.45])  # eixo ate o dorso
alt_baixo=lambda u:raio(u)*np.interp(u,[-9,0,14,21,25],[.98,.98,1.04,1.25,1.4])    # eixo ate a barriga
ESC=3.5; DY=-12.2+.951*ESC; DZ=Z0-.045*ESC; CORTE=-7.4                    # cabeca do Meshy: p*ESC+(0,DY,DZ); corte do pescoco em u=CORTE
HIN=(-.25*ESC+DY,-.12*ESC+DZ); FECHA=20.0                                     # dobradica da mandibula (y,z) e quanto a boca fecha (graus) em relacao ao Meshy
UF=[-1.2,-2.5,-3.8,-5.0,-6.2,-7.4,-8.7]                                       # cabeca de Pescoco1..6 e Cabeca
NC=15; UT=[1.2+1.33*i for i in range(NC+1)]                                   # cabeca de Cauda1..15 e do leque da cauda (1.2 ... 21.15)
PESC=['Pescoco%d'%i for i in range(1,7)]; CAUD=['Cauda%d'%i for i in range(1,NC+1)]
v=lambda *a:np.array(a,float); P0=lambda u,z=0.,x=0.:v(x,u,Z0+z)
KC=1.10                                                                       # a cabeca do adulto cresce 10% a partir da nuca
_su=lambda t:np.clip(t,0,1)**2*(3-2*np.clip(t,0,1))
def cab_escala(co,k,z=None):
    """aumenta a cabeca a partir da nuca; some ate o corte do pescoco"""
    co=np.asarray(co,float)
    if k==1: return co
    s=1+(k-1)*(1-_su((co[...,1]+8.9)/1.45)); c=np.array([0,-8.7,Z0 if z is None else z]); return c+(co-c)*s[...,None]
ZQ=.25                                                                        # nas idades novas a cabeca cresce a partir do queixo, para nao entrar no chao
DA_CAB=['Mandibula','Lingua','CristaCabeca','BochechaE','BochechaD','BarbilhaoE','BarbilhaoD','BarbilhaoPontaE','BarbilhaoPontaD','Cabeca']
def ossos():
    """{nome:(cabeca,ponta,normal,pai)} na ordem pai->filho"""
    z=v(0,0,1); O={'Raiz':(v(0,0,0),v(0,-2,0),z,None),'Corpo':(P0(1.2),P0(-1.2),z,'Raiz')}
    pa='Corpo'
    for i,n in enumerate(PESC): O[n]=(P0(UF[i]),P0(UF[i+1]),z,pa); pa=n
    O['Cabeca']=(P0(-8.7),P0(FOC+.3),z,pa); pa='Corpo'
    for i,n in enumerate(CAUD): O[n]=(P0(UT[i]),P0(UT[i+1]),z,pa); pa=n
    # preenchidos depois de medir a cabeca/leques (posicoes provisorias iguais ao desenho)
    O['Mandibula']=(v(0,*HIN),v(0,-11.2,HIN[1]-.35),z,'Cabeca'); O['Lingua']=(P0(-9.9,-.38),P0(-11.4,-.45),z,'Mandibula')
    O['LequeNucaA']=(P0(-6.6,.9),P0(-5.2,3.4),v(0,-1,0),'Pescoco5'); O['LequeNucaB']=(P0(-5.2,1.0),P0(-3.2,2.9),v(0,-1,0),'Pescoco4')
    O['CristaCabeca']=(P0(-9.6,.75),P0(-8.7,2.6),v(0,-1,0),'Cabeca')
    for l,s in(('E',1),('D',-1)):
        O['Bochecha'+l]=(P0(-9.0,-.05,s*.75),P0(-7.0,.05,s*1.75),z,'Cabeca'); O['Barbilhao'+l]=(P0(-10.6,-.75,s*.32),P0(-9.9,-1.5,s*.45),z,'Mandibula'); O['BarbilhaoPonta'+l]=(P0(-9.9,-1.5,s*.45),P0(-9.0,-2.0,s*.5),z,'Barbilhao'+l)
        O['Nadadeira'+l]=(P0(2.95,-.62,s*1.45),P0(4.0,-1.05,s*2.5),z,'Cauda2'); O['NadadeiraPonta'+l]=(P0(4.0,-1.05,s*2.5),P0(5.4,-1.6,s*3.6),z,'Nadadeira'+l)
    O['Crista1']=(P0(6.2,1.5),P0(7.9,3.4),v(0,-1,0),'Cauda4'); O['Crista2']=(P0(10.6,1.35),P0(12.2,3.0),v(0,-1,0),'Cauda8'); O['Crista3']=(P0(14.8,1.1),P0(16.2,2.4),v(0,-1,0),'Cauda11')
    u=UT[NC]; O['LequeCauda']=(P0(u),P0(u+2.2),z,'Cauda15'); O['LequeCaudaC']=(P0(u+.6,.3),P0(u+3.6,2.3),v(0,-1,0),'LequeCauda'); O['LequeCaudaB']=(P0(u+.6,-.3),P0(u+3.6,-2.3),v(0,-1,0),'LequeCauda')
    for b in DA_CAB: h,t,n,p=O[b]; O[b]=(h if b=='Cabeca' else cab_escala(h,KC),cab_escala(t,KC),n,p)
    return O
def base(d,n):
    d=d/np.linalg.norm(d); n=n-d*(n@d); n=n/np.linalg.norm(n); return np.stack([np.cross(d,n),d,n],1)
def repouso():
    O=ossos(); nomes=list(O); RM=[]
    for b in nomes:
        h,t,n,p=O[b]; m=np.eye(4); m[:3,:3]=base(t-h,n); m[:3,3]=h; RM.append(m)
    return nomes,{b:O[b][3] for b in nomes},np.array(RM),np.array([O[b][0] for b in nomes]),np.array([O[b][1] for b in nomes])
if __name__=='__main__':
    n,p,RM,c,t=repouso(); print(len(n),'ossos'); [print(b,p[b],c[i].round(2),t[i].round(2)) for i,b in enumerate(n)]
