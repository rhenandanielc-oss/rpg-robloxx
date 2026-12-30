import sys, json
from PIL import Image, ImageDraw
n,saida=sys.argv[1],sys.argv[2]; L=json.load(open(f'review/q/{n}.json')); S=230; o=Image.new('RGB',(S*10,S*len(L)))
for r,k in enumerate(L):
    for j in range(10): t,i=(0,j) if j<6 else (1,j-6); o.paste(Image.open(f'review/q/{n}_{k}_{t}{i}.png').convert('RGB'),(j*S,r*S))
    ImageDraw.Draw(o).text((4,r*S+4),k,fill=(200,0,0))
o.save(saida,quality=85)
