"""python build/secao.py saida.png eixo valores janela(x0,x1,y0,y1)  -> cortes da malha crua"""
import sys, numpy as np
from PIL import Image, ImageDraw
d=np.load('meshy/m1_geo.npz'); co,tri=d['co'],d['tri']; ax='xyz'.index(sys.argv[2]); vs=[float(x) for x in sys.argv[3].split(',')]; x0,x1,y0,y1=[float(x) for x in sys.argv[4].split(',')]; o=[i for i in range(3) if i!=ax]; W=620; H=int(W*(y1-y0)/(x1-x0)); im=Image.new('RGB',(W*min(3,len(vs)),H*-(-len(vs)//3)),'white'); dr=ImageDraw.Draw(im)
for k,v in enumerate(vs):
    ox,oy=(k%3)*W,(k//3)*H; s=co[tri][:,:,ax]-v; m=(s.min(1)<0)&(s.max(1)>0); T=co[tri[m]]; S=s[m]; X=lambda p:(ox+(p[0]-x0)/(x1-x0)*W,oy+H-(p[1]-y0)/(y1-y0)*H)
    for g in np.arange(np.ceil(x0/.02)*.02,x1,.02): dr.line((*X((g,y0)),*X((g,y1))),fill=(220,230,240)); dr.text(X((g,y0+.012)),'%.2f'%g,fill=(90,90,90))
    for g in np.arange(np.ceil(y0/.02)*.02,y1,.02): dr.line((*X((x0,g)),*X((x1,g))),fill=(220,230,240)); dr.text(X((x0,g)),'%.2f'%g,fill=(90,90,90))
    for t,q in zip(T,S):
        P=[]
        for a,b in ((0,1),(1,2),(2,0)):
            if q[a]*q[b]<0: P.append((t[a]+(t[b]-t[a])*(q[a]/(q[a]-q[b])))[o])
        if len(P)==2 and x0<P[0][0]<x1 and y0<P[0][1]<y1: dr.line((*X(P[0]),*X(P[1])),fill=(160,0,0),width=2)
    dr.text((ox+5,oy+5),'%s=%.3f'%(sys.argv[2],v),fill=(0,0,0))
im.save(sys.argv[1])
