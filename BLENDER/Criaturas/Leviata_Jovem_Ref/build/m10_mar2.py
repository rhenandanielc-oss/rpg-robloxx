"""Segundo lote de mar (28/12): anim/json_mar2/*.json -> export/clipes_mar2/*.rbxmx + clipes_mar2.json, mesma conversao "bruta" do m9.  python build/m10_mar2.py ; depois lune run build/m10_juntar.luau"""
import os
_s=open(os.path.join(os.path.dirname(os.path.abspath(__file__)),'m9_movimentos.py'),encoding='utf-8').read(); exec(_s[:_s.index('sys.path.insert(0,B+"/anim"); import mede')])      # gerar(), nodes, idx, filhos (sem tocar nos clipes antigos)
OUT=B+'/export/clipes_mar2'; os.makedirs(OUT,exist_ok=True); [os.remove(x) for x in glob.glob(OUT+'/*.rbxmx')]
R=json.load(open(B+'/anim/relatorio_mar2.json',encoding='utf-8')); ant=json.load(open(B+'/export/envio/clipes.json',encoding='utf-8'))['clipes']; D={}; C={}; AG=5.2
OBS={'SaltoMar':'comeca e termina no quadro 0 do Nado; a raiz anda reto a 24 studs/s na superficie, o salto esta no clipe; o assento inclina ate 52 graus e deita 24 de lado: pode ir montado','SaltoGiro':'comeca e termina no quadro 0 do Nado; raiz a 18 studs/s; gira 176 graus e cai de costas, desvira debaixo da agua: so selvagem','CaudaMar':'raiz parada; a cabeca desce 22 studs abaixo da linha da agua: precisa de fundo; duas batidas; so selvagem','Rolar':'raiz parada; duas batidas da nadadeira do lado E; so selvagem','Espiar':'raiz parada; a cauda desce 26 studs: precisa de fundo; so selvagem','OndaTitanica':'peito e nadadeiras batem juntos no impacto','RupturaMares':'agora da 2 voltas (antes 1); continua terminando virado para a frente','Emergir':'mesma raiz_z de antes; o corpo sai todo da agua','Rugido':'peito para fora, a cabeca varre para os dois lados','CaudaGolpe':'a ponta encosta na agua em 0,93 e a pancada cheia e em 0,98, 28 studs atras da raiz'}
for a in sorted(glob.glob(B+'/anim/json_mar2/*.json')):
    n=os.path.basename(a)[:-5]; d=json.load(open(a)); assert set(d['ossos'])==set(idx)-{'Raiz'},n; r=R[n]; pr=ant[n]['prioridade'] if n in ant else 2
    if n in ant: assert abs(ant[n]['dur']-round((d['quadros'] if d['loop'] else d['quadros']-1)/d['fps'],4))<1e-3,(n,'duracao mudou')
    v=gerar(a,n,None,pr); D[n]=v; ev=d['sincronizacao']['eventos']; e=dict(novo=n not in ant,dur=v['dur'],loop=v['loop'],velocidade=d['velocidade'],prioridade=pr,onde=r['onde'],linha_dagua_acima_da_Raiz=AG,altura_max_acima_da_agua=r['altura_max_acima_da_agua'],cavaleiro=r['cavaleiro'])
    if ev: e['eventos']=ev
    if ev.get('impacto'): e['impacto']=ev['impacto']
    if r.get('impacto_em'): e['ponto_impacto']=r['impacto_em']['ponto']; e['parte_do_impacto']=r['impacto_em']['parte']; e['impacto_principal']=r['impacto_em']['t']
    b=r['batidas']; e['sai_da_agua']={k:next((x['t'] for x in b if x['parte']==k and x['tipo']=='sai' and x['vel_vertical']>10),None) for k in('cabeca','corpo','cauda')}; e['batidas']=[dict(t=x['t'],parte=x['parte'],frente=x['frente'],lado=x['lado'],forca=round(min(1.,-x['vel_vertical']/90),2)) for x in b if x['tipo']=='entra' and x['vel_vertical']<-18]; e['cruza_a_agua']=b
    if d.get('extra'): e['extra']=d['extra']
    e['obs']=OBS[n]; C[n]=e
json.dump(D,open(OUT+'/duracoes.json','w'),indent=1)
nota="sai_da_agua = segundos em que cada parte rompe a superficie (null = nao sai com forca). batidas = pancadas na agua para efeito e som: t no clipe, 'frente' = studs a frente da raiz naquele instante (negativo = atras), 'lado' = + para o lado E, forca 0..1 pela velocidade. cruza_a_agua = tudo, com vel_vertical em studs/s. ponto_impacto = [lado, altura acima da raiz, frente]. Medidas do adulto: multiplique pelo fator da idade. Raiz 5,20 abaixo da linha d'agua."
S='../Envio_2712/Leviata/envio/clipes_mar2.json'; json.dump(dict(_nota=nota,clipes=C),open(os.path.join(B,S),'w',encoding='utf-8'),indent=1,ensure_ascii=False); print(len(C),'clipes',sum(v['kb'] for v in D.values()),'KB')
for n,e in C.items(): print(n,e['dur'],e['altura_max_acima_da_agua'],e['sai_da_agua'],[(x['t'],x['parte'],x['frente'],x['lado'],x['forca']) for x in e['batidas']],e.get('ponto_impacto'))
