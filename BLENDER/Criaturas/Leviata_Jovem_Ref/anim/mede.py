"""le os JSON e mede pontas/pele. python anim/mede.py"""
import sys,os; sys.path.insert(0,os.path.dirname(os.path.abspath(__file__))); from motor import *
def carrega(n): return json.load(open(AQ+'/anim/json/%s.json'%n))
def quadro(d,f):
    X={}
    for b in OS:
        i=IX[b]; R0=RM[i][:3,:3]; t0=RM[i][:3,3]
        if b=='Raiz': R,t=np.eye(3),np.zeros(3)
        else: q=d['ossos'][b][f*7:f*7+7]; x,y,z,w=q[:4]; R=ar([1-2*(y*y+z*z),2*(x*y-z*w),2*(x*z+y*w)],[2*(x*y+z*w),1-2*(x*x+z*z),2*(y*z-x*w)],[2*(x*z-y*w),2*(y*z+x*w),1-2*(x*x+y*y)]); t=ar(*q[4:])
        L=R0@R@R0.T; dt=R0@t+t0-L@t0
        if PAI[b]: Rp,tp=X[PAI[b]]; X[b]=(Rp@L,Rp@dt+tp)
        else: X[b]=(L,dt)
    return X
if __name__=='__main__':
    d=carrega('Terra'); P=np.array([ponta(quadro(d,f),'NadF3E') for f in range(d['quadros'])]); print('ponta y',P[:,1].round(1).tolist()); print('ponta z',P[:,2].round(2).tolist()); T=np.arange(len(P))/30; m=(T>1.35)&(T<2.45); print('vel no apoio',np.polyfit(T[m],P[m,1],1)[0].round(2),'erro max',abs(P[m,1]-np.polyval(np.polyfit(T[m],P[m,1],1),T[m])).max().round(2))
    for n in('Montar_E','Montar_D','MontarAreia_E','MontarAreia_D','TerraParada'):
        d=carrega(n); f=min(d['quadros']-1,30); X=quadro(d,f); q=pele(X); l=IX['NadF3'+('D' if n[-1]=='D' else 'E')]; o=X[HUB]; s=o[0]@SELA+o[1]; print(n,'pontas',ponta(X,'NadF3E').round(1),ponta(X,'NadF3D').round(1),'min z',q[:,2].min().round(2),'assento',s.round(1))
