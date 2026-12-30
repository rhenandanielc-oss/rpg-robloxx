import random
random.seed(7)
def malha_fina(): com(lambda w,a,r: (setattr(bpy.context.object.data,'remesh_voxel_size',0.0092), bpy.ops.object.voxel_remesh()))
faz(malha_fina); faz(None)
Y=lambda x,c: c[0][1] if x<=c[0][0] else next((a[1]+(b[1]-a[1])*(x-a[0])/(b[0]-a[0]) for a,b in zip(c,c[1:]) if a[0]<=x<=b[0]),c[-1][1])
BOCA=[(50,297),(150,309),(220,314),(290,322),(350,343),(420,362),(500,357),(560,375),(620,412),(700,434),(780,452),(1040,470)]
def pontos(passo, x0,x1,y0,y1):
    L=[]; j=0; y=y0
    while y<y1:
        x=x0+(passo/2 if j%2 else 0)
        while x<x1: L.append((x+random.uniform(-.24,.24)*passo,y+random.uniform(-.24,.24)*passo)); x+=passo
        y+=passo*0.86; j+=1
    return L
def lado():
    T=arvore(); lotes={}
    for faixa,(passo,tam,forca) in {"fina":(17,24,0.8),"media":(24,34,0.85),"grossa":(34,48,0.9)}.items():
        for x,y in pontos(passo,66,1020,110,700):
            f="fina" if x<330 else ("media" if x<620 else "grossa")
            if 330<=x<620 and y<160: f="grossa"
            if f!=faixa: continue
            if ((x-492)/72)**2+((y-214)/52)**2<1 or ((x-202)/36)**2+((y-221)/28)**2<1: continue   # olho e narina livres
            if x<800 and abs(y-Y(x,BOCA))<30: continue                                          # labios livres
            loc,n,_,_=T.ray_cast(V(p(x,y,-4)),V((0,1,0)))
            if loc is None or -n.y<0.45: continue
            lotes.setdefault(faixa,[]).append(((x,y),tam,forca))
    for k,L in lotes.items():
        pincel("bolha", L[0][1], L[0][2])
        for (x,y),_,_ in L:
            for _ in range(3): clique(p(x,y))
    print("ESCAMAS lado",{k:len(v) for k,v in lotes.items()},flush=True)
vista("FRONT", zoom=5.2, centro=(-0.1,0,-0.1)); agora(lado)
foto("c1.png")
def topo():
    T=arvore(); pincel("bolha", 36, 0.85); n=0
    for x,y in pontos(25,75,1020,0,210):
        w=V(((x-560)*0.005,-y*0.005,3.0)); loc,nn,_,_=T.ray_cast(w,V((0,0,-1)))
        if loc is None or nn.z<0.8: continue
        [clique(w) for _ in range(3)]; n+=1
    print("ESCAMAS topo",n,flush=True)
vista(giro=(0,0,0), zoom=5.2, centro=(-0.1,0,0)); agora(topo)
foto("c1_topo.png")
# botoes osseos no meio da cabeca e em duas fileiras, de cima
def botoes():
    for k,x in enumerate(range(345,1000,46)):
        pincel("bolha", 62-(k%2)*12, 1.0)
        for _ in range(4): clique(V(((x-560)*0.005,0,3.0)))
    pincel("bolha", 44, 1.0)
    for x in range(560,1000,52):
        for _ in range(4): clique(V(((x-560)*0.005,-0.42-(x-560)*0.0004,3.0)))
agora(botoes)
vista("FRONT", zoom=5.2, centro=(-0.1,0,-0.1))
# espinhos puxados com o gancho: borda da sobrancelha, nuca e canto da mandibula
def espinhos():
    T=arvore()
    for x,y,dx,dy,tam in ((372,166,10,-26,40),(420,156,14,-32,44),(470,150,16,-36,46),(522,152,20,-36,46),(574,162,22,-34,44),(628,182,24,-30,42),(684,206,26,-28,40),
                          (760,232,30,-34,50),(840,262,34,-34,52),(925,296,36,-32,52),(800,330,36,-10,46),(860,372,38,-4,48),(830,430,38,8,44),
                          (770,556,24,26,40),(710,524,20,26,36),(840,590,28,26,42)):
        pincel("gancho", tam, 1.0); traco([p(x,y),p(x+dx*.5,y+dy*.55),p(x+dx,y+dy)],5)
agora(espinhos)
# escamas do labio: riscos de espacos irregulares
def placas():
    pincel("desenho", 12, 0.35, True); x=125
    while x<730:
        yb=Y(x,BOCA); traco([p(x,yb-10),p(x+random.uniform(-3,5),yb-24)],4); x+=random.uniform(24,40)
    x=140
    while x<730:
        yb=Y(x,BOCA); traco([p(x,yb+14),p(x+random.uniform(-3,5),yb+30)],4); x+=random.uniform(26,44)
agora(placas)
foto("c2.png")
vista(giro=(78,0,-42), zoom=5.2, centro=(-0.3,0,-0.1)); foto("c2_34.png")
vista(giro=(84,0,-90), zoom=3.6, centro=(0,0,-0.1)); foto("c2_frente.png")
faz(lambda: bpy.ops.wm.save_as_mainfile(filepath=RAIZ+"/Basilisco_Cabeca_esculpida.blend",copy=True))
