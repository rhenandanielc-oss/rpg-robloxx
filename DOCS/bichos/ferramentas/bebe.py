"""bebe.py (28/12): da ao corpo Filhote proporcoes de filhote de verdade, direto no GLB (mesmos ossos, UV, pesos e texturas; os movimentos continuam valendo).
python bebe.py entrada.glb saida.glb receita.json
receita: focinho=[z0,f]  (encurta tudo a frente de z0 na cabeca) | olhos=[[x,y,z,raio,fator],...] | testa=[x,y,z,raio,alto]
ossos={"regex":[sx,sy,sz]} (escala da carne em volta do osso) | elo={"regex":[sx,sy,sz]} (escala da distancia ate o osso pai) | chao=true (reapoia no mesmo chao)"""
import sys,json,struct,re
import numpy as np
def ler(p):
    b=open(p,'rb').read(); n=struct.unpack('<I',b[12:16])[0]; j=json.loads(b[20:20+n]); o=20+n; m=struct.unpack('<I',b[o:o+4])[0]; return j,bytearray(b[o+8:o+8+m])
def gravar(p,j,B):
    while len(B)%4: B.append(0)
    j['buffers'][0]['byteLength']=len(B); s=json.dumps(j,separators=(',',':')).encode(); s+=b' '*(-len(s)%4); open(p,'wb').write(struct.pack('<4sII',b'glTF',2,28+len(s)+len(B))+struct.pack('<I4s',len(s),b'JSON')+s+struct.pack('<I4s',len(B),b'BIN\0')+bytes(B))
TP={5120:'i1',5121:'u1',5122:'<i2',5123:'<u2',5125:'<u4',5126:'<f4'}; NC={'SCALAR':1,'VEC2':2,'VEC3':3,'VEC4':4,'MAT4':16}
def vista(j,B,i):
    a=j['accessors'][i]; v=j['bufferViews'][a['bufferView']]; t=np.dtype(TP[a['componentType']]); c=NC[a['type']]; o=v.get('byteOffset',0)+a.get('byteOffset',0); st=v.get('byteStride') or t.itemsize*c
    return np.ndarray((a['count'],c),t,buffer=B,offset=o,strides=(st,t.itemsize))
def Rq(q):
    X,Y,Z,w=q; return np.array([[1-2*(Y*Y+Z*Z),2*(X*Y-Z*w),2*(X*Z+Y*w)],[2*(X*Y+Z*w),1-2*(X*X+Z*Z),2*(Y*Z-X*w)],[2*(X*Z-Y*w),2*(Y*Z+X*w),1-2*(X*X+Y*Y)]])
def su(x,a,b): t=np.clip((x-a)/(b-a),0,1); return t*t*(3-2*t)
def bebe(ent,sai,R):
    j,B=ler(ent); nd=j['nodes']; par={c:i for i,x in enumerate(nd) for c in x.get('children',[])}; js=j['skins'][0]['joints']; memo={}
    def W(i):
        if i in memo: return memo[i]
        x=nd[i]; m=np.eye(4); assert 'matrix' not in x; m[:3,:3]=Rq(x.get('rotation',[0,0,0,1]))*np.array(x.get('scale',[1,1,1])); m[:3,3]=x.get('translation',[0,0,0]); memo[i]=W(par[i])@m if i in par else m; return memo[i]
    ib=vista(j,B,j['skins'][0]['inverseBindMatrices']); BW=[np.linalg.inv(ib[k].reshape(4,4).T.astype(float)) for k in range(len(js))]; er=max(np.abs(BW[k]-W(i)).max() for k,i in enumerate(js)); nome=[nd[i]['name'] for i in js]; H=np.array([b[:3,3] for b in BW]); ix={i:k for k,i in enumerate(js)}
    cab={k for k,n in enumerate(nome) if re.match(R.get('cabeca','Cabeca$'),n)}
    def desc(k):
        while k is not None:
            if k in cab: return True
            k=ix.get(par.get(js[k]))
        return False
    eh=np.array([desc(k) for k in range(len(js))])
    def dobra(p,wc):                                                                       # so na cabeca (wc = quanto o ponto e da cabeca)
        p=p.copy(); d=np.zeros_like(p)
        for x,y,z,r,f in R.get('olhos',[]): v=p-np.array([x,y,z]); q=np.linalg.norm(v,axis=1)/r; d+=v*((f-1)*(1-su(q,.35,1.0)))[:,None]
        if 'testa' in R: x,y,z,r,h=R['testa']; q=np.linalg.norm(p-np.array([x,y,z]),axis=1)/r; d[:,1]+=h*(1-su(q,0,1))
        if 'focinho' in R: z0,f=R['focinho'][:2]; a=np.maximum(p[:,2]-z0,0); s=su(a,0,.8*max(1e-3,R['focinho'][2] if len(R['focinho'])>2 else 1)); d[:,2]-=a*(1-f)*s
        return p+d*wc[:,None]
    def achar(D,n,pad):
        for r,v in D.items():
            if re.match(r,n): return np.array(v,float)
        return pad
    um=np.ones(3); D=np.array([achar(R.get('ossos',{}),n,um) for n in nome]); H1=dobra(H,eh.astype(float)); N=np.zeros_like(H)
    ordem=sorted(range(len(js)),key=lambda k:(lambda f:f(f,js[k]))(lambda f,i:0 if i not in par else 1+f(f,par[i])))
    for k in ordem:
        p=ix.get(par.get(js[k])); N[k]=H1[k] if p is None else N[p]+achar(R.get('elo',{}),nome[k],D[p])*(H1[k]-H1[p])
    feito=set(); PV=[]
    for m in j['meshes']:
        for pr in m['primitives']:
            at=pr['attributes']; ip=at['POSITION']
            if ip in feito: continue
            feito.add(ip); P=vista(j,B,ip); J=vista(j,B,at['JOINTS_0']).astype(int); w=vista(j,B,at['WEIGHTS_0']).astype(float); w/=np.maximum(w.sum(1,keepdims=True),1e-9); p=P.astype(float); q=dobra(p,(w*eh[J]).sum(1)); n=np.zeros_like(p)
            for c in range(4): k=J[:,c]; n+=w[:,c:c+1]*(N[k]+D[k]*(q-H1[k]))
            solto=np.array([nome[k]=='Raiz' for k in J[np.arange(len(J)),w.argmax(1)]]); PV.append((ip,P,p,n,solto)); 
            if 'NORMAL' in at: G=vista(j,B,at['NORMAL']); g=sum(w[:,c:c+1]*G/D[J[:,c]] for c in range(4)); G[:]=g/np.maximum(np.linalg.norm(g,axis=1,keepdims=True),1e-9)
    mn=lambda c:min(v[c][~v[4],1].min() for v in PV if (~v[4]).any()); y0=mn(2); y1=mn(3); dy=np.array([0,y0-y1,0]) if R.get('chao',True) else np.zeros(3); raiz={k for k in range(len(js)) if ix.get(par.get(js[k])) is None}
    for k in range(len(js)):
        if k not in raiz: N[k]+=dy
    for ip,P,p,n,solto in PV: P[:]=np.where(solto[:,None],n,n+dy); a=j['accessors'][ip]; a['min']=[float(x) for x in P.min(0)]; a['max']=[float(x) for x in P.max(0)]
    for k,i in enumerate(js):
        pw=par.get(i); p=ix.get(pw); M=BW[k].copy(); M[:3,3]=N[k]; ib[k]=np.linalg.inv(M).T.ravel()
        if p is not None: R0=BW[p].copy(); R0[:3,3]=N[p]; nd[i]['translation']=[float(x) for x in (np.linalg.inv(R0)@np.append(N[k],1))[:3]]
    gravar(sai,j,B); return er,dy[1]
if __name__=='__main__': print(sys.argv[2],'erro ossos %.4f subiu %.2f'%bebe(sys.argv[1],sys.argv[2],json.load(open(sys.argv[3],encoding='utf8'))))
