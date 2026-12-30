import os,sys,numpy as np; sys.path.insert(0,'../../../../DOCS/bichos/ferramentas'); from bebe import *; from PIL import Image,ImageDraw
def corpo(p):
    j,B=ler(p); pr=j['meshes'][0]['primitives'][0]; a=pr['attributes']; return j,B,{k:vista(j,B,i).copy() for k,i in a.items()},vista(j,B,pr['indices']).reshape(-1,3).astype(int)
def ossos(j,B):
    js=j['skins'][0]['joints']; ib=vista(j,B,j['skins'][0]['inverseBindMatrices']); BW=[np.linalg.inv(ib[k].reshape(4,4).T.astype(float)) for k in range(len(js))]; return [j['nodes'][i]['name'] for i in js],BW
def novo():
    j,B,V,T=corpo('modelo/leaozinho.glb'); n=[x for x in j['nodes'] if 'mesh' in x][0]; assert not any(k in n for k in('rotation','matrix')),n
    P=V['POSITION'].astype(float); s=12.6/np.ptp(P[:,1]); P*=s; P[:,1]-=P[:,1].min(); return V,T,P,s
if __name__=='__main__':
    V,T,P,s=novo(); print('novo',P.min(0).round(2),P.max(0).round(2))
    e='../../Envio_2712/Bebes/Leao_Bebe.glb'; j,B,v,t=corpo(e); nm,BW=ossos(j,B)
    ims=[]
    for Q,tt in((P,T),(v['POSITION'],t)):
        for a,b in((2,1),(0,1),(0,2)):
            im=Image.new('RGB',(720 if a==2 else 420,520),(235,235,235)); d=ImageDraw.Draw(im); K=28; X=lambda q:(( -q[a]+8.5 if a==2 else q[a]+7)*K,(14.5-q[b])*K if b==1 else (-q[b]+8.5)*K*.8)
            for f in tt[::1]:
                p=[X(Q[i]) for i in f]; d.polygon(p,outline=(170,170,180))
            for n,M in zip(nm,BW):
                h=M[:3,3]; x,y=X(h); 
                if 'Juba' in n or 'Aux' in n: continue
                d.ellipse((x-3,y-3,x+3,y+3),fill=(220,0,0)); d.text((x+4,y-5),n.replace('Antebraco','Ante').replace('Metatarso','Meta'),fill=(0,0,160))
            ims.append(im)
    W=sum(i.width for i in ims[:3]); o=Image.new('RGB',(W,1040)); x=0
    for k,i in enumerate(ims):
        if k==3:x=0
        o.paste(i,(x,520*(k//3))); x+=i.width
    o.save('review/juntas.png')
    for n,M in zip(nm,BW): print(n,M[:3,3].round(2).tolist(),end='; ')
    print()
    for f in(-1,1):                                         # patas e pernas novas
        for z0,z1 in((-8,-2.5),(-2.5,6)):
            for y in(.4,1.5,2.5,3.5,4.5):
                m=(P[:,0]*f>.2)&(P[:,2]>z0)&(P[:,2]<z1)&(abs(P[:,1]-y)<.45); q=P[m]; print(f,z0,y,'x',q[:,0].min().round(1),q[:,0].max().round(1),'z',q[:,2].min().round(1),q[:,2].max().round(1),end=' | ')
            print()
