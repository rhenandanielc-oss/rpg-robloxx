# linha d'agua do nado e rampa: mede o dorso, o focinho e as patas de apoio nos clipes finais
import math
import sys,os; sys.argv=sys.argv[:sys.argv.index("--")]+["--","Adulto","medir","__nada__"]
exec(open("build/k9_quadros.py",encoding="utf-8").read())
dom=np.array(dom); D=np.isin(dom,["Coluna1","Coluna2","Quadril"]); F=np.isin(dom,["Cabeca","Mandibula","Labio_D","Labio_E"])&(np.array([v.co.y for v in corpo.data.vertices])<-13.8 if abs(corpo.matrix_world[2][2]-1)<.01 else True)
for n in("Nado","NadoParado"):
    d=carrega(n)
    for f in range(0,d["quadros"],d["quadros"]//8): aplica(d,f); C=malha(); q=C[D]; m=C[np.isin(dom,["Mandibula"])]; print("AGUA",n,f,"dorso topo por trecho",[round(float(q[(q[:,1]>a)&(q[:,1]<=a+3),2].max()),2) for a in(-3,0,3,6) if ((q[:,1]>a)&(q[:,1]<=a+3)).any()],"queixo min",round(float(m[:,2].min()),2),"mandibula media",round(float(m[:,2].mean()),2),"cauda",round(float(C[np.isin(dom,["Cauda1","Cauda2"]),2].max()),2))
for n,sg in(("SubirEncosta",1),("DescerEncosta",-1)):
    d=carrega(n); tg=math.tan(math.radians(20)) if "math" in globals() else .36397; L=[]
    for f in range(0,d["quadros"],3): aplica(d,f); C=malha(); L.append(min(float((C[g,2]-sg*tg*(-C[g,1])).min()) for g in G.values()))
    print("RAMPA",n,"distancia do chao (min por quadro)",np.round(L,2).tolist())
