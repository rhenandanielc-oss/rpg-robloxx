import sys,re,pickle,json
from PIL import Image,ImageDraw
log=sys.argv[1]; A="abcdefghijklmnopqrstuvwxyzABCDEFGHIJKLMNOPQRSTUVWXYZ0123456789"
G={};O=[]
for l in open(log,encoding='utf8',errors='ignore'):
    m=re.search(r'RIOMAP (-?\d+) (\S+)',l)
    if m: G[int(m[1])]=m[2]
    i=l.find('RIOOBJ ')
    if i>=0:
        for q in l[i+7:].strip().split('|'):
            f=q.split(';')
            if len(f)==7: O.append((f[0],f[1])+tuple(map(int,f[2:])))
zs=sorted(G); W=len(G[zs[0]]); S=4
D=[[ (lambda i:(i if i<26 else -(i-26)-1))(A.index(c)) if c!='?' else None for c in G[z]] for z in zs]
pickle.dump((zs,D,O),open('mapa.pkl','wb'))
im=Image.new('RGB',(W*S,len(zs)*S)); d=ImageDraw.Draw(im)
def cor(v):
    if v is None: return (255,0,255)
    if v>=0: return (150,215,235) if v<4 else (70,140,220) if v<10 else (20,50,140)
    h=-v-1; return (90+h*4,110+h*4,60+h*4)
for j,r in enumerate(D):
    for i,v in enumerate(r): d.rectangle([i*S,j*S,i*S+S-1,j*S+S-1],fill=cor(v))
P=lambda x,z:((x-3800)/12*S,(z+2000)/12*S)
C={'Travessias':(255,255,0),'Vila_do_Pantano':(255,60,60),'Lugares':(255,150,0),'Achados':(255,150,0),'Entradas':(255,0,200),'Ferreiros':(255,0,0),'Luminarias':(255,120,120),'Habitats':(255,255,255),'Pontos_Interesse':(0,255,160)}
for o in O:
    for k,c in C.items():
        if k in o[0]:
            x,y=P(o[2],o[4]); r=max(1.5,o[5]/12*S/2*.6); d.rectangle([x-r,y-r,x+r,y+r],outline=c)
T=[(5588,704),(6124,-1496),(7004,-1216),(7492,32),(7692,616),(7332,-560),(7596,-1440),(6620,-1152),(4876,-1240),(6300,320),(4876,616)]
for n,(x,z) in enumerate(T):
    a,b=P(x,z); d.ellipse([a-15,b-15,a+15,b+15],outline=(255,0,0),width=2); d.text((a-3,b-6),str(n+1),fill=(255,255,255))
for x in range(4000,8300,500): a,_=P(x,0); d.text((a,0),str(x),fill=(255,255,255)); d.line([a,0,a,8],fill=(255,255,255))
for z in range(-2000,2000,500): _,b=P(0,z); d.text((0,b),str(z),fill=(255,255,255))
im.save('mapa.png'); print(im.size,len(O),len(zs),W)
