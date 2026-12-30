"""JSON do k5_assar -> KeyframeSequence .rbxmx na MESMA convencao do Bufalo (bruta, pose do topo RootPart). python build/k5_rbxmx.py ; depois lune run build/k5_juntar.luau"""
import json, math, struct, glob, os
B=os.path.dirname(os.path.dirname(os.path.abspath(__file__))); E=B+"/export/clipes/json/"; OUT=B+"/export/clipes/rbxmx/"; os.makedirs(OUT,exist_ok=True)
for a in glob.glob(OUT+"*.rbxmx"): os.remove(a)
raw=open(B+"/export/envio/Leao_Adulto.glb","rb").read(); g=json.loads(raw[20:20+struct.unpack("<I",raw[12:16])[0]]); nodes=g["nodes"]; J=set(g["skins"][0]["joints"]); idx={nodes[i]["name"]:i for i in J}; filhos=lambda i:[c for c in nodes[i].get("children",[]) if c in J]
f=lambda v:"0" if abs(v)<5e-6 else ("%.5f"%v).rstrip("0").rstrip("."); NM=["X","Y","Z","R00","R01","R02","R10","R11","R12","R20","R21","R22"]; INFO=json.load(open(B+"/export/clipes/info.json")); D={}
GOLPE={"Mordida","PatadaE","PatadaD","Salto","SaltoPreparo","SaltoVoo","SaltoPouso","GarraSolar","Rugido","ReacaoGolpe","ReacaoGolpeE","ReacaoGolpeD","EsquivaE","EsquivaD","Morte","Morto"}
for nome,inf in INFO.items():
    d=json.load(open(E+nome+".json")); fps,Q,loop,O=d["fps"],d["quadros"],d["loop"],d["ossos"]; n=[0]; prio=3 if inf["parcial"] else 2 if nome in GOLPE else 1 if not loop else 1
    if not loop and not inf["parcial"]: prio=2
    def ref(): n[0]+=1; return "R%d"%n[0]
    def cf(b,i):
        x,y,z,w,tx,ty,tz=O[b][i*7:i*7+7]; k=math.sqrt(x*x+y*y+z*z+w*w); x,y,z,w=x/k,y/k,z/k,w/k
        return [tx,ty,tz,1-2*(y*y+z*z),2*(x*y-z*w),2*(x*z+y*w),2*(x*y+z*w),1-2*(x*x+z*z),2*(y*z-x*w),2*(x*z-y*w),2*(y*z+x*w),1-2*(x*x+y*y)]
    def pose(j,i):
        b=nodes[j]["name"]; fs="".join(pose(c,i) for c in filhos(j)); tem=b in O
        if not tem and not fs: return ""
        c='<CoordinateFrame name="CFrame">%s</CoordinateFrame>'%"".join("<%s>%s</%s>"%(k,f(v),k) for k,v in zip(NM,cf(b,i))) if tem else ""
        return '<Item class="Pose" referent="%s"><Properties><string name="Name">%s</string><float name="Weight">%d</float>%s</Properties>%s</Item>'%(ref(),b,1 if tem else 0,c,fs)
    ult=Q if loop else Q-1
    x=['<roblox version="4"><Item class="KeyframeSequence" referent="S"><Properties><string name="Name">Leao_%s</string><bool name="Loop">%s</bool><token name="Priority">%d</token></Properties>'%(nome,"true" if loop else "false",prio)]
    for q in range(ult+1): x.append('<Item class="Keyframe" referent="%s"><Properties><string name="Name">Keyframe</string><float name="Time">%s</float></Properties><Item class="Pose" referent="%s"><Properties><string name="Name">RootPart</string><float name="Weight">0</float></Properties>%s</Item></Item>'%(ref(),"%.6f"%(q/fps),ref(),pose(idx["Raiz"],q%Q)))
    x.append("</Item></roblox>"); open(OUT+"Leao_%s.rbxmx"%nome,"w",encoding="utf-8",newline="\n").write("".join(x)); D[nome]=dict(dur=round(ult/fps,4),loop=loop)
json.dump(D,open(B+"/export/clipes/duracoes.json","w"),indent=1); print(len(D),"movimentos")
