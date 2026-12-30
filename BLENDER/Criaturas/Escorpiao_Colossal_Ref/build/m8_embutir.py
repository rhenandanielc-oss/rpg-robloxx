"""poe cor/normal/rugosidade dentro dos GLB. python build/m8_embutir.py Adulto PreAdulto Jovem Filhote"""
import sys,io,os,struct,json
from PIL import Image
B=os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
def le(p):
    b=open(p,'rb').read(); L=struct.unpack('<I',b[12:16])[0]; g=json.loads(b[20:20+L]); q=20+L; T=struct.unpack('<I',b[q:q+4])[0]; return g,b[q+8:q+8+T]
def grava(p,g,bi):
    while len(bi)%4: bi.append(0)
    g['buffers']=[dict(byteLength=len(bi))]; j=json.dumps(g,separators=(',',':')).encode(); j+=b' '*(-len(j)%4)
    open(p,'wb').write(struct.pack('<III',0x46546C67,2,28+len(j)+len(bi))+struct.pack('<II',len(j),0x4E4F534A)+j+struct.pack('<II',len(bi),0x004E4942)+bytes(bi)); return round(os.path.getsize(p)/1e6,2)
def png(im,lado):
    m=io.BytesIO(); im.resize((lado,lado),Image.LANCZOS).save(m,'PNG',optimize=True); return m.getvalue()
def rug(p,met=None):
    r=Image.open(p).convert('L'); return Image.merge('RGB',(Image.new('L',r.size,255),r,Image.open(met).convert('L') if met else Image.new('L',r.size,0)))
if __name__=='__main__':
    os.makedirs(B+'/export/tex',exist_ok=True)
    for n in sys.argv[1:]:
        g,b=le(B+'/export/%s_cru.glb'%n); bi=bytearray(b); lado=1024 if n in('PreAdulto','Adulto') else 512; pr='filhote' if n=='Filhote' else 'bronze'; T=B+'/tex/T_%s.png'
        L=[('T_%s_cor'%n,png(Image.open(T%(pr+'_cor')).convert('RGB'),lado)),('T_%s_normal'%n,png(Image.open(T%('filhote_normal' if n=='Filhote' else 'adulto_normal')).convert('RGB'),lado)),('T_%s_rugosidade'%n,png(rug(T%(pr+'_rug')),lado))]
        if n=='Adulto':
            S=B+'/sela/m/T_%s.png'; L+=[('T_Escorpiao_Sela_Normal',png(Image.open(S%'normal').convert('RGB'),1024)),('T_Escorpiao_Sela_Cor',png(Image.open(S%'base_color').convert('RGB'),1024)),('T_Escorpiao_Sela_MetalRug',png(rug(S%'roughness',S%'metallic'),1024))]
            for k,d in L[3:]: open(B+'/export/tex/sela_%s.png'%k,'wb').write(d)
        g['images'],g['textures'],g['samplers']=[],[],[dict(magFilter=9729,minFilter=9987,wrapS=10497,wrapT=10497)]
        for i,(k,d) in enumerate(L):
            while len(bi)%4: bi.append(0)
            g['bufferViews'].append(dict(buffer=0,byteOffset=len(bi),byteLength=len(d))); bi+=d; g['images'].append(dict(bufferView=len(g['bufferViews'])-1,mimeType='image/png',name=k)); g['textures'].append(dict(source=i,sampler=0))
        for i,m in enumerate(g['materials']):
            sela='Sela' in m['name']; o=3 if sela else 0; g['materials'][i]=dict(name=m['name'],doubleSided=True,normalTexture=dict(index=3 if sela else 1),pbrMetallicRoughness=dict(baseColorTexture=dict(index=4 if sela else 0),metallicRoughnessTexture=dict(index=5 if sela else 2),**({} if sela else dict(metallicFactor=0,roughnessFactor=1))))
        print(n,grava(B+'/export/envio/Escorpiao_%s.glb'%n,g,bi),'MB',[x['name'] for x in g['nodes'] if 'mesh' in x],len(g['skins'][0]['joints']),[m['name'] for m in g['materials']],[len(m['primitives']) for m in g['meshes']])
