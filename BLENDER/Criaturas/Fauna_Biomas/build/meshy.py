"""Fauna no Meshy: Image to 3D (meshy-7.5, textura 2K + PBR, malha ja reduzida e a original guardada). 30 creditos por modelo; creditos liberados pelo usuario em 27/12/2026.
Trava: se modelo/<nome>/tarefa.json existir, NAO cria outra tarefa. So envia imagem conferida (lista nomes na linha de comando).
Uso: python -I build/meshy.py <nome> [nome ...]   (ate 5 ao mesmo tempo)"""
import json, os, sys, time, urllib.request, urllib.error, threading
os.chdir(os.path.join(os.path.dirname(os.path.abspath(__file__)), ".."))
src=open('../Basilisco_Ref/meshy/meshy_basilisco.py',encoding='utf-8').read().split('PROMPT_IMG')[0]; exec(src)
TRI={'mariposa':7000,'lebre':8000,'gaivota':8000,'corvo':8000}
def um(n,sem):
    with sem:
        out='modelo/'+n; os.makedirs(out,exist_ok=True); reg=out+'/tarefa.json'
        try:
            if os.path.exists(reg): tid=json.load(open(reg))['tarefa']
            else:
                corpo={'image_url':data_uri('imagem/%s.png'%n),'ai_model':'meshy-7.5','should_texture':True,'enable_pbr':True,'texture_resolution':'2k','image_enhancement':False,
                       'should_remesh':True,'topology':'triangle','target_polycount':TRI.get(n,10000),'save_pre_remeshed_model':True,'target_formats':['glb']}
                tid=req(BASE+'image-to-3d',corpo)['result']; json.dump({'tarefa':tid},open(reg,'w'))
            while True:
                try: t=req(BASE+'image-to-3d/'+tid)
                except Exception as e: time.sleep(8); continue
                if t['status'] in ('SUCCEEDED','FAILED','CANCELED'): break
                time.sleep(8)
            if t['status']=='SUCCEEDED':
                for f,u in t['model_urls'].items():
                    if u: urllib.request.urlretrieve(u,out+'/'+('pre.glb' if 'pre' in f else n+'.'+f))
                for k,u in (t.get('texture_urls') or [{}])[0].items():
                    if u: urllib.request.urlretrieve(u,out+'/T_%s.png'%k)
                if t.get('thumbnail_url'): urllib.request.urlretrieve(t['thumbnail_url'],out+'/thumb.png')
            json.dump({'tarefa':tid,'status':t['status'],'creditos':t.get('consumed_credits'),'erro':t.get('task_error')},open(reg,'w'),indent=1)
            print(n,t['status'],t.get('consumed_credits'),flush=True)
        except urllib.error.HTTPError as e: print(n,'ERRO',e.code,e.read().decode()[:300],flush=True)
        except Exception as e: print(n,'ERRO',repr(e)[:200],flush=True)
print('saldo antes',req(BASE+'balance').get('balance'),flush=True); s=threading.Semaphore(5)
T=[threading.Thread(target=um,args=(n,s)) for n in sys.argv[1:]]; [t.start() for t in T]; [t.join() for t in T]
print('saldo depois',req(BASE+'balance').get('balance'),'FIM',flush=True)
