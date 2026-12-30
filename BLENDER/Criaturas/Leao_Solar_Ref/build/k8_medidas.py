"""Escreve export/envio/clipes.json: duracao, laco, velocidade, impacto, deslocamento e medidas do corpo. python build/k8_medidas.py"""
import json, os, numpy as np
B=os.path.dirname(os.path.dirname(os.path.abspath(__file__))); I=json.load(open(B+"/export/clipes/info.json")); M=json.load(open(B+"/export/clipes/medidas_Adulto.json"))
VEL={"Andar":7.8,"Trote":17.0,"Galope":34.7,"Furtivo":3.75,"SubirEncosta":6.4,"DescerEncosta":6.4,"Nado":4.5}
IMP={"Mordida":dict(impacto=.80,alcance_frente=20.5,boca_abre=.60,nota="avanca 4,6 studs, fecha a boca em 0,80 e volta ao mesmo lugar dentro do proprio movimento (nao mover o modelo)"),
 "MordidaMov":dict(impacto=.40,alcance_frente=16.2,nota="so pescoco e cabeca; toca por cima de andar/trote/galope"),
 "PatadaE":dict(impacto=.90,preparo_fim=.76,alcance_frente=15.4),"PatadaD":dict(impacto=.90,preparo_fim=.76,alcance_frente=15.5),"PatadaEMov":dict(impacto=.56,preparo_fim=.47,alcance_frente=15.6,nota="pescoco, cabeca e a pata esquerda da frente"),"PatadaDMov":dict(impacto=.56,preparo_fim=.47,alcance_frente=15.6,nota="pescoco, cabeca e a pata direita da frente"),
 "GarraSolar":dict(impacto=.80,soltar_onda=.80,preparo_fim=.67,alcance_frente=16.2,nota="ergue a pata DIREITA a 13 studs de altura e rasga de cima e de fora para baixo e para dentro; a meia-lua sai em 0,80, na altura de 8 a 4 studs"),"GarraSolarMov":dict(impacto=.60,soltar_onda=.60,preparo_fim=.47,alcance_frente=15.9,nota="mesma garra so com pescoco, cabeca e pata direita"),
 "Rugido":dict(impacto=1.70,som_de=1.55,som_ate=3.25),"RugidoMov":dict(impacto=.55,som_de=.45,som_ate=1.90),"Ameaca":dict(som_de=2.2,som_ate=4.0),
 "Salto":dict(sai_do_chao=.76,impacto=1.65,patas_traseiras_no_chao=1.88,altura=7.0,avanco=45.0,nota="movimento inteiro; o jogo leva o modelo para a frente pela curva 'avanco' (multiplicar para outras distancias) e a altura ja esta dentro do movimento"),
 "SaltoPreparo":dict(sai_do_chao=.76,avanco=5.05),"SaltoVoo":dict(altura=7.0,avanco=39.2,nota="0,9 s no ar; pode acelerar/atrasar para o salto curto ou longo"),"SaltoPouso":dict(impacto=0.0,patas_traseiras_no_chao=.22,avanco=.75),
 "Pulo":dict(altura=6.5,avanco=16.0),"EsquivaE":dict(avanco_lado=4.5,de=.30,ate=.74,nota="desliza para a ESQUERDA dele; o jogo move o modelo"),"EsquivaD":dict(avanco_lado=-4.5,de=.30,ate=.74,nota="desliza para a DIREITA dele; o jogo move o modelo"),
 "ReacaoGolpe":dict(impacto=.07),"ReacaoGolpeMov":dict(impacto=.07),"ReacaoGolpeE":dict(nota="golpe veio do lado ESQUERDO dele"),"ReacaoGolpeD":dict(nota="golpe veio do lado DIREITO dele"),
 "Morte":dict(impacto=1.62,cabeca_no_chao=1.93,nota="pernas cedem, tomba para a DIREITA dele; depois tocar Morto"),"Morto":dict(nota="ultimo quadro da Morte, laco parado, sem respirar"),
 "VirarE":dict(giro_graus_s=50,nota="passos no lugar girando para a esquerda dele; o jogo gira o modelo. Para girar mais rapido, acelerar na mesma proporcao"),"VirarD":dict(giro_graus_s=50,nota="igual, para a direita dele"),
 "Beber":dict(som_de=1.5,som_ate=4.7,focinho=dict(frente=14.1,altura=1.1)),"Comer":dict(som_de=1.5,som_ate=5.7,focinho=dict(frente=14.0,altura=1.0)),"Nado":dict(linha_dagua=11.3),"NadoParado":dict(linha_dagua=11.3),
 "Montar_E":dict(cavaleiro_pula=1.45,cavaleiro_senta=2.55,leao_levanta_de=3.0,leao_levanta_ate=3.9,nota="cavaleiro sobe pelo lado ESQUERDO do leao; o leao se abaixa e levanta com ele"),"Montar_D":dict(cavaleiro_pula=1.45,cavaleiro_senta=2.55,leao_levanta_de=3.0,leao_levanta_ate=3.9,nota="lado DIREITO"),
 "Desmontar_E":dict(cavaleiro_sai_de=1.75,cavaleiro_sai_ate=2.35,leao_levanta_de=2.6,leao_levanta_ate=3.4),"Desmontar_D":dict(cavaleiro_sai_de=1.75,cavaleiro_sai_ate=2.35,leao_levanta_de=2.6,leao_levanta_ate=3.4),
 "LamberPata":dict(nota="comeca e termina DEITADO (igual ao Deitado)"),"SubirEncosta":dict(nota="corpo ja inclinado 20 graus: usar com o modelo EM PE (sem inclinar pelo terreno)"),"DescerEncosta":dict(nota="corpo ja inclinado 20 graus para baixo: usar com o modelo EM PE")}
NOVOS={"VirarE","VirarD","Mordida","MordidaMov","PatadaEMov","PatadaDMov","GarraSolar","GarraSolarMov","RugidoMov","ReacaoGolpe","ReacaoGolpeMov","Sacudir","OlharEmVolta","Morte","Morto"}
C={}
for n,i in I.items():
    d=dict(dur=i["dur"],laco=i["laco"],camada="cabeca e pescoco" if i["parcial"] and n.startswith(("Mordida","Rugido","Reacao")) else "pata, pescoco e cabeca" if i["parcial"] else "corpo inteiro",origem="novo (27/12)" if n in NOVOS else "aprovado (r11)")
    if n in VEL: d["velocidade"]=VEL[n]
    d.update(IMP.get(n,{})); a=np.array(i["avanco"],float)
    if n in("Salto","SaltoPreparo","SaltoVoo","SaltoPouso","Pulo","Arrancada","Freada","EsquivaE","EsquivaD","RepousoParaAndar","AndarParaRepouso","AndarParaTrote","TroteParaAndar","TroteParaGalope","GalopeParaTrote"):
        k=1 if n.startswith("Esquiva") else 0; s=a[:,k]-a[0,k]; p=max(1,len(s)//14); q=sorted(set(list(range(0,len(s),p))+[len(s)-1])); d["curva_avanco"]=[[round(j/i["fps"],3),round(float(s[j]),2)] for j in q]
    if n.endswith("_Filhote"): d.update(origem="novo (27/12)",nota="mesmo movimento com o peito do filhote na altura certa (tronco mais curto); usar SO no corpo Filhote no lugar de "+n[:-8])
    elif n+"_Filhote" in I: d["versao_filhote"]=n+"_Filhote"
    m=M.get(n)
    if m: d["topo_do_corpo"]=m["topo"]
    C[n]=d
co=np.load(B+"/export/clipes/mapa_adulto.npz")["co"]; IDs={}
def larg(c,y0,y1,z0=0): s=(c[:,1]>=y0)&(c[:,1]<y1)&(c[:,2]>=z0); return round(float(np.abs(c[s,0]).max()),2)
for n in("Filhote","Jovem","PreAdulto"):
    z=np.load(B+"/export/clipes/idade_%s.npz"%n); c=z["co"]; v=np.unique(z["v"]); c=c[v]; IDs[n]=dict(altura=round(float(np.ptp(c[:,2])),2),comprimento=round(float(np.ptp(c[:,1])),2),meia_largura=round(float(np.abs(c[:,0]).max()),2),fator_altura=round(float(np.ptp(c[:,2])/np.ptp(co[:,2])),3),focinho_a_frente=round(float(-c[:,1].min()),2),cauda_atras=round(float(c[:,1].max()),2),altura_do_lombo=11.3)
IDs["Adulto"]=dict(altura=round(float(np.ptp(co[:,2])),2),comprimento=round(float(np.ptp(co[:,1])),2),meia_largura=round(float(np.abs(co[:,0]).max()),2),fator_altura=1.0,focinho_a_frente=round(float(-co[:,1].min()),2),cauda_atras=round(float(co[:,1].max()),2),altura_do_lombo=11.3)
P=lambda f,l,a:dict(frente=f,lado_esquerdo=l,altura=a)
o=dict(leia=dict(unidade="1 unidade = 1 stud (corpo adulto)",eixos="frente = lado do focinho; lado_esquerdo positivo = esquerda de verdade do leao; altura a partir do chao; origem = Raiz (0,0,0) no chao",lados="E e D = esquerda e direita DO LEAO (igual ao Bufalo). No arquivo do Blender os nomes estao ao contrario (D = x+ = esquerda dele); aqui ja foi trocado",convencao="KeyframeSequence bruta, pose do topo RootPart, 63 ossos; o osso Raiz so sobe e desce: quem anda e gira e o jogo",camadas="movimentos ...Mov mexem so em pescoco/cabeca (e na pata do golpe) e tem prioridade 3",curva_avanco="[tempo, studs desde o comeco]; em Esquiva e para a esquerda dele (+) ou direita (-)"),
 corpo=dict(comprimento_com_cauda=IDs["Adulto"]["comprimento"],focinho_a_traseiro=round(float(-co[:,1].min())+9.6,1),altura_juba=IDs["Adulto"]["altura"],altura_lombo=11.3,altura_ombro=11.5,meia_largura_juba=larg(co,-13,-6,4),meia_largura_tronco=larg(co,-2,1,5),meia_largura_quadril=larg(co,3,8,0),patas_da_frente=dict(frente=8.6,lado=1.7),patas_de_tras=dict(frente=-5.5,lado=1.9),linha_dagua_nado=11.3,
  colisao_sugerida=[dict(frente=11.5,raio=4.2,altura=12),dict(frente=6.5,raio=4.4,altura=9),dict(frente=1,raio=3.2,altura=8.5),dict(frente=-5,raio=3.6,altura=7)],boca=P(15.2,-.18,12.7),olhos=P(14.4,-.2,14.3),lancamento_da_onda=P(14.5,-1.0,4.5)),
 sela=dict(malha="Leao_Solar_Sela",osso="Coluna1",topo_do_assento=P(-.2,.45,11.6),quadril_do_cavaleiro=P(-.2,.45,12.51),pega_da_mao=P(.95,.45,12.45),pe_esquerdo=P(.35,2.35,11.38),pe_direito=P(.35,-1.45,11.38)),
 ossos={k:P(*v) for k,v in dict(Raiz=(0,0,0),Quadril=(-6.6,0,9.4),Coluna1=(-3,0,9.7),Coluna2=(1,0,9.9),Peito=(5,0,10),Pescoco1=(7.6,0,10.4),Pescoco2=(10.3,0,12.4),Cabeca=(12,-.1,13.3),Mandibula=(12.75,0,12.35),Mao_DD=(8.2,1.62,1.9),Mao_DE=(8.1,-1.48,1.9),Metatarso_TD=(-5.4,2.63,3.6),Metatarso_TE=(-9.2,-.88,3.7),Cauda1=(-6.9,0,9.3)).items()},
 ossos_nota="nos ossos o sufixo D continua sendo o lado x+ (esquerda de verdade): Mao_DD = pata dianteira ESQUERDA, Mao_DE = dianteira DIREITA, TD = traseira ESQUERDA, TE = traseira DIREITA",
 texturas=dict(adulto_preadulto_jovem=dict(Dourado="T_dourado_cor (ja embutida)",Bronze="T_bronze_cor",Areia="T_areia_cor",Lendaria="T_lend_cor + T_lend_brilho"),filhote=dict(aviso="o corpo do filhote tem textura propria (sem juba): as do adulto NAO servem nele",Dourado="T_dourado_filhote_cor (ja embutida)",Bronze="T_bronze_filhote_cor",Areia="T_areia_filhote_cor",Lendaria="T_lend_filhote_cor + T_lend_filhote_brilho",normal="T_filhote_normal",rugosidade="T_filhote_rug")),
 idades=IDs,movimentos=C)
json.dump(o,open(B+"/export/envio/clipes.json","w",encoding="utf-8"),ensure_ascii=False,indent=1); print("clipes.json",len(C),"movimentos",os.path.getsize(B+"/export/envio/clipes.json")//1024,"KB"); print(json.dumps(o["corpo"],ensure_ascii=False)); print(json.dumps(IDs,ensure_ascii=False))
