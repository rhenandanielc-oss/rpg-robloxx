"""ponto (eixos do GLB: x lado E, y cima, z frente) onde a pinca/ferrao esta no impacto; acrescenta em export/envio/clipes.json"""
from choques import *
p=AQ+'/export/envio/clipes.json'; J=json.load(open(p)); C=J['clipes']
def ponta(n,b,t):
    d=carrega(n); X=quadro(d,min(d['quadros']-1,int(round(t*30)))); i=IX[b]; V=VV[WW==i]; k=((V-RM[i][:3,3])@RM[i][:3,1]).argmax(); q=X[b][0]@V[k]+X[b][1]; return [round(float(v),1) for v in(q[0],q[2],-q[1])]
for n,l in {'PincaE':['MaoE'],'PincaD':['MaoD'],'PincaMov':['MaoD'],'PincaMovE':['MaoE'],'Ferrao':['Ferrao'],'FerraoMov':['Ferrao'],'PincasAgarra':['MaoE','MaoD'],'PincasAperta':['MaoE','MaoD'],'Emergir':['MaoE','MaoD']}.items():
    t=C[n].get('impacto',.3); C[n]['ponto_impacto']={b:ponta(n,b,t) for b in l}; print(n,t,C[n]['ponto_impacto'])
json.dump(J,open(p,'w'),indent=1)
for n,c in C.items(): print(n,c['dur'],'laco' if c['loop'] else '',c['velocidade'] or '',c.get('giro_graus_s',''),c.get('eventos',''))
