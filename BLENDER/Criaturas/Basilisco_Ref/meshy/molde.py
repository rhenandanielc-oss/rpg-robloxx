# Molde de proporcoes (frente e costas) medido na vista de lado vistas/lado.png: chao y=722, barriga 605, costas 385, cabeca 300-420, barbatana 185
from PIL import Image, ImageDraw, ImageFilter
import math
N=1254*2; S=2*1.62; CX=N/2; G=N*0.86
def P(x,h): return (CX+x*S, G-h*S)
def novo(): i=Image.new('RGB',(N,N),(232,232,232)); return i,ImageDraw.Draw(i)
def el(d,x,h,rx,rh,c): a=P(x-rx,h+rh); b=P(x+rx,h-rh); d.ellipse((*a,*b),fill=c)
def cap(d,p,q,r1,r2,c):
    for k in range(61):
        t=k/60; el(d,p[0]+(q[0]-p[0])*t,p[1]+(q[1]-p[1])*t,r1+(r2-r1)*t,r1+(r2-r1)*t,c)
def perna(d,s,ombro,cot,pulso,c,esc=1.0,pe=1.0):
    cap(d,(s*ombro[0],ombro[1]),(s*cot[0],cot[1]),54*esc,42*esc,c); cap(d,(s*cot[0],cot[1]),(s*pulso[0],pulso[1]),42*esc,34*esc,c)
    f=(s*(pulso[0]+6),22); el(d,*f,60*pe,22,c)
    for t in range(4): el(d,f[0]+(-45+30*t)*pe,10,11,10,(120,112,100))
def barb(d,x0,h0,x1,h1,larg,c):
    for s in (-1,1): d.polygon([P(s*x0,h0),P(s*(x0+larg),h0-18),P(s*x1,h1)],fill=c)
def frente():
    i,d=novo()
    for s in (-1,1): perna(d,s,(85,250),(128,170),(122,60),(120,125,120),.85,.85)
    barb(d,8,400,40,537,60,(222,160,80)); barb(d,40,385,78,490,50,(214,150,72)); barb(d,70,365,112,430,40,(206,140,66)); barb(d,92,340,132,378,30,(200,134,60))
    el(d,0,227,116,110,(140,142,136)); el(d,0,190,84,72,(176,160,136))
    for s in (-1,1): perna(d,s,(104,262),(158,180),(150,62),(104,108,104))
    cap(d,(0,270),(0,340),82,62,(150,146,136)); el(d,0,360,78,58,(112,116,112)); el(d,0,346,46,36,(150,146,136))
    for s in (-1,1): el(d,s*46,378,10,8,(240,200,30))
    return i
def costas():
    i,d=novo()
    el(d,0,365,66,48,(120,124,120))
    barb(d,8,400,40,537,60,(222,160,80)); barb(d,40,385,78,490,50,(214,150,72)); barb(d,70,365,112,430,40,(206,140,66)); barb(d,92,340,132,378,30,(200,134,60))
    for s in (-1,1): perna(d,s,(100,255),(150,175),(146,60),(128,132,128),.85,.85)
    el(d,0,232,116,106,(112,116,112))
    for s in (-1,1): perna(d,s,(92,245),(150,172),(144,60),(100,104,100))
    el(d,0,225,86,88,(120,124,118)); cap(d,(0,222),(0,120),66,10,(132,134,126))
    d.polygon([P(-9,300),P(9,300),P(0,372)],fill=(222,160,80))
    for k in range(6): h=285-k*28; d.polygon([P(-6,h),P(6,h),P(0,h+22)],fill=(214,150,72))
    return i
for n,f in (('frente',frente),('costas',costas)): f().filter(ImageFilter.GaussianBlur(3)).resize((1254,1254),Image.LANCZOS).save(f'vistas/molde_{n}.png')
a=Image.new('RGB',(2508,1254)); a.paste(Image.open('vistas/molde_frente.png'),(0,0)); a.paste(Image.open('vistas/molde_costas.png'),(1254,0)); a.resize((1254,627)).save('vistas/molde_par.png')
