"""cor da textura do Meshy por vertice da alta (so para achar dentes e olhos). python build/m4_cormeshy.py -> assado/corvert.npz"""
import json, struct, io, numpy as np; from PIL import Image; Image.MAX_IMAGE_PIXELS=None
b=open('meshy/m1/modelo.glb','rb').read(); jl=struct.unpack('<I',b[12:16])[0]; g=json.loads(b[20:20+jl]); bn=b[28+jl:]
def ac(i):
    a=g['accessors'][i]; v=g['bufferViews'][a['bufferView']]; t={5126:'<f4',5125:'<u4',5123:'<u2'}[a['componentType']]; n={'SCALAR':1,'VEC2':2,'VEC3':3}[a['type']]; o=v.get('byteOffset',0)+a.get('byteOffset',0); return np.frombuffer(bn,t,a['count']*n,o).reshape(-1,n)
p=g['meshes'][0]['primitives'][0]; co=ac(p['attributes']['POSITION']); uv=ac(p['attributes']['TEXCOORD_0']); m=g['materials'][p['material']]; ti=g['textures'][m['pbrMetallicRoughness']['baseColorTexture']['index']]['source']; v=g['bufferViews'][g['images'][ti]['bufferView']]; o=v.get('byteOffset',0); im=np.asarray(Image.open(io.BytesIO(bn[o:o+v['byteLength']])).convert('RGB').resize((2048,2048),Image.BOX)); print(co.shape,im.shape,g['nodes'])
x=(uv[:,0]%1*2047).astype(int); y=(uv[:,1]%1*2047).astype(int); c=im[y,x]; q=np.stack([co[:,0],-co[:,2],co[:,1]],1); d=np.load('meshy/m1_geo.npz')['co']; print(q.min(0),q.max(0),d.min(0),d.max(0)); np.savez_compressed('assado/corvert.npz',co=q.astype('f4'),cor=c)
