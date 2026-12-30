"""cortes da cabeca em x constante e y constante. python build/sec.py"""
import numpy as np; from PIL import Image, ImageDraw
D=np.load('assado/alta.npz'); co=D['co']; T=D['T']
def corte(ax,v):
    d=co[:,ax]-v; a=T[(d[T].min(1)<0)&(d[T].max(1)>=0)]; S=[]
    for t in a:
        q=[]
        for i,j in((0,1),(1,2),(2,0)):
            u,w=d[t[i]],d[t[j]]
            if (u<0)!=(w<0): s=u/(u-w); q.append(co[t[i]]+(co[t[j]]-co[t[i]])*s)
        if len(q)==2: S.append(q)
    return np.array(S)
s=48; W=int(22*s); H=int(13*s); F=Image.new('RGB',(W,H*2+20),'white'); d=ImageDraw.Draw(F)
X=lambda y:(y+31)*s; Zz=lambda z,o:H-(z+1)*s+o
for k,vs in enumerate(((.03,2.2),(1.2,3.2))):
    o=k*(H+20)
    for g in range(-31,-9): d.line([X(g),o,X(g),o+H],fill=(225,225,225) if g%5 else (150,150,150)); d.text((X(g)+2,o+2),str(g),fill=(0,0,0))
    for g in range(-1,12): d.line([0,Zz(g,o),W,Zz(g,o)],fill=(225,225,225) if g%5 else (150,150,150)); d.text((2,Zz(g,o)-11),str(g),fill=(0,0,0))
    for v,c in zip(vs,((200,30,30),(30,60,200))):
        for q in corte(0,v):
            if q[:,1].min()<-9: d.line([(X(q[0][1]),Zz(q[0][2],o)),(X(q[1][1]),Zz(q[1][2],o))],fill=c,width=2)
F.save('review/q/sec_x.png')
s=60; ys=(-28.5,-26,-23.5,-21,-19,-17.5,-16,-13,-10); F=Image.new('RGB',(3*8*s,3*13*s//1),'white'); d=ImageDraw.Draw(F)
for k,y in enumerate(ys):
    ox,oy=(k%3)*8*s,(k//3)*13*s
    for g in range(0,8): d.line([ox+g*s,oy,ox+g*s,oy+13*s],fill=(225,225,225)); d.text((ox+g*s+2,oy+2),str(g),fill=(0,0,0))
    for g in range(-1,12): d.line([ox,oy+13*s-(g+1)*s,ox+8*s,oy+13*s-(g+1)*s],fill=(225,225,225)); d.text((ox+2,oy+13*s-(g+1)*s-11),str(g),fill=(0,0,0))
    d.text((ox+200,oy+14),'y=%s'%y,fill=(200,0,0))
    for q in corte(1,y):
        if q[:,0].max()<8: d.line([(ox+q[0][0]*s,oy+13*s-(q[0][2]+1)*s),(ox+q[1][0]*s,oy+13*s-(q[1][2]+1)*s)],fill=(30,60,200),width=2)
F.resize((F.width*2//3,F.height*2//3),Image.LANCZOS).save('review/q/sec_y.png')
