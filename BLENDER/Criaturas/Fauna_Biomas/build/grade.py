import sys, json, math
from PIL import Image, ImageDraw
N=820
for n in sys.argv[1:]:
    J=json.load(open('review/_g_%s.json'%n)); c,T=J['c'],J['T']; F=Image.new('RGB',(N*3,N)); pas=.1 if T<2.5 else .2 if T<5 else .5 if T<12 else 1
    for i in range(3):
        a=Image.open('review/_g_%s%d.png'%(n,i)).convert('RGB'); D=ImageDraw.Draw(a); hx=(1,0,0)[i]; vx=(2,2,1)[i]; k0=int(-T/pas)-2
        for k in range(k0,-k0+int(max(c)/pas)*2+4):
            g=k*pas; X=N/2+(g-c[hx])/T*N; Y=N/2-(g-c[vx])/T*N; f=(200,0,0) if k==0 else ((60,60,190) if k%5==0 else (165,165,225)); b=k%5==0 or pas>=.5
            if 0<X<N: D.line([(X,0),(X,N)],fill=f); b and D.text((X+2,2),'%g'%round(g,2),fill=(160,0,0))
            if 0<Y<N: D.line([(0,Y),(N,Y)],fill=f); b and D.text((2,Y+1),'%g'%round(g,2),fill=(160,0,0))
        F.paste(a,(i*N,0))
    F.save('review/g_%s.jpg'%n,quality=88)
