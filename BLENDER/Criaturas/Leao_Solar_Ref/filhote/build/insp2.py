import sys; sys.path.insert(0,'build'); from juntas import *; import glob,json
D='../export/clipes/json/'; fs=sorted(glob.glob(D+'*.json')); print(len(fs))
for b in('Mandibula','Palpebra_D','Palpebra_E','Orelha_D','Lingua1','Labio_D','Quadril'):
    R=[]
    for f in fs:
        d=json.load(open(f)); q=d['ossos'].get(b)
        if q is None: continue
        q=np.array(q).reshape(-1,7); a=np.degrees(2*np.arccos(np.clip(abs(q[:,3]),0,1))); i=a.argmax(); R.append((round(float(a[i])),round(float(np.linalg.norm(q[:,4:],axis=1).max()),2),d['nome'],q[i,:3].round(2).tolist()))
    R.sort(reverse=True); print(b,R[:5],[r for r in R if r[2].startswith(('Dormir','Repouso'))][:3])
j,B,v,t=corpo('../export/envio/Leao_Filhote.glb'); nm,BW=ossos(j,B); H={n:M for n,M in zip(nm,BW)}
for b in('Palpebra_D','Labio_D','Mandibula','Lingua1','Orelha_D'):
    k=nm.index(b); w=(v['WEIGHTS_0']*(v['JOINTS_0']==k)).sum(1); m=w>.3; w=w/255 if w.max()>2 else w; q=v['POSITION'][m]; print(b,m.sum(),q.min(0).round(2) if m.any() else '',q.max(0).round(2) if m.any() else '', 'eixos',H[b][:3,:3].round(2).tolist())
