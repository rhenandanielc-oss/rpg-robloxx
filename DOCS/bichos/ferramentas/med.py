import sys,numpy as np,re,io; from bebe import ler,vista; from PIL import Image
for g in sys.argv[1:]:
    j,B=ler(g); js=j['skins'][0]['joints']; ib=vista(j,B,j['skins'][0]['inverseBindMatrices']); print('##',g.split('/')[-1])
    par={c:i for i,x in enumerate(j['nodes']) for c in x.get('children',[])}
    nm=[j['nodes'][i]['name'] for i in js]
    for k,i in enumerate(js):
        n=nm[k]
        if re.search('Cabeca|Mandib|Orelha|Olho|Palp|Pesc|Barba|Labio|Chifre|Corcova',n):
            M=np.linalg.inv(ib[k].reshape(4,4).T.astype(float)); print(n,np.round(M[:3,3],2),'pai',j['nodes'][par[i]]['name'])
    for m in j['meshes']:
        for p in m['primitives']:
            at=p['attributes']; P=vista(j,B,at['POSITION']).astype(float); J=vista(j,B,at['JOINTS_0']).astype(int); w=vista(j,B,at['WEIGHTS_0']).astype(float); u=vista(j,B,at['TEXCOORD_0'])
            mt=j['materials'][p['material']]; t=mt['pbrMetallicRoughness'].get('baseColorTexture'); 
            im=None
            if t: v=j['bufferViews'][j['images'][j['textures'][t['index']]['source']]['bufferView']]; o=v.get('byteOffset',0); im=np.asarray(Image.open(io.BytesIO(bytes(B[o:o+v['byteLength']]))).convert('RGB')).astype(int)
            dom=np.array(nm)[J[np.arange(len(J)),w.argmax(1)]]; print(' malha',m['name'],len(P))
            for n in sorted(set(dom)):
                if re.search('Cabeca|Mandib|Orelha|Palp|Olho|Barba',n): q=P[dom==n]; print('  ',n,len(q),np.round(q.min(0),1),np.round(q.max(0),1))
            if im is not None:
                c=im[np.clip((u[:,1]%1*im.shape[0]).astype(int),0,im.shape[0]-1),np.clip((u[:,0]%1*im.shape[1]).astype(int),0,im.shape[1]-1)]
                s=(c[:,0]>95)&(c[:,0]>2.2*c[:,1])&(c[:,0]>2.2*c[:,2])
                for n in sorted(set(dom)):
                    if 'Cabeca' in n and (s&(dom==n)).sum()>2: q=P[s&(dom==n)]; x=q[:,0]; md=np.median(P[dom==n][:,0]); print('   vermelho',n,len(q),np.round(np.median(q[x<md],0),2) if (x<md).any() else '',np.round(np.median(q[x>=md],0),2) if (x>=md).any() else '')
