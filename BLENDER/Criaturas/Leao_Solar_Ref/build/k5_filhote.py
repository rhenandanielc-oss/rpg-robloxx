"""O tronco do filhote e mais curto: sentado e deitado o peito descia e as patas da frente entravam no chao. Aqui saem versoes <Nome>_Filhote desses movimentos:
a coluna sobe o peito o tanto que falta e a escapula e o pescoco devolvem o angulo (pata e cabeca continuam na mesma direcao). O resto do movimento e identico.
blender -b --factory-startup -P build/k5_filhote.py --   (depois k5_rbxmx.py e k5_juntar.luau)"""
import sys; _t=["Sentar","Sentado","LevantarSentado","Deitar","Deitado","DeitadoParaDormir","Dormir","DormirParaDeitado","Levantar","LamberPata"]
sys.argv=sys.argv[:1]+["--","Filhote","medir","__nada__"]; exec(open("build/k9_quadros.py",encoding="utf-8").read())
from mathutils import Matrix
G={p:G[p] for p in("DD","DE")}; info=json.load(open("export/clipes/info.json")); ORD=["Coluna1","Coluna2","Peito","Pescoco1","Pescoco2","Escapula_DD","Escapula_DE"]; EIXO=V((1,0,0))
def gira(b,a):                                                                       # gira o osso em volta do eixo lateral do mundo, na propria junta
    M=arm.matrix_world@PB[b].matrix; h=M.translation.copy(); PB[b].matrix=arm.matrix_world.inverted()@(Matrix.Translation(h)@Matrix.Rotation(a,4,EIXO)@Matrix.Translation(-h)@M); bpy.context.view_layer.update()
def corrige(d,f,a):
    aplica(d,f)
    for b,k in(("Coluna1",.4),("Coluna2",.35),("Peito",.25),("Pescoco1",-.55),("Pescoco2",-.45),("Escapula_DD",-1),("Escapula_DE",-1)): gira(b,a*k)
def altura(): return min((arm.matrix_world@PB[b].head).z for b in("Mao_DD","Mao_DE"))
def suave(x,laco):
    k=np.exp(-(np.arange(-5,6)/2.2)**2); k/=k.sum(); return np.convolve(np.concatenate([x[-5:],x,x[:5]]) if laco else np.pad(x,5,"edge"),k,"valid")
for n in _t:
    d=carrega(n); Q=d["quadros"]; s=np.zeros(Q)
    for f in range(Q): aplica(d,f); C=malha(); s[f]=max(0,-min(C[g,2].min() for g in G.values())-.03)
    s=suave(s,d["loop"])
    A_=[]; novo={b:[] for b in ORD}
    for f in range(Q):
        aplica(d,f); h0=altura(); a=0.0
        if s[f]>.01:
            a=-s[f]/8.5
            for _ in range(4): corrige(d,f,a); e=altura()-h0; a*=s[f]/max(e,.05) if e>0 else -1
            corrige(d,f,a)
        A_.append(math.degrees(a) if "math" in globals() else a*57.3)
        for b in ORD: q=PB[b].matrix_basis.to_quaternion(); t=PB[b].matrix_basis.translation; novo[b]+=[q.x,q.y,q.z,q.w,t.x,t.y,t.z]
    for b in ORD:                                                                    # mesmo sinal de quadro para quadro
        z=np.array(novo[b]).reshape(-1,7)
        for i in range(1,len(z)):
            if (z[i,:4]*z[i-1,:4]).sum()<0: z[i,:4]*=-1
        d["ossos"][b]=[round(float(x),6) for x in z.reshape(-1)]
    d["nome"]=n+"_Filhote"; json.dump(d,open("export/clipes/json/%s_Filhote.json"%n,"w")); info[n+"_Filhote"]=dict(info[n],acao=info[n]["acao"]+" (filhote)"); C=[]
    for f in range(0,Q,max(1,Q//12)): aplica(d,f); c=malha(); C.append([c[g,2].min() for g in G.values()]+[c[:,2].min()])
    C=np.array(C); print("FILHOTE %-18s sobe ate %.2f  giro %.1f graus  patas da frente %.2f a %.2f  minimo do corpo %.2f"%(n,s.max(),min(A_),C[:,:2].min(),C[:,:2].max(),C[:,2].min()))
json.dump(info,open("export/clipes/info.json","w")); print("FILHOTE_OK")
