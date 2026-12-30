import sys
from PIL import Image, ImageDraw
for a in sys.argv[1:]:
    n,p=a.split(':'); p=float(p); im=Image.open('review/q/g_%s.png'%n).convert('RGB'); (cr,cu),r,u,k=eval(open('review/q/g_%s.txt'%n).read()); W,H=im.size; d=ImageDraw.Draw(im); import math
    nome=lambda v:('+' if sum(v)>0 else '-')+'xyz'[[abs(x)>.5 for x in v].index(True)]
    i=math.ceil((cr-k/2)/p)
    while i*p<cr+k/2: x=(i*p-cr)/k*W+W/2; d.line((x,0,x,H),fill=(200,60,60) if i%5==0 else (120,160,200)); d.text((x+2,2),'%.2f'%(i*p*(1 if sum(r)>0 else -1)),fill=(0,0,0)); i+=1
    i=math.ceil((cu-k/2)/p)
    while i*p<cu+k/2: y=H/2-(i*p-cu)/k*H; d.line((0,y,W,y),fill=(200,60,60) if i%5==0 else (120,160,200)); d.text((2,y+1),'%.2f'%(i*p*(1 if sum(u)>0 else -1)),fill=(0,0,0)); i+=1
    d.text((W-90,H-14),nome(r)+' '+nome(u),fill=(255,0,0)); im.save('review/q/gg_%s.png'%n)
