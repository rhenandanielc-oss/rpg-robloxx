"""python build/escolha.py saida animal:Clipe,Clipe ... (junta linhas ja renderizadas de varias folhas)"""
import sys
from PIL import Image, ImageDraw
S=230; L=[(a.split(':')[0],k) for a in sys.argv[2:] for k in a.split(':')[1].split(',')]; o=Image.new('RGB',(S*10,S*len(L)))
for r,(n,k) in enumerate(L):
    for j in range(10): t,i=(0,j) if j<6 else (1,j-6); o.paste(Image.open(f'review/q/{n}_{k}_{t}{i}.png').convert('RGB'),(j*S,r*S))
    ImageDraw.Draw(o).text((4,r*S+4),n+' '+k,fill=(200,0,0))
o.save(sys.argv[1],quality=85)
