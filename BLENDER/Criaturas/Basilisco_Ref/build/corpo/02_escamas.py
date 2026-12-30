import random
random.seed(11); X=(1,0,0); Yy=(0,1,0); Z=(0,0,1); xw=lambda x:(x-300)*.0424; zw=lambda y:(262-y)*.0424
def corpo(x,y=140,z=9.5): vista("FRONT",zoom=z,centro=(W(x,y).x,0,W(x,y).z))
perna=lambda l:(l.z<3.4 and (-1.3<l.x<2.0 or 5.0<l.x<7.8)) ; sela=lambda l: 1.4<l.x<4.6 and l.z>6.6
lado=lambda x0,x1,y0,y1,p,t,f,**k: varre((0,1,0),X,Z,(xw(x0),xw(x1)),(zw(y1),zw(y0)),p,t,f,**k)
for a,b in ((212,262),(262,330),(330,405),(405,470),(470,530)):
    corpo((a+b)/2); t=.40 if a<262 else .46
    lado(a,b,40,200,t*.84,t*1.15,.75,livre=lambda l:perna(l) or sela(l))
for a,b,t in ((530,590,.38),(590,650,.31),(650,710,.25),(710,765,.19),(765,815,.14)): corpo((a+b)/2,172,7); lado(a,b,90,205,t*.84,t*1.15,.7)
# pernas: escama menor
for x in (305,450): corpo(x,215,5.5); lado(x-45,x+40,182,250,.21,.29,.7,livre=lambda l: l.z>3.4,minimo=.5)
corpo(370,150,9.5)
# costas de cima (placas maiores fora da sela)
for x0,x1,t in ((-3.4,1.4,.5),(4.6,9.5,.5),(9.5,14,.36),(14,18.5,.26)):
    vista(giro=(0,0,0),zoom=8,centro=((x0+x1)/2,0,0)); varre((0,0,-1),X,Yy,(x0,x1),(-3,0),t*.84,t*1.2,.85,minimo=.72)
vista(giro=(0,0,0),zoom=8,centro=(3,0,0)); varre((0,0,-1),X,Yy,(1.4,4.6),(-3,0),.34,.42,.35,minimo=.72)   # lugar da sela: relevo baixo
# frente e tras das pernas, peito e pescoco por baixo
vista(giro=(90,0,-90),zoom=8,centro=(0,0,4)); varre((1,0,0),Yy,Z,(-3.6,0),(.8,9),.30,.40,.7,minimo=.6)
vista(giro=(90,0,90),zoom=8,centro=(0,0,4)); varre((-1,0,0),Yy,Z,(-3.6,0),(.8,7),.30,.40,.7,minimo=.6)
# barriga: placas atravessadas, vistas por baixo
vista(giro=(180,0,0),zoom=12,centro=(3,0,0))
def barriga():
    pincel("vinco",px(.30),.5,True); x=-2.6
    while x<9: traco([V((x,-1.75,-20)),V((x+.08,-.9,-20)),V((x,0,-20))],8); x+=random.uniform(.36,.5)
agora(barriga); varre((0,0,1),X,Yy,(-3.8,9),(-2.6,-1.2),.34,.44,.6,minimo=.6)
foto("c_baixo.png")
vista("FRONT", zoom=20, centro=(5,0,3.5)); foto("c_lado.png"); vista(giro=(70,0,-40), zoom=17, centro=(4,0,3)); foto("c_34.png"); vista(giro=(0,0,0), zoom=20, centro=(5,0,0)); foto("c_topo.png")
faz(lambda: bpy.ops.wm.save_as_mainfile(filepath=RAIZ+"/Basilisco_Corpo_esculpido.blend",copy=True))
