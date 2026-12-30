"""Mariposa Glacial legivel na neve: asa azul-noite de gelo com as nervuras e os cristais brancos por cima, borda escura e pelo cinza-azulado."""
import os, json, numpy as np
from PIL import Image, ImageFilter, ImageDraw
B=os.path.dirname(os.path.dirname(os.path.abspath(__file__))); I=Image.open(B+'/review/T_mariposa_cor_antes.png').convert('RGB'); a=np.asarray(I).astype(float)/255
fino=np.asarray(I.filter(ImageFilter.GaussianBlur(1))).astype(float)/255; largo=np.asarray(I.filter(ImageFilter.GaussianBlur(14))).astype(float)/255
lum=a@[.3,.59,.11]; ll=largo@[.3,.59,.11]; m=Image.new('L',I.size,0); d=ImageDraw.Draw(m); [d.polygon([(u*I.width,(1-v)*I.height) for u,v in t],fill=255) for t in json.load(open(B+'/review/q/asa_uv.json'))]
m=m.filter(ImageFilter.MaxFilter(5)).filter(ImageFilter.GaussianBlur(1.5)); azul=np.asarray(m).astype(float)/255      # onde e asa
alto=np.clip((lum-ll)*3.4+.10,0,1)**1.15; claro=np.clip((lum-.35)/.6,0,1)                                                                       # nervura e cristal = mais claro que em volta
fundo=np.array([.045,.13,.27])*(1-claro[...,None])+np.array([.13,.34,.56])*claro[...,None]; veia=np.array([.80,.93,1.0]); asa=fundo*(1-alto[...,None])+veia*alto[...,None]
pelo=np.clip((a-.5)*1.25+.5,0,1)**1.7*np.array([.56,.65,.78]); o=asa*azul[...,None]+pelo*(1-azul[...,None]); Image.fromarray((np.clip(o,0,1)*255).astype('uint8')).save(B+'/export/tex/T_mariposa_cor.png',optimize=True); print('ok',round(float(azul.mean()),2))
