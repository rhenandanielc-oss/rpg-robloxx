import sys; sys.path.insert(0,'build'); from esq import *; import io
z=np.load('tmp/corpo.npz'); nm,pai,bind,rest,loc,BW,_=esqueleto(); j,B=ler('../../Envio_2712/Bebes/Leao_Bebe.glb'); pr=j['meshes'][0]['primitives'][0]; js=j['skins'][0]['joints']; assert [j['nodes'][i]['name'] for i in js]==nm; a=pr['attributes']
def poe(i,x,ct,tp):
    while len(B)%4: B.append(0)
    x=np.ascontiguousarray(x); j['bufferViews'].append({'buffer':0,'byteOffset':len(B),'byteLength':x.nbytes}); B.extend(x.tobytes()); ac=j['accessors'][i]; ac.clear(); ac.update(bufferView=len(j['bufferViews'])-1,byteOffset=0,count=len(x),componentType=ct,type=tp)
    if tp=='VEC3': ac.update(min=[float(v) for v in x.min(0)],max=[float(v) for v in x.max(0)])
W=z['W']; o=np.argsort(-W,1)[:,:4]; w=np.take_along_axis(W,o,1).astype('<f4'); w/=w.sum(1,keepdims=True); o[w==0]=0
poe(a['POSITION'],z['P'].astype('<f4'),5126,'VEC3'); poe(a['NORMAL'],z['N'].astype('<f4'),5126,'VEC3'); poe(a['TEXCOORD_0'],z['U'].astype('<f4'),5126,'VEC2'); poe(a['JOINTS_0'],o.astype('u1'),5121,'VEC4'); poe(a['WEIGHTS_0'],w,5126,'VEC4'); poe(pr['indices'],z['T'].astype('<u2').ravel(),5123,'SCALAR'); poe(j['skins'][0]['inverseBindMatrices'],np.array([np.linalg.inv(M).T.ravel() for M in bind],'<f4'),5126,'MAT4')
def qt(R):
    w=np.sqrt(max(0,1+R[0,0]+R[1,1]+R[2,2]))/2
    if w>.1: return [(R[2,1]-R[1,2])/(4*w),(R[0,2]-R[2,0])/(4*w),(R[1,0]-R[0,1])/(4*w),w]
    v,q=np.linalg.eigh(np.array([[R[0,0]-R[1,1]-R[2,2],R[1,0]+R[0,1],R[2,0]+R[0,2],R[2,1]-R[1,2]],[0,R[1,1]-R[0,0]-R[2,2],R[2,1]+R[1,2],R[0,2]-R[2,0]],[0,0,R[2,2]-R[0,0]-R[1,1],R[1,0]-R[0,1]],[0,0,0,R[0,0]+R[1,1]+R[2,2]]]).T/3); return q[:,-1].tolist()
for k,i in enumerate(js):
    L=bind[k] if pai[k]<0 else np.linalg.inv(bind[pai[k]])@bind[k]; j['nodes'][i]['translation']=[float(x) for x in L[:3,3]]; q=qt(L[:3,:3]); assert np.abs(Rq(q)-L[:3,:3]).max()<1e-3,nm[k]; j['nodes'][i]['rotation']=[float(x) for x in q]
for i,f in enumerate(('cor','normal','rug')):
    b=open('tex/T_%s.png'%('dourado_filhote_cor' if f=='cor' else 'filhote_'+f),'rb').read()
    while len(B)%4: B.append(0)
    j['bufferViews'].append({'buffer':0,'byteOffset':len(B),'byteLength':len(b)}); B.extend(b); j['images'][i].update(bufferView=len(j['bufferViews'])-1,mimeType='image/png')
import cara_bebe as cb; B=cb.compacta(j,B); gravar('../../Envio_2712/Bebes/Leao_Bebe2.glb',j,B); print('GLB',len(B)//1024,'KB imagens',[i.get('name') for i in j['images']])
