import sys
from PIL import Image
S,L=sys.argv[1],sys.argv[2:]; W=520; o=Image.new('RGB',(W*min(4,len(L)),W*((len(L)+3)//4)),(216,216,216))
for i,n in enumerate(L):
    a=Image.open('imagem/%s.png'%n).convert('RGB'); a.thumbnail((W,W)); o.paste(a,(i%4*W+(W-a.width)//2,i//4*W))
o.save('review/%s.jpg'%S)
