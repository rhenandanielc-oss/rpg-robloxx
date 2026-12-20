"""folha.py PASTA t0 t1 n : folha de quadros entre t0 e t1 (s) da captura"""
import sys
from PIL import Image
d=sys.argv[1]; T=[float(x) for x in open(d+"/tempos.txt")]; a,b,n=float(sys.argv[2]),float(sys.argv[3]),int(sys.argv[4])
o=Image.new("RGB",(368*4,187*((n+3)//4)))
for i in range(n):
    t=a+(b-a)*i/(n-1); k=min(range(len(T)),key=lambda j:abs(T[j]-t)); o.paste(Image.open(d+"/f%05d.jpg"%k).resize((368,187)),(368*(i%4),187*(i//4)))
o.save(d+"_det.jpg",quality=85)
