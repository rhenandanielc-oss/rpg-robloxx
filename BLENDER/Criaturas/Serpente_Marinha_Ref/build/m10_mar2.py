"""Segundo lote de mar (28/12): anim/json_mar2/*.json -> export/clipes_mar2/*.rbxmx + clipes_mar2.json, mesma conversao "bruta" do m9.  python build/m10_mar2.py ; depois lune run build/m10_juntar.luau"""
import os
_s=open(os.path.join(os.path.dirname(os.path.abspath(__file__)),'m9_movimentos.py'),encoding='utf-8').read(); exec(_s[:_s.index('FR=["Pescoco')])      # gerar(), nodes, idx, filhos (sem tocar nos clipes antigos)
OUT=B+'/export/clipes_mar2'; os.makedirs(OUT,exist_ok=True); [os.remove(x) for x in glob.glob(OUT+'/*.rbxmx')]
R=json.load(open(B+'/anim/relatorio_mar2.json',encoding='utf-8')); ant=json.load(open(B+'/export/envio/clipes.json'))['clipes']; D={}; C={}; AG=2.4
OBS={'Arcos':'raiz na superficie; pode ir montado','SaltoMar':'a raiz anda reto a 26 studs/s na superficie, o salto esta no clipe; pode ir montado','Rodopio':'so debaixo da agua, com a raiz a pelo menos 6 studs da superficie; o assento gira junto: so selvagem','Erguer':'o assento fica na vertical: so selvagem','EspiralEntra':'comeca na pose do NadoParado, termina no quadro 0 do EspiralAperta; alvo no mesmo lugar de antes (11 a frente)','EspiralAperta':'o pescoco fica 9 studs acima da agua; o alvo cabe no meio com raio 1,5','EspiralSolta':'comeca no quadro 0 do EspiralAperta, termina no NadoParado','Correnteza':'o golpe agora e para a FRENTE: a cabeca bate na agua no impacto e a onda corre ate a cauda, que bate por ultimo','InvestidaFim':'comeca no quadro 0 da Investida, termina no NadoParado'}
for a in sorted(glob.glob(B+'/anim/json_mar2/*.json')):
    n=os.path.basename(a)[:-5]; d=json.load(open(a)); assert set(d['ossos'])==set(idx)-{'Raiz'},n; r=R[n]; pr=1 if d['loop'] else 2
    if n in ant: pr=ant[n]['prioridade']; assert abs(ant[n]['dur']-round((d['quadros'] if d['loop'] else d['quadros']-1)/d['fps'],4))<1e-3,(n,'duracao mudou')
    k,v=gerar(a,n,None,1.0,2 if n=='EspiralAperta' else pr); D[n]=v; ev=d['sincronizacao']['eventos']; e=dict(novo=n not in ant,dur=v['dur'],loop=v['loop'],velocidade=d['velocidade'],prioridade=pr,onde=r['onde'],linha_dagua_acima_da_Raiz=AG,altura_max_acima_da_agua=r['altura_max_acima_da_agua'],cavaleiro=r['cavaleiro'])
    if ev: e['eventos']=ev
    if n in ant and 'impacto' in ant[n]: e['impacto']=ant[n]['impacto']
    if r['onde']!='submersa': b=r['batidas']; e['sai_da_agua']={k:next((x['t'] for x in b if x['parte']==k and x['tipo']=='sai' and x['vel_vertical']>8),None) for k in('cabeca','corpo','cauda')}; e['batidas']=[dict(t=x['t'],parte=x['parte'],frente=x['frente'],lado=x['lado'],forca=round(min(1.,-x['vel_vertical']/55),2)) for x in b if x['tipo']=='entra' and x['vel_vertical']<-10]; e['cruza_a_agua']=b
    if r.get('impacto_em'): e['ponto_impacto']=r['impacto_em']
    if n in OBS: e['obs']=OBS[n]
    C[n]=e
json.dump(D,open(OUT+'/duracoes.json','w'),indent=1)
nota="sai_da_agua = segundos em que cada parte rompe a superficie (null = nao sai com forca). batidas = pancadas na agua para efeito e som: t no clipe, 'frente' = studs a frente da raiz naquele instante (negativo = atras), 'lado' = + para o lado E, forca 0..1 pela velocidade. cruza_a_agua = tudo, com vel_vertical em studs/s. ponto_impacto = [lado, altura acima da raiz, frente]. Medidas do adulto: multiplique pelo fator da idade. Raiz 2,40 abaixo da linha d'agua. Os poderes partem do NadoParado: na areia a cauda entra no chao no comeco e no fim; em terra use os clipes antigos."
S='../Envio_2712/Serpente/envio/clipes_mar2.json'; json.dump(dict(_nota=nota,clipes=C),open(os.path.join(B,S),'w',encoding='utf-8'),indent=1,ensure_ascii=False); print(len(C),'clipes',sum(v['kb'] for v in D.values()),'KB')

for n,e in C.items(): print(n,e['dur'],e['altura_max_acima_da_agua'],e.get('sai_da_agua'),[(x['t'],x['parte'],x['frente'],x['lado'],x['forca']) for x in e.get('batidas',[])],e.get('ponto_impacto'))
