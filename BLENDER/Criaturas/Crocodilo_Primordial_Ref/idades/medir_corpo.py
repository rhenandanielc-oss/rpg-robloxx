"""Medidas por idade (studs do modelo, antes da escala do jogo) no Repouso, no espaco do pivo do jogo. Uso: blender -b -P medir_corpo.py"""
import bpy, os, json
import numpy as np
A=os.path.dirname(os.path.abspath(__file__)); R=os.path.dirname(A); O=os.path.join(A,"export_r1"); out={}
for n in ("Adulto","Filhote","Jovem","PreAdulto","Anciao"):
    bpy.ops.wm.open_mainfile(filepath=os.path.join(O,"CR_Croc_%s.blend"%n)); arm=bpy.data.objects["CR_Croc_Rig"]; me=bpy.data.objects["CR_Croc_LOW"]
    with bpy.data.libraries.load(os.path.join(R,"CR_Crocodilo_Anim_P1.blend")) as (s,d): d.actions=["Croc_Repouso","Croc_Andar"]
    act=d.actions[0]; arm.animation_data_create(); arm.animation_data.action=act
    if act.slots: arm.animation_data.action_slot=act.slots[0]
    bpy.context.scene.frame_set(int(act.frame_range[0])); dg=bpy.context.evaluated_depsgraph_get(); ev=me.evaluated_get(dg); m=ev.to_mesh(); co=np.array([v.co[:] for v in m.vertices]); ev.to_mesh_clear()
    pv=lambda c:[round(float(-c[0]-0.088),3),round(float(c[2]-2.89),3),round(float(c[1]),3)]
    b={k:pv(arm.pose.bones[k].head) for k in ("MaoD","MaoE","PeD","PeE","OlhoE","OlhoD","Mandibula","Cabeca","Cauda8","Coluna2","Pelve")}
    gi={g.index:g.name for g in me.vertex_groups}; dono=[max(v.groups,key=lambda g:g.weight) if v.groups else None for v in me.data.vertices]; dono=[gi[g.group] if g else "" for g in dono]
    sola={}
    for k in ("MaoD","MaoE","PeD","PeE"):
        c=co[[i for i,x in enumerate(dono) if x==k]]; c=c[c[:,2]<c[:,2].min()+0.5]; sola[k]=pv(c.mean(0))
    out[n]=dict(ossos=b,sola=sola,topo=round(float(co[:,2].max()),2),focinho=round(float(co[:,1].min()),2),cauda=round(float(co[:,1].max()),2),chao=round(float(co[:,2].min()),2),larg=round(float(np.ptp(co[np.array([x in("Pelve","Coluna1") for x in dono])][:,0])),2))
    print("MED",n,json.dumps(out[n]))
json.dump(out,open(os.path.join(O,"medidas_corpo.json"),"w"),indent=1)
