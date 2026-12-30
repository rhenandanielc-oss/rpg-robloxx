"""Clipes JSON -> KeyframeSequence .rbxmx (mesma conversao "bruta" do Basilisco) + texturas 1024 + clipes.json e fichas.json.  python build/clipes_rbxmx.py nome ..."""
import json, math, struct, glob, os, sys
from PIL import Image
B=os.path.dirname(os.path.dirname(os.path.abspath(__file__))); PARTE,CONV="RootPart","bruta"; OUT=os.path.join(B,"export","clipes"); os.makedirs(OUT,exist_ok=True); os.makedirs(B+"/export/tex",exist_ok=True)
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

JC,JF=B+"/export/clipes.json",B+"/export/fichas.json"; TC=json.load(open(JC)) if os.path.exists(JC) else {}; TF=json.load(open(JF)) if os.path.exists(JF) else {}
for N_ in sys.argv[1:]:
    raw=open(B+"/export/%s.glb"%N_,"rb").read(); g=json.loads(raw[20:20+struct.unpack("<I",raw[12:16])[0]]); nodes=g["nodes"]; juntas=set(g["skins"][0]["joints"]); idx={nodes[i]["name"]:i for i in juntas}; filhos=lambda i:[c for c in nodes[i].get("children",[]) if c in juntas]; assert "Raiz" in idx and not any(m.get("name")!="Corpo" for m in g["meshes"]),[m.get("name") for m in g["meshes"]]
    [os.remove(x) for x in glob.glob(OUT+"/%s_*.rbxmx"%N_) if N_.endswith("_voo") or not os.path.basename(x)[len(N_)+1:].startswith(("voo_","brejo_"))]; TC[N_]={}
    for a in sorted(glob.glob(B+"/clipes/%s_*.json"%N_)):
        nome=os.path.basename(a)[len(N_)+1:-5]
        if nome.startswith(("voo_","brejo_")): continue
        d=json.load(open(a)); PASSO=2 if nome in("Parado","Comer","Alerta","Planar") or d["quadros"]>100 else 10**6 if nome=="Morto" else 1
        k,v=gerar(a,nome,None,1.0,1 if d["loop"] else 2); TC[N_][k]=dict(dur=v["dur"],loop=v["loop"],vel=d["velocidade"],kb=v["kb"],eventos=(d.get("sincronizacao") or {}).get("eventos") or {},**({"origem":d["origem"]} if "origem" in d else {}))
    if os.path.exists(B+"/modelo/%s/T_base_color.png"%N_):
        for a,c in (("base_color","cor"),("normal","normal"),("roughness","rug")):
            im=Image.open(B+"/modelo/%s/T_%s.png"%(N_,a)).convert("RGB" if c!="rug" else "L"); im.resize((1024,1024),Image.LANCZOS).save(B+"/export/tex/T_%s_%s.png"%(N_,c),optimize=True)
    TF.update(json.load(open(B+"/review/q/ficha_%s.json"%N_))); TF[N_]["ossos"]=len(TF[N_]["ossos"]) if isinstance(TF[N_]["ossos"],list) else TF[N_]["ossos"]
    print(N_,"clipes",len(TC[N_]),"kb",sum(c["kb"] for c in TC[N_].values()),"vel",{k:c["vel"] for k,c in TC[N_].items() if c["vel"]})
json.dump(TC,open(JC,"w"),indent=1); json.dump(TF,open(JF,"w"),indent=1)
