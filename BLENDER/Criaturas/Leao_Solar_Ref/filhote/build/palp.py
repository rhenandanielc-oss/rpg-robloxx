import sys; sys.path.insert(0,'build'); import numpy as np
z=np.load('tmp/corpo.npz'); P=z['P'][:int(z['ob'])]; N=z['N'][:int(z['ob'])]
f=P[(N[:,2]>.1)&(P[:,2]>8.6)&(P[:,1]>9)&(P[:,1]<11.5)]
def zs(xy,s=.09): d=((f[None,:,:2]-xy[:,None])**2).sum(2); w=np.exp(-d/s**2)+1e-12; return (w*f[:,2]).sum(1)/w.sum(1)
for cx in(.92,-.93):
    for x in(-.35,0,.35): y=np.arange(9.4,10.75,.1); print(cx,x,zs(np.c_[np.full(len(y),cx+x),y]).round(2))
def ang(a): c,s=np.cos(np.radians(a)),np.sin(np.radians(a)); return np.array([[c,-s],[s,c]])   # (y,z): Rx(a)
def fecha(q,w,Q,a):      # q alvo com -26... p tal que LBS com angulo cheio 27 chega em q
    I=np.eye(2); out=[]
    for i in range(len(q)):
        M=I+w[i]*(ang(27)-I); p=np.linalg.solve(M,q[i]-Q); out.append((I+w[i]*(ang(a)-I))@p+Q)
    return np.array(out)
HH=.33; OF=.10; import itertools; best=[]
for yp in np.arange(9.3,11.2,.12):
  for zp in np.arange(8.7,9.9,.12):
    Q=np.array([yp,zp]); mn=9; rest=-9; ok=True; al=[]
    for cx,s in((.92,1),(-.93,-1)):
        for x in(-.35,-.15,0,.15,.35):
            h=HH*(1-.35*(x/.5)**2); v=np.linspace(0,1,7); y=9.93+h-2*h*v; q=np.c_[y,zs(np.c_[np.full(7,cx+x),y])+np.interp(v,[0,.17,.34,1],[-.05,.02,OF,OF])]
            w=v
            for a in(0,7,14,21,27):
                p=fecha(q,w,Q,a); c=p[:,1]-zs(np.c_[np.full(7,cx+x),p[:,0]]); 
                if a==0: rest=max(rest,c.max()); al.append(p[-1,0]-9.93)
                else:
                    k=(p[:,0]<10.04)&(p[:,0]>9.66); mn=min(mn,c[k].min() if k.any() else 9)
    best.append((mn,rest,min(al),max(al),yp,zp))
best=[b for b in best if b[2]>.17 and b[3]<.6]; best.sort(key=lambda b:-b[0]+max(0,b[1]+.01)*2)
for b in best[:10]: print(np.round(b,2))
