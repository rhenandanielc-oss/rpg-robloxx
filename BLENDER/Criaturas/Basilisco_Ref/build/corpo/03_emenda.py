import random
random.seed(5); X=(1,0,0); Yy=(0,1,0); Z=(0,0,1); xw=lambda x:(x-300)*.0424
def alisa(vs):
    def f():
        pincel("alisar",px(.9),.9)
        for _ in range(5):
            for l in vs: traco(l,8)
    agora(f)
C=W(236,95); vista("FRONT",zoom=6.5,centro=(C.x,0,C.z)); alisa([[W(233,62),W(233,95),W(233,132)],[W(238,64),W(238,98),W(238,136)]])
varre((0,1,0),X,Z,(xw(224),xw(246)),(5,9),.27,.36,.75)
vista(giro=(0,0,0),zoom=6.5,centro=(C.x,0,0)); alisa([[V((C.x-.13,-1.4,20)),V((C.x-.13,0,20))]]); varre((0,0,-1),X,Yy,(xw(224),xw(246)),(-2,0),.27,.36,.8,minimo=.6)
vista(giro=(180,0,0),zoom=6.5,centro=(C.x,0,0)); alisa([[V((C.x-.13,-1.4,-20)),V((C.x-.13,0,-20))]]); varre((0,0,1),X,Yy,(xw(222),xw(248)),(-2,0),.27,.36,.7,minimo=.5)
vista("FRONT", zoom=9, centro=(-4,0,6)); foto("e_pescoco.png"); vista("FRONT", zoom=20, centro=(5,0,3.5)); foto("e_lado.png")
faz(lambda: bpy.ops.wm.save_as_mainfile(filepath=RAIZ+"/Basilisco_Esculpido.blend",copy=True))
