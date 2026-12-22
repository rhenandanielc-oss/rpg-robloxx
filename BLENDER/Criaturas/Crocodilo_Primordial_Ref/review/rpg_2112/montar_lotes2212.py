import os, subprocess, numpy as np
from PIL import Image, ImageDraw, ImageFont
W,H,FPS,SR=1218,560,30,48000; B='video/'; G=45
CAPS=[("1. Pontas soltas: aviso do capacete na bancada","com o capacete feito o aviso some; sem ele, \"Fazer Capacete\" volta",[('m3_aviso',0.5,15.5)]),
("2. Capacete do Blender: cores por armadura","aro e rebites de bronze com a de Crocodilo, roxos com a de Basilisco",[('IMG','IMG',5.5)]),
("3. Capacete do Blender na bancada","3 peles colocadas; a malha nova se forma no manequim",[('m1_bancada',5.5,23.5)]),
("4. Capacete do Blender no fundo","de lado e de frente: com a de Crocodilo o aro escuro, com a de Basilisco o aro roxo",[('m4_fundo',0.5,27.5)]),
("5. Nascimento do filhote","jogador sem crocodilo pega o ovo no ninho, choca 10 s e nasce o Filhote ao lado",[('m6_ovo',3.5,11.5),('m7_ovo',13.5,36.5)])]
IMG="C:/Users/Rhenan/Downloads/RPG_Roblox_GitHub_Pacote_Inicial/BLENDER/Equipamentos/Armaduras_Pantano/review/combina/combina_capacete_armaduras_r2.jpg"
A={};F={}
for n in {s[0] for c in CAPS for s in c[2] if s[0]!='IMG'}:
    A[n]=(np.frombuffer(open(B+n+'.wav','rb').read()[44:],dtype='<f4').reshape(-1,2)*1000*G,int(open(B+n+'.wav.t0').read())) if os.path.exists(B+n+'.wav') else (np.zeros((1,2),'f4'),10**15)   # sem audio: silencio
    F[n]=([float(v)*1000 for v in open(B+n+'/tempos.txt')],os.path.getmtime(B+n+'/f00000.jpg')*1000)
f1,f2=ImageFont.truetype("C:/Windows/Fonts/segoeuib.ttf",44),ImageFont.truetype("C:/Windows/Fonts/segoeui.ttf",24)
p=subprocess.Popen(["ffmpeg","-y","-loglevel","error","-threads","3","-f","rawvideo","-pix_fmt","rgb24","-s",f"{W}x{H}","-r",str(FPS),"-i","-","-c:v","libx264","-preset","veryfast","-crf","24","-pix_fmt","yuv420p","v.mp4"],stdin=subprocess.PIPE)
n=0;m=[];som=[]
for t,s,segs in CAPS:
    m.append(f"{n/FPS:.1f}:{t}"); c=Image.new("RGB",(W,H),(12,20,24)); d=ImageDraw.Draw(c)
    d.text((W/2,H/2-24),t,font=f1,fill=(235,240,235),anchor="mm"); d.text((W/2,H/2+34),s,font=f2,fill=(150,190,190),anchor="mm")
    for _ in range(66 if not segs else 54): p.stdin.write(c.tobytes())
    k_=66 if not segs else 54; n+=k_; som.append(np.zeros((k_*SR//FPS,2),'f4'))
    for cap,a,b in segs:
        if cap=='IMG':
            im=Image.open(IMG).convert('RGB'); r=min(W/im.width,H/im.height); im=im.resize((int(im.width*r),int(im.height*r)),Image.LANCZOS); fundo=Image.new('RGB',(W,H),(12,20,24)); fundo.paste(im,((W-im.width)//2,(H-im.height)//2))
            q=int(b*FPS); bb=fundo.tobytes()
            for _ in range(q): p.stdin.write(bb)
            som.append(np.zeros((q*SR//FPS,2),'f4')); n+=q; continue
        T,t0=F[cap]; q=int((b-a)*FPS); x,ta=A[cap]; k=0; ult=-1
        for i in range(q):
            tt=a*1000+i*1000/FPS
            while k+1<len(T) and T[k+1]<=tt: k+=1
            if k!=ult: buf=Image.open(f"{B}{cap}/f{k:05d}.jpg").convert("RGB").resize((W,H),Image.LANCZOS).tobytes(); ult=k
            p.stdin.write(buf)
        i=int((t0+a*1000-ta)*SR/1000); L=q*SR//FPS; s_=np.zeros((L,2),'f4'); y=x[max(i,0):max(i+L,0)]; o=max(-i,0); y=y[:max(0,L-o)]; s_[o:o+len(y)]=y; e=1440; s_[:e]*=np.linspace(0,1,e)[:,None]; s_[-e:]*=np.linspace(1,0,e)[:,None]; som.append(s_); n+=q
        print(cap,'desl',round((t0-ta)/1000,2),'pico',round(float(abs(s_).max()),2))
p.stdin.close();p.wait();np.concatenate(som).clip(-1,1).astype('<f4').tofile('mix.raw')
O='video/lotes_2212_tarde.mp4'
subprocess.run(["ffmpeg","-y","-loglevel","error","-i","v.mp4","-f","f32le","-ar","48000","-ac","2","-i","mix.raw","-c:v","copy","-c:a","aac","-b:a","160k","-movflags","+faststart",O],check=True); os.remove('mix.raw'); os.remove('v.mp4')
open('video/capitulos_lotes_2212.txt','w',encoding='utf8').write("|".join(m)); print(n/FPS,os.path.getsize(O)/1e6,"|".join(m))
