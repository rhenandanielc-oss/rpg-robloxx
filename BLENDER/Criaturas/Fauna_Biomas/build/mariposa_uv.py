import bpy, os, json
C=bpy.data.objects['Corpo']; me=C.data; nm=[g.name for g in C.vertex_groups]; uv=me.uv_layers.active.data; T=[]
print('GRUPOS',nm)
for p in me.polygons:
    n=[max(me.vertices[v].groups,key=lambda g:g.weight).group for v in p.vertices]
    if sum(nm[i].startswith('Asa') for i in n)>=2: T.append([tuple(uv[l].uv) for l in p.loop_indices])
json.dump(T,open('review/q/asa_uv.json','w')); print('ASA',len(T),'de',len(me.polygons))
