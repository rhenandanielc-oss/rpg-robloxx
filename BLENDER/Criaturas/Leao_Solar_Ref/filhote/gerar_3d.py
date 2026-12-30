"""Leao filhote: Multi-Image to 3D (meshy-7.5). ~30 creditos, OK do usuario em 28/12/2026 ("Pode criar"). Trava: com tarefa.json nao cria outra.
Vista de costas fora do envio: a cauda dela esta pendurada e na de lado esta estendida (daria duas caudas)."""
import os,sys; os.chdir(os.path.dirname(os.path.abspath(__file__)))
exec(open('../../Basilisco_Ref/meshy/meshy_basilisco.py',encoding='utf-8').read().split('PROMPT_IMG')[0]); import urllib.error
out='modelo'; os.makedirs(out,exist_ok=True); reg=out+'/tarefa.json'; print('saldo',req(BASE+'balance').get('balance'),flush=True)
if os.path.exists(reg): tid=json.load(open(reg))['tarefa']
else:
    c={'image_urls':[data_uri('imagem/%s.png'%n) for n in('frente','lado','angulo')],'ai_model':'meshy-7.5','should_texture':True,'enable_pbr':True,'texture_resolution':'4k','image_enhancement':False,'should_remesh':True,'topology':'triangle','target_polycount':13000,'save_pre_remeshed_model':True,'target_formats':['glb']}
    try: tid=req(BASE+'multi-image-to-3d',c)['result']
    except urllib.error.HTTPError as e: print('ERRO',e.code,e.read().decode()[:500]); sys.exit(2)
    json.dump({'tarefa':tid},open(reg,'w')); print('criada',flush=True)
while True:
    try: t=req(BASE+'multi-image-to-3d/'+tid)
    except Exception: time.sleep(8); continue
    if t['status'] in('SUCCEEDED','FAILED','CANCELED'): break
    time.sleep(8)
if t['status']=='SUCCEEDED':
    for f,u in t['model_urls'].items():
        if u: urllib.request.urlretrieve(u,out+'/'+('pre.glb' if 'pre' in f else 'leaozinho.'+f))
    for n,u in (t.get('texture_urls') or [{}])[0].items():
        if u: urllib.request.urlretrieve(u,out+'/T_%s.png'%n)
json.dump({'tarefa':tid,'status':t['status'],'creditos':t.get('consumed_credits'),'erro':t.get('task_error')},open(reg,'w'),indent=1)
print(t['status'],t.get('consumed_credits'),'saldo',req(BASE+'balance').get('balance'),os.listdir(out))
