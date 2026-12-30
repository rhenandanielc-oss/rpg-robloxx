# recorta as 3 folhas de desenhos dos materiais da fauna em icones de 200 px (atlas 1000x800, 5 por linha) com fundo transparente. python DOCS/fauna/arte/recorta.py [1 2 3]
# a ordem dos icones e a de Fauna_Materiais.ordem: folha 1 = 1..20, folha 2 = 21..40, folha 3 = 41..54
import numpy as np, os, sys
from PIL import Image, ImageFilter
A='DOCS/fauna/arte/'; E='BLENDER/Criaturas/Fauna_Biomas/export/envio/'; Q={1:(4,20),2:(4,20),3:(3,14)}; T=1000
def pecas(m):                                                              # peca = pixels ligados (por trechos de linha, com uniao): devolve o mapa de numeros
    pai=[0]; ant=[]; R=[]
    def raiz(i):
        while pai[i]!=i: pai[i]=pai[pai[i]]; i=pai[i]
        return i
    for y in range(m.shape[0]):
        z=np.flatnonzero(np.diff(np.concatenate([[0],m[y].astype('i1'),[0]]))); at=[]; j=0
        for a,b in zip(z[::2],z[1::2]):
            n=0
            while j<len(ant) and ant[j][1]<=a: j+=1
            k=j
            while k<len(ant) and ant[k][0]<b:
                r=raiz(ant[k][2]); n=r if not n else (pai.__setitem__(max(n,r),min(n,r)) or min(n,r)); k+=1
            if not n: n=len(pai); pai.append(n)
            at.append((a,b,n)); R.append((y,a,b,n))
        ant=at
    L=np.zeros(m.shape,'i4')
    for y,a,b,n in R: L[y,a:b]=raiz(n)
    return L
for f in [int(x) for x in sys.argv[1:]] or [1,2,3]:
    lin,qt=Q[f]; ch=T/lin
    if not os.path.exists(A+'folha_%d.png'%f): print('falta folha',f); continue
    im=Image.open(A+'folha_%d.png'%f).convert('RGB').resize((T,T),Image.LANCZOS); g=np.asarray(im.filter(ImageFilter.GaussianBlur(1.1))).astype(int); fundo=np.median(np.concatenate([g[:5].reshape(-1,3),g[-5:].reshape(-1,3)]),0); d=np.abs(g-fundo).max(2)
    B=pecas(d<13); n=np.bincount(B.ravel()); n[0]=0; F=B==n.argmax(); P=pecas(~F); N=np.bincount(P.ravel()); N[0]=0; pe={}      # fundo = a maior mancha parecida com a cor de fundo; buraco pequeno continua sendo desenho
    for i in np.flatnonzero(N>260): ys,xs=np.nonzero(P==i); pe.setdefault(int(ys.mean()//ch)*5+int(xs.mean()//200),[]).append(i)
    md=np.bincount(B.ravel(),d.ravel())/np.maximum(1,np.bincount(B.ravel())); furos=[i for i in np.flatnonzero(n>220) if i!=n.argmax() and (md[i]<4.2 or n[i]>2500 and md[i]<6)]; vaz=np.isin(B,furos)                                   # vao cercado (arco do chifre, laco da corda) e fundo tambem
    out=Image.new('RGBA',(1000,800),(24,14,9,0))
    for q in range(qt):
        if q not in pe: print('folha',f,'celula vazia',q+1); continue
        mx=max(N[i] for i in pe[q]); al=Image.fromarray(((np.isin(P,[i for i in pe[q] if N[i]>mx*.06])&~vaz)*255).astype('uint8')).filter(ImageFilter.MinFilter(3)).filter(ImageFilter.GaussianBlur(.9)); x=im.convert('RGBA'); x.putalpha(al); x=x.crop(al.point(lambda v:255 if v>30 else 0).getbbox()); k=min(184/x.width,184/x.height); x=x.resize((max(1,int(x.width*k)),max(1,int(x.height*k))),Image.LANCZOS); out.alpha_composite(x,((q%5)*200+(200-x.width)//2,(q//5)*200+(200-x.height)//2))
    out.save(E+'icones_fauna_%d.png'%f); v=Image.new('RGBA',out.size,(70,60,50,255)); v.alpha_composite(out); v.convert('RGB').save(A+'ver_%d.jpg'%f,quality=88); print('folha',f,'fundo',fundo,'icones',len([k for k in pe if k<qt]),'vaos',[(int(n[i]),round(float(md[i]),1)) for i in furos],'mantidos',[(int(n[i]),round(float(md[i]),1)) for i in np.flatnonzero(n>220) if i not in furos and i!=n.argmax()],'sobras',[k for k in pe if k>=qt])
