import sys; sys.path.insert(0,'build'); from juntas import *
V,T,P,s=novo()
for p in('../export/envio/Leao_Filhote.glb','../export/envio/Leao_Adulto.glb'):
    j,B,v,t=corpo(p); nm,BW=ossos(j,B); H={n:M[:3,3] for n,M in zip(nm,BW)}; q=v['POSITION']; print(p,q.min(0).round(1),q.max(0).round(1))
    for c in(['Quadril','Coluna1','Coluna2','Peito','Pescoco1','Pescoco2','Cabeca','Mandibula'],['Escapula_DD','Umero_DD','Antebraco_DD','Mao_DD','Dedos_DD'],['Escapula_DE','Umero_DE','Antebraco_DE','Mao_DE','Dedos_DE'],['Coxa_TD','Canela_TD','Metatarso_TD','Dedos_TD'],['Coxa_TE','Canela_TE','Metatarso_TE','Dedos_TE'],['Cauda%d'%i for i in range(1,7)],['Labio_D','Labio_E','Orelha_D','Orelha_E','Palpebra_D','Palpebra_E','Lingua1','Lingua2']): print('  ',' '.join('%s%s'%(n,H[n].round(2).tolist()) for n in c),'| comp',[round(float(np.linalg.norm(H[b]-H[a])),2) for a,b in zip(c,c[1:])])
print({j['nodes'][i]['name']:[j['nodes'][c]['name'] for c in j['nodes'][i].get('children',[])] for i in j['skins'][0]['joints'] if len(j['nodes'][i].get('children',[]))>1})
# perfil do filhote novo: altura das costas/barriga e largura ao longo de z; cabeca
for z in np.arange(-11,11.1,1):
    m=(abs(P[:,2]-z)<.5)&(abs(P[:,0])<.7); q=P[m]; w=P[abs(P[:,2]-z)<.5]; print('z%+.0f y %.1f-%.1f larg %.1f'%(z,q[:,1].min(),q[:,1].max(),np.ptp(w[:,0])),end=' | ')
print()
h=P[P[:,2]>7]; print('cabeca',h.min(0).round(2),h.max(0).round(2))
