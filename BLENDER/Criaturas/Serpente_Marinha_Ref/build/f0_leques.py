"""recorta os leques da folha ref/nad_a.png: contorno simplificado, linha dos raios (menor caminho pela cor azul) e a imagem sem o fundo rosa.
python build/f0_leques.py -> assado/leques.json + tex/fonte/leque_<n>.png (cor sem fundo) + review/q/leques.png"""
import numpy as np, json, heapq
from PIL import Image, ImageDraw, ImageFilter
import contourpy, sys; sys.path.insert(0,'build'); from util import borra
I=np.asarray(Image.open('ref/nad_a.png').convert('RGB'),float); r,g,b=I[...,0],I[...,1],I[...,2]; mag=np.minimum(r,b)-g; al=1-np.clip((mag-18)/190,0,1)
CX={'nuca':(0,60,500,490),'cauda':(530,20,990,495),'dorso':(1030,70,1525,480),'bochecha':(10,585,495,935),'nadadeira':(540,620,985,940),'coroa':(1050,570,1510,950)}
RA={'nuca':[((22,135),(466,464)),((50,206),(462,464)),((38,312),(458,466)),((36,392),(455,466)),((78,470),(450,466)),((325,102),(470,464))],
 'cauda':[((614,64),(972,246)),((553,144),(970,250)),((584,216),(968,253)),((546,258),(975,256)),((585,301),(968,258)),((554,370),(970,262)),((620,460),(972,266))],
 'dorso':[((1042,93),(1322,464)),((1285,208),(1385,464)),((1368,273),(1441,464)),((1442,332),(1504,464)),((1122,287),(1245,464)),((1105,378),(1196,455))],
 'bochecha':[((165,603),(474,738)),((32,666),(474,742)),((24,758),(474,746)),((133,822),(474,749)),((86,921),(474,753)),((253,921),(476,760))],
 'nadadeira':[((690,682),(955,650)),((587,750),(930,664)),((557,842),(925,668)),((557,926),(922,674)),((674,919),(920,682)),((803,881),(925,690))],
 'coroa':[((1065,586),(1238,932)),((1197,626),(1335,932)),((1312,686),(1424,932)),((1410,742),(1488,932))]}
def dp(p,e):
    if len(p)<3: return p
    a,b_=p[0],p[-1]; d=b_-a; L=np.linalg.norm(d); q=np.abs(d[0]*(p[:,1]-a[1])-d[1]*(p[:,0]-a[0]))/L if L>1e-6 else np.linalg.norm(p-a,axis=1); i=int(q.argmax())
    if q[i]<e: return np.array([a,b_])
    return np.concatenate([dp(p[:i+1],e)[:-1],dp(p[i:],e)])
def fecha(p,e):
    i=int(np.linalg.norm(p-p.mean(0),axis=1).argmax()); p=np.roll(p,-i,0); j=int(np.linalg.norm(p-p[0],axis=1).argmax()); q=np.concatenate([dp(p[:j+1],e)[:-1],dp(np.concatenate([p[j:],p[:1]]),e)[:-1]]); return q
azul=np.clip((b-g-3)/16,0,1)*np.clip((150-(r+g+b)/3)/90,.15,1)*al; azul=borra(azul,1.2)
def raio(p,q,box):
    x0,y0,x1,y1=box; C=1/(.03+azul[y0:y1,x0:x1])+60*(al[y0:y1,x0:x1]<.4); H,W=C.shape; D=np.full((H,W),1e18); A={}; s=(p[1]-y0,p[0]-x0); e=(q[1]-y0,q[0]-x0); D[s]=0; h=[(0,s)]
    while h:
        d,(i,j)=heapq.heappop(h)
        if (i,j)==e: break
        if d>D[i,j]: continue
        for di,dj in((0,1),(1,0),(0,-1),(-1,0),(1,1),(1,-1),(-1,1),(-1,-1)):
            k,l=i+di,j+dj
            if 0<=k<H and 0<=l<W:
                n=d+C[k,l]*(1.414 if di and dj else 1)
                if n<D[k,l]: D[k,l]=n; A[(k,l)]=(i,j); heapq.heappush(h,(n,(k,l)))
    o=[e]
    while o[-1]!=s: o.append(A[o[-1]])
    return np.array([(j+x0,i+y0) for i,j in o[::-1]],float)
if __name__=='__main__':
    O={}; dbg=Image.open('ref/nad_a.png').convert('RGB'); dw=ImageDraw.Draw(dbg)
    # cor sem rosa: tira a contaminacao e espalha a cor da borda para fora
    F=I.copy(); 
    k=np.clip(mag,0,None)[...,None]*np.array([1,0,1.]); F=np.clip(F-k*1.0,0,255); ok=borra((al>.93).astype(float),1.1)>.80; W_=ok.astype(float); C_=F*W_[...,None]
    for s in (1,2,4,8,16,32):
        bl=lambda a:borra(a,s); w=bl(W_); c=np.stack([bl(C_[...,i]) for i in range(3)],-1)/np.maximum(w,1e-4)[...,None]; m=(W_<.5)&(w>.02); C_[m]=c[m]; W_[m]=1
    for n,(x0,y0,x1,y1) in CX.items():
        a=np.zeros_like(al); a[y0:y1,x0:x1]=al[y0:y1,x0:x1]; ls=contourpy.contour_generator(z=np.pad(np.asarray(Image.fromarray((a*255).astype('u1')).filter(ImageFilter.GaussianBlur(.8)),float)/255,1)).lines(.5); p=max(ls,key=len)-1; p=p[:-1]; cp=fecha(p,2.6); R=[]
        for t,q in RA[n]: l=raio(t,q,(x0,y0,x1,y1)); l=np.stack([np.convolve(np.pad(l[:,i],6,'edge'),np.ones(13)/13,'valid') for i in range(2)],-1); R.append(l)
        dw.line([tuple(v) for v in cp]+[tuple(cp[0])],fill=(255,255,0),width=1); [dw.ellipse((v[0]-2,v[1]-2,v[0]+2,v[1]+2),fill=(255,0,0)) for v in cp]
        for l in R: dw.line([tuple(v) for v in l],fill=(0,255,0),width=2)
        O[n]=dict(contorno=cp.round(1).tolist(),raios=[l[::4].round(1).tolist() for l in R],caixa=[x0,y0,x1,y1]); print(n,'contorno',len(p),'->',len(cp),'raios',[len(l) for l in R]); Image.fromarray(C_[y0:y1,x0:x1].clip(0,255).astype('u1')).save('tex/fonte/leque_%s.png'%n)
    json.dump(O,open('assado/leques.json','w')); dbg.save('review/q/leques.png'); Image.fromarray(C_.clip(0,255).astype('u1')).save('review/q/leques_cor.png'); np.save('assado/leques_azul.npy',azul.astype('f4'))
