import os, subprocess, numpy as np
from PIL import Image, ImageDraw, ImageFont
W,H,FPS,SR=1104,560,30,48000; B='video/'; G=45
A={}; F={}
for n in ['sons','monta_ad','monta_an','agarra','agarra2','menu']:
    A[n]=(np.frombuffer(open(B+n+'.wav','rb').read()[44:],dtype='<f4').reshape(-1,2)*1000*G,int(open(B+n+'.wav.t0').read()))
    F[n]=([float(v)*1000 for v in open(B+n+'/tempos.txt')],os.path.getmtime(B+n+'/f00000.jpg')*1000)
K=1797850000000
CAPS=[("1. Montar e descer com a sela no lugar","Adulto já crescido, depois Ancião",[('monta_ad',4109819,4135600),('monta_an',4153568,4174500)]),
("2. Agarrão do Ancião até o fim","jogador de verdade, preso pela mão",[('agarra',4188600,4194900),('agarra',4199200,4205500)]),
("3. Preso sem mão e pé dentro do chão","Adulto; mesmo ajuste no Ancião",[('agarra2',4468500,4474700)]),
("4. Tela do celular nas 5 idades","toque no crocodilo; botões sem nada por cima",[('menu',4317000,4361800)]),
("5. Sons no tamanho de cada idade","Filhote, Jovem, Pré-adulto; Adulto e Ancião montados; Filhote na água",[('sons',3969000,3974500),('sons',3975800,3981300),('sons',3982600,3988100),('monta_ad',4118500,4124500),('monta_an',4162000,4167500),('sons',4003000,4007200)])]
f1,f2=ImageFont.truetype("C:/Windows/Fonts/segoeuib.ttf",44),ImageFont.truetype("C:/Windows/Fonts/segoeui.ttf",24)
p=subprocess.Popen(["ffmpeg","-y","-loglevel","error","-threads","3","-f","rawvideo","-pix_fmt","rgb24","-s",f"{W}x{H}","-r",str(FPS),"-i","-","-c:v","libx264","-preset","veryfast","-crf","23","-pix_fmt","yuv420p","v.mp4"],stdin=subprocess.PIPE)
n=0; m=[]; som=[]
def quadros(k): som.append(np.zeros((k*SR//FPS,2),'f4'))
for t,s,segs in CAPS:
    m.append(f"{n/FPS:.1f}:{t}"); c=Image.new("RGB",(W,H),(12,20,24)); d=ImageDraw.Draw(c)
    d.text((W/2,H/2-24),t,font=f1,fill=(235,240,235),anchor="mm"); d.text((W/2,H/2+34),s,font=f2,fill=(150,190,190),anchor="mm")
    for _ in range(54): p.stdin.write(c.tobytes())
    n+=54; quadros(54)
    for cap,a,b in segs:
        T,t0=F[cap]; a+=K; b+=K; q=int((b-a)/1000*FPS); x,ta=A[cap]; k=0; ult=-1
        for i in range(q):
            tt=a+i*1000/FPS-t0
            while k+1<len(T) and T[k+1]<=tt: k+=1
            if k!=ult: buf=Image.open(f"{B}{cap}/f{k:05d}.jpg").convert("RGB").resize((W,H),Image.LANCZOS).tobytes(); ult=k
            p.stdin.write(buf)
        i=int((a-ta)*SR/1000); L=q*SR//FPS; s=np.zeros((L,2),'f4'); y=x[max(i,0):i+L]; s[max(-i,0):max(-i,0)+len(y)]=y; e=1440; s[:e]*=np.linspace(0,1,e)[:,None]; s[-e:]*=np.linspace(1,0,e)[:,None]; som.append(s); n+=q
        print(cap,'pico',round(float(abs(s).max()),2),'rms',round(float(np.sqrt((s**2).mean())),4))
p.stdin.close(); p.wait(); np.concatenate(som).clip(-1,1).astype('<f4').tofile('mix.raw')
subprocess.run(["ffmpeg","-y","-loglevel","error","-i","v.mp4","-f","f32le","-ar","48000","-ac","2","-i","mix.raw","-c:v","copy","-c:a","aac","-b:a","160k","-movflags","+faststart","video/crocodilo_acabamento_sons.mp4"],check=True); os.remove('mix.raw'); os.remove('v.mp4')
open('video/capitulos.txt','w',encoding='utf8').write("|".join(m)); print(n/FPS,os.path.getsize('video/crocodilo_acabamento_sons.mp4')/1e6,"|".join(m))
