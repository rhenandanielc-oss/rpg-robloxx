def varre(origem, direcao, eixo_a, eixo_b, faixa_a, faixa_b, passo, tam, forca, minimo, livre):
    def f():
        T=arvore(); d=V(direcao); A=V(eixo_a); B=V(eixo_b); pincel("bolha",tam,forca); j=0; b=faixa_b[0]; n=0
        while b<=faixa_b[1]:
            a=faixa_a[0]+(passo/2 if j%2 else 0)
            while a<=faixa_a[1]:
                q=V(origem)+A*a+B*b; loc,nn,_,_=T.ray_cast(q,d)
                if loc is not None and -nn.dot(d)>minimo and not livre(loc):
                    for _ in range(3): clique(loc)
                    n+=1
                a+=passo
            b+=passo*0.86; j+=1
        print("ESCAMAS",tam,n,flush=True)
    agora(f)
# ponta do focinho, vista de frente (so um lado; o espelho faz o outro)
vista(giro=(90,0,-90), zoom=3.6, centro=(0,0,-0.1))
varre((-4,0,0),(1,0,0),(0,1,0),(0,0,1),(0.0,0.62),(-0.35,0.75),0.075,22,0.7,0.6,lambda l: l.x>-1.9 or 0.09<l.z<0.30)
foto("d1_frente.png")
# garganta e queixo, vistos por baixo
vista(giro=(180,0,0), zoom=5.2, centro=(-0.1,0,0))
varre((0,0,-4),(0,0,1),(1,0,0),(0,1,0),(-2.2,2.3),(0.0,1.0),0.15,44,0.8,0.62,lambda l: False)
foto("d1_baixo.png")
vista("FRONT", zoom=5.2, centro=(-0.1,0,-0.1)); foto("d2.png")
faz(lambda: bpy.ops.wm.save_as_mainfile(filepath=RAIZ+"/Basilisco_Cabeca_esculpida.blend",copy=True))
