"""tampa.py: fecha o furo sob o queixo do Leao filhote (borda de 20 pontos escondida pela juba no adulto). Leque com pontos novos, UV pequena no pelo da garganta."""
import sys,numpy as np; from bebe import ler,gravar,vista
def tampa(g,y=(7.4,8.4),z=(3.7,4.5)):
    j,B=ler(g); pr=j['meshes'][0]['primitives'][0]; a=pr['attributes']; V={k:vista(j,B,i).copy() for k,i in a.items()}; P=V['POSITION']; T=vista(j,B,pr['indices']).reshape(-1,3).astype(int)
    u,ix,inv=np.unique(P.round(3),axis=0,return_index=True,return_inverse=True); inv=inv.ravel(); t=inv[T]; e=np.concatenate([t[:,[0,1]],t[:,[1,2]],t[:,[2,0]]]); k={tuple(x) for x in e.tolist()}; nx={}
    for p,q in k:
        if (q,p) not in k and all(y[0]<u[i][1]<y[1] and z[0]<u[i][2]<z[1] for i in (p,q)): nx[p]=q
    L=[next(iter(nx))]
    while nx[L[-1]]!=L[0]: L.append(nx[L[-1]])
    print('volta',len(L),'de',len(nx)); L=L[::-1]; o=ix[L]; n0=len(P); c=P[o].mean(0); m=int(np.argmin(np.linalg.norm(P-(c+[0,-.25,-1.2]),axis=1))); N={}
    f=sum(np.cross(P[o[i]]-c,P[o[(i+1)%len(o)]]-c) for i in range(len(o))); f/=np.linalg.norm(f); print('normal',f.round(2),'centro',c.round(2),'pelo de',P[m].round(2))
    for k_,v in V.items():
        x=v[o].copy(); x=np.concatenate([x,x[:1]])
        if k_=='POSITION': x[-1]=c+f*.12
        if k_=='NORMAL': x[:]=f
        if k_=='TEXCOORD_0': r=x[:-1]*0; an=np.arange(len(o))/len(o)*2*np.pi; x[:-1]=v[m]+.004*np.stack([np.cos(an),np.sin(an)],1); x[-1]=v[m]
        if k_ in('JOINTS_0','WEIGHTS_0'): x[-1]=v[o[len(o)//2]]
        N[k_]=np.concatenate([v,x])
    nl=len(o); T=np.concatenate([T,np.array([[n0+i,n0+(i+1)%nl,n0+nl] for i in range(nl)])])
    def poe(i,x):
        while len(B)%4: B.append(0)
        ac=j['accessors'][i]; x=np.ascontiguousarray(x); j['bufferViews'].append({'buffer':0,'byteOffset':len(B),'byteLength':x.nbytes}); B.extend(x.tobytes()); ac.update(bufferView=len(j['bufferViews'])-1,byteOffset=0,count=len(x) if x.ndim>1 else x.size)
    for k_,i in a.items(): poe(i,N[k_])
    ac=j['accessors'][pr['indices']]; ac['componentType']=5123 if len(N['POSITION'])<65536 else 5125; poe(pr['indices'],T.astype('<u2' if ac['componentType']==5123 else '<u4').ravel())
    if 'POSITION' in a: q=j['accessors'][a['POSITION']]; q['min']=[float(x) for x in N['POSITION'].min(0)]; q['max']=[float(x) for x in N['POSITION'].max(0)]
    gravar(g,j,B)
if __name__=='__main__': tampa(sys.argv[1])
