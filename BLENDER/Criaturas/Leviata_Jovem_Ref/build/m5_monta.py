"""monta o leviata de jogo (2 malhas com pele + esqueleto) numa idade. Modulo, ou: bash b.sh Leviata_baixa.blend -P build/m5_monta.py -- Adulto saida.blend"""
import bpy, sys, os, math, numpy as np; sys.path.insert(0,os.path.abspath('build')); from mathutils import Vector as V; from mathutils.bvhtree import BVHTree
su=lambda t:np.clip(t,0,1)**2*(3-2*np.clip(t,0,1)); FECHA=17.5; DOB=np.array([0.,-20.5,5.6])
IDADES={'Adulto':dict(f=1.0),'PreAdulto':dict(f=.78,cab=1.06,tro=1.0,rab=.97,gord=.95,nad=1.05,nadz=.915,placa=.80,olho=1.05),'Jovem':dict(f=.52,cab=1.16,tro=.96,rab=.92,gord=.95,nad=1.13,nadz=.90,placa=.55,olho=1.15),'Filhote':dict(f=.30,cab=1.34,tro=.90,rab=.84,gord=1.02,nad=1.24,nadz=1.0,placa=.26,olho=1.32)}
OC=np.array([2.47,-22.99,8.24]); _d=np.array([.90,-.42,.03]); _d/=np.linalg.norm(_d); _r=np.cross([0,0,1],_d); _r/=np.linalg.norm(_r); _u=np.cross(_d,_r)
PAIS={'Raiz':None,'Corpo':'Raiz','Pescoco1':'Corpo','Pescoco2':'Pescoco1','Cabeca':'Pescoco2','Mandibula':'Cabeca','Lingua1':'Mandibula','Lingua2':'Lingua1','PalpebraE':'Cabeca','PalpebraD':'Cabeca','Dorso1':'Corpo','Dorso2':'Dorso1','Quadril':'Dorso2','Cauda1':'Quadril','Cauda2':'Cauda1','Cauda3':'Cauda2','Cauda4':'Cauda3','Cauda5':'Cauda4','LequeE':'Cauda5','LequeD':'Cauda5'}
for l in 'ED':
    for k,p in(('F','Corpo'),('T','Quadril')):
        for j in(1,2,3): PAIS['Nad%s%d%s'%(k,j,l)]=p if j==1 else 'Nad%s%d%s'%(k,j-1,l)
JY=[-30.,-19.5,-16.2,-13.,-4.5,.5,5.,9.8,13.8,17.8,21.5,25.2,30.]; JZ=[5.6,5.9,5.5,5.1,4.8,4.8,4.8,4.7,4.2,3.7,3.1,2.5,1.4]; ESP=['Cabeca','Pescoco2','Pescoco1','Corpo','Dorso1','Dorso2','Quadril','Cauda1','Cauda2','Cauda3','Cauda4','Cauda5']
def gira(p,c,a):
    """gira em volta do eixo X (graus, + = nariz desce) por vertice"""
    a=np.radians(a); q=p-c; r=q.copy(); r[:,1]=np.cos(a)*q[:,1]-np.sin(a)*q[:,2]; r[:,2]=np.sin(a)*q[:,1]+np.cos(a)*q[:,2]; return r+c
def normais(co,t):
    n=np.zeros_like(co); a,b,c=co[t[:,0]],co[t[:,1]],co[t[:,2]]; f=np.cross(b-a,c-a); f/=np.linalg.norm(f,axis=1,keepdims=True)+1e-12
    for i in range(3):
        u=co[t[:,(i+1)%3]]-co[t[:,i]]; v=co[t[:,(i+2)%3]]-co[t[:,i]]; an=np.arccos(np.clip((u*v).sum(1)/(np.linalg.norm(u,axis=1)*np.linalg.norm(v,axis=1)+1e-12),-1,1)); np.add.at(n,t[:,i],f*an[:,None])
    return n/(np.linalg.norm(n,axis=1,keepdims=True)+1e-12)
_B=None
def meia():
    """metade E na pose de descanso (boca fechada, area do arreio baixa): pecas, pesos"""
    global _B
    if _B: return _B
    P=[]
    for nm in('L_frente','L_corpo'):
        me=bpy.data.objects[nm].data; nv=len(me.vertices); co=np.empty(nv*3); me.vertices.foreach_get('co',co); no=np.empty(nv*3); me.vertices.foreach_get('normal',no); t=np.empty(len(me.polygons)*3,int); me.polygons.foreach_get('vertices',t); uv=np.empty(len(me.loops)*2); me.uv_layers.active.data.foreach_get('uv',uv); rg=np.empty(len(me.polygons),int); me.attributes['reg'].data.foreach_get('value',rg); t=t.reshape(-1,3); rv=np.zeros(nv,int); rv[t.ravel()]=np.repeat(rg,3); P.append(dict(nm=nm,co=co.reshape(-1,3),no=no.reshape(-1,3),t=t,uv=uv.reshape(-1,3,2),rg=rg,rv=rv))
    # ---- peso da mandibula: solucao suave na malha (soldada)
    co=np.vstack([p['co'] for p in P]); t=np.vstack([P[0]['t'],P[1]['t']+len(P[0]['co'])]); rv=np.concatenate([p['rv'] for p in P]); _,iv=np.unique(np.round(co,3),axis=0,return_inverse=True); iv=iv.ravel(); n=iv.max()+1; c=np.zeros((n,3)); c[iv]=co; R=np.zeros(n,int); R[iv]=rv; T=iv[t]; E=np.unique(np.sort(np.vstack([T[:,[0,1]],T[:,[1,2]],T[:,[2,0]]]),1),axis=0); E=E[E[:,0]!=E[:,1]]
    pai=np.arange(n)
    def ac(i):
        while pai[i]!=i: pai[i]=pai[pai[i]]; i=pai[i]
        return i
    fr=c[:,1]<-23.42
    for a,b in E[fr[E[:,0]]&fr[E[:,1]]]: pai[ac(a)]=ac(b)
    rt=np.array([ac(i) for i in range(n)]); q=np.where(fr&(R<6))[0]; baixo=np.zeros(n,bool); cima=np.zeros(n,bool)
    for r in np.unique(rt[q]):
        m=q[rt[q]==r]
        if c[m,2].mean()<5.55: baixo[m]=True
        else: cima[m]=True
    print('mandibula',baixo.sum(),'cranio',cima.sum()); x,y,z=c.T; W=np.where(baixo,1.,0.); fixo=baixo|cima|(z>7.4)|(y>-15.6)|(R>=6); ini=su((-17.-y)/6)*su((6.6-z)/2.); W=np.where(fixo,W,np.maximum(ini,W*.9)); W[(~baixo)&fixo]=0
    A_=np.concatenate([E[:,0],E[:,1]]); B_=np.concatenate([E[:,1],E[:,0]]); w=1/np.maximum(np.linalg.norm(c[A_]-c[B_],axis=1),.05); g=np.bincount(A_,w,n); g[g==0]=1; lv=~fixo
    for _ in range(2500): N_=np.bincount(A_,w*W[B_],n)/g; W[lv]=N_[lv]
    W=su(W*.55+.0)*0+W; wj=W[iv]
    # ---- pose de descanso
    def descanso(p):
        p=gira(p,DOB,-FECHA*wj); m=(np.abs(p[:,0])<2.0)&(p[:,1]>-14.9)&(p[:,1]<-4.3); k=su((p[:,1]+14.9)/.25)*su((-4.3-p[:,1])/.35)*m; top=9.0+.25*(np.abs(p[:,0])<.5); p[:,2]-=np.maximum(p[:,2]-top,0)*.80*k; w=su((-18.3-p[:,1])/3.6)*su((p[:,1]+29.6)/6.4)*su((np.abs(p[:,0])-.7)/2.0)*np.exp(-((p[:,2]-6.1)/1.55)**2); p[:,2]-=1.05*w; return p
    n0=len(P[0]['co']); D=descanso(co.copy()); ns=0
    for p,a,b in((P[0],0,n0),(P[1],n0,len(co))): p['rep']=D[a:b]; g0=normais(p['co'],p['t']); g1=normais(p['rep'],p['t']); v=p['no']+g1-g0; p['nr']=v/(np.linalg.norm(v,axis=1,keepdims=True)+1e-12); p['wj']=wj[a:b]
    # ---- eixo das nadadeiras (repouso)
    F={}
    for k,rg_,xs in(('F',1,(5.4,11.2,17.2,22.9)),('T',4,(4.5,7.4,10.4,13.1))):
        q=D[rv==rg_]; L=[]
        for x_ in xs: m=np.abs(q[:,0]-np.clip(x_,xs[0]+1.4,xs[3]-.6))<.8; L.append((x_,(q[m,1].min()+q[m,1].max())/2,(q[m,2].min()+q[m,2].max())/2))
        F[k]=np.array(L)
    ar=t; bv=BVHTree.FromPolygons(D.tolist(),t.tolist()); ys=np.arange(-30,31,1.); env=[]
    for y_ in ys:
        m=(np.abs(D[:,1]-y_)<1.)&(rv!=1)&(rv!=4)&(rv!=5); hw=D[m,0].max(); h=bv.ray_cast(V((hw*.42,y_,30)),V((0,0,-1)))[0]; env.append((h.z if h else D[m,2].max())+.10*hw)
    env=np.array(env); 
    for _ in range(3): env=np.convolve(np.pad(env,1,'edge'),[.25,.5,.25],'valid')
    _B=dict(P=P,F=F,ys=ys,env=env); print('nadadeiras',{k:v.round(2).tolist() for k,v in F.items()}); return _B
def lingua_peso(p):
    x,y,z=p.T; return su((-23.2-y)/1.6)*su((1.55-x)/.5),su((-25.6-y)/1.6)
def pesos(p):
    """matriz de pesos da metade E: dict osso->vetor"""
    x,y,z=p['rep'].T; n=len(x); rv=p['rv']; W={}; res=np.ones(n)
    for i in range(1,len(ESP)):
        J=JY[i]; h=.46*min(JY[i]-JY[i-1],JY[i+1]-JY[i],7.); a=su((y-(J-h))/(2*h)); W[ESP[i-1]]=res*(1-a); res=res*a
    W[ESP[-1]]=res
    F=_B['F']
    for k,rg_,w0,x0,yl in(('F',1,2.6,5.0,(-14.6,-4.6)),('T',4,2.0,3.7,(3.2,11.6))):
        e=F[k]; ym=su((y-yl[0])/2.2)*su((yl[1]-y)/2.2); s=su((x-x0)/w0)*np.maximum(ym,su((x-(6.5 if k=='F' else 5.7))/1.6)*(y>(-20 if k=='F' else 0))*(y<(-1 if k=='F' else 16)))
        for b in W: W[b]=W[b]*(1-s)
        a2=su((x-(e[1][0]-1.7))/3.4); a3=su((x-(e[2][0]-1.7))/3.4); W['Nad%s1E'%k]=s*(1-a2); W['Nad%s2E'%k]=s*a2*(1-a3); W['Nad%s3E'%k]=s*a2*a3
    s=su((x-1.1)/5.)*su((y-20.5)/3.); 
    for b in W: W[b]=W[b]*(1-s)
    W['LequeE']=s; j=p['wj']
    for b in W: W[b]=W[b]*(1-j)
    W['Mandibula']=j.copy(); dentro=(rv==2)&(j>.6)&(p['co'][:,2]>3.7)&(p['co'][:,0]<1.6); l1,l2=lingua_peso(p['co']); l1=l1*dentro*su((p['co'][:,2]-3.75)/.35); W['Lingua1']=j*l1*(1-l2); W['Lingua2']=j*l1*l2; W['Mandibula']=j*(1-l1)
    m=rv==8
    for b in W: W[b]=np.where(m,0,W[b])
    m2=(rv==6)|(rv==7)
    for b in W: W[b]=np.where(m2,1. if b=='Cabeca' else 0,W[b])
    W['PalpebraE']=m.astype(float); return W
def dobra(a):
    """funcao de espaco da idade: (pontos, zona) -> pontos"""
    if a['f']==1.0 and 'cab' not in a: return lambda p,z=None:p.copy()
    ys,env=_B['ys'],_B['env']; e=lambda k,d:a.get(k,d); Fe=_B['F']
    # comprimento por trecho (cabeca, tronco, cauda), depois volta a 60
    g=np.linspace(-31,31,621); s=e('cab',1)*(1-su((g+20.5)/5))+su((g+20.5)/5)*(e('tro',1)*(1-su((g-7)/6))+e('rab',1)*su((g-7)/6)); Y=np.cumsum(s)*.1; Y=Y-np.interp(-9.,g,Y)-9.; k=60./(np.interp(30.,g,Y)-np.interp(-30.,g,Y)); zc=lambda y:np.interp(y,JY,JZ)
    def f(p,z=None):
        x,y,h=p.T.copy(); hh=h.copy(); en=np.interp(y,ys,env); hh=np.where((np.abs(x)<2.6)&(h>en),en+(h-en)*e('placa',1),h); c=zc(y)-1.75*(1-su((y+20.0)/6)); fc=e('cab',1)*.97*(1-su((y+20.0)/6))+su((y+20.0)/6)*e('gord',1); q=np.stack([x*fc,np.interp(y,g,Y),c+(hh-c)*fc],1)
        for kk,rg_,yl,x0 in(('F',1,(-15,-4),5.0),('T',4,(3,12),3.7)):                                 # nadadeiras maiores em volta da raiz
            o=Fe[kk][0]; o2=np.array([o[0]*np.interp(o[1],[-26,-14],[e('cab',1),e('gord',1)]),np.interp(o[1],g,Y),o[2]]); d=p-o; xa=np.abs(x); m=su((xa-x0)/2.4)*np.maximum(su((y-yl[0])/2)*su((yl[1]-y)/2),su((xa-(6.5 if kk=='F' else 5.7))/1.6)*(y>(-20 if kk=='F' else 0))*(y<(-1 if kk=='F' else 16))); sg=np.sign(x)+(x==0); d=p-np.stack([o[0]*sg,np.full(len(x),o[1]),np.full(len(x),o[2])],1); r=np.stack([o2[0]*sg,np.full(len(x),o2[1]),np.full(len(x),o2[2])],1)+d*np.array([e('nad',1),e('nad',1),e('nadz',1)]); q=q*(1-m[:,None])+r*m[:,None]
        return q*k
    return f
def ossos(f,chao):
    F=_B['F']; B={}; P=lambda *v:(f(np.array([v],float))[0]+[0,0,chao])
    B['Raiz']=((0,0,0),(0,0,1.5),(0,-1,0)); jo=[P(0,y,z) for y,z in zip(JY,JZ)]
    for i,b in enumerate(ESP):
        B[b]=(jo[i+1],jo[i],(0,0,1)) if i<=3 else (jo[i],jo[i+1],(0,0,1))
    B['Mandibula']=(P(*DOB),P(0,-29.0,4.6),(0,0,1)); B['Lingua1']=(P(0,-23.0,4.9),P(0,-25.6,4.9),(0,0,1)); B['Lingua2']=(P(0,-25.6,4.9),P(0,-28.0,4.7),(0,0,1))
    B['PalpebraE']=(P(*OC),P(*(OC+_d*.9)),(0,0,1)); B['LequeE']=(P(1.0,24.4,2.3),P(11.2,28.0,1.6),(0,0,1))
    for k in 'FT':
        z={'F':1,'T':4}[k]; e=[f(np.array([v]),np.array([z]))[0]+[0,0,chao] for v in F[k]]
        for j in(1,2,3): B['Nad%s%dE'%(k,j)]=(e[j-1],e[j],(0,0,1))
    m=np.array([-1.,1,1])
    for k in list(B):
        if k[-1]=='E' and k!='Raiz': B[k[:-1]+'D']=tuple(np.array(v)*m for v in B[k])
    return {k:tuple(np.array(x,float) for x in B[k]) for k in PAIS}
def material(nome,cor,nor,rug,bri=None):
    m=bpy.data.materials.new(nome); m.use_nodes=True; nt=m.node_tree; b=nt.nodes['Principled BSDF']; b.inputs['Metallic'].default_value=0; m.use_backface_culling=False
    def im(c,nc): t=nt.nodes.new('ShaderNodeTexImage'); t.image=bpy.data.images.load(os.path.abspath(c),check_existing=True); t.image.colorspace_settings.name='Non-Color' if nc else 'sRGB'; return t
    c=im(cor,False); nt.links.new(c.outputs[0],b.inputs['Base Color']); nt.links.new(im(rug,True).outputs[0],b.inputs['Roughness']); n=nt.nodes.new('ShaderNodeNormalMap'); nt.links.new(im(nor,True).outputs[0],n.inputs['Color']); nt.links.new(n.outputs[0],b.inputs['Normal'])
    if bri: e=im(bri,True); mx=nt.nodes.new('ShaderNodeMix'); mx.data_type='RGBA'; mx.blend_type='MULTIPLY'; mx.inputs[0].default_value=1; nt.links.new(e.outputs[0],mx.inputs[6]); nt.links.new(c.outputs[0],mx.inputs[7]); nt.links.new(mx.outputs[2],b.inputs['Emission Color']); b.inputs['Emission Strength'].default_value=1.0
    return m
def materiais(idade,pad=None):
    pad=pad or('filhote' if idade=='Filhote' else 'azul'); br='tex/T_%s_brilho_%d.png'; return [material('M_Leviata_%s_%d'%(idade,i),'tex/T_%s_cor_%d.png'%(pad,i),'tex/T_%s_normal_%d.png'%('filhote' if idade=='Filhote' else 'adulto',i),'tex/T_rug_%d.png'%i,br%(pad,i) if os.path.exists(br%(pad,i)) else None) for i in(1,2)]
def monta(idade='Adulto',mats=None,arq='Leviata_baixa.blend'):
    if 'L_frente' not in bpy.data.objects:
        with bpy.data.libraries.load(os.path.abspath(arq)) as (a,b): b.objects=['L_frente','L_corpo']
    B=meia(); a=IDADES[idade]; f=dobra(a); sc=bpy.context.scene; obs=[]; PE=[pesos(p) for p in B['P']]; CO=[f(p['rep'],p['rv']) for p in B['P']]
    if a.get('olho'):                                                       # olho maior em volta do proprio centro
        o=f(OC[None])[0]; q=CO[0]; m=B['P'][0]['rv']>=6; k0=(np.linalg.norm(B['P'][0]['rep']-OC,axis=1)<.75)&(B['P'][0]['rv']<6); q[m]=o+(q[m]-o)*a['olho']/a.get('cab',1)*1.0; q[k0]+=(q[k0]-o)*.10
    ch=-min(c[:,2].min() for c in CO if len(c)); tr=np.concatenate([c[(p['rv']==0)|(p['rv']==3)][:,2] for c,p in zip(CO,B['P'])]); ch=-float(tr.min()); OS=ossos(f,ch)
    ar=bpy.data.armatures.new('Leviata_Rig'); rg=bpy.data.objects.new('Leviata_Rig',ar); sc.collection.objects.link(rg); bpy.context.view_layer.objects.active=rg; bpy.ops.object.mode_set(mode='EDIT')
    for k,p in PAIS.items():
        e=ar.edit_bones.new(k); h,t,n=OS[k]; e.head=V(h); e.tail=V(t); e.align_roll(V(n)); e.use_deform=True
        if p: e.parent=ar.edit_bones[p]
    bpy.ops.object.mode_set(mode='OBJECT')
    for i,(p,c,W) in enumerate(zip(B['P'],CO,PE)):
        nm='Leviata_Jovem' if i==0 else 'Leviata_Jovem_Corpo'; c=c+[0,0,ch]; n=len(c); v=p['nr']+normais(c,p['t'])-normais(p['rep'],p['t']); v/=np.linalg.norm(v,axis=1,keepdims=True)+1e-12; mi=np.array([-1.,1,1]); C2=np.vstack([c,c*mi]); N2=np.vstack([v,v*mi]); T2=np.vstack([p['t'],p['t'][:,::-1]+n]); U2=np.vstack([p['uv'],p['uv'][:,::-1]])
        me=bpy.data.meshes.new(nm); me.from_pydata(C2.tolist(),[],T2.tolist()); u=me.uv_layers.new(name='UVMap'); u.data.foreach_set('uv',U2.reshape(-1)); me.polygons.foreach_set('use_smooth',np.ones(len(T2),bool)); me.update(); me.normals_split_custom_set_from_vertices(N2.tolist()); x=bpy.data.objects.new(nm,me); sc.collection.objects.link(x)
        nb=[b for b in PAIS]; M=np.zeros((2*n,len(nb)))
        for b,w in W.items():
            M[:n,nb.index(b)]=w; M[n:,nb.index(b[:-1]+'D' if b[-1]=='E' and b!='Raiz' else b)]=w
        if i==1: k=int(np.argmin(c[:,2]+np.abs(c[:,1]+2))); M[k]*=.98; M[k,0]=.02
        o4=np.sort(M,1)[:,-4][:,None]; M=np.where(M>=np.maximum(o4,.004),M,0); M/=M.sum(1,keepdims=True)
        for j,b in enumerate(nb):
            q=np.where(M[:,j]>0)[0]
            if len(q):
                g=x.vertex_groups.new(name=b); r=np.round(M[q,j],4)
                for val in np.unique(r): g.add(q[r==val].tolist(),float(val),'REPLACE')
        m=x.modifiers.new('Rig','ARMATURE'); m.object=rg; x.parent=rg
        if mats: me.materials.append(mats[i])
        obs.append(x); print(nm,idade,'tris',len(T2),'verts',len(C2),C2.min(0).round(2),C2.max(0).round(2),flush=True)
    for o in list(bpy.data.objects):
        if o.name[:2]=='L_': bpy.data.objects.remove(o)
    return rg,obs
if __name__=='__main__':
    a=sys.argv[sys.argv.index('--')+1:]; monta(a[0],materiais(a[0],a[2] if len(a)>2 else None)); bpy.ops.outliner.orphans_purge(do_recursive=True); bpy.ops.wm.save_as_mainfile(filepath=os.path.abspath(a[1]),compress=True); print('PRONTO')
