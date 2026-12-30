"""cara_bebe (28/12): rosto de filhote de verdade para Cerbero e Bufalo, antes das proporcoes do corpo (bebe.py).
 tira a sobrancelha brava, encurta e estreita o focinho, arredonda a testa, aumenta e pinta o olho redondo. Mesmos ossos, UV e pesos.
 python cara_bebe.py Cerbero|Bufalo   -> Envio_2712/Bebes/<Nome>_Bebe.glb e tex/T_*_bebe_cor*.png"""
import sys,io,json,os,numpy as np; from PIL import Image,ImageFilter
from bebe import ler,gravar,vista,bebe,su; from bebes_receitas import R,E,C; from texpos import texpos
un=lambda v:v/np.linalg.norm(v)
def base(e):                                                                                     # olhos -> direita, cima, frente
    a,b=map(np.array,e); r=un(b-a) if b[0]>a[0] or abs(b[0]-a[0])<1e-6 else un(a-b); return (a+b)/2,r
def alisa(P,T,peso,n,vol=.5):
    k=np.round(P,3); _,ix,inv=np.unique(k,axis=0,return_index=True,return_inverse=True); inv=inv.ravel(); Q=P[ix].copy(); w=np.zeros(len(ix)); np.maximum.at(w,inv,peso); t=inv[T]; e=np.concatenate([t[:,[0,1]],t[:,[1,2]],t[:,[2,0]]]); e=np.concatenate([e,e[:,::-1]]); d=np.bincount(e[:,0],minlength=len(Q)); d=np.maximum(d,1)[:,None]
    def L(Q): s=np.zeros_like(Q); np.add.at(s,e[:,0],Q[e[:,1]]); return s/d-Q
    for _ in range(n): Q+=.6*w[:,None]*L(Q); Q-=.6*vol*w[:,None]*L(Q)
    return Q[inv]
def normais(P,T):
    k=np.round(P,3); _,inv=np.unique(k,axis=0,return_inverse=True); inv=inv.ravel(); f=np.cross(P[T[:,1]]-P[T[:,0]],P[T[:,2]]-P[T[:,0]]); N=np.zeros((inv.max()+1,3))
    for c in range(3): np.add.at(N,inv[T[:,c]],f)
    N/=np.maximum(np.linalg.norm(N,axis=1,keepdims=True),1e-9); return N[inv]
PALP=False
def pinta(im,X,olhos,cor,brilho=None):
    """olho redondo de filhote: borda escura, iris grande, pupila grande, dois brilhos. im float HxWx3"""
    out=im.copy(); br=None if brilho is None else brilho.copy()
    for c,r,u,n,raio in olhos:
        d=X-c; x=d@r/raio; y=d@u/raio; f=d@n/raio; q=np.sqrt(x*x+y*y); ok=~np.isnan(q)&(np.abs(f)<1.1)&(q<1.35); q=np.where(ok,q,9); x=np.nan_to_num(x); y=np.nan_to_num(y)
        def por(m,cc):
            m=m[...,None]; out[:]=out*(1-m)+np.array(cc,float)*m
        lim=lambda a,b:1-su(q,a,b)
        por(lim(1.0,1.3),(14,11,11)); por(lim(.80,.88),np.array(cor)*.45); t=np.clip((.55-y)/1.3,0,1); m=(lim(.72,.80))[...,None]; out[:]=out*(1-m)+(np.array(cor,float)*(.62+.75*t[...,None])).clip(0,255)*m; por(lim(*((.58,.68) if PALP else (.50,.60))),(6,5,6))
        q2=np.where(ok,np.hypot(x+.26,y-(.14 if PALP else .32)),9); por(1-su(q2,.13,.19),(245,242,236)); q3=np.where(ok,np.hypot(x-.25,y+.33),9); por(.45*(1-su(q3,.07,.12)),(230,225,220))
        if PALP:                                                                                 # palpebra: cobre o alto do olho e tira o ar assustado
            pp=su(y+.10*x*x,.34,.46)*lim(1.0,1.3); por(pp,(24,20,20))
        if br is not None:
            m=(lim(1.0,1.3))[...,None]; br[:]=br*(1-m); m=((lim(.72,.80))*(1-lim(.50,.60)))[...,None]; br[:]=br*(1-m)+np.array(cor,float)*.8*m
            if PALP: br[:]=br*(1-pp[...,None])
    return out,br
def img(j,B,i): v=j['bufferViews'][j['images'][i]['bufferView']]; o=v.get('byteOffset',0); return Image.open(io.BytesIO(bytes(B[o:o+v['byteLength']]))).convert('RGB')
def trocar(j,B,i,im):
    b=io.BytesIO(); im.save(b,'PNG',optimize=True); b=b.getvalue()
    while len(B)%4: B.append(0)
    j['bufferViews'].append({'buffer':0,'byteOffset':len(B),'byteLength':len(b)}); B.extend(b); j['images'][i].update(bufferView=len(j['bufferViews'])-1,mimeType='image/png')
def compacta(j,B):
    usa=sorted({a['bufferView'] for a in j['accessors']}|{i['bufferView'] for i in j['images']}); N=bytearray(); mp={}; V=[]
    for u in usa:
        v=dict(j['bufferViews'][u]); o=v.get('byteOffset',0)
        while len(N)%4: N.append(0)
        v['byteOffset']=len(N); N+=B[o:o+v['byteLength']]; mp[u]=len(V); V.append(v)
    for a in j['accessors']: a['bufferView']=mp[a['bufferView']]
    for i in j['images']: i['bufferView']=mp[i['bufferView']]
    j['bufferViews']=V; return N
def feito(nome,K):
    global PALP; PALP=K.get('palp',False)
    ent,rec=R[nome]; j,B=ler(ent); nd=j['nodes']; js=j['skins'][0]['joints']; nm=[nd[i]['name'] for i in js]; par={c:i for i,x in enumerate(nd) for c in x.get('children',[])}; ix={i:k for k,i in enumerate(js)}
    ib=vista(j,B,j['skins'][0]['inverseBindMatrices']); BW=[np.linalg.inv(ib[k].reshape(4,4).T.astype(float)) for k in range(len(js))]
    def sob(k,raiz):
        while k is not None:
            if nm[k]==raiz: return True
            k=ix.get(par.get(js[k]))
        return False
    H=np.array([b[:3,3] for b in BW]); N=H.copy(); mal=[]
    for m in j['meshes']:
        for p in m['primitives']:
            a=p['attributes']; P=vista(j,B,a['POSITION']); J=vista(j,B,a['JOINTS_0']).astype(int); w=vista(j,B,a['WEIGHTS_0']).astype(float); w/=np.maximum(w.sum(1,keepdims=True),1e-9); mal.append(dict(n=m['name'],p=p,P=P,q=P.astype(float).copy(),J=J,w=w,T=vista(j,B,p['indices']).reshape(-1,3).astype(int),uv=vista(j,B,a['TEXCOORD_0'])))
    pint=[]
    for cab,q in K['cabecas'].items():
        o,r=base(q['olhos']); eh=np.array([float(sob(k,cab)) for k in range(len(js))]); lados=[-1,1]; f=un(np.cross(r,[0,1,0])); f=f if f@(q['frente'])>0 else -f; u=np.cross(f,r); u=u if u[1]>0 else -u; M=np.stack([r,u,f]); hb=H[nm.index(cab)]
        E2=[((np.array(e)-o)@M.T) for e in q['olhos']]; E2.sort(key=lambda e:e[0]); s=q['s']; el=[]
        def forma(l):                                                                            # l = pontos no referencial do rosto
            l=l.copy(); a=q
            y=l[:,1]; k=su(-y,a['ini']*s,(a['ini']+1.2)*s); b=np.maximum(-y-a['ini']*s,0); l[:,1]+=b*(1-a['curto'])                                # focinho sobe para perto dos olhos
            l[:,0]*=1-(1-a['estreito'])*k; fr=np.maximum(l[:,2]-a['z']*s,0); l[:,2]-=fr*(1-a['raso'])*k; l[:,2]+=a.get('avanca',0)*s*k*su(l[:,2],-1.5*s,.6*s)
            t=np.linalg.norm((l-np.array([0,1.6*s,-.6*s]))/np.array([2.0*s,1.9*s,2.0*s]),axis=1); l[:,1]+=a['testa']*s*(1-su(t,.2,1.1)); l[:,2]+=a['testa']*.7*s*(1-su(t,.2,1.1))
            return l
        for m in mal:
            wc=(m['w']*eh[m['J']]).sum(1); 
            if wc.max()<.5: continue
            l=(m['q']-o)@M.T
            if m['n'].startswith(K['liso']):                                                     # alisa so em volta dos olhos e na testa
                pw=np.zeros(len(l))
                for e in E2: pw=np.maximum(pw,1-su(np.linalg.norm((l-e)/np.array([1.5,1.25,1.4])/s,axis=1),.65,1.15))
                lt=q.get('lisotudo',0)*(1-.8*su(-l[:,1],1.0*s,2.2*s))*(1-su(np.abs(l[:,0]),1.7*s,2.3*s)*su(l[:,1],.3*s,1.2*s)); pw=np.maximum(pw,lt); pw*=wc>.5; m['q']=alisa(m['q'],m['T'],pw,q['n'],q.get('vol',.35)); l=(m['q']-o)@M.T
            g=forma(l)
            if m['n'].startswith(K['liso']) and q.get('nariz'):                                  # tira a quina da ponte do nariz
                cn=np.array([0,-(q['ini']+q['nariz'])*s,np.percentile(g[(np.abs(g[:,0])<.5*s)&(np.abs(g[:,1]+q['ini']*s)<.7*s)&(wc>.5),2],90)]); pw=(1-su(np.linalg.norm((g-cn)/np.array([1.3,.95,1.6])/s,axis=1),.55,1.1))*(wc>.5); g=alisa(g,m['T'],pw,q.get('nn',30),.45)
            m['wc']=wc; m['l']=g
        E3=[]
        prin=[m for m in mal if m['n'].startswith(K['liso'])][0]
        for e in E2:                                                                             # centro do olho = superficie mais perto depois de tudo
            e=forma(e[None])[0]+np.array([0,q.get('desce',0)*s,0]); d=np.linalg.norm((prin['l']-e)*[1,1,.35],axis=1); pt=prin['l'][np.argsort(d)[:14]]; e=np.array([e[0],e[1],np.median(pt[:,2])]); E3.append(e)
        no=normais(prin['l'],prin['T'])
        for e in E3:
            d=np.linalg.norm(prin['l']-e,axis=1); n=un((no*np.exp(-(d/(.7*s))**2)[:,None]*(prin['wc']>.5)[:,None]).sum(0)); 
            n=un(n*np.array([1,.45,1])+np.array([0,0,q.get('olhafrente',.25)])); rr=un(np.cross([0,1,0],n)); uu=np.cross(n,rr); el.append((e,rr,uu,n))
        def bola(l):
            for e,rr,uu,n in el:
                R0=q['olho']*s; d=l-e; x=d@rr; y=d@uu; z=d@n; t=np.sqrt(x*x+y*y)/R0; m=(np.abs(z)<1.6*R0); alvo=.42*R0*np.sqrt(np.clip(1-(t/1.12)**2,0,1))+q.get('fora',0)*R0; k=(1-su(t,.95,1.3))*m; l=l+((alvo-z)*k)[:,None]*n
            return l
        for m in mal:
            if 'l' not in m: continue
            g=bola(m['l']) if m is prin else m['l']; w=np.clip(m['wc'],0,1)[:,None]
            ang=np.radians(q.get('ergue',0)); W=g@M+o; 
            if ang: d=W-hb; cy,sn=np.cos(ang),np.sin(ang); ff=d@f; yy=d[:,1]; W=W+np.outer(ff*cy+yy*-sn*-1*0-ff,f)*0; d2=d+np.outer(ff*(cy-1)-yy*sn,f)+np.outer(ff*sn+yy*(cy-1),[0,1,0]); W=hb+d2+np.array([0,q.get('sobe',0),0])+f*q.get('leva',0)
            m['q']=m['q']*(1-w)+W*w; del m['l']
        def osso(h):
            g=forma(((h-o)@M.T)[None])[0]@M+o
            if q.get('ergue'): ang=np.radians(q['ergue']); d=g-hb; ff=d@f; yy=d[1]; g=hb+d+f*(ff*(np.cos(ang)-1)-yy*np.sin(ang))+np.array([0,1,0])*(ff*np.sin(ang)+yy*(np.cos(ang)-1))+np.array([0,q.get('sobe',0),0])+f*q.get('leva',0)
            return g
        for k in range(len(js)):
            if eh[k] and nm[k]!=cab: N[k]=osso(H[k])
        ang=np.radians(q.get('ergue',0))
        def gv(v): return v+f*((v@f)*(np.cos(ang)-1)-v[1]*np.sin(ang))+np.array([0,1,0])*((v@f)*np.sin(ang)+v[1]*(np.cos(ang)-1))
        for e,rr,uu,n in el:
            W=e@M+o; vs=[gv(v@M) for v in (rr,uu,n)]
            if ang: d=W-hb; W=hb+gv(d)+np.array([0,q.get('sobe',0),0])+f*q.get('leva',0)
            pint.append((W,*vs,q['olho']*s))
    for m in mal:
        m['P'][:]=m['q']; a=m['p']['attributes']; G=vista(j,B,a['NORMAL']); mud=np.array([(m.get('wc',np.zeros(len(G)))>.05)]).ravel(); nn=normais(m['q'],m['T']); G[mud]=nn[mud]; ac=j['accessors'][a['POSITION']]; ac['min']=[float(x) for x in m['P'].min(0)]; ac['max']=[float(x) for x in m['P'].max(0)]
        if 'TANGENT' in a: del a['TANGENT']
    for k in range(len(js)):
        M=BW[k].copy(); M[:3,3]=N[k]; ib[k]=np.linalg.inv(M).T.ravel(); p=ix.get(par.get(js[k]))
        if p is not None: R0=BW[p].copy(); R0[:3,3]=N[p]; nd[js[k]]['translation']=[float(x) for x in (np.linalg.inv(R0)@np.append(N[k],1))[:3]]
    pr=[m for m in mal if m['n'].startswith(K['liso'])][0]; mt=j['materials'][pr['p']['material']]; pm=mt['pbrMetallicRoughness']; ti=lambda t:j['textures'][t['index']]['source']; X=texpos(pr['q'],pr['uv'],pr['T'],1024); an=lambda i:np.asarray(i.convert('RGB').resize((1024,1024)),float); sai=lambda a:Image.fromarray(a.clip(0,255).astype('u1'))
    testa=np.zeros((1024,1024))                                                                  # testa e sobrancelha: tira o franzido que vem da textura
    if K.get('amacia'):
        for a_,b_ in zip(pint[0::2],pint[1::2]):
            md=(a_[0]+b_[0])/2+np.array([0,.5,0]); la=np.linalg.norm(a_[0]-b_[0]); t=np.linalg.norm(X-md,axis=2)/la; t=np.where(np.isnan(t),9,t); testa=np.maximum(testa,1-su(t,.55,.95))
    testa=testa[...,None]; val=(~np.isnan(X[...,0])).astype(float)
    def amac(im):
        if not K.get('amacia'): return im
        from numpy.fft import rfft2,irfft2,fftfreq,rfftfreq; g=np.exp(-2*(np.pi*14)**2*(fftfreq(1024)[:,None]**2+rfftfreq(1024)[None]**2)); f=lambda x:irfft2(rfft2(x)*g,s=(1024,1024)); d=np.maximum(f(val),1e-3); bl=np.stack([f(im[...,c]*val)/d for c in range(3)],-1); gr=im-bl; return im*(1-testa)+(bl+gr*.35)*testa
    i=ti(pm['baseColorTexture']); c,_=pinta(amac(an(img(j,B,i))),X,pint,K['iris'][K['padrao']]); trocar(j,B,i,sai(c)); mask=pinta(np.zeros((1024,1024,3)),X,pint,(255,255,255))[0]; q=np.full((1024,1024),9.)
    for cc,r,u,n,ra in pint: d=X-cc; t=np.sqrt((d@r)**2+(d@u)**2)/ra; t=np.where(np.isnan(t)|(np.abs(d@n)>1.1*ra),9,t); q=np.minimum(q,t)
    k=(1-su(q,1.0,1.3))[...,None]; i=ti(mt['normalTexture']); T_n=an(img(j,B,i)); T_n=T_n*(1-k)+np.array([128,128,255.])*k; T_n=T_n*(1-.8*testa)+np.array([128,128,255.])*.8*testa; trocar(j,B,i,sai(T_n)); i=ti(pm['metallicRoughnessTexture']); g=an(img(j,B,i)); g=g*(1-k)+np.array([g[0,0,0],40,0])*k; trocar(j,B,i,sai(g))
    os.makedirs(K['tex'],exist_ok=True); sai(T_n).save(K['tex']+'T_bebe_normal.png'); sai(np.repeat(g[...,1:2],3,2)).save(K['tex']+'T_bebe_rug.png')
    for v,cor in K['iris'].items():
        if v=='-': continue
        p0=K['cores'](v); im=amac(an(Image.open(p0))); pb=K['brilho'](v); br=an(Image.open(pb)) if pb else None; c,b=pinta(im,X,pint,cor,br); sai(c).save(K['tex']+f'T_{v}_bebe_cor.png'); 
        if b is not None: sai(b).save(K['tex']+f'T_{v}_bebe_brilho.png')
    B=compacta(j,B); tmp=E+'Bebes/_t.glb'; gravar(tmp,j,B); r=bebe(tmp,E+'Bebes/%s_Bebe.glb'%nome,{**rec,**K.get('rec',{})}); os.remove(tmp); print(nome,'erro %.4f subiu %.2f'%r,'olhos',[np.round(p[0],1).tolist() for p in pint])
cz=dict(s=1,ini=.35,curto=.66,estreito=.84,z=.2,raso=.8,avanca=.55,testa=.45,n=60,vol=.2,nariz=.1,nn=14,olho=.64,desce=-.12,olhafrente=.45)
CT=E+'Cerbero/tex/'
KK={
 'Cerbero':dict(liso='Cerbero_Cabeca',padrao='carbonizado',amacia=True,palp=True,iris={'carbonizado':(78,22,14),'sepulcral':(78,22,14),'vermelho':(104,46,18),'lend':(255,120,30)},tex=CT+'bebe/',cores=lambda v:CT+f'T_{v}_filhote_cor_cabeca.png',brilho=lambda v:CT+'T_lend_filhote_brilho_cabeca.png' if v=='lend' else None,
  cabecas={'CabecaC':dict(cz,olhos=[(-1.57,17.43,9.76),(1.55,17.34,9.5)],frente=np.array([0,0,1.])),'CabecaD':dict(cz,s=.92,olhos=[(5.76,15.1,9.04),(7.38,15.59,6.37)],frente=np.array([1.,0,.6])),'CabecaE':dict(cz,s=.92,olhos=[(-7.3,15.77,7.81),(-4.49,15.61,9.75)],frente=np.array([-.6,0,1.]))},rec=json.loads('{}')),
 'Bufalo':dict(liso='Bufalo_Meshy',padrao='-',iris={'-':(74,40,18),'marrom':(74,40,18),'cinza':(70,52,36),'dourado':(92,52,20),'lend':(214,150,60)},tex=C+'Bufalo_Colossal_Ref/export/tex/'+'bebe/',cores=lambda v:C+'Bufalo_Colossal_Ref/export/tex/'+("corpo_Bufalo_Colossal_cor_1024.png" if v=="marrom" else f'T_{v}_cor.png'),brilho=lambda v:C+'Bufalo_Colossal_Ref/export/tex/'+'T_lend_brilho.png' if v=='lend' else None,
  cabecas={'Cabeca':dict(s=1,ini=.3,curto=.74,estreito=.96,z=-.9,raso=1,avanca=.8,testa=.35,n=14,vol=.3,lisotudo=.8,olho=.46,desce=.1,olhafrente=0,ergue=24,sobe=.5,leva=.2,olhos=[(-1.95,7.62,8.62),(1.27,7.79,8.94)],frente=np.array([0,0,1.]))}),
}
if __name__=='__main__':
    for n in sys.argv[1:]: feito(n,KK[n])
