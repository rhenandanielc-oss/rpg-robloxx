"""Cores oficiais do Bufalo (Marrom Selvagem = a aprovada; Cinza Rochoso; Dourado das Planicies) e a pele lendaria de TERRA (cor + mascara de brilho).
So o pelo muda: chifre, casco, focinho e olho ficam. python build/j3_cores.py -> export/tex/T_{cinza,dourado,lend}_cor.png, T_lend_brilho.png"""
import numpy as np, os, json, struct
from PIL import Image, ImageFilter, ImageDraw
B=os.path.dirname(os.path.dirname(os.path.abspath(__file__))); S=B+'/export/tex/'; N=2048
A=np.asarray(Image.open(B+'/tex/jogo6/Bufalo_Colossal_cor_2048.png').convert('RGB'),'f')/255
raw=open(B+'/export/Bufalo_Colossal_R4_rig.glb','rb').read(); L=struct.unpack('<I',raw[12:16])[0]; g=json.loads(raw[20:20+L]); bi=raw[28+L:]
def acc(i):
    a=g['accessors'][i]; v=g['bufferViews'][a['bufferView']]; o=v.get('byteOffset',0)+a.get('byteOffset',0); n={'SCALAR':1,'VEC2':2,'VEC3':3,'VEC4':4}[a['type']]; t={5126:'f4',5123:'u2',5125:'u4',5121:'u1'}[a['componentType']]; st=v.get('byteStride') or n*np.dtype(t).itemsize
    return np.stack([np.frombuffer(bi,t,n,o+k*st) for k in range(a['count'])]) if st!=n*np.dtype(t).itemsize else np.frombuffer(bi,t,a['count']*n,o).reshape(a['count'],n)
def malha(k): p=g['meshes'][k]['primitives'][0]; at=p['attributes']; return acc(at['POSITION']),acc(at['NORMAL']),acc(at['TEXCOORD_0']),acc(p['indices']).reshape(-1,3).astype('i4')
nomes=[m['name'] for m in g['meshes']]; ic=next(i for i,n in enumerate(g['nodes']) if n.get('name')=='Bufalo_Colossal'); ir=next(i for i,n in enumerate(g['nodes']) if n.get('name')=='Bufalo_Colossal_Rigidos')
C,R=malha(g['nodes'][ic]['mesh']),malha(g['nodes'][ir]['mesh'])
# posicao (glTF: y cima, z frente) e zona de cada ponto da textura
M=1024; P=np.zeros((M,M,3),'f'); Q=np.zeros((M,M,3),'f'); ok=np.zeros((M,M),bool); duro=np.zeros((M,M),bool)
for (po,no,uv,tr),rig in ((R,True),(C,False)):
    for t in tr:
        a,b,c=[(uv[i][0]*M,uv[i][1]*M) for i in t]; x0,x1=int(min(a[0],b[0],c[0]))-1,int(max(a[0],b[0],c[0]))+2; y0,y1=int(min(a[1],b[1],c[1]))-1,int(max(a[1],b[1],c[1]))+2; x0,y0,x1,y1=max(x0,0),max(y0,0),min(x1,M),min(y1,M)
        if x1<=x0 or y1<=y0: continue
        X,Y=np.meshgrid(np.arange(x0,x1)+.5,np.arange(y0,y1)+.5); d=(b[1]-c[1])*(a[0]-c[0])+(c[0]-b[0])*(a[1]-c[1])
        if abs(d)<1e-9: continue
        u=((b[1]-c[1])*(X-c[0])+(c[0]-b[0])*(Y-c[1]))/d; v=((c[1]-a[1])*(X-c[0])+(a[0]-c[0])*(Y-c[1]))/d; w=1-u-v; m=(u>-.06)&(v>-.06)&(w>-.06)
        if not m.any(): continue
        q=np.stack([u,v,w],-1)[m]; P[y0:y1,x0:x1][m]=q@po[t]; Q[y0:y1,x0:x1][m]=q@no[t]; ok[y0:y1,x0:x1][m]=True
        if rig: duro[y0:y1,x0:x1][m]=True
        else: duro[y0:y1,x0:x1][m]=False
np.savez_compressed(B+'/build/j_uv.npz',P=P,Q=Q,ok=ok,duro=duro)
up=lambda a:np.asarray(Image.fromarray(a.astype('f')).resize((N,N),Image.BILINEAR)) if a.ndim==2 else np.stack([up(a[...,i]) for i in range(a.shape[2])],-1)
P,Q,okN,duro=up(P),up(Q),up(ok)>.5,up(duro)
su=lambda x,a,b:(lambda t:t*t*(3-2*t))(np.clip((x-a)/(b-a),0,1)); bl=lambda a,s:np.asarray(Image.fromarray((np.clip(a,0,1)*255).astype('u1')).filter(ImageFilter.GaussianBlur(s)),'f')/255
Lu=A@np.array([.299,.587,.114],'f'); sat=(A.max(-1)-A.min(-1))/np.maximum(A.max(-1),.02)
osso=np.clip(duro+su(Lu,.40,.52)*(1-su(sat,.38,.55)),0,1)                      # chifre e casco (e o osso claro que sobrou no corpo)
x,h,f=P[...,0],P[...,1],P[...,2]                                               # lado, altura, frente (+ = cabeca)
olho=np.exp(-((np.abs(x)-1.75)**2+(h-8.9)**2+(f-11.4)**2)/.18); foc=su(f,12.6,13.3)*(1-su(h,7.6,8.4)); fixo=np.clip(osso+olho*0+foc*.8,0,1)
def ramp(l,pts,co): co=np.array(co,'f')/255; return np.stack([np.interp(l,pts,co[:,i]) for i in range(3)],-1)
def grava(cor,nome,lado=1024):
    im=cor.copy(); o=okN.copy()
    for _ in range(9):
        for dy,dx in((0,1),(0,-1),(1,0),(-1,0)): s=np.roll(im,(dy,dx),(0,1)); so=np.roll(o,(dy,dx),(0,1)); k=so&~o; im[k]=s[k]; o=o|k
    Image.fromarray((np.clip(im,0,1)*255).astype('u1')).resize((lado,lado),Image.LANCZOS).save(S+nome,optimize=True)
esc=su(h,11.4,14.8)*.5                                                          # a juba da corcova ja e mais clara na base
fib=np.clip(Lu*2.3,0,1)                                                         # luz do pelo (0..1)
cab=su(f,8.6,10.6); perna=1-su(h,3.2,5.6)
# Cinza Rochoso: cinza frio de pedra, juba prateada, cabeca e pernas de ardosia
c1=ramp(fib,[0,.2,.45,.75,1],[(23,22,22),(58,57,56),(106,104,100),(158,155,148),(198,194,184)]); c1*=(1-.34*cab-.30*perna)[...,None]; k=fixo[...,None]; grava(c1*(1-k)+A*k,'T_cinza_cor.png')
# Dourado das Planicies: capim seco; juba de trigo, cabeca e pernas castanhas
c2=ramp(fib,[0,.2,.45,.75,1],[(38,22,9),(98,62,24),(164,112,48),(214,164,86),(240,204,134)]); esc2=ramp(fib,[0,.3,.6,1],[(24,13,6),(66,38,17),(118,72,34),(172,116,62)]); t=np.clip(.80*cab+.72*perna,0,1)[...,None]; c2=c2*(1-t)+esc2*t; grava(c2*(1-k)+A*k,'T_dourado_cor.png')
# Lendaria (Terra): pelo de basalto e terra escura, com veios de ouro ocre que correm pelo corpo; chifres de obsidiana com fendas acesas
med=bl(Lu,12); vao=np.clip((med-Lu)/(med*.6+.02),0,1); fen=su(vao,.30,.72)
def onda(alt,larg,am,fr,fa): return np.exp(-((h-(alt+am*np.sin(f*fr+fa)+.22*np.sin(f*2.1+fa*2)))/larg)**2)
corpo=(1-cab)*(1-perna); ban=np.maximum.reduce([onda(11.7,.42,.7,.55,.4),onda(9.3,.36,.8,.48,2.1),.75*onda(7.2,.34,.6,.62,1.2)])*(.35+.65*su(np.sin(f*.7+h*.5),-.6,.6))*corpo
pern=.65*su(np.sin(h*1.7+f*1.1+np.abs(x)),.35,.95)*su(h,1.2,2.2)*(1-su(h,5.0,6.6)); crina=.55*su(np.sin(f*1.6+np.abs(x)*1.3+h*.8),.55,.98)*su(h,12.4,14.6)
# rachaduras de terra seca (celulas 3D): seguem o corpo, sem costura entre as ilhas da textura
def racha(cel,semente,larg):
    q=np.stack([x,h,f],-1)[::2,::2]/cel; o2=okN[::2,::2]; q=q[o2]; ce=np.floor(q).astype('i4'); d1=np.full(len(q),9,'f'); d2=d1.copy(); rg=np.random.default_rng(semente); J=rg.random((32,32,32,3)).astype('f')
    for i in(-1,0,1):
        for j in(-1,0,1):
            for k_ in(-1,0,1):
                c=ce+(i,j,k_); s_=c+J[c[:,0]&31,c[:,1]&31,c[:,2]&31]; d=np.sqrt(((q-s_)**2).sum(-1)); m=d<d1; d2=np.where(m,d1,np.minimum(d2,d)); d1=np.where(m,d,d1)
    r=np.zeros(o2.shape,'f'); r[o2]=1-su(d2-d1,larg*.25,larg); return np.asarray(Image.fromarray(r).resize((N,N),Image.BILINEAR))
ru=lambda a,b_,c_:np.sin(f*a+h*b_+np.abs(x)*c_)+.6*np.sin(f*a*2.3-h*b_*1.7+1.3)
g1,g2=racha(2.3,7,.05),racha(1.05,11,.05); onde=su(ru(.55,.8,.6),-.5,1.0); liso=(1-su(f,1.5,4.0))*(1-cab)             # g1 = grandes, no corpo liso; g2 = finas, perto das grandes
corp=np.clip(g1*(.16+.84*onde)+g2*.5*su(ru(.8,1.1,.4),.5,1.4),0,1)*(liso+.35*(1-liso))*(1-cab)*su(h,.9,2.0)
linha=np.clip(corp+(ban*1.35+crina*1.3)*np.clip(fen*1.7,0,1)*(1-liso*.7)+.30*cab*np.clip(fen*1.4,0,1)*su(ru(1.3,1.1,1.0),.4,1.3),0,1)*(1-osso)
ch=np.clip(duro,0,1)*(h>7); fch=ch*su(np.maximum(vao*1.6,su(np.sin(h*5.2+np.abs(x)*4.0+f*2),.86,.99)*.8),.45,.95); k3=ramp(fib,[0,.22,.5,.8,1],[(9,8,8),(32,28,25),(66,58,50),(108,94,76),(150,130,102)]); k3*=(1-.25*cab)[...,None]
osc=ramp(Lu,[0,.3,.6,1],[(10,9,9),(38,34,32),(78,70,64),(126,114,102)]); c3=k3*(1-k)+osc*k; OU=np.array([.78,.50,.13],'f'); gl=np.clip(linha+fch,0,1); q=np.clip(gl*.9,0,1)[...,None]; c3=c3*(1-q)+OU*q; grava(c3,'T_lend_cor.png')
br=np.clip(gl+.14*bl(gl,6),0,1); br[~okN]=0; Image.fromarray((br*255).astype('u1')).resize((1024,1024),Image.LANCZOS).convert('RGB').save(S+'T_lend_brilho.png',optimize=True)
print({n:os.path.getsize(S+n)//1024 for n in os.listdir(S) if n.startswith('T_')},'brilho medio',round(float(br.mean()),4))
