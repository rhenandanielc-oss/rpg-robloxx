"""Previa rapida (numpy + PIL, sem Blender) dos movimentos de mar: desenha a malha do GLB na pose do motor, com a agua por cima do que esta abaixo da linha.
Usada pela Serpente e pelo Leviata: P=Previa(glb, motor.pose, OS, linha_dagua); P.folha(saida, fn, tempos, vel=..., vista='lado', cols=2)"""
import numpy as np, json, struct, io, os
from PIL import Image, ImageDraw, ImageFont
def le(p):
    b=open(p,'rb').read(); n=struct.unpack('<I',b[12:16])[0]; g=json.loads(b[20:20+n]); return g,b[20+n+8:]
MUN=dict(lado=(90,0),ladoD=(-90,0),q34=(48,16),fr=(8,8),top=(90,88),t34=(138,20),alto=(60,35),lado2=(80,8))
class Previa:
    def __init__(s,glb,OS,agua,so=lambda n:'Sela' not in n,extra=()):
        g,b=le(glb); js=g['skins'][0]['joints']; nm=[g['nodes'][j]['name'] for j in js]; T={5126:'<f4',5121:'u1',5123:'<u2',5125:'<u4'}; K={'SCALAR':1,'VEC2':2,'VEC3':3,'VEC4':4}
        def acc(i): a=g['accessors'][i]; v=g['bufferViews'][a['bufferView']]; k=K[a['type']]; t=T[a['componentType']]; o=v.get('byteOffset',0)+a.get('byteOffset',0); st=v.get('byteStride',0); n=a['count']; sz=np.dtype(t).itemsize*k; return (np.frombuffer(b,t,n*k,o).reshape(-1,k) if st in(0,sz) else np.array([np.frombuffer(b,t,k,o+i*st) for i in range(n)]))
        V,J,W,F,C=[],[],[],[],[]; of=0
        for m in g['meshes']:
            if not so(m['name']): continue
            for p in m['primitives']:
                q=acc(p['attributes']['POSITION']).astype(float); j=acc(p['attributes']['JOINTS_0']); w=acc(p['attributes']['WEIGHTS_0']).astype(float); w=w/w.sum(1,keepdims=True); f=acc(p['indices']).reshape(-1,3).astype(int); V.append(np.stack([q[:,0],-q[:,2],q[:,1]],1)); J.append(j); W.append(w); F.append(f+of); of+=len(q); cor=np.full((len(f),3),110.)
                try:
                    im=g['images'][g['textures'][g['materials'][p['material']]['pbrMetallicRoughness']['baseColorTexture']['index']].get('source',0)]; v=g['bufferViews'][im['bufferView']]; I=np.asarray(Image.open(io.BytesIO(b[v['byteOffset']:v['byteOffset']+v['byteLength']])).convert('RGB').resize((512,512)),float); u=acc(p['attributes']['TEXCOORD_0'])[f].mean(1)%1.; cor=I[(u[:,1]*511).astype(int),(u[:,0]*511).astype(int)]
                except Exception as e: print('sem textura',m['name'],e)
                C.append(cor)
        s.V=np.concatenate(V); s.J=np.concatenate(J); s.W=np.concatenate(W); s.F=np.concatenate(F); s.C=np.concatenate(C); s.nm=nm; s.agua=agua; s.extra=list(extra)
    def pele(s,X):
        R=np.stack([X[n][0] for n in s.nm]); t=np.stack([X[n][1] for n in s.nm]); r=np.zeros_like(s.V)
        for k in range(4): r+=s.W[:,k:k+1]*(np.einsum('nij,nj->ni',R[s.J[:,k]],s.V)+t[s.J[:,k]])
        return r
    def quadro(s,X,vista='lado',larg=90.,centro=(0,0,4),tam=(620,300),raiz=0.,txt='',caixas=(),agua=None):
        """raiz = quanto a raiz ja andou para a frente (-Y)"""
        az,el=MUN[vista] if isinstance(vista,str) else vista; A=s.agua if agua is None else agua; a,e=np.radians(az),np.radians(el); d=np.array([np.sin(a)*np.cos(e),-np.cos(a)*np.cos(e),np.sin(e)]); rt=np.array([np.cos(a),np.sin(a),0]); up=np.cross(d,rt); 
        q=s.pele(X); F=s.F; C=s.C
        if caixas:
            q=np.concatenate([q]+[c for c in caixas]); of=len(s.V); fs=[]; 
            for c in caixas: fs.append(np.array([[0,1,3],[0,3,2],[4,6,7],[4,7,5],[0,4,5],[0,5,1],[2,3,7],[2,7,6],[0,2,6],[0,6,4],[1,5,7],[1,7,3]])+of); of+=8
            F=np.concatenate([F]+fs); C=np.concatenate([C,np.tile([205.,80.,60.],(12*len(caixas),1))])
        q=q-np.array([0,raiz,0]); T=q[F]; n=np.cross(T[:,1]-T[:,0],T[:,2]-T[:,0]); n/=np.linalg.norm(n,axis=1,keepdims=True)+1e-9; L=np.array([.35,-.35,.86]); sh=.45+.65*np.clip(abs(n@L)*.4+np.clip(n@L,0,1)*.6,0,1); c=np.clip(C*1.35*sh[:,None]+12,0,255); z=T[:,:,2].mean(1); m=z<A; ag=np.array([52,112,134.]); c[m]=c[m]*.42+ag*.58
        w,h=tam; k=w/larg; ce=np.array(centro,float); P=(T-ce); x=(P@rt)*k+w/2; y=h/2-(P@up)*k; o=np.argsort(T.mean(1)@d); im=Image.new('RGB',tam,(206,216,222)); D=ImageDraw.Draw(im)
        if el<4: yl=h/2-(A-ce[2])*k*np.cos(e); D.rectangle([0,yl,w,h],fill=(98,146,164))
        else: D.rectangle([0,0,w,h],fill=(120,164,180))
        for g in range(-400,400,10):                                         # marcas fixas no mundo a cada 10 studs
            for r_ in ((0,) if el<4 else (0,)): p=np.array([0,g,A])-ce; X0=p@rt*k+w/2; Y0=h/2-p@up*k; D.line([X0,Y0-3,X0,Y0+3],fill=(40,60,70))
        x_=x[o]; y_=y[o]; c_=c[o].astype(int)
        for i in range(len(o)): D.polygon([(x_[i,0],y_[i,0]),(x_[i,1],y_[i,1]),(x_[i,2],y_[i,2])],fill=(c_[i,0],c_[i,1],c_[i,2]))
        if el<4: D.line([0,yl,w,yl],fill=(20,70,100),width=1)
        if txt: D.text((6,4),txt,fill=(10,10,10),font=ImageFont.truetype('C:/Windows/Fonts/arial.ttf',15))
        return im
    def folha(s,saida,pose,fn,tempos,vel=0.,vista='lado',cols=3,larg=90.,centro=(0,0,4),tam=(620,300),segue=False,caixas=None,nome='',agua=None):
        L=[]
        for t in tempos:
            X=pose(fn(t)) if fn else pose(t); r=0. if segue else vel*t; L.append(s.quadro(X,vista,larg,centro,tam,r,'%s %.2f s'%(nome,t),caixas(X) if caixas else (),agua))
        w,h=tam; n=len(L); S=Image.new('RGB',(w*cols,h*(-(-n//cols))),(200,200,200))
        for i,x in enumerate(L): S.paste(x,((i%cols)*w,(i//cols)*h))
        S.save(saida,quality=88); print(saida,S.size)
def caixa(X,b,lim):
    """8 cantos (x0,x1,y0,y1,z0,z1) presos ao osso b"""
    R,t=X[b]; x0,x1,y0,y1,z0,z1=lim; return np.array([[x,y,z] for x in(x0,x1) for y in(y0,y1) for z in(z0,z1)])@R.T+t
