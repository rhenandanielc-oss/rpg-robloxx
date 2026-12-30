"""sulcos da garganta/barriga na malha alta + mascara dos dentes. bash b.sh Leviata_alta.blend -P build/m2b_ventre.py -> Leviata_alta2.blend"""
import bpy, os, time, numpy as np
t0=time.time(); log=lambda *a:print('[%.0fs]'%(time.time()-t0),*a,flush=True); o=bpy.data.objects['Alta']; me=o.data; n=len(me.vertices); co=np.empty(n*3); me.vertices.foreach_get('co',co); co=co.reshape(-1,3); no=np.empty(n*3); me.vertices.foreach_get('normal',no); no=no.reshape(-1,3)
su=lambda t:np.clip(t,0,1)**2*(3-2*np.clip(t,0,1)); x,y,z=co.T
ed=np.empty(len(me.edges)*2,int); me.edges.foreach_get('vertices',ed); ed=ed.reshape(-1,2); A=np.concatenate([ed[:,0],ed[:,1]]); B=np.concatenate([ed[:,1],ed[:,0]]); g=np.bincount(A,minlength=n).astype(float); borda=abs(x)<1e-3
def suav(p,k):
    for _ in range(k):
        s=np.stack([np.bincount(A,p[B,i],n) for i in range(p.shape[1])],1)/g[:,None]; p=p+(s-p)*.6
        if p.shape[1]==3: p[borda,0]=0
    return p
sm=suav(co.copy(),260); dz=(co-sm)[:,2]; dt=np.where((y<-22.3)&(z>5.6)&(z<7.1),su((-dz-.10)/.16),0)+np.where((y<-23.6)&(z>3.2)&(z<5.3),su((dz-.10)/.16),0); dt*=((x>.05)|(y<-28.6)); dt[(x<1.15)&(y>-27.8)&(z<6)]=0
# cada dente: acha a ponta e pinta um cone ate a gengiva
idx=np.where(dt>.45)[0]; loc={v:i for i,v in enumerate(idx)}; pai=np.arange(len(idx))
def ac(i):
    while pai[i]!=i: pai[i]=pai[pai[i]]; i=pai[i]
    return i
for u,v in ed[(dt[ed[:,0]]>.45)&(dt[ed[:,1]]>.45)]: pai[ac(loc[u])]=ac(loc[v])
rt=np.array([ac(i) for i in range(len(idx))]); dt=np.zeros(n); TP=[]; est=np.zeros((n,3)); rg_=np.random.default_rng(11)
for c in np.unique(rt):
    m=idx[rt==c]
    if len(m)<5: continue
    cima=z[m].mean()>5.55; t=m[z[m].argmin() if cima else z[m].argmax()]; L=abs(dz[t])*1.35+.14; TP.append((float(x[t]),float(y[t]),float(z[t]),float(L),bool(cima))); h=(z-z[t])*(1 if cima else -1); rr=np.hypot(x-x[t],y-y[t]); lim=.12+.25*np.clip(h/L,0,1)**.7; mk=su((L-h)/.10)*su((lim+.05-rr)/.07)*(h>-.05); dt=np.maximum(dt,mk); fa=(1.75 if len(TP)%3==0 else 1.4 if len(TP)%3==1 else 1.12)*rg_.uniform(.94,1.06); sg=1 if cima else -1; est[:,2]-=sg*(fa-1)*L*np.clip(1-h/L,0,1)*np.clip(mk*2,0,1); est[:,0]+=(x-x[t])*.22*mk; est[:,1]+=(y-y[t])*.22*mk
co+=est; x,y,z=co.T
print('dentes',len(TP),'compr',np.array([q[3] for q in TP]).round(2)); import json; json.dump(TP,open('build/dentes.json','w'))
zc=np.interp(y,[-30,-26,-20,-10,0,8,14,30],[3.2,3.6,4.4,4.8,4.9,4.2,3.6,2.5]); ph=np.arctan2(x,zc-z); r=np.hypot(x,zc-z); ph=ph+.030*np.sin(y*.62+ph*4)+.016*np.sin(y*1.7+ph*9+1)
ng=12.5; q=ph*ng; k=np.abs(np.sin(q*np.pi/2)); sul=(1-k)**1.7                                          # sulco fino, dobra larga
w=su((1.28-np.abs(ph))/.40)*su((y+29.6)/2.2)*su((9.0-y)/11.)*su((-no[:,2]+.12)/.45)*(z<4.2)*(1-np.clip(dt,0,1))
prof=.20*np.clip(r/4.,.35,1.); d=w*prof*(-sul+.22*k); co2=co+no*d[:,None]; co2[borda,0]=0; s2=suav(co2.copy(),1); wv=np.clip(w*1.5,0,1)[:,None]; co2=co2*(1-wv)+s2*wv; me.vertices.foreach_set('co',co2.ravel()); me.update(); no=np.empty(n*3); me.vertices.foreach_get('normal',no); no=no.reshape(-1,3)
R={}; p=co2.copy(); k0=0
for nm,kk in(('r1',12),('r2',80),('r3',500)): p=suav(p,kk-k0); k0=kk; R[nm]=((co2-p)*no).sum(1); me.attributes[nm].data.foreach_set('value',R[nm].astype('f')); log(nm,np.percentile(R[nm],[1,10,50,90,99]).round(3))
for nm,v in(('dente',dt),('ventre',w)): a=me.attributes.new(nm,'FLOAT','POINT'); a.data.foreach_set('value',v.astype('f'))
bpy.ops.wm.save_as_mainfile(filepath=os.path.abspath('Leviata_alta2.blend'),compress=True); log('PRONTO')
import sys; sys.path.insert(0,os.path.abspath('build')); from cena import *
sc=bpy.context.scene; luz(sc); VIS.update(garg=(40,-35,(0,-15,5),34),bx=(90,-89,(0,-5,0),52),bocaE=(40,5,(0,-24,5),14)); [vista(sc,v,'review/q/v_%s.png'%v) for v in('garg','bx')]
sc.display.shading.color_type='VERTEX'; c=np.ones((n,4),'f'); c[:,1]=c[:,2]=1-np.clip(dt,0,1); a=me.color_attributes.new('vis','FLOAT_COLOR','POINT'); a.data.foreach_set('color',c.ravel()); me.color_attributes.active_color=a; vista(sc,'bocaE','review/q/v_dente.png')
