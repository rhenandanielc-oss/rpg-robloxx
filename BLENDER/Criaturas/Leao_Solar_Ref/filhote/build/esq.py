import sys; sys.path.insert(0,'build'); from juntas import *
J={'Raiz':(0,0,0),'Quadril':(0,8.3,-3.8),'Coluna1':(0,8.5,-1.6),'Coluna2':(0,8.5,.6),'Peito':(0,8.3,2.8),'Pescoco1':(0,8.4,4.9),'Pescoco2':(0,9.3,6.1),'Cabeca':(0,9.7,7.3),
 'Cauda1':(0,8.4,-4.5),'Cauda2':(0,7.7,-6.2),'Cauda3':(0,7.1,-7.6),'Cauda4':(0,6.85,-8.8),'Cauda5':(0,6.8,-9.8),'Cauda6':(0,6.85,-10.6),
 'Mandibula':(0,8.6,8.7),'Lingua1':(0,7.95,9.35),'Lingua2':(0,7.85,9.85)}
for l,s in(('D',1),('E',-1)):
    J.update({'Escapula_D'+l:(.75*s,9.0,4.3),'Umero_D'+l:(1.35*s,7.0,5.95),'Antebraco_D'+l:(1.5*s,4.4,5.0),'Mao_D'+l:(1.4*s,1.7,5.25),'Dedos_D'+l:(1.4*s,.55,6.1),
     'Coxa_T'+l:(1.3*s,8.0,-4.0),'Canela_T'+l:(1.6*s,5.1,-2.6),'Metatarso_T'+l:(1.45*s,3.2,-4.75),'Dedos_T'+l:(1.55*s,.62,-3.4),
     'Orelha_'+l:(1.95*s,10.7,8.35),'Palpebra_'+l:(.93*s,9.54,8.70),'Labio_'+l:(.5*s,8.3,10.3)})
SEG={}                                                                            # osso -> filho que da a direcao (o resto fica com o eixo do adulto)
for l in'DE': SEG.update({'Escapula_D'+l:'Umero_D'+l,'Umero_D'+l:'Antebraco_D'+l,'Antebraco_D'+l:'Mao_D'+l,'Coxa_T'+l:'Canela_T'+l,'Canela_T'+l:'Metatarso_T'+l,'Metatarso_T'+l:'Dedos_T'+l})
for i in range(1,6): SEG['Cauda%d'%i]='Cauda%d'%(i+1)
def giro(a,b):
    a=a/np.linalg.norm(a); b=b/np.linalg.norm(b); v=np.cross(a,b); c=a@b; K=np.array([[0,-v[2],v[1]],[v[2],0,-v[0]],[-v[1],v[0],0]]); return np.eye(3)+K+K@K/(1+c)
def esqueleto():
    """nomes, pais, bind (4x4 na pose do filhote), rest (4x4 no mundo com os eixos do adulto), local de descanso"""
    j,B,v,t=corpo('../export/envio/Leao_Filhote.glb'); nm,BW=ossos(j,B); js=j['skins'][0]['joints']; nd=j['nodes']; par={c:i for i,x in enumerate(nd) for c in x.get('children',[])}; pai=[js.index(par[i]) if par.get(i) in js else -1 for i in js]; H0={n:M[:3,3] for n,M in zip(nm,BW)}; pn=[nm[p] if p>=0 else None for p in pai]
    for n,p in zip(nm,pn):                                                        # juba, auxiliares e tufo: acompanham, sem peso
        if n in J: continue
        if n.endswith(('_Aux_DD','_Aux_DE')): J[n]=J[p] if False else J[{'Punho':'Mao','Cotov':'Antebraco'}[n[:5]]+n[-3:]]
        elif n.startswith('Tufo'): J[n]=J['Cauda5'] if n[-1]=='1' else J['Cauda6']
        else: J[n]=tuple(np.array(J[p])+(H0[n]-H0[p])*.6)
    A={}
    for n,p in zip(nm,pn):
        A[n]=giro(H0[SEG[n]]-H0[n],np.array(J[SEG[n]])-np.array(J[n])) if n in SEG else (A['Cauda5'] if n.startswith(('Cauda6','Tufo')) else np.eye(3))
    bind=[]; loc=[]; rest=[]
    for k,n in enumerate(nm): M=np.eye(4); M[:3,:3]=A[n]@BW[k][:3,:3]; M[:3,3]=J[n]; bind.append(M)
    for k,n in enumerate(nm):
        L=np.eye(4)
        if pai[k]<0: L=BW[k].copy()
        else: L[:3,:3]=BW[pai[k]][:3,:3].T@BW[k][:3,:3]; L[:3,3]=(np.linalg.inv(bind[pai[k]])@bind[k])[:3,3]
        loc.append(L); rest.append(L if pai[k]<0 else rest[pai[k]]@L)
    return nm,pai,bind,rest,loc,BW,(j,B,v,t)
def pele(P,W,bind,pose): 
    h=np.c_[P,np.ones(len(P))]; o=np.zeros((len(P),3))
    for k in np.flatnonzero(W.any(0)): o+=W[:,k:k+1]*(h@(pose[k]@np.linalg.inv(bind[k])).T)[:,:3]
    return o
if __name__=='__main__':
    V,T,P,s=novo(); nm,pai,bind,rest,loc,BW,_=esqueleto(); R={n:M[:3,3] for n,M in zip(nm,rest)}
    for n in('Quadril','Umero_DD','Mao_DD','Dedos_DD','Dedos_DE','Dedos_TD','Dedos_TE','Metatarso_TD','Metatarso_TE','Cauda6'): print(n,R[n].round(2).tolist(),end=' ')
    _,ix,inv=np.unique(P.round(4),axis=0,return_index=True,return_inverse=True); inv=inv.ravel(); t=inv[T]; t=t[(t[:,0]!=t[:,1])&(t[:,1]!=t[:,2])&(t[:,0]!=t[:,2])]; q=P[ix]; f=lambda p:[float(p[0]),float(-p[2]),float(p[1])]; Bn=[]
    pon={'Cabeca':(0,10,10.3),'Dedos_DD':(1.4,.4,6.9),'Dedos_DE':(-1.4,.4,6.9),'Dedos_TD':(1.55,.4,-2.6),'Dedos_TE':(-1.55,.4,-2.6),'Cauda6':(0,6.9,-11.2),'Mao_DD':J['Dedos_DD'],'Mao_DE':J['Dedos_DE'],'Quadril':J['Coluna1'],'Coluna1':J['Coluna2'],'Coluna2':J['Peito'],'Peito':J['Pescoco1'],'Pescoco1':J['Pescoco2'],'Pescoco2':J['Cabeca'],**{a:J[b] for a,b in SEG.items()}}
    for n in nm:
        if n in pon: Bn.append((n,f(J[n]),f(pon[n])))
    np.savez('tmp/in.npz',co=np.c_[q[:,0],-q[:,2],q[:,1]],T=t,B=np.array(Bn,dtype=object),inv=inv); print('\nverts',len(P),'soldados',len(q))
    im=Image.new('L',(1024,1024)); d=ImageDraw.Draw(im); uv=V['TEXCOORD_0']*1024
    for a in T: d.polygon([tuple(uv[i]) for i in a],fill=255,outline=255)
    o=np.asarray(im)>0; print('uv usado %.2f'%o.mean()); c=np.cumsum(np.cumsum(np.pad(o,((1,0),(1,0))).astype(int),0),1)
    for S in(140,110,90,70,50,36):
        q=c[S:,S:]-c[:-S,S:]-c[S:,:-S]+c[:-S,:-S]; w=np.argwhere(q==0)
        if len(w): print('livre',S,w[0],w[len(w)//2],w[-1]); break
