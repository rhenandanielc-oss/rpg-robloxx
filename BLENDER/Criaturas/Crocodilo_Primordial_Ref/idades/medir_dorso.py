import bpy, os, json
import numpy as np
A=os.path.dirname(os.path.abspath(__file__)); R=os.path.dirname(A); O=os.path.join(A,"export_r1")
for n in ("Adulto","Anciao"):
    bpy.ops.wm.open_mainfile(filepath=os.path.join(O,"CR_Croc_%s.blend"%n)); me=bpy.data.objects["CR_Croc_LOW"]
    co=np.array([v.co[:] for v in me.data.vertices]); 
    for y in (-7,-6.4,-5.8,-5.2):
        s=co[(abs(co[:,1]-y)<0.35)&(abs(co[:,0]+0.0)<0.9)]; print("DORSO",n,y,round(s[:,2].max(),2), "largura",round(np.ptp(co[abs(co[:,1]-y)<0.35][:,0]),2))
    print("OBJ",n,[(o.name,o.type) for o in bpy.data.objects])
