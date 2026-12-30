"""Poe as 3 texturas dentro do GLB (cor, normal, rugosidade) para enviar um arquivo so por animal: export/envio/<nome>.glb. python build/embutir.py [nomes]"""
import json,struct,os,sys,io
from concurrent.futures import ThreadPoolExecutor
from PIL import Image
B=os.path.dirname(os.path.dirname(os.path.abspath(__file__))); E=B+'/export/'; S=E+'envio/'; os.makedirs(S,exist_ok=True)
def faz(n):
    b=open(E+n+'.glb','rb').read(); L=struct.unpack('<I',b[12:16])[0]; g=json.loads(b[20:20+L]); q=20+L; T=struct.unpack('<I',b[q:q+4])[0]; bi=bytearray(b[q+8:q+8+T])
    r=Image.open(E+'tex/T_%s_rug.png'%n).convert('L'); z=Image.new('L',r.size,0); m=io.BytesIO(); Image.merge('RGB',(Image.new('L',r.size,255),r,z)).save(m,'PNG',optimize=True)
    I=[('cor',open(E+'tex/T_%s_cor.png'%n,'rb').read()),('normal',open(E+'tex/T_%s_normal.png'%n,'rb').read()),('rug',m.getvalue())]; g['images']=[]; g['textures']=[]; g['samplers']=[dict(magFilter=9729,minFilter=9987,wrapS=10497,wrapT=10497)]
    for i,(k,d) in enumerate(I):
        while len(bi)%4: bi.append(0)
        g['bufferViews'].append(dict(buffer=0,byteOffset=len(bi),byteLength=len(d))); bi+=d; g['images'].append(dict(bufferView=len(g['bufferViews'])-1,mimeType='image/png',name='T_%s_%s'%(n,k))); g['textures'].append(dict(source=i,sampler=0))
    while len(bi)%4: bi.append(0)
    assert len(g['materials'])==1; M=g['materials'][0]; M['name']='M_'+n; M['pbrMetallicRoughness']=dict(baseColorTexture=dict(index=0),metallicRoughnessTexture=dict(index=2),metallicFactor=1,roughnessFactor=1); M['normalTexture']=dict(index=1)
    g['buffers'][0]['byteLength']=len(bi); j=json.dumps(g,separators=(',',':')).encode(); j+=b' '*(-len(j)%4); o=struct.pack('<III',0x46546C67,2,12+8+len(j)+8+len(bi))+struct.pack('<II',len(j),0x4E4F534A)+j+struct.pack('<II',len(bi),0x004E4942)+bytes(bi); open(S+n+'.glb','wb').write(o); return n,round(len(o)/1e6,2)
N=sys.argv[1:] or list(json.load(open(E+'clipes.json',encoding='utf-8')))
with ThreadPoolExecutor(4) as p: R=dict(p.map(faz,N))
print(len(R),'maior',max(R.values()),'total',round(sum(R.values()),1),R)
