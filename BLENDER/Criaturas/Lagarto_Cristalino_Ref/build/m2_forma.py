"""acerta a altura/largura do modelo do Meshy pelo desenho de lado (ref/lado_s_a.png) e de frente. python build/m2_forma.py -> meshy/m2_geo.npz (co novo)"""
import numpy as np; from PIL import Image
g=np.load('meshy/m1_geo.npz'); co=g['co'].astype(float); E=77.4
im=np.asarray(Image.open('ref/lado_s_a.png').convert('RGB')).astype(int); ref=(im.max(-1)-im.min(-1)>10)|(im.mean(-1)<190)
X=np.arange(50,1732,6); ys=(X-45)/E-10.915; rt,rb,mt,mb=[],[],[],[]
for x,y in zip(X,ys):
    r=np.where(ref[:,x-2:x+3].any(1))[0]; s=co[(abs(co[:,1]-y)<.05)&(abs(co[:,0])<2.6 if y>-3 else abs(co[:,0])<9)]; rt.append((790-r.min())/E); rb.append((790-r.max())/E); mt.append(s[:,2].max()); mb.append(s[:,2].min())
rt,rb,mt,mb=map(np.array,(rt,rb,mt,mb)); perna=(rb<.7)|(mb<.7)
med=lambda a,k:np.array([np.median(a[max(0,i-k):i+k+1]) for i in range(len(a))])
liso=lambda a,s:(lambda K:np.convolve(np.pad(a,len(K)//2,mode='edge'),K,'valid'))((lambda t:np.exp(-t*t/2/s/s)/np.exp(-t*t/2/s/s).sum())(np.arange(-3*s,3*s+1)))
rrt=liso(med(rt/mt,5),7); q=~perna; rrb=liso(med(np.interp(ys,ys[q],(rb/mb)[q]),4),7); ZT,ZB=liso(med(mt,4),4),liso(np.interp(ys,ys[q],mb[q]),4)
print('topo',rrt[::20].round(2)); print('base',rrb[::20].round(2))
f=lambda A:np.interp(co[:,1],ys,A); zt,zb,a,b=f(ZT),f(ZB),f(rrt),f(rrb); t=np.clip((co[:,2]-zb)/(zt-zb),0,1); t=t*t*(3-2*t); new=co.copy(); new[:,2]=co[:,2]*(b+(a-b)*t)
new[:,2]=np.where(co[:,2]<.35,co[:,2]*1.0+(new[:,2]-co[:,2])*np.clip(co[:,2]/.35,0,1),new[:,2])
np.savez('meshy/m2_geo.npz',co=new.astype('f4'),tri=g['tri']); print(new.min(0).round(2),new.max(0).round(2))
# frente
im=np.asarray(Image.open('ref/frente_s_b.png').convert('RGB')).astype(int); rf=(im.max(-1)-im.min(-1)>10)|(im.mean(-1)<190); EF=(1118-88)/((790-228)/E)
for z in np.arange(.2,7.2,.4):
    r=np.where(rf[int(1118-z*EF)])[0]; s=new[abs(new[:,2]-z)<.04]; print('z%.1f ref %.2f mod %.2f'%(z,np.ptp(r)/EF/2,abs(s[:,0]).max()))
for y in np.arange(-10.8,-6,.4):
    s=new[abs(new[:,1]-y)<.05]; print('y%.1f meia larg %.2f z %.2f-%.2f'%(y,abs(s[:,0]).max(),s[:,2].min(),s[:,2].max()),end=' | ')
# largura: cabeca e ombros mais largos (frente do desenho), patas quase iguais
y,z,x=new[:,1],new[:,2],new[:,0]; S=lambda t:(lambda q:q*q*(3-2*q))(np.clip(t,0,1)); cab=1-S((y+9.0)/1.6)*1.0; frente=S((y+8.6)/1.4)*(1-S((y+3.0)/3.5)); cau=S((y-2.5)/2.5)
alto=S((z-1.2)/1.9); fx=1.05+alto*(.09+.16*frente)*(1-cau)+cab*(.23)*S((z-1.5)/1.0)*(1-S((y+8.2)/.8)); fx=fx*(1-cau)+cau*1.10
# junta cabeca->pescoco sem degrau: alisa fx ao longo de y,z por grade
gy=np.linspace(-11.2,11.2,113); gz=np.linspace(-.2,7.6,40); Yg,Zg=np.meshgrid(gy,gz,indexing='ij')
def FX(y,z):
    cab=1-S((y+8.8)/1.8); fr=S((y+8.8)/1.8)*(1-S((y+3.0)/3.5)); ca=S((y-2.5)/2.5); al=S((z-1.2)/1.9); r=1.05+al*(.09+.17*fr)+cab*.20*al; return r*(1-ca)+ca*1.10
new[:,0]=x*FX(y,z); np.savez('meshy/m2_geo.npz',co=new.astype('f4'),tri=g['tri']); print('final',new.min(0).round(2),new.max(0).round(2))
for z_ in np.arange(.2,7.2,.6):
    r=np.where(rf[int(1118-z_*EF)])[0]; s=new[abs(new[:,2]-z_)<.04]; print('z%.1f ref %.2f mod %.2f'%(z_,np.ptp(r)/EF/2,abs(s[:,0]).max()))
