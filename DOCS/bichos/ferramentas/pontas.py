"""pontas.py (28/12): acha na malha adulta a ponta de cada arma (dentes, garras, chifres, cauda), no espaco do modelo do Roblox (frente = -Z)."""
import sys,numpy as np
from bebe import ler,vista,Rq
C='C:/Users/Rhenan/Downloads/RPG_Roblox_GitHub_Pacote_Inicial/BLENDER/Criaturas/'; E=C+'Envio_2712/%s/envio/%s_Adulto.glb'
A={n:E%(n,n) for n in ('Urso','LoboArtico','Cerbero','Lagarto','Serpente','Leviata')}
A.update(Bufalo=C+'Bufalo_Colossal_Ref/export/envio/Bufalo_Adulto.glb',Leao=C+'Leao_Solar_Ref/export/envio/Leao_Adulto.glb',Escorpiao=C+'Escorpiao_Colossal_Ref/export/envio/Escorpiao_Adulto.glb')
F=(0,0,-1); P={'Urso':[('Cabeca',F),('Mandibula',F),('DedosD',F),('DedosE',F)],'LoboArtico':[('Cabeca',F),('Mandibula',F),('Dedos_D',F),('Dedos_E',F)],
'Cerbero':[(b+x,F) for x in 'CDE' for b in ('Cabeca','Mandibula')],'Lagarto':[('Cabeca',F),('Mandibula',F),('Cauda8',(0,0,1))],'Serpente':[('Cabeca',F),('Mandibula',F)],'Leviata':[('Cabeca',F),('Mandibula',F),('Cauda5',(0,0,1)),('LequeD',(0,0,1)),('LequeE',(0,0,1))],
'Bufalo':[('Cabeca',F),('Cabeca',(1,.0,-.3)),('Cabeca',(-1,.0,-.3))],'Leao':[('Cabeca',F),('Mandibula',F),('Dedos_DD',F),('Dedos_DE',F)],'Escorpiao':[('MaoD',F),('DedoD',F),('MaoE',F),('DedoE',F),('Ferrao','longe')]}
for n,arq in A.items():
    j,B=ler(arq); nd=j['nodes']; js=j['skins'][0]['joints']; nome=[nd[i]['name'] for i in js]; ib=vista(j,B,j['skins'][0]['inverseBindMatrices']); H=np.array([np.linalg.inv(ib[k].reshape(4,4).T.astype(float))[:3,3] for k in range(len(js))])*[-1,1,-1]; pos=[];dom=[]
    for m in j['meshes']:
        for p in m['primitives']:
            a=p['attributes']; v=np.array(vista(j,B,a['POSITION']),float)*[-1,1,-1]; J=np.array(vista(j,B,a['JOINTS_0'])); w=np.array(vista(j,B,a['WEIGHTS_0']),float); pos.append(v); dom.append(J[np.arange(len(v)),w.argmax(1)])
    pos=np.concatenate(pos); dom=np.concatenate(dom); o=[]
    for b,d in P[n]:
        k=nome.index(b); q=pos[dom==k]; s=np.linalg.norm(q-H[k],axis=1) if d=='longe' else q@np.array(d,float); t=q[np.argsort(-s)[:4]].mean(0); o.append('%s %s'%(b,','.join('%.2f'%x for x in t)))
    print(n,'| osso',nome[3],np.round(H[3],1),'|','; '.join(o))
