import bpy, numpy as np
C=bpy.data.objects["Bufalo_Colossal"]; R=bpy.data.objects["Bufalo_Colossal_Rigidos"]
for o in (C,R):
    P=np.array([v.co for v in o.data.vertices]); n=len(P); pai=list(range(n))
    def f(i):
        while pai[i]!=i: pai[i]=pai[pai[i]]; i=pai[i]
        return i
    for e in o.data.edges: a,b=f(e.vertices[0]),f(e.vertices[1]); pai[a]=b
    # soldar por posicao
    d={}
    for i,p in enumerate(P): k=tuple(np.round(p,3)); d.setdefault(k,[]).append(i)
    for L in d.values():
        for i in L[1:]: a,b=f(L[0]),f(i); pai[a]=b
    G={}
    for i in range(n): G.setdefault(f(i),[]).append(i)
    nm={g.index:g.name for g in o.vertex_groups}
    for L in sorted(G.values(),key=len,reverse=True)[:14]:
        q=P[L]; w={}
        for i in L:
            for g in o.data.vertices[i].groups: w[nm[g.group]]=w.get(nm[g.group],0)+g.weight
        print("COMP",o.name[-8:],len(L),q.min(0).round(2),q.max(0).round(2),sorted(((k,round(v/len(L),2)) for k,v in w.items()),key=lambda x:-x[1])[:3])
    if o is C:
        m=(abs(P[:,0])>2.6)&(P[:,1]<-10)&(P[:,2]>8.5); print("C na zona dos chifres",m.sum(),P[m][:3])
