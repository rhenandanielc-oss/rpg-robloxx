import sys; sys.path.insert(0,'build'); from juntas import *; import cara_bebe as cb, json; from texpos import texpos; from PIL import ImageFilter
z=np.load('tmp/corpo.npz'); P,U,T,N=z['P'],z['U'],z['T'],z['N']; ob=int(z['ob']); PAT=json.loads(str(z['pat'])); G=1024
ab=lambda f:np.asarray(Image.open('modelo/T_%s.png'%f).convert('RGB').resize((G,G),Image.LANCZOS)).astype(float)
cor,nor,rug=ab('base_color'),ab('normal'),ab('roughness'); X=texpos(P,U,T,G); Lu=lambda c:c@np.array([.299,.587,.114]); med=np.median(cor.reshape(-1,3),0)
cb.PALP=False; pint=[]
for l,sg in(('D',1),('E',-1)):
    q=np.load('tmp/olho_%s.npy'%l); c=np.array([.915*sg,9.92,0]); i=np.argmin(np.linalg.norm(q[:,:2]-c[:2],axis=1)); c[2]=q[i,2]-.05; d=np.linalg.norm(P[:ob]-c,axis=1); n=(N[:ob]*np.exp(-(d/.3)**2)[:,None]).sum(0); n/=np.linalg.norm(n); r=np.cross([0,1,0],n); r/=np.linalg.norm(r); pint.append((c,r,np.cross(n,r),n,.31)); print('olho',c.round(2),n.round(2))
for q in PAT.values(): X[max(0,q[1]-3):q[1]+q[2]+3,max(0,q[0]-3):q[0]+q[2]+3]=np.nan
def olhos(im,iris,L=(1.,)):
    """so a iris e a pupila: o contorno e as palpebras pintadas pelo modelo ficam como estao"""
    out=im.copy(); iris=np.array(iris,float)
    for cx in(.905,-.94):
        a=(X[...,0]-cx)/.255; b=(X[...,1]-9.94)/.255; ok=(np.nan_to_num(X[...,2])>9.5); q=np.where(ok,np.hypot(a,b),9); q=np.nan_to_num(q,nan=9); a=np.nan_to_num(a); b=np.nan_to_num(b)
        def por(m,c): m=m[...,None]; out[:]=out*(1-m)+np.array(c,float)*m
        lim=lambda r0,r1:1-su(q,r0,r1); por(lim(.96,1.10),(22,15,12)); m=lim(.84,.95)[...,None]; t=np.clip(.62+.55*(-b)+.15*np.sin(np.arctan2(b,a)*23),.4,1.35)[...,None]; out[:]=out*(1-m)+np.clip(iris*t,0,255)*m; por(lim(.50,.60),(10,8,8)); por(su(b,.35,.95)*lim(.96,1.1)*.55,(14,10,8))
        por(1-su(np.where(ok,np.hypot(a+.26,b-.30),9),.14,.21),(248,244,236)); por(.4*(1-su(np.where(ok,np.hypot(a-.24,b+.34),9),.07,.13)),(230,225,220))
    return out
m_=(np.nan_to_num(X[...,2])>8.6)&(np.nan_to_num(X[...,1])>10.2)&(np.nan_to_num(X[...,1])<11.7)&(np.abs(np.nan_to_num(X[...,0]))<1.8); YX=np.argwhere(m_); XX=X[m_]; S_=PAT['pele'][2]+2; gy,gx=np.mgrid[0:S_,0:S_]/(S_-1); al=np.stack([.95+(gx-.5)*1.0,11.25-gy*.8],-1).reshape(-1,2); viz=np.array([np.argmin(((XX[:,:2]-p)**2).sum(1)) for p in al])
def manchas(im,pele):
    x,y,S=PAT['boca']; g=np.linspace(0,1,S)[:,None,None]; im[max(0,y-1):y+S+1,x-1:x+S+1]=(92,58,44); im[y:y+S,x:x+S]=np.array([150,66,66.])*(1-g)+np.array([52,14,18.])*g; im[y:y+7,x:x+S]=(92,58,44)
    for n,c in(('lingua',(196,96,100)),('dente',(240,232,214))): x,y,S=PAT[n]; im[max(0,y-1):y+S+1,x-1:x+S+1]=c
    x,y,S=PAT['pele']; im[max(0,y-1):y+S+1,x-1:x+S+1]=pele if np.ndim(pele)<2 else pele[(1 if y==0 else 0):]; im[y+S-7:y+S+1,x-1:x+S+1]=(38,26,20); return im        # borda de baixo da palpebra escura
k=Lu(cor)/Lu(med); ks=k[...,None]; creme=np.clip((ks-1)/.55,0,1)
def tinge(alvo,claro,f=1.): 
    c=np.array(alvo,float)*ks**f; m=creme*.65; c=c*(1-m)+np.array(claro,float)*np.clip(ks/1.5,.6,1.12)*m; esc=1-su(k,.28,.55); return np.clip(c*(1-esc[...,None])+cor*esc[...,None],0,255)
nariz=(np.abs(X[...,0])<.36)&(X[...,1]>8.15)&(X[...,1]<8.75)&(X[...,2]>10.55)
def sai(a,n): Image.fromarray(np.clip(a,0,255).astype('u1')).save('../../Envio_2712/Leao/tex/'+n+'.png',optimize=True)
V={'dourado':((212,150,84),(250,226,188),(150,92,38)),'areia':((210,180,138),(246,234,212),(146,100,48)),'bronze':((152,98,58),(214,176,134),(150,90,38)),'lend':((206,190,164),(250,242,224),(235,165,50))}
x,y,h=[np.nan_to_num(X[...,i],nan=-99) for i in range(3)]; tem=~np.isnan(X[...,0])
veu=su(np.sin(1.25*h+1.0*y+.9*np.sin(.9*x+.55*h)),.30,.98)*su(y,3.6,5.2)*(1-su(h,6.2,7.6)); pata=(1-su(y,.5,2.6)); rabo=su(-h,9.3,10.7); peito=su(h,4.6,5.8)*(1-su(np.abs(x),.6,1.5))*su(y,4.4,5.4)*(1-su(y,7.0,8.0)); testa=su(y,11.0,12.4)*.35*su(h,7,8.5); luz=np.clip(np.maximum.reduce([veu*.75,pata*.75,rabo,peito*.9,testa]),0,1)*tem
for n,(a,c,iris) in V.items():
    im=tinge(a,c,.9)
    if n=='lend': im=im*(1-luz[...,None]*.8)+np.array([255,200,112.])*np.clip(ks,.6,1.0)*luz[...,None]*.8
    pele=im[YX[viz][:,0],YX[viz][:,1]].reshape(S_,S_,3)*.93; im=manchas(im,pele); im=olhos(im,iris); sai(im,'T_%s_filhote_cor'%n); print(n,np.median(im.reshape(-1,3),0).round())
    if n=='lend':
        b=np.repeat((luz*(.35+.65*np.clip(k,0,1.3)/1.3)*235)[...,None],3,2); b=manchas(b,0)*0+b
        for q in PAT.values(): b[max(0,q[1]-1):q[1]+q[2]+1,q[0]-1:q[0]+q[2]+1]=0
        for c_,r,u,nn,ra in pint: d=X-c_; t=np.sqrt((d@r)**2+(d@u)**2)/ra; b[np.nan_to_num(t,nan=9)<1.25]=20
        sai(b,'T_lend_filhote_brilho')
m0=(0,0,0); nor=manchas(nor,(128,128,255))
for q in PAT.values(): nor[max(0,q[1]-1):q[1]+q[2]+1,q[0]-1:q[0]+q[2]+1]=(128,128,255); rug[max(0,q[1]-1):q[1]+q[2]+1,q[0]-1:q[0]+q[2]+1]=150
for cx in(.905,-.94): m=(np.hypot(np.nan_to_num(X[...,0],nan=99)-cx,np.nan_to_num(X[...,1],nan=99)-9.94)<.27)&(np.nan_to_num(X[...,2])>9.5); nor[m]=(128,128,255); rug[m]=60
sai(nor,'T_filhote_normal'); sai(rug,'T_filhote_rug')
