"""Poe cor/normal/rugosidade dentro dos GLB das idades. python build/j6_embutir.py Filhote Jovem PreAdulto"""
import sys,io,os,struct,json
sys.path.insert(0,os.path.dirname(os.path.abspath(__file__)))
from j1_glb import le,grava,B
from PIL import Image
T=B+'/export/tex/corpo_Bufalo_Colossal_%s_1024.png'
for n in sys.argv[1:]:
    g,b=le(B+'/export/%s_cru.glb'%n); bi=bytearray(b); r=Image.open(T%'rugosidade').convert('RGB')
    lado=1024 if n in('PreAdulto','Adulto') else 512
    def png(k):
        im=Image.open(T%k).convert('RGB'); 
        if k=='rugosidade': c=im.split(); im=Image.merge('RGB',(Image.new('L',im.size,255),c[1],Image.new('L',im.size,0)))
        m=io.BytesIO(); im.resize((lado,lado),Image.LANCZOS).save(m,'PNG',optimize=True); return m.getvalue()
    g['images'],g['textures'],g['samplers']=[],[],[dict(magFilter=9729,minFilter=9987,wrapS=10497,wrapT=10497)]
    for i,k in enumerate(('cor','normal','rugosidade')):
        while len(bi)%4: bi.append(0)
        d=png(k); g['bufferViews'].append(dict(buffer=0,byteOffset=len(bi),byteLength=len(d))); bi+=d; g['images'].append(dict(bufferView=len(g['bufferViews'])-1,mimeType='image/png',name='T_%s_%s'%(n,k))); g['textures'].append(dict(source=i,sampler=0))
    assert len(g['materials'])==1; g['materials'][0]=dict(name='M_Bufalo_'+n,pbrMetallicRoughness=dict(baseColorTexture=dict(index=0),metallicRoughnessTexture=dict(index=2),metallicFactor=0,roughnessFactor=1),normalTexture=dict(index=1),doubleSided=True)
    print(n,grava(B+'/export/envio/Bufalo_%s.glb'%n,g,bi),'MB',[x['name'] for x in g['nodes'] if 'mesh' in x],len(g['skins'][0]['joints']))
