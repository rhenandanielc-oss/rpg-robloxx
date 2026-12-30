"""confere se pinca, pernas e cauda se atravessam. python anim/choques.py"""
import sys, os, glob; sys.path.insert(0,os.path.dirname(os.path.abspath(__file__))); from motor import *
def forma(b,nb=14):
    i=IX[b]; v=(VV[WW==i]-RM[i][:3,3])@RM[i][:3,:3]; y=np.linspace(v[:,1].min(),v[:,1].max(),nb+1); r=[]
    for a,c in zip(y[:-1],y[1:]):
        m=(v[:,1]>=a-.25)&(v[:,1]<=c+.25); q=v[m][:,[0,2]] if m.any() else np.zeros((1,2)); r.append((*q.mean(0)*0+(q.min(0)+q.max(0))/2,*(np.ptp(q,axis=0)/2)))
    return y,np.array(r)
F={b:forma(b) for b in ('MaoE','MaoD','Cauda1','Cauda2','Cauda3','Cauda4','Cauda5')}
def dentro(P,b,X):
    i=IX[b]; q=((P-X[b][1])@X[b][0]-RM[i][:3,3])@RM[i][:3,:3]; y,r=F[b]; k=np.clip(np.searchsorted(y,q[:,1])-1,0,len(r)-1); ok=(q[:,1]>y[0]+.2)&(q[:,1]<y[-1]-.1); e=((q[:,0]-r[k,0])/(r[k,2]*.86+1e-6))**2+((q[:,2]-r[k,1])/(r[k,3]*.86+1e-6))**2; d=(1-np.sqrt(e))*np.minimum(r[k,2],r[k,3]); return float(np.where(ok,d,-9).max())
def carrega(n):
    d=json.load(open(AQ+'/anim/json/%s.json'%n)); return d
def quadro(d,f):
    X={'Raiz':(np.eye(3),np.zeros(3))}
    for b in OS[1:]:
        q=d['ossos'][b][f*7:f*7+7]; x,y,z,w=q[:4]; Rb=ar([1-2*(y*y+z*z),2*(x*y-z*w),2*(x*z+y*w)],[2*(x*y+z*w),1-2*(x*x+z*z),2*(y*z-x*w)],[2*(x*z-y*w),2*(y*z+x*w),1-2*(x*x+y*y)]); Rr,tr=RM[IX[b]][:3,:3],RM[IX[b]][:3,3]; R2=Rr@Rb@Rr.T; t2=Rr@ar(*q[4:])+tr-R2@tr; Rp,tp=X[PAI[b]]; X[b]=(Rp@R2,Rp@t2+tp)
    return X
if __name__=='__main__':
    for a in sorted(glob.glob(AQ+'/anim/json/*.json')):
        n=os.path.basename(a)[:-5]; 
        if sys.argv[1:] and n not in sys.argv[1:]: continue
        d=carrega(n); R_={}
        for f in range(0,d['quadros'],2):
            X=quadro(d,f); W_=lambda b:VV[WW==IX[b]]@X[b][0].T+X[b][1]
            for l,o in ('ED','DE'):
                for b in ['Coxa1'+l,'Canela1'+l,'Pe1'+l,'Canela2'+l,'Quelicera'+l,'Corpo','Ferrao','Mao'+o]: 
                    v=dentro(W_(b),'Mao'+l,X); k=b+'>Mao'+l
                    if v>R_.get(k,(.12,))[0]: R_[k]=(round(v,2),round(f/30,2))
            for b in('Cauda2','Cauda3','Cauda4','Cauda5'):
                for q in('Corpo','Coxa4E','Coxa4D','Canela4E'):
                    v=dentro(W_(q),b,X); k=q+'>'+b
                    if v>R_.get(k,(.12,))[0]: R_[k]=(round(v,2),round(f/30,2))
        if R_: print(n,R_)
