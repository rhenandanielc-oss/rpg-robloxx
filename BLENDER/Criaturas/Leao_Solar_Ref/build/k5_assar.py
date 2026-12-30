"""Movimentos do Leao -> JSON "no lugar" para o jogo (27/12). blender -b Leao_Solar_Ref_E5_clipes_r11.blend -P build/k5_assar.py
Junta os clipes aprovados (r11) com os novos (export/clipes/ger), tira o deslocamento/giro da Raiz (o jogo e que move o modelo) e grava export/clipes/json/*.json + export/clipes/info.json.
LADOS: no gerador D = x+ do Blender = ESQUERDA de verdade do leao. Aqui os nomes ficam pelo lado REAL do animal (E = esquerda dele), igual ao Bufalo."""
import os,sys,json
D=os.path.dirname(os.path.abspath(__file__)); BASE=os.path.dirname(D); P=os.path.join(D,"e5","e5_20_clipes.py"); s=open(P,encoding="utf-8").read()
m="# ------------------------------------------------------------------ simulacao de um clipe"; s=s.replace(m,"exec(open(r'%s',encoding='utf-8').read())\n"%os.path.join(D,"k5_novos.py")+m,1); s=s[:s.index("# ------------------------------------------------------------------ principal")]
SAI=os.path.join(BASE,"export","clipes","json"); os.makedirs(SAI,exist_ok=True); sys.argv=["b","--",os.path.join(BASE,"export","clipes","ger"),"nenhum","0"]; __file__=P; exec(compile(s,P,"exec"),globals())
for arq in("novos","morte"):
    with bpy.data.libraries.load(os.path.join(BASE,"export","clipes","ger",arq+".blend")) as (a,b): b.actions=[n for n in a.actions if n.startswith("Leao_J_")]
    for x in b.actions: x.use_fake_user=True
ALTO=["Pescoco1","Pescoco2","Cabeca","Mandibula","Lingua1","Lingua2","Orelha_D","Orelha_E","Palpebra_D","Palpebra_E","Labio_D","Labio_E"]+[b.name for b in BD if b.name.startswith("Juba_")]
PX=lambda k:[b+"_"+k for b in("Escapula","Umero","Antebraco","Mao","Dedos","Cotovelo_Aux","Punho_Aux")]
# nome no jogo: (acao, opcoes)   op: fps 15 (lento) | so (ossos) | de/ate (quadros) | fica (nao tira o deslocamento: vai e volta) | fim (so o ultimo quadro, laco)
T={"Repouso":("Repouso_Vigilante",dict(fps=15)),"RepousoRelaxado":("Repouso_Relaxado",dict(fps=15)),"OlharEmVolta":("J_OlharEmVolta",{}),"Farejar":("Observar_Farejar",{}),
 "Andar":("Andar",{}),"Trote":("Trote",{}),"Galope":("Corrida",{}),"Furtivo":("Aproximacao_Furtiva",{}),"RepousoParaAndar":("Repouso_para_Andar",{}),"AndarParaRepouso":("Andar_para_Repouso",{}),"AndarParaTrote":("Andar_para_Trote",{}),"TroteParaAndar":("Trote_para_Andar",{}),
 "TroteParaGalope":("Trote_para_Corrida",{}),"GalopeParaTrote":("Corrida_para_Trote",{}),"Arrancada":("Arrancada",{}),"Freada":("Frenagem",{}),"VirarE":("J_VirarX+",{}),"VirarD":("J_VirarX-",{}),"SubirEncosta":("Subir_Encosta",dict(dz=-1.83)),"DescerEncosta":("Descer_Encosta",dict(dz=2.75)),
 "Mordida":("J_Mordida",dict(fica=True)),"MordidaMov":("J_MordidaMov",dict(so=ALTO)),"PatadaE":("Patada_D",{}),"PatadaD":("Patada_E",{}),"PatadaEMov":("J_PatadaMovX+",dict(so=ALTO+PX("DD"))),"PatadaDMov":("J_PatadaMovX-",dict(so=ALTO+PX("DE"))),
 "Salto":("Bote",{}),"SaltoPreparo":("Bote",dict(de=1,ate=24)),"SaltoVoo":("Bote",dict(de=24,ate=51)),"SaltoPouso":("Bote",dict(de=51,ate=91)),"Pulo":("Pular_Obstaculo",{}),"GarraSolar":("J_GarraSolar",{}),"GarraSolarMov":("J_GarraSolarMov",dict(so=ALTO+PX("DE"))),
 "Rugido":("Rugido",{}),"RugidoMov":("J_RugidoMov",dict(so=ALTO)),"Rosnado":("Rosnado",{}),"Alerta":("Alerta_Ameaca",{}),"Ameaca":("Intimidacao",{}),"ReacaoGolpe":("J_ReacaoGolpe",{}),"ReacaoGolpeMov":("J_ReacaoGolpeMov",dict(so=ALTO)),"ReacaoGolpeE":("Reacao_Golpe_D",{}),"ReacaoGolpeD":("Reacao_Golpe_E",{}),
 "EsquivaE":("Esquiva_D",{}),"EsquivaD":("Esquiva_E",{}),"Cansado":("Fadiga_Recuperacao",{}),"Morte":("J_Morte",{}),"Morto":("J_Morte",dict(fim=True)),
 "Deitar":("Deitar",{}),"Deitado":("Descanso_Deitado",dict(fps=15)),"DeitadoParaDormir":("Deitado_para_Dormir",{}),"Dormir":("Dormir",dict(fps=15)),"DormirParaDeitado":("Dormir_para_Deitado",{}),"Levantar":("Levantar",{}),"Beber":("Beber",{}),"Comer":("Comer",{}),"LamberPata":("Lamber_Pata",{}),
 "Bocejar":("Bocejar",{}),"Espreguicar":("Espreguicar",{}),"Sentar":("Sentar",{}),"Sentado":("Sentado",dict(fps=15)),"LevantarSentado":("Levantar_Sentado",{}),"Sacudir":("J_Sacudir",{}),"Nado":("Nadar",{}),"NadoParado":("Nadar_Parado",{}),
 "Montar_E":("Montar_D",{}),"Montar_D":("Montar_E",{}),"Desmontar_E":("Desmontar_D",{}),"Desmontar_D":("Desmontar_E",{})}
inv=BD["Raiz"].matrix_local.to_3x3().inverted(); RZ=BD["Raiz"].matrix_local.to_3x3(); INFO={}
arm.animation_data_create()
def amostra(nome):
    act=bpy.data.actions["Leao_"+nome]; arm.animation_data.action=act
    try: arm.animation_data.action_slot=act.slots[0]
    except Exception: pass
    cl=CLIPES.get(nome); n=int(round(act.frame_range[1])); tr=simular(cl) if cl else None; out=[]
    for pb in PB: pb.rotation_quaternion=(1,0,0,0); pb.location=(0,0,0)
    for f in range(1,n+1):
        sc.frame_set(f); po={pb.name:(pb.rotation_quaternion.copy().normalized(),pb.location.copy()) for pb in PB}; rz=V((0,0,0)); yw=0.0
        if tr: q=tr[f-1]; rz,yw=V(q["raiz"]),q["yaw"]
        out.append((po,rz,yw))
    return out,(cl["loop"] if cl else False),cl
cache={}
for nome,(ac,op) in T.items():
    if ac not in cache: cache[ac]=amostra(ac)
    F,loop,cl=cache[ac]; de,ate=op.get("de",1),op.get("ate",len(F)); fs=list(range(de,ate+1)); passo=30//op.get("fps",30)
    if op.get("fim"): fs=[len(F)]*2; loop=True; passo=1
    if "de" in op: loop=False
    if passo>1: assert not loop or len(fs)%passo==0,(nome,len(fs)); fs=fs[::passo]
    os_={b:[] for b in(op.get("so") or [b.name for b in BD])}; ant={}; r0=F[de-1][1] if "de" in op else V((0,0,0)); av=[]
    for f in fs:
        po,rz,yw=F[f-1]
        for b in os_:
            q,l=po[b]; q,l=q.copy(),l.copy()
            if b=="Raiz":
                w=RZ@l
                if not op.get("fica"): w=qz(-yw)@(w-rz)
                w=w+V((0,0,op.get('dz',0)))                          # rampa: o chao passa no pe do modelo
                l=inv@w
                if abs(yw)>1e-6 and "Virar" not in nome: q=rot_local("Raiz",qz(-yw))@q
                if "Virar" in nome: q=Quaternion()
            if b in ant and ant[b].dot(q)<0: q=-q
            ant[b]=q; os_[b]+=[round(q.x,5),round(q.y,5),round(q.z,5),round(q.w,5),round(l.x,5),round(l.y,5),round(l.z,5)]
        av.append((round(-rz.y,3),round(rz.x,3)))
    fps=1 if op.get("fim") else 30//passo; ult=len(fs) if loop else len(fs)-1
    json.dump(dict(nome=nome,fps=fps,loop=loop,quadros=len(fs),duracao=round(ult/fps,4),ossos=os_),open(os.path.join(SAI,nome+".json"),"w"),separators=(",",":"))
    alt=[round((RZ@F[f-1][0]["Raiz"][1]).z-F[f-1][1].z,3) for f in fs]
    INFO[nome]=dict(acao=ac,dur=round(ult/fps,4),laco=loop,fps=fps,parcial=bool(op.get("so")),avanco=av,altura_raiz=alt)
    print("ASSADO",nome,ac,round(ult/fps,3),"laco" if loop else "",len(os_),"ossos")
json.dump(INFO,open(os.path.join(BASE,"export","clipes","info.json"),"w"))
arm.animation_data.action=bpy.data.actions["Leao_Repouso_Vigilante"]; sc.frame_set(1)
bpy.ops.wm.save_as_mainfile(filepath=os.path.join(BASE,"Leao_Solar_Ref_J_clipes_jogo.blend")); print("ASSAR_OK",len(INFO))
