# Inspecao para o jogo (27/12): pecas soltas da malha rigida (chifres, cascos, olhos), ossos que pegam cada uma e alturas do corpo. So leitura.
import bpy
from collections import defaultdict
sc=bpy.context.scene
for o in sc.objects: print("OBJ",o.name,o.type,len(o.data.vertices) if o.type=="MESH" else "",[round(x,2) for x in o.dimensions],o.parent and o.parent.name)
A=[o for o in sc.objects if o.type=="ARMATURE"][0]
for b in A.data.bones: print("OSSO",b.name,b.parent and b.parent.name,[round(x,2) for x in b.head_local],[round(x,2) for x in b.tail_local])
for o in sc.objects:
    if o.type!="MESH" or "igid" not in o.name: continue
    me=o.data; pai=list(range(len(me.vertices)))
    def ac(i):
        while pai[i]!=i: pai[i]=pai[pai[i]]; i=pai[i]
        return i
    for e in me.edges:
        a,b=ac(e.vertices[0]),ac(e.vertices[1])
        if a!=b: pai[a]=b
    G=defaultdict(list)
    for i in range(len(pai)): G[ac(i)].append(i)
    nm={g.index:g.name for g in o.vertex_groups}
    for r,L in sorted(G.items(),key=lambda x:-len(x[1]))[:40]:
        P=[me.vertices[i].co for i in L]; w=defaultdict(float)
        for i in L:
            for g in me.vertices[i].groups: w[nm[g.group]]+=g.weight
        print("PECA",len(L),"min",[round(min(p[k] for p in P),2) for k in range(3)],"max",[round(max(p[k] for p in P),2) for k in range(3)],sorted(((round(v/len(L),2),k) for k,v in w.items()),reverse=True)[:3])
print("IMAGENS",[(i.name,tuple(i.size)) for i in bpy.data.images])
