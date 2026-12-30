# tempos medidos nos movimentos finais: pata do golpe (alcance, velocidade) e altura do focinho (beber/comer)
import sys; sys.argv=sys.argv[:sys.argv.index("--")]+["--","Adulto","medir","__nada__"]; exec(open("build/k9_quadros.py",encoding="utf-8").read())
for n,b in(("PatadaE","Dedos_DD"),("PatadaD","Dedos_DE"),("PatadaEMov","Dedos_DD"),("PatadaDMov","Dedos_DE"),("GarraSolar","Dedos_DE"),("GarraSolarMov","Dedos_DE")):
    d=carrega(n); p=[]
    for f in range(d["quadros"]): aplica(d,f,base if len(d["ossos"])<63 else None); q=arm.matrix_world@PB[b].tail; p.append((-q.y,q.x,q.z))
    p=np.array(p); v=np.linalg.norm(np.diff(p,axis=0),axis=1)*30; print("GOLPE",n,"frente max %.1f em %.2f | alto max %.1f em %.2f | vel max %.0f em %.2f"%(p[:,0].max(),p[:,0].argmax()/30,p[:,2].max(),p[:,2].argmax()/30,v.max(),v.argmax()/30),"| lado de %.1f a %.1f"%(p[:,1].min(),p[:,1].max()),"caminho",[tuple(x.round(1)) for x in p[::4]])
for n in("Beber","Comer","Mordida","MordidaMov"):
    d=carrega(n); z=[]
    for f in range(0,d["quadros"],3): aplica(d,f,base if len(d["ossos"])<63 else None); q=arm.matrix_world@PB["Labio_D"].tail; z.append((round(f/30,1),round(q.z,1),round(-q.y,1)))
    print("FOCINHO",n,z)
