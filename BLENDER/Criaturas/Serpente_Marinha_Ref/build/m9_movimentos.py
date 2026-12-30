"""Clipes JSON -> KeyframeSequence .rbxmx (conversao "bruta", topo RootPart, igual ao Bufalo) e clipes.json/medidas.  python build/m9_movimentos.py ; depois lune run build/m9_juntar.luau"""
import json, math, struct, glob, os, sys, numpy as np
B=os.path.dirname(os.path.dirname(os.path.abspath(__file__))); PARTE,CONV="RootPart","bruta"; OUT=os.path.join(B,"export","clipes"); os.makedirs(OUT,exist_ok=True); N_="Serpente"
PAD=[0,0,0,1,0,0,0]; f=lambda v:"0" if abs(v)<5e-6 else ("%.5f"%v).rstrip("0").rstrip(".")
PASSO=1
def quais(ult):
    q=list(range(0,ult+1,PASSO)); return q if q[-1]==ult else q+[ult]
def gerar(arq, nome, so=None, ganho=1.0, prio=2, fim=False):
    d = json.load(open(arq, encoding="utf-8"))
    if fim: d.update(ossos={b: a[-7:] * 2 for b, a in d["ossos"].items()}, quadros=2, fps=1, loop=True, sincronizacao={})
    fps, Q, loop = d["fps"], d["quadros"], bool(d["loop"]); so_q = d.get('so_q'); O = {b: a for b, a in d["ossos"].items() if not so or b in so}
    n = [0]
    def ref(): n[0] += 1; return "R%d" % n[0]
    def cf(b, i):
        qx, qy, qz, qw, tx, ty, tz = O[b][i * 7:i * 7 + 7]
        if ganho != 1.0: qx, qy, qz = qx * ganho, qy * ganho, qz * ganho; qw = math.copysign(math.sqrt(max(0.0, 1 - qx * qx - qy * qy - qz * qz)), qw)
        if CONV == "giro180y": qx, qz, tx, tz = -qx, -qz, -tx, -tz
        k = math.sqrt(qx * qx + qy * qy + qz * qz + qw * qw); qx, qy, qz, qw = qx / k, qy / k, qz / k, qw / k
        return [tx, ty, tz, 1 - 2 * (qy * qy + qz * qz), 2 * (qx * qy - qz * qw), 2 * (qx * qz + qy * qw), 2 * (qx * qy + qz * qw), 1 - 2 * (qx * qx + qz * qz), 2 * (qy * qz - qx * qw), 2 * (qx * qz - qy * qw), 2 * (qy * qz + qx * qw), 1 - 2 * (qx * qx + qy * qy)]
    NM = ["X", "Y", "Z", "R00", "R01", "R02", "R10", "R11", "R12", "R20", "R21", "R22"]
    def pose(j, i):
        b = nodes[j]["name"]; fs = "".join(pose(c, i) for c in filhos(j)); tem = b in O
        if not tem and not fs: return ""
        c = '<CoordinateFrame name="CFrame">%s</CoordinateFrame>' % "".join("<%s>%s</%s>" % (k, f(v), k) for k, v in zip(NM, cf(b, i))) if tem else ""
        return '<Item class="Pose" referent="%s"><Properties><string name="Name">%s</string><float name="Weight">%d</float>%s</Properties>%s</Item>' % (ref(), b, 1 if tem else 0, c, fs)
    ult = Q if loop else Q - 1; ev = {}
    for e, t in ((d.get("sincronizacao") or {}).get("eventos") or {}).items(): ev.setdefault(min(ult, int(t * fps + 0.5)), []).append(e)
    x = ['<roblox version="4"><Item class="KeyframeSequence" referent="S"><Properties><string name="Name">%s</string><bool name="Loop">%s</bool><token name="Priority">%d</token></Properties>' % (N_+"_"+nome, "true" if loop else "false", prio)]
    for q in quais(ult):
        x.append('<Item class="Keyframe" referent="%s"><Properties><string name="Name">Keyframe</string><float name="Time">%s</float></Properties><Item class="Pose" referent="%s"><Properties><string name="Name">%s</string><float name="Weight">0</float></Properties>%s</Item>%s</Item>' % (ref(), "%.6f" % (q / fps), ref(), PARTE, pose(idx["Raiz"], q % Q), "".join('<Item class="KeyframeMarker" referent="%s"><Properties><string name="Name">%s</string><string name="Value"></string></Properties></Item>' % (ref(), e) for e in ev.get(q, []))))
    x.append("</Item></roblox>"); p = os.path.join(OUT, "%s_%s.rbxmx" % (N_, nome)); open(p, "w", encoding="utf-8", newline="\n").write("".join(x)); return nome, {"dur": round(ult / fps, 4), "loop": loop, "kb": os.path.getsize(p) // 1024}


sys.path.insert(0,B+"/build"); from m8_embutir import le
g,bi=le(B+"/export/envio/Serpente_Adulto.glb"); nodes=g["nodes"]; juntas=set(g["skins"][0]["joints"]); idx={nodes[i]["name"]:i for i in juntas}; filhos=lambda i:[c for c in nodes[i].get("children",[]) if c in juntas]
FR=["Pescoco%d"%i for i in range(1,7)]+["Cabeca","Mandibula","Lingua","LequeNucaA","LequeNucaB","CristaCabeca","BochechaE","BochechaD","BarbilhaoE","BarbilhaoD","BarbilhaoPontaE","BarbilhaoPontaD"]
PARC={"MordidaMov":FR,"ReacaoGolpeMov":FR}; glb=lambda p:[round(p[0],2),round(p[2],2),round(-p[1],2)]
AGUA={"NadoParado":"superficie","Nado":"superficie","NadoRapido":"superficie","MordidaMov":"superficie ou terra","FundoParado":"submersa","Fundo":"submersa","FundoRapido":"submersa","Mergulhar":"da superficie para o fundo","Emergir":"do fundo para a superficie","Investida":"submersa","InvestidaFim":"do fundo para fora da agua"}
REL=json.load(open(B+"/anim/relatorio.json")); C={}; D={}
[os.remove(x) for x in glob.glob(OUT+"/Serpente_*.rbxmx")]
for a in sorted(glob.glob(B+"/anim/json/*.json")):
    n=os.path.basename(a)[:-5]; d=json.load(open(a)); assert set(d["ossos"])==set(idx)-{"Raiz"},(n,set(d["ossos"])^set(idx))
    PASSO=2 if n in("TerraParada","NadoParado","FundoParado","Comer","Enrolada","Atordoado","Morto") else 1
    pr=1 if d["loop"] else 2; pr=3 if n in PARC else pr
    k,v=gerar(a,n,PARC.get(n),1.0,2 if n in("Morto","EspiralAperta","Investida") else pr); D[n]=v; ev=d["sincronizacao"]["eventos"]; e=dict(dur=v["dur"],loop=v["loop"],velocidade=d["velocidade"],prioridade=pr); r=REL[n]
    if ev: e["eventos"]=ev
    if "dano" in ev or "agarra" in ev or "onda" in ev: e["impacto"]=ev.get("dano",ev.get("agarra",ev.get("onda")))
    if r.get("boca"): e["ponto_impacto"]=glb(r["boca"])
    if n in PARC: e["parcial"]=PARC[n]
    p=r["pontos"]; e["pontos"]={k:(glb(x) if isinstance(x,list) else x) for k,x in p.items()}
    if n in AGUA:
        w=2.40; e["agua"]=dict(onde=AGUA[n],linha_dagua_acima_da_Raiz=w if n not in("FundoParado","Fundo","FundoRapido","Investida") else None,dorso_no_assento_acima_da_linha=round(p["dorso_no_assento"]-w,2) if "submersa"!=AGUA[n] else None,focinho_acima_da_linha=round(p["focinho"][2]-w,2) if "submersa"!=AGUA[n] else None,ponto_mais_baixo_abaixo_da_Raiz=p["baixo"])
    C[n]=e
C["EspiralEntra"]["ponto_impacto"]=[0,2.5,11.0]; C["Correnteza"]["ponto_impacto"]=[0,2.5,-14]; C["Correnteza"]["obs"]="a cauda varre de um lado ao outro atras/ao lado do corpo, raio ~24 studs a partir da Raiz"
json.dump(D,open(OUT+"/duracoes.json","w"),indent=1)
def V(n):
    g,b=le(B+"/export/envio/Serpente_%s.glb"%n); R={}; js=g["skins"][0]["joints"]
    def acc(i): a=g["accessors"][i]; v=g["bufferViews"][a["bufferView"]]; t={5126:"<f4",5121:"u1",5123:"<u2",5125:"<u4"}[a["componentType"]]; k={"SCALAR":1,"VEC2":2,"VEC3":3,"VEC4":4}[a["type"]]; return np.frombuffer(b,t,a["count"]*k,v.get("byteOffset",0)+a.get("byteOffset",0)).reshape(-1,k)
    for m in g["meshes"]:
        p=m["primitives"][0]; q=acc(p["attributes"]["POSITION"]); j=acc(p["attributes"]["JOINTS_0"]); w=acc(p["attributes"]["WEIGHTS_0"]); o=[g["nodes"][js[x]]["name"] for x in j[np.arange(len(j)),w.argmax(1)]]; R[m["name"]]=(q,np.array(o),g["accessors"][p["indices"]]["count"]//3)
    return R
FATOR={"Adulto":1.0,"PreAdulto":.78,"Jovem":.52,"Filhote":.30}; M={}
for n,f in FATOR.items():
    r=V(n); q=np.concatenate([r[k][0] for k in r if "Sela" not in k]); r2=lambda v:[round(float(x),2) for x in v]; c=r["Serpente_Marinha"][0]; s=c[(abs(c[:,2]+.5)<.4)]; ca=c[c[:,2]>8.6]; M[n]=dict(fator=f,triangulos={k:r[k][2] for k in r},comprimento_total=round(float(np.ptp(q[:,2])),2),altura_total_com_cristas=round(float(q[:,1].max()),2),altura_dorso_no_assento=round(float(s[:,1].max()),2),meia_largura_corpo=round(float(abs(c[c[:,2]<7][:,0]).max()),2),meia_largura_cabeca=round(float(abs(ca[:,0]).max()),2),meia_largura_com_nadadeiras=round(float(abs(q[:,0]).max()),2),barriga_min_y=round(float(c[:,1].min()),3),leques_min_y=round(float(q[:,1].min()),2),focinho=r2(c[c[:,2].argmax()]),ponta_cauda=r2(q[q[:,2].argmin()]))
M["Adulto"].update(assento=[0,3.45,-.5],boca=[0,1.27,11.9],altura_eixo_do_corpo=1.68)
M["_nota"]="eixos do GLB: +Z frente, +Y cima, +X lado E do animal. As 4 idades estao no TAMANHO DO ADULTO: o jogo aplica o fator com ScaleTo. Os pontos dos clipes sao em relacao a Raiz (RootPart), que fica no chao, embaixo do assento."
M["espiral"]=dict(centro_do_alvo=[0,0,11.0],raio_do_alvo=1.5,altura_da_pilha=6.2,voltas="1,8 volta (corpo + pescoco); visto de cima, horario",obs="a Raiz fica parada: durante a espiral o corpo inteiro (e o assento) vai para cima do alvo, 11 studs a frente da Raiz")
M["ninho"]=dict(centro=[round(-6.06,2),0,0],raio_livre=4.4,obs="em Enrolada o ninho fica do lado D da Raiz")
M["agua"]=dict(linha_dagua_acima_da_Raiz=2.40,obs="na superficie ponha a Raiz 2,40 studs abaixo da linha d'agua. Mergulhar/Emergir so fazem a curva do corpo: quem desce/sobe a Raiz e o jogo")
json.dump(dict(clipes=C,medidas=M),open(B+"/export/envio/clipes.json","w"),indent=1); print(len(C),"clipes",sum(v["kb"] for v in D.values()),"KB"); print(json.dumps(M,indent=None))
