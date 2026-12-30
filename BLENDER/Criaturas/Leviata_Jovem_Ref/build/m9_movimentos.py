"""Clipes JSON -> KeyframeSequence .rbxmx (conversao "bruta", topo RootPart, igual ao Bufalo) e clipes.json com medidas. python build/m9_movimentos.py ; depois lune run build/m9_juntar.luau"""
import json, math, glob, os, sys, numpy as np
B=os.path.dirname(os.path.dirname(os.path.abspath(__file__))); PARTE="RootPart"; OUT=os.path.join(B,"export","clipes"); os.makedirs(OUT,exist_ok=True); N_="Leviata"; PASSO=1; f=lambda v:"0" if abs(v)<5e-6 else ("%.5f"%v).rstrip("0").rstrip(".")
def gerar(arq,nome,so=None,prio=2):
    d=json.load(open(arq,encoding="utf-8")); fps,Q,loop=d["fps"],d["quadros"],bool(d["loop"]); O={b:a for b,a in d["ossos"].items() if not so or b in so}; n=[0]
    def ref(): n[0]+=1; return "R%d"%n[0]
    def cf(b,i): qx,qy,qz,qw,tx,ty,tz=O[b][i*7:i*7+7]; k=math.sqrt(qx*qx+qy*qy+qz*qz+qw*qw); qx,qy,qz,qw=qx/k,qy/k,qz/k,qw/k; return [tx,ty,tz,1-2*(qy*qy+qz*qz),2*(qx*qy-qz*qw),2*(qx*qz+qy*qw),2*(qx*qy+qz*qw),1-2*(qx*qx+qz*qz),2*(qy*qz-qx*qw),2*(qx*qz-qy*qw),2*(qy*qz+qx*qw),1-2*(qx*qx+qy*qy)]
    NM=["X","Y","Z","R00","R01","R02","R10","R11","R12","R20","R21","R22"]
    def pose(j,i):
        b=nodes[j]["name"]; fs="".join(pose(c,i) for c in filhos(j)); tem=b in O
        if not tem and not fs: return ""
        c='<CoordinateFrame name="CFrame">%s</CoordinateFrame>'%"".join("<%s>%s</%s>"%(k,f(v),k) for k,v in zip(NM,cf(b,i))) if tem else ""
        return '<Item class="Pose" referent="%s"><Properties><string name="Name">%s</string><float name="Weight">%d</float>%s</Properties>%s</Item>'%(ref(),b,1 if tem else 0,c,fs)
    ult=Q if loop else Q-1; ev={}
    for e,t in ((d.get("sincronizacao") or {}).get("eventos") or {}).items(): ev.setdefault(min(ult,int(t*fps+.5)),[]).append(e)
    qd=list(range(0,ult+1,PASSO)); qd+=[ult] if qd[-1]!=ult else []; qd=sorted(set(qd)|set(ev)); x=['<roblox version="4"><Item class="KeyframeSequence" referent="S"><Properties><string name="Name">%s</string><bool name="Loop">%s</bool><token name="Priority">%d</token></Properties>'%(N_+"_"+nome,"true" if loop else "false",prio)]
    for q in qd: x.append('<Item class="Keyframe" referent="%s"><Properties><string name="Name">Keyframe</string><float name="Time">%s</float></Properties><Item class="Pose" referent="%s"><Properties><string name="Name">%s</string><float name="Weight">0</float></Properties>%s</Item>%s</Item>'%(ref(),"%.6f"%(q/fps),ref(),PARTE,pose(idx["Raiz"],q%Q),"".join('<Item class="KeyframeMarker" referent="%s"><Properties><string name="Name">%s</string><string name="Value"></string></Properties></Item>'%(ref(),e) for e in ev.get(q,[]))))
    x.append("</Item></roblox>"); p=os.path.join(OUT,"%s_%s.rbxmx"%(N_,nome)); open(p,"w",encoding="utf-8",newline="\n").write("".join(x)); return {"dur":round(ult/fps,4),"loop":loop,"kb":os.path.getsize(p)//1024}
sys.path.insert(0,B+"/build"); from m8_embutir import le
g,bi=le(B+"/export/envio/Leviata_Adulto.glb"); nodes=g["nodes"]; juntas=set(g["skins"][0]["joints"]); idx={nodes[i]["name"]:i for i in juntas}; filhos=lambda i:[c for c in nodes[i].get("children",[]) if c in juntas]
sys.path.insert(0,B+"/anim"); import mede; from motor import ponta,pele,HUB,SELA,OS
glbp=lambda p:[round(float(p[0]),2),round(float(p[2]),2),round(float(-p[1]),2)]                 # Blender -> GLB (+Z frente, +Y cima)
IMP={"Mordida":("dano","Cabeca"),"MordidaMov":("dano","Cabeca"),"CaudaGolpe":("dano","Cauda5"),"OndaTitanica":("dano","NadF3E"),"Emergir":("dano","Corpo")}
AGUA={"NadoParado":5.2,"Nado":5.2,"NadoRapido":5.0,"Respirar":5.2,"Atordoado":5.2,"Comer":5.2,"Descanso":5.6,"Morto":5.0}
FUNDO=("FundoParado","Fundo","FundoRapido"); REL=json.load(open(B+"/anim/relatorio.json")); C={}; D={}; [os.remove(x) for x in glob.glob(OUT+"/%s_*.rbxmx"%N_)]
for a in sorted(glob.glob(B+"/anim/json/*.json")):
    n=os.path.basename(a)[:-5]; d=json.load(open(a)); assert set(d["ossos"])==set(idx)-{"Raiz"},(n,set(d["ossos"])^set(idx))
    PASSO=2 if n in("NadoParado","FundoParado","Descanso","Morto","Atordoado","TerraParada") else 1; pc=d.get("parcial"); pr=3 if pc else 1 if d["loop"] else 2; v=gerar(a,n,pc,2 if n=="Morto" else pr); D[n]=v; ev=d["sincronizacao"]["eventos"]; e=dict(dur=v["dur"],loop=v["loop"],velocidade=d["velocidade"],prioridade=2 if n=="Morto" else pr,meio=d["meio"])
    if d.get("giro"): w=math.radians(abs(d["giro"])); e["giro_graus_s"]=d["giro"]; e["nota_giro"]="gire a raiz nesse ritmo; a 15 studs/s da raio de %.0f studs, a 7 studs/s da %.0f"%(15/w,7/w)
    if ev: e["eventos"]=ev
    if n in IMP: k,b=IMP[n]; e["impacto"]=ev[k]; q=min(d["quadros"]-1,int(ev[k]*30+.5)); X=mede.quadro(d,q); e["ponto_impacto"]=glbp(ponta(X,b) if b!="Corpo" else X[HUB][0]@np.array([0,-8.,0.])+X[HUB][1]); e["osso_impacto"]=b
    if n in("Montar_E","Montar_D","MontarAreia_E","MontarAreia_D","Desmontar_E","Desmontar_D","DesmontarAreia_E","DesmontarAreia_D"): q=int(1.1*30); X=mede.quadro(d,q); l="E" if n[-1]=="E" else "D"; e["ponta_da_rampa"]=glbp(ponta(X,"NadF3"+l)); e["assento_na_rampa"]=glbp(X[HUB][0]@SELA+X[HUB][1])
    if n in AGUA: e["linha_dagua_y"]=AGUA[n]
    if pc: e["parcial"]=pc
    if d.get("extra"): e["extra"]=d["extra"]
    C[n]=e
json.dump(D,open(OUT+"/duracoes.json","w"),indent=1)
def V(n):
    g,b=le(B+"/export/envio/Leviata_%s.glb"%n); R={}; js=g["skins"][0]["joints"]
    def acc(i): a=g["accessors"][i]; v=g["bufferViews"][a["bufferView"]]; t={5126:"<f4",5121:"u1",5123:"<u2",5125:"<u4"}[a["componentType"]]; k={"SCALAR":1,"VEC2":2,"VEC3":3,"VEC4":4}[a["type"]]; return np.frombuffer(b,t,a["count"]*k,v.get("byteOffset",0)+a.get("byteOffset",0)).reshape(-1,k)
    for m in g["meshes"]: p=m["primitives"][0]; q=acc(p["attributes"]["POSITION"]); j=acc(p["attributes"]["JOINTS_0"]); w=acc(p["attributes"]["WEIGHTS_0"]); R[m["name"]]=(q,np.array([g["nodes"][js[x]]["name"] for x in j[np.arange(len(j)),w.argmax(1)]]),g["accessors"][p["indices"]]["count"]//3)
    return R
FATOR={"Adulto":1.0,"PreAdulto":.78,"Jovem":.52,"Filhote":.30}; M={}; r2=lambda v:[round(float(x),2) for x in v]
for n,ft in FATOR.items():
    r=V(n); q=np.concatenate([r[k][0] for k in r if "Sela" not in k]); o=np.concatenate([r[k][1] for k in r if "Sela" not in k]); c=q[np.isin(o,["Corpo","Dorso1","Dorso2"])]; cb=q[o=="Cabeca"]; mb=q[o=="Mandibula"]; cd=q[np.isin(o,["Cauda5","LequeE","LequeD"])]; om=c[(c[:,2]>7)&(c[:,2]<12)&(abs(c[:,0])<2.5)]; nd=np.array([x.startswith("Nad") for x in o])
    M[n]=dict(fator=ft,triangulos={k:r[k][2] for k in r},comprimento=round(float(np.ptp(q[:,2])),2),comprimento_no_jogo=round(float(np.ptp(q[:,2]))*ft,1),altura_total_com_placas=round(float(q[:,1].max()),2),altura_do_dorso_na_sela=round(float(np.percentile(om[:,1],90)),2),meia_largura_do_corpo=round(float(abs(c[:,0]).max()),2),meia_largura_nadadeiras_abertas=round(float(abs(q[nd][:,0]).max()),2),meia_largura_leque=round(float(abs(cd[:,0]).max()),2),barriga_min_y=round(float(q[~nd][:,1].min()),3),focinho=r2([0,cb[cb[:,2].argmax()][1],cb[:,2].max()]),boca=r2([0,(mb[:,1].max()+cb[cb[:,2]>27][:,1].min())/2,cb[:,2].max()-2.2]),ponta_da_cauda=r2([0,cd[cd[:,2].argmin()][1],cd[:,2].min()]))
M["Adulto"]["assento"]=[0,9.9,9.35]; M["Adulto"]["olhos"]=[[2.9,8.2,23.0],[-2.9,8.2,23.0]]; M["Adulto"]["argolas_das_redeas"]=[[2.4,9.6,19.7],[-2.4,9.6,19.7]]
M["agua"]=dict(linha_dagua_y=AGUA,submerso="FundoParado/Fundo/FundoRapido: corpo todo submerso; teto da agua pelo menos 16 studs acima da raiz para nao sair a placa do dorso",nota="altura da superficie da agua medida a partir da raiz (barriga=0), no tamanho do adulto; multiplique pelo fator da idade",profundidade_minima_nado=11,profundidade_minima_Mergulhar=36)
M["giro"]=dict(raio_minimo_nado=25,raio_minimo_nado_rapido=57,raio_minimo_devagar=12,nota="com VirarE/VirarD a 34 graus/s: raio = velocidade / 0,593")
M["_nota"]="eixos do GLB: +Z frente, +Y cima, +X lado E do animal, 1 = 1 stud. As 4 idades estao no TAMANHO DO ADULTO (como o Bufalo): o jogo aplica o fator com ScaleTo. Fatores provisorios (iguais aos do Escorpiao)."
json.dump(dict(clipes=C,medidas=M),open(B+"/export/envio/clipes.json","w"),indent=1,ensure_ascii=False); print(len(C),"clipes",sum(v["kb"] for v in D.values()),"KB"); print(json.dumps(M,indent=None,ensure_ascii=False)); print({k:(v["impacto"],v["ponto_impacto"]) for k,v in C.items() if "impacto" in v})
