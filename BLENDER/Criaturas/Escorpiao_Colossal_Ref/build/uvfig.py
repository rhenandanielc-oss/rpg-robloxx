import json, colorsys; from PIL import Image, ImageDraw
T=json.load(open('review/q/uv.json')); im=Image.new('RGB',(1024,1024),'white'); d=ImageDraw.Draw(im)
for i,(n,t) in enumerate(T.items()):
    c=tuple(int(255*x) for x in colorsys.hsv_to_rgb(i/len(T),.5,.9)); [d.polygon([(p[0]*1024,1024-p[1]*1024) for p in q],fill=c,outline=(60,60,60)) for q in t]
im.save('review/q/uv.png')
