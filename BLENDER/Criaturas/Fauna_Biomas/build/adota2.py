"""Atlas e clipes dos animais adotados. python build/adota2.py nome ..."""
import json, os, sys, glob, math
from PIL import Image
R=os.path.dirname(os.path.dirname(os.path.abspath(__file__))); CR=os.path.dirname(R); F=CR+'/Fauna_Floresta_Ancestral/'
TX={'cervo':F+'Cervo_do_Bosque_Ref/low_v2/T_Cervo_%s_%s.png','javali':F+'Javali_Silvestre_Ref/low_v1/T_Javali_%s_%s.png','javali_brejo':CR+'/Javali_do_Brejo_Ref/texturas/T_JavaliBrejo_%s_%s.png','coruja_voo':F+'Coruja_da_Floresta_Ref/low_v1/T_Coruja_%s_%s.png'}
ESC={'cervo':3.0,'javali':4.35,'javali_brejo':4.6,'coruja_voo':4.68}
c=F+'Cervo_do_Bosque_Ref/rig/clipes_r2/json/Cervo_%s.json'; j=F+'Javali_Silvestre_Ref/rig/clipes_%s/json/Javali_%s.json'; o=F+'Coruja_da_Floresta_Ref/rig/clipes_%s/json/Coruja_%s.json'
JV={'Parado':j%('LA','Repouso'),'Comer':j%('LC','Fucar'),'Alerta':[j%('LC','Alerta'),30,j%('LC','AlertaParaRepouso')],'Andar':j%('LA','Andar'),'Correr':j%('LB','Corrida'),'Dano':j%('LD_r2','ReacaoImpacto'),'Morte':j%('LD_r2','Derrota'),'Morto':j%('LD_r2','Derrotado')}
MAPA={'cervo':{'Parado':c%'Repouso','Comer':c%'Pastar','Alerta':c%'Alerta','Andar':c%'Andar','Correr':c%'Corrida','Dano':c%'ReacaoFrente','Morte':c%'Derrota','Morto':c%'Caido'},'javali':JV,'javali_brejo':dict(JV),
 'coruja_voo':{'Voar':o%('LB','BaterAsas'),'Planar':o%('LB','Planar'),'Morto':o%('LD','Derrotada')}}
def le(f): return json.load(open(f,encoding='utf-8'))
def quadro(d,i): return {b:a[i*7:i*7+7] for b,a in d['ossos'].items()}
def dif(p,q): return max(max(abs(x-y) for x,y in zip(p[b],q[b])) for b in p if b in q)
def grava(n,k,qs,loop,vel,orig,ev=None):
    S=ESC[n]; bs=list(qs[0]); os_={b:[round(v*(S if i%7>3 else 1),6) for q in qs for i,v in enumerate(q[b])] for b in bs}; os_={b:a for b,a in os_.items() if any(abs(a[i]-(1 if i%7==3 else 0))>2e-4 for i in range(len(a)))}
    N=len(qs); json.dump(dict(nome=n+'_'+k,fps=30,loop=loop,duracao=(N if loop else N-1)/30,quadros=N,velocidade=round(vel*S,3),ossos=os_,sincronizacao=dict(eventos=ev or {}),origem=orig),open(f'{R}/clipes/{n}_{k}.json','w'))
for n in sys.argv[1:]:
    os.makedirs(f'{R}/modelo/{n}',exist_ok=True)
    for a,b in (('Cor','base_color'),('Normal','normal'),('Rugosidade','roughness')):
        md='L' if a=='Rugosidade' else 'RGB'; im=Image.new(md,(1024,1024)); hc=round(1024*.4); im.paste(Image.open(TX[n]%('Cabeca',a)).convert(md).resize((1024,hc),Image.LANCZOS),(0,1024-hc)); im.paste(Image.open(TX[n]%('Corpo',a)).convert(md).resize((1024,1024-hc),Image.LANCZOS),(0,0)); im.save(f'{R}/modelo/{n}/T_{b}.png')
    for k,f in MAPA[n].items():
        if isinstance(f,list):
            d1,d2=le(f[0]),le(f[2]); q1=[quadro(d1,i) for i in range(d1['quadros'])]; q2=[quadro(d2,i) for i in range(d2['quadros'])]; print(n,k,'emenda',round(dif(q1[-1],q2[0]),4),'volta',round(dif(q2[-1],q1[0]),4)); qs=q1+[q1[-1]]*f[1]+q2; grava(n,k,qs[:-1],True,0,[os.path.basename(x) for x in (f[0],f[2])]); continue
        d=le(f); qs=[quadro(d,i) for i in range(d['quadros'])]; lp=bool(d['loop']); df=dif(qs[0],qs[-1])
        if k in('Comer','Alerta') and not lp and df<.02: lp=True; qs=qs[:-1]
        print(n,k,os.path.basename(f),'loop',lp,'fim-inicio',round(df,4)); grava(n,k,qs,lp,d.get('velocidade') or 0,os.path.basename(f))
    if n=='javali_brejo':
        inv=le(j%('LD_r2','Investida')); grava(n,'Investida',[quadro(inv,i) for i in range(inv['quadros'])],False,0,'Javali_Investida.json')
        # Ataque = corpo da Investida + chifrada da cabeca no fim do bote, e volta ao repouso
        ch=le(j%('LE','Chifrada')); rp=quadro(le(JV['Parado']),0); su=lambda t:max(0,min(1,t))**2*(3-2*max(0,min(1,t))); CB=('Pescoco','Pescoco2','Cabeca','OrelhaE','OrelhaD')
        def mx(p,q,k):
            r={}
            for b in p:
                x,y=p[b],q.get(b,[0,0,0,1,0,0,0]); sg=1 if sum(m*n_ for m,n_ in zip(x[:4],y[:4]))>=0 else -1; z=[m*(1-k)+(sg if i<4 else 1)*n_*k for i,(m,n_) in enumerate(zip(x,y))]; l=math.sqrt(sum(v*v for v in z[:4])); r[b]=[v/l for v in z[:4]]+z[4:]
            return r
        qs=[]
        for i in range(34):
            q=quadro(inv,min(6+i,30)); hc=quadro(ch,min(max(i-5,0),ch['quadros']-1)); k=su((i-3)/4); m_=mx(q,{**q,**{b:hc[b] for b in CB}},k); m_=mx(m_,rp,su((i-19)/13)); m_=mx(rp,m_,su((i+1)/4)); qs.append(m_)
        grava(n,'Ataque',qs,False,0,['Javali_Investida.json','Javali_Chifrada.json'],{'dano':.4})
