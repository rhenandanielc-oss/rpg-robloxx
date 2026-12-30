# junta review/video/<nome>/ em um video so, com um cartao antes de cada bioma (sem texto em cima da imagem)
import os,subprocess,numpy as np
from PIL import Image,ImageDraw,ImageFont
R=os.path.abspath(os.path.join(os.path.dirname(__file__),'..')); W,H=1280,720
L=[('Pântano Nebuloso','Garça-do-Pântano  ·  Javali-do-Brejo  ·  Besouro Luminoso',['garca','javali_brejo','besouro_luminoso']),('Montanhas Altas','Íbex Montanhês  ·  Águia-real  ·  Besouro Rochoso',['ibex','aguia','besouro_rochoso']),
('Floresta Ancestral','Cervo-do-Bosque  ·  Javali Silvestre  ·  Coruja-da-Floresta',['cervo','javali','coruja']),('Planícies Douradas','Antílope-das-Planícies  ·  Avestruz Selvagem  ·  Tatu Rochoso',['antilope','avestruz','tatu']),
('Tundra Congelada','Lebre Ártica  ·  Cabra-das-Neves  ·  Mariposa Glacial',['lebre','cabra_neves','mariposa']),('Deserto de Cristal','Raposa-do-Deserto  ·  Abutre Desértico  ·  Escaravelho Cristalino',['raposa','abutre','escaravelho']),
('Costas Selvagens','Gaivota Costeira  ·  Caranguejo-de-Recife  ·  Lagarto Costeiro',['gaivota','caranguejo','lagarto']),('Terras Corrompidas','Corvo Sombrio  ·  Rato Espinhoso  ·  Besouro-de-Cinzas',['corvo','rato_espinhoso','besouro_cinzas'])]
f1,f2=ImageFont.truetype('C:/Windows/Fonts/segoeuib.ttf',46),ImageFont.truetype('C:/Windows/Fonts/segoeui.ttf',25); O=f'{R}/review/video/fauna_2712.mp4'
p=subprocess.Popen(['ffmpeg','-y','-loglevel','error','-threads','4','-f','rawvideo','-pix_fmt','rgb24','-s',f'{W}x{H}','-r','30','-i','-','-c:v','libx264','-preset','medium','-crf','20','-maxrate','1900k','-bufsize','5000k','-pix_fmt','yuv420p','-movflags','+faststart',O],stdin=subprocess.PIPE); n=0; C=[]
for t,s,A in L:
    C.append(f'{n/30:.1f}:{t}'); c=Image.new('RGB',(W,H),(14,11,9)); d=ImageDraw.Draw(c); d.text((W/2,H/2-24),t,font=f1,fill=(226,190,112),anchor='mm'); d.text((W/2,H/2+34),s,font=f2,fill=(178,160,132),anchor='mm'); c=np.asarray(c)
    for i in range(48): p.stdin.write((c*min(1,(i+1)/8,(48-i)/8)).astype('u1').tobytes()); n+=1
    for a in A:
        F=sorted(x for x in os.listdir(f'{R}/review/video/{a}') if x.startswith('f'))
        for i,x in enumerate(F):
            m=np.asarray(Image.open(f'{R}/review/video/{a}/{x}').convert('RGB').resize((W,H),Image.LANCZOS)); g=min(1,(i+1)/6,(len(F)-i)/6); p.stdin.write((m*g).astype('u1').tobytes() if g<1 else m.tobytes()); n+=1
p.stdin.close(); p.wait(); open(f'{R}/review/video/capitulos.txt','w',encoding='utf-8').write('|'.join(C)); print(n/30,'s',os.path.getsize(O)//1024,'KB')
