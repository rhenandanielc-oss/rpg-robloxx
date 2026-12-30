"""monta o lagarto de jogo (corpo + cristais + esqueleto) numa idade. blender -b --factory-startup -P build/m6_monta.py -- Adulto saida.blend [cor]"""
import bpy, sys, os, json, math, numpy as np; sys.path.insert(0,os.path.abspath('build')); from mathutils import Vector as V; from mathutils.bvhtree import BVHTree; import cristais as CR
# cabeca/pata/cauda/perna = proporcoes; cr = tamanho dos cristais; crl = largura deles
IDADES={'Adulto':dict(f=1.0),'PreAdulto':dict(f=.78,cab=1.05,pata=1.05,cauda=.97,perna=.96,cr=.70,crl=.80,barr=.97),'Jovem':dict(f=.52,cab=1.13,pata=1.12,cauda=.92,perna=.93,cr=.44,crl=.60,barr=.92,olho=1.12,liso=.35,dente=.85),'Filhote':dict(f=.30,cab=1.36,pata=1.24,cauda=.82,perna=.93,cr=.22,crl=.42,barr=.84,olho=1.32,liso=.85,dente=.55)}
def dados(): d=np.load('assado/corpo.npz'); return {k:d[k] for k in d.files}
def forma(idade,D=None):
    """aplica as proporcoes da idade em copias dos dados; ossos das pernas e do tronco nao mudam de lugar (os movimentos servem em todas)"""
    D=D or dados(); a=IDADES[idade]; O=[str(x) for x in D['ossos']]; ix={b:i for i,b in enumerate(O)}; cab,pon=D['cab'].copy(),D['pon'].copy(); esc=np.ones(len(O)); pai=[str(x) for x in D['pais']]
    for b in O:
        if b in('Cabeca','Mandibula') or b.startswith('Palp'): esc[ix[b]]=a.get('cab',1)
        if b.startswith('Cauda'): esc[ix[b]]=a.get('cauda',1)
    NH=cab.copy()
    for i,b in enumerate(O):
        if pai[i] and pai[i]!='Raiz': p=ix[pai[i]]; NH[i]=NH[p]+esc[p]*(cab[i]-cab[p])
    NP=NH+esc[:,None]*(pon-cab)
    # ponta da cauda: com a cauda menor a altura muda pouco; fica como esta
    def move(P,W,corpo):
        Q=np.zeros_like(P); X=P.copy()
        if corpo:                                                                    # grossura das pernas, patas e barriga, sem mexer nas juntas
            for l,s in(('E',1),('D',-1)):
                wp=W[:,[ix[k+l] for k in('Braco','Antebraco','Coxa','Canela')]].sum(1); wm=W[:,[ix[k+l] for k in('Mao','Dedos')]].sum(1); wq=W[:,[ix[k+l] for k in('Pe','DedosPe')]].sum(1); pe,pa=a.get('perna',1),a.get('pata',1)
                for k in('Braco','Antebraco','Coxa','Canela'):
                    h,t=cab[ix[k+l]],pon[ix[k+l]]; d=(t-h)/np.linalg.norm(t-h); w=W[:,ix[k+l]]; r=(P-h)-((P-h)@d)[:,None]*d; X-=r*(1-pe)*w[:,None]*np.clip((P[:,2]-.2)/.6,0,1)[:,None]
                for w,h in((wm,cab[ix['Mao'+l]]),(wq,cab[ix['Pe'+l]])): X[:,:2]+=((P-h)[:,:2]*(pa-1))*w[:,None]
            wt=W[:,[ix[k] for k in('Pelve','Coluna1','Coluna2','Peito')]].sum(1); X[:,0]-=P[:,0]*(1-a.get('barr',1))*wt; X[:,2]+=np.clip(4.2-P[:,2],0,9)*(1-a.get('barr',1))*1.1*wt*(P[:,1]>-9)
        for i in range(len(O)):
            m=W[:,i]>0
            if m.any(): Q[m]+=W[m,i:i+1]*(NH[i]+esc[i]*(X[m]-cab[i]))
        return Q
    if a.get('liso'):                                                                # pele mais lisa: alisa as placas (sem mexer na borda da boca)
        P=D['CO'].copy(); T=D['T']; e=np.sort(np.vstack([T[:,[0,1]],T[:,[1,2]],T[:,[2,0]]]),1); e,ct=np.unique(e,axis=0,return_counts=True); fx=np.ones(len(P)); fx[np.unique(e[ct==1])]=0
        for _ in range(3): g_=fx.copy(); np.minimum.at(g_,e[:,0],fx[e[:,1]]+.33); np.minimum.at(g_,e[:,1],fx[e[:,0]]+.33); fx=np.minimum(fx,g_)
        fx*=np.clip((P[:,2]-.7)/.8,0,1); Q=P.copy(); q=np.bincount(e.ravel(),minlength=len(P)).astype(float)
        for _ in range(9): S=np.zeros_like(Q); np.add.at(S,e[:,0],Q[e[:,1]]); np.add.at(S,e[:,1],Q[e[:,0]]); Q=Q*.4+S/q[:,None]*.6; Q[abs(P[:,0])<1e-6,0]=0
        D=dict(D,CO=P+(Q-P)*(fx*a['liso'])[:,None])
    if a.get('dente'):                                                               # dentes menores (15 pontos por dente: os 5 primeiros sao a base)
        X1=np.load('assado/uv1.npz')['ex_dente']; u=D['PU']; de=((u[...,0]>X1[0])&(u[...,0]<X1[2])&(u[...,1]>X1[1])&(u[...,1]<X1[3])).all(1); vi=np.unique(D['PF'][de]); PV_=D['PV'].copy(); assert len(vi)%15==0
        for g in vi.reshape(-1,15): c0=PV_[g[:5]].mean(0); PV_[g]=c0+(PV_[g]-c0)*a['dente']
        D=dict(D,PV=PV_)
    CO=move(D['CO'],D['W'],True); PV=move(D['PV'],D['PW'],False); return dict(D,CO=CO,PV=PV,cab=NH,pon=NP,esc=esc),a
def material(nome,cor=None,nor=None,rug=None,base=(.35,.32,.28),bri=None,forca=1.6):
    m=bpy.data.materials.new(nome); m.use_nodes=True; nt=m.node_tree; b=nt.nodes['Principled BSDF']; b.inputs['Metallic'].default_value=0; b.inputs['Base Color'].default_value=(*base,1); b.inputs['Roughness'].default_value=.6
    def im(c,nc): t=nt.nodes.new('ShaderNodeTexImage'); t.image=bpy.data.images.load(os.path.abspath(c),check_existing=True); t.image.colorspace_settings.name='Non-Color' if nc else 'sRGB'; return t
    if cor: nt.links.new(im(cor,False).outputs[0],b.inputs['Base Color'])
    if rug: s=nt.nodes.new('ShaderNodeSeparateColor'); nt.links.new(im(rug,True).outputs[0],s.inputs[0]); nt.links.new(s.outputs[1],b.inputs['Roughness'])
    if bri: x=nt.nodes.new('ShaderNodeMixRGB'); x.blend_type='MULTIPLY'; x.inputs[0].default_value=1; nt.links.new(im(cor,False).outputs[0],x.inputs[1]); nt.links.new(im(bri,True).outputs[0],x.inputs[2]); nt.links.new(x.outputs[0],b.inputs['Emission Color']); b.inputs['Emission Strength'].default_value=forca
    if nor: n=nt.nodes.new('ShaderNodeNormalMap'); nt.links.new(im(nor,True).outputs[0],n.inputs['Color']); nt.links.new(n.outputs[0],b.inputs['Normal'])
    return m
def cria(nome,co,tri,uv,W,O,rg,mat,liso,nor=None):
    me=bpy.data.meshes.new(nome); me.from_pydata(co.tolist(),[],tri.tolist()); u=me.uv_layers.new(name='UVMap'); u.data.foreach_set('uv',uv.reshape(-1).astype('f')); me.polygons.foreach_set('use_smooth',np.full(len(tri),liso)); me.materials.append(mat); me.update(); o=bpy.data.objects.new(nome,me); bpy.context.scene.collection.objects.link(o)
    for i,b in enumerate(O):
        w=W[:,i]; j=np.where(w>0)[0]
        if not len(j): continue
        g=o.vertex_groups.new(name=b)
        for q in np.unique(w[j].round(3)): g.add(j[w[j].round(3)==q].tolist(),float(q),'REPLACE')
    m=o.modifiers.new('Rig','ARMATURE'); m.object=rg; o.parent=rg; return o
def lista_cristais():
    """cristais no corpo ADULTO, com osso; base enterrada ate ficar toda dentro da pele"""
    D=dados(); bv=BVHTree.FromPolygons(D['CO'].tolist(),D['T'].tolist()); ray=lambda o,d:(lambda h:None if h[0] is None else tuple(h[0]))(bv.ray_cast(V(o),V(d)))
    L=CR.lista(ray); cy=D['cab'][[list(D['ossos']).index('Cauda%d'%i) for i in range(1,9)],1]
    for c in L:
        l='E' if c['s']>=0 else 'D'; y=c['p'][1]; g=c['g']
        c['osso']={'bra':'Braco'+l,'cox':'Coxa'+l,'qua':'CristaQuadril','pei':'CristaPeito'}.get(g) or ('Cabeca' if y<-8.55 else 'Pescoco2' if y<-7.75 and g=='cab' else 'CristaPescoco' if g in('pes','cab') else 'Cauda%d'%max(1,int(np.searchsorted(cy,y))))
        ns=[bv.find_nearest(V(c['p'])+V(o_)*.12)[1] for o_ in((0,0,0),(1,0,0),(-1,0,0),(0,1,0),(0,-1,0),(0,0,1),(0,0,-1))]; nn=np.array(sum(ns,V((0,0,0))).normalized()); lad=np.sqrt(max(0,1-float(nn@c['ax'])**2)); c['la']*=1.10; p0=c['p'].copy()
        if nn@c['ax']<.30: c['ax']=CR.un(c['ax']+nn*(.38-nn@c['ax']))                    # nenhum cristal deitado na pele
        for q_ in np.arange(0,.95,.12):                                              # afunda ate a base inteira ficar dentro da pele, sem furar do outro lado
            c['p']=p0-nn*c['la']*(.10+.42*lad+q_)
            for f in np.arange(.15,.75,.05):
                v,_,_=CR.malha(c,1.0,fundo=f); d=[]
                for k_ in range(6): q=V(v[k_*7]); h=bv.find_nearest(q); d.append((q-h[0]).dot(h[1]))
                if max(d)<-.03: break
            if max(d)<-.03: break
        if max(d)>=-.03 and g=='cau':                                               # ponta fina da cauda: o cristal abraca a ponta, sem sair por baixo
            c['la']*=.80; c['p']=p0-nn*.12; f=.12; d=[-1]
        c['C']+=float(np.linalg.norm(p0-c['p']))*.9
        c['ok']=max(d)<0; c['fundo']=float(f)+(.20 if g in('pes','pei','qua') or (g=='cab' and c['p'][1]>-9.0) else 0)     # as da crista vao mais fundo: podem arrepiar sem mostrar a base
    print('fundo medio',np.mean([c['fundo'] for c in L]).round(2),'max',max(c['fundo'] for c in L),'com canto da base fora',[(c['n'],c['g'],c['s']) for c in L if not c['ok']]); return L
def monta(idade='Adulto',mat=None,matc=None):
    D,a=forma(idade); O=[str(x) for x in D['ossos']]; ix={b:i for i,b in enumerate(O)}; pai=[str(x) for x in D['pais']]; sc=bpy.context.scene
    ar=bpy.data.armatures.new('Lagarto_Rig'); rg=bpy.data.objects.new('Lagarto_Rig',ar); sc.collection.objects.link(rg); bpy.context.view_layer.objects.active=rg; bpy.ops.object.mode_set(mode='EDIT')
    for i,b in enumerate(O): e=ar.edit_bones.new(b); e.head=V(D['cab'][i]); e.tail=V(D['pon'][i]); e.roll=0; d=(e.tail-e.head).normalized(); e.align_roll(V((0,0,1)) if abs(d.z)<.9 else V((0,-1,0))); e.parent=ar.edit_bones[pai[i]] if pai[i] else None
    bpy.ops.object.mode_set(mode='OBJECT'); mat=mat or material('M_Lagarto'); matc=matc or material('M_Cristal',base=(.75,.72,.70))
    ab=a.get('olho',1); PV=D['PV'].copy()
    if ab!=1:                                                                        # olho maior no filhote: cresce em volta do centro
        A=dados(); kc=a.get('cab',1); oc=np.array(A['olho']); hc=A['cab'][ix['Cabeca']]; nh=D['cab'][ix['Cabeca']]
        for s in(1,-1): c=nh+kc*(oc*(s,1,1)-hc); m=(np.linalg.norm(PV-c,axis=1)<.27*kc); PV[m]=c+(PV[m]-c)*ab
    n=len(D['CO']); W=np.vstack([D['W'],D['PW']]); r=int(np.where((D['W'][:,ix['Coluna1']]>.6))[0][D['CO'][D['W'][:,ix['Coluna1']]>.6][:,2].argmin()]); W[r]*=.98; W[r,ix['Raiz']]=.02
    co=cria('Lagarto_Corpo',np.vstack([D['CO'],PV]),np.vstack([D['T'],D['PF']+n]),np.vstack([D['UV'],D['PU']]),W,O,rg,mat,True)
    A=dados(); L=lista_cristais(); VV,TT,UU,BB=[],[],[],[]; b0=0; ce,cl=a.get('cr',1),a.get('crl',1); viz=None
    from mathutils.kdtree import KDTree
    kd=KDTree(len(A['CO'])); [kd.insert(V(p),i) for i,p in enumerate(A['CO'])]; kd.balance()
    for c in L:
        if ce<.6 and c['C']*ce<.16: continue                                         # filhote: some o que ficaria menor que uma unha
        idx=[i for _,i,_ in kd.find_n(V(c['p']),6)]; d=D['CO'][idx].mean(0)-A['CO'][idx].mean(0); q=dict(c,p=c['p']+d); k=D['esc'][ix[c['osso']]]; v,t,u=CR.malha(q,ce*k,cl*k,fundo=c['fundo']*(ce*.45+.55)); VV.append(v); TT.append(t+b0); UU.append(u[t]); BB+=[c['osso']]*len(v); b0+=len(v)
    BB=np.array(BB); w=np.zeros((b0,len(O))); w[np.arange(b0),[ix[b] for b in BB]]=1; cr=cria('Lagarto_Cristais',np.vstack(VV),np.vstack(TT),np.vstack(UU),w,O,rg,matc,False)
    for o in(co,cr): x=np.array([v.co[:] for v in o.data.vertices]); print(o.name,idade,'tris',len(o.data.polygons),x.min(0).round(2),x.max(0).round(2))
    if idade=='Adulto': cr['num']=len(TT); vb=np.vstack([D['CO'],PV]); vc=np.vstack(VV); np.savez_compressed('assado/rig.npz',ossos=np.array(O),pais=np.array(pai),RM=np.array([np.array(ar.bones[b].matrix_local) for b in O]),cab=D['cab'],pon=D['pon'],V=np.vstack([vb,vc]),W=np.vstack([W,w]).astype('f4'),nb=len(vb),npele=n,T=D['T'],eixo=D['eixo'],olho=D['olho'])
    print('cristais',len(TT)); return rg,[co,cr]
def tex(idade,cor='quartzo'):
    f=idade=='Filhote'; q=lambda n:'tex/T_%s.png'%n; ex=lambda n:q(n) if os.path.exists(q(n)) else None; c='filhote' if f and cor=='quartzo' else cor; return dict(cor=ex(c+'_cor'),nor=ex('filhote_normal' if f else 'adulto_normal'),rug=ex(c+'_rug') or ex('quartzo_rug'),bri=ex('lend_brilho') if cor=='lend' else None)
if __name__=='__main__':
    a=sys.argv[sys.argv.index('--')+1:]; bpy.ops.wm.read_factory_settings(use_empty=True); t=tex(a[0],a[2] if len(a)>2 else 'quartzo'); monta(a[0],material('M_Lagarto',**t),material('M_Lagarto_Cristal',**t) if t['cor'] else None); bpy.ops.wm.save_as_mainfile(filepath=os.path.abspath(a[1]),compress=True); print('PRONTO')
