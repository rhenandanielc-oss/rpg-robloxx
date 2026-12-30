"""Clipes JSON -> KeyframeSequence .rbxmx (conversao "bruta", topo RootPart, igual ao Bufalo) e clipes.json/medidas.  python build/m9_movimentos.py ; depois lune run build/m9_juntar.luau"""
import json, math, struct, glob, os, sys, numpy as np
B=os.path.dirname(os.path.dirname(os.path.abspath(__file__))); PARTE,CONV="RootPart","bruta"; OUT=os.path.join(B,"export","clipes"); os.makedirs(OUT,exist_ok=True); N_="Lagarto"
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
g,bi=le(B+"/export/envio/Lagarto_Adulto.glb"); nodes=g["nodes"]; juntas=set(g["skins"][0]["joints"]); idx={nodes[i]["name"]:i for i in juntas}; filhos=lambda i:[c for c in nodes[i].get("children",[]) if c in juntas]
FR=["Pescoco1","Pescoco2","Cabeca","Mandibula","PalpebraE","PalpebraD"]; PARC={"MordidaMov":FR+["CristaPescoco"],"DisparoMov":FR+["CristaPescoco","CristaPeito","CristaQuadril"],"ReacaoGolpeMov":FR+["CristaPescoco","CristaPeito"]}
REL=json.load(open(B+"/anim/relatorio.json")); C={}; D={}
[os.remove(x) for x in glob.glob(OUT+"/Lagarto_*.rbxmx")]
LENTO=("Repouso","RepousoAlerta","Deitado","Dormir","TomarSol","Atordoado","EscalarParado","NadoParado","LamberCristal","CocarPedra","Comer","Beber")
for a in sorted(glob.glob(B+"/anim/json/*.json")):
    n=os.path.basename(a)[:-5]; d=json.load(open(a)); assert set(d["ossos"])==set(idx)-{"Raiz"},(n,set(d["ossos"])^set(idx))
    PASSO=2 if n in LENTO else 1; pr=1 if d["loop"] else 2; pr=3 if n in PARC else pr
    k,v=gerar(a,n,PARC.get(n),1.0,2 if n=="Morto" else pr); D[n]=v; ev=d["sincronizacao"]["eventos"]; agua=n.startswith("Nado"); e=dict(dur=v["dur"],loop=v["loop"],prioridade=pr); e["velocidade_agua" if agua else "velocidade_parede" if REL[n].get("parede") else "velocidade"]=d["velocidade"]
    if REL[n].get("giro"): e["giro_graus_s"]=REL[n]["giro"]
    if REL[n].get("varre"): e["varre_graus"]=REL[n]["varre"]
    if ev: e["eventos"]=ev
    if "dano" in ev:
        p=REL[n]["pontos"]["dano"]; e["impacto"]=ev["dano"]; e["ponto_impacto"]={"Cauda8":p["cauda"]} if n=="GolpeCauda" else {"Cabeca":p["boca"]}
        if n=="GolpeCauda": e["raio_cauda"]=round(math.hypot(p["cauda"][0],p["cauda"][2]-2.7),1); e["centro_giro"]=[0,0,2.7]
    if n in PARC: e["parcial"]=PARC[n]
    C[n]=e
json.dump(D,open(OUT+"/duracoes.json","w"),indent=1)
def V(n):
    g,b=le(B+"/export/envio/Lagarto_%s.glb"%n); R={}; js=g["skins"][0]["joints"]
    def acc(i): a=g["accessors"][i]; v=g["bufferViews"][a["bufferView"]]; t={5126:"<f4",5121:"u1",5123:"<u2",5125:"<u4"}[a["componentType"]]; k={"SCALAR":1,"VEC2":2,"VEC3":3,"VEC4":4}[a["type"]]; return np.frombuffer(b,t,a["count"]*k,v.get("byteOffset",0)+a.get("byteOffset",0)).reshape(-1,k)
    for m in g["meshes"]:
        p=m["primitives"][0]; q=acc(p["attributes"]["POSITION"]); j=acc(p["attributes"]["JOINTS_0"]); w=acc(p["attributes"]["WEIGHTS_0"]); o=[g["nodes"][js[x]]["name"] for x in j[np.arange(len(j)),w.argmax(1)]]; R[m["name"]]=(q,np.array(o),g["accessors"][p["indices"]]["count"]//3)
    return R
FATOR={"Adulto":1.0,"PreAdulto":.78,"Jovem":.52,"Filhote":.30}; M={}
for n,f_ in FATOR.items():
    r=V(n); q,o,_=r["Lagarto_Corpo"]; qc=r["Lagarto_Cristais"][0]; tt=np.concatenate([q,qc]); r1=lambda x:round(float(x),2); r2=lambda v:[r1(x) for x in v]; Z=q[:,2]; Y=q[:,1]; X=q[:,0]; dz=(abs(X)<.5)&(Z>0)&(Z<1.2); om=(abs(X)<1.6)&(Z>4)&(Z<6.5); ca=q[o=="Cabeca"]; ma=q[o=="Mandibula"]
    M[n]=dict(fator=f_,triangulos={k:r[k][2] for k in r},comprimento=r1(np.ptp(tt[:,2])),altura_total=r1(tt[:,1].max()),altura_dorso_sela=r1(np.percentile(Y[dz],99)),altura_ombro=r1(np.percentile(Y[om],99)),altura_barriga=r1(Y[(abs(X)<1)&(Z<3)&(Z>-3)&(Y>1)].min()),meia_largura_tronco=r1(np.percentile(abs(X[(Z<3)&(Z>1)&(Y>2)]),99)),meia_largura_total=r1(abs(tt[:,0]).max()),min_y=round(float(tt[:,1].min()),3),focinho=r2(ca[ca[:,2].argmax()]),boca=[0,r1((ma[:,1].max()+ma[:,1].min())/2),r1(ma[:,2].max()-.15)],centro_cabeca=r2((ca.max(0)+ca.min(0))/2*np.array([0,1,1])),ponta_cauda=r2(tt[tt[:,2].argmin()]))
M["Adulto"]["assento"]=[0,6.26,.45]; M["Adulto"]["osso_do_assento"]="Coluna1"
M["_nota"]="eixos do GLB: +Z frente, +Y cima, +X lado E do animal. As 4 idades estao no TAMANHO DO ADULTO: o jogo aplica o fator. Pontos na pose de descanso; ponto_impacto na pose do golpe."
NOTAS=dict(parede="Escalar e EscalarParado: o chao do clipe e a parede. O jogo gira o corpo todo (raiz) para a parede; a barriga fica a ~0,7 stud dela.",GolpeCauda="o bicho gira 360 graus no lugar dentro do clipe (a raiz nao gira) em volta de centro_giro; a cauda passa na frente em dano; use a janela comeca..termina para acertar em volta.",Virar="laco: o jogo gira a raiz na velocidade giro_graus_s.",Disparo="arrepia = cristais sobem; dano = instante do tiro; o feixe sai dos cristais do dorso/ombro e segue a cabeca.",cavaleiro="pernas abertas e joelho para a frente (joelho ~1,25 e pe ~1,35 stud a frente do assento, pe a 2,35 do centro): na corrida a coxa do bicho passa perto da canela.",filhote="na cor lendaria usar as mesmas T_lend_cor/T_lend_brilho: o UV e igual em todas as idades.",Montar="sobe = o cavaleiro senta; desce = o cavaleiro sai.",Deitar="Deitar termina na pose de Deitado; Levantar comeca nela. Dormir e TomarSol tem pose propria: entrar com mistura de ~0,5 s.",TomarSol="tocar em cima da pedra: barriga no zero.")
json.dump(dict(clipes=C,medidas=M,notas=NOTAS),open(B+"/export/envio/clipes.json","w"),indent=1); print(len(C),"clipes",sum(v["kb"] for v in D.values()),"KB"); print(json.dumps(M,indent=None))
