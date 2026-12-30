"""geometria dos cristais (numpy): prisma de 6 lados com ponta de 6 faces, base enterrada. Usado pelo m5 e pelas idades."""
import numpy as np, sys, os
sys.path.insert(0,os.path.dirname(os.path.abspath(__file__))); from cristais_lista import L as LISTA, Y, Z, E
ZONA={'cab':0,'pes':1,'pei':2,'bra':3,'cox':3,'qua':4,'ca1':4,'cau':5}; FX=150/1024; NV=2
un=lambda v:v/(np.linalg.norm(v)+1e-12)
def lista(raio,seed=7):
    """raio(origem,dir)->ponto ou None. Devolve lista de dicts: base (na pele), eixo, comp, larg, zona, var, grupo, lado"""
    rg=np.random.default_rng(seed); R=[]
    for i,(g,t,b,w,modo) in enumerate(LISTA):
        ty,tz,by,bz=Y(t[0]),Z(t[1]),Y(b[0]),Z(b[1]); C=np.hypot(ty-by,tz-bz); la=w/E; lados=(0,) if modo=='C' else (1,-1)
        for s in lados:
            k=1.0 if s>=0 else rg.uniform(.84,1.06); j=rg.normal(0,.05,3); 
            if modo=='L':
                h=raio((9,by,bz),(-1,0,0)); 
                if h is None: print('sem base',g,b); continue
                p=np.array(h); fora=.55 if g in('bra','cox') else .42; ax=un(np.array([fora,(ty-by)/C,(tz-bz)/C])+j)
            else:
                x=0. if modo=='C' else modo; h=raio((x,by,12),(0,0,-1)); 
                if h is None: print('sem base',g,b); continue
                p=np.array(h); ax=un(np.array([(rg.uniform(-.09,.09) if modo=='C' else .10+.17*x),(ty-by)/C,(tz-bz)/C])+j*.6)
            if s<0: p=p*(-1,1,1); ax=ax*(-1,1,1)
            R.append(dict(g=g,p=p,ax=ax,C=C*k,la=la*(k*.5+.5),z=ZONA[g],v=int(rg.integers(NV)),s=s,giro=rg.uniform(0,np.pi/3),jit=rg.uniform(.86,1.14,6),pt=rg.normal(0,.10,2),n=i))
    return R
def malha(c,esc=1.0,larg=None,fundo=None):
    """-> (vertices por face 'solta', triangulos, uv) ; esc = tamanho do cristal"""
    C=c['C']*esc; w=c['la']*(larg if larg is not None else esc)/2; ax=c['ax']; e1=un(np.cross(ax,(.3,1,.2))); e2=np.cross(ax,e1); f=fundo if fundo is not None else c.get('fundo',.35)*max(esc,.45)
    a=c['giro']+np.arange(6)*np.pi/3; dirs=np.cos(a)[:,None]*e1+np.sin(a)[:,None]*e2; ombro=max(C-max(1.9*w,.24*C),.45*C); p=c['p']
    r0=p-ax*f+dirs*(w*.80*c['jit'])[:,None]; r1=p+ax*ombro+dirs*(w*(.94+.06*c['jit']))[:,None]; tip=p+ax*C+(e1*c['pt'][0]+e2*c['pt'][1])*w
    V,T,U=[],[],[]; k=c['z']*NV+c['v']; u0=k/12+.004; du=(1/12-.008)/3; vb,vo,vt=.004,FX*(.10+.66),FX-.004
    for j in range(6):
        q=(j+1)%6; m=j%3; a0,a1=(u0+m*du,u0+(m+1)*du); b=len(V); h=len(V)
        V+=[r0[j],r0[q],r1[q],r1[j]]; U+=[(a0,vb),(a1,vb),(a1,vo),(a0,vo)]; T+=[(b,b+1,b+2),(b,b+2,b+3)]
        b=len(V); V+=[r1[j],r1[q],tip]; U+=[(a0,vo),(a1,vo),((a0+a1)/2,vt)]; T+=[(b,b+1,b+2)]
    return np.array(V),np.array(T),np.array(U)
