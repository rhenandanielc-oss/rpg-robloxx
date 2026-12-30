"""Basilisco m2: Multi-Image to 3D (meshy-7.5, textura 4K + PBR). 30 creditos, OK do usuario em 26/12/2026.
Trava: se modelo_m2/tarefa.json existir, NAO cria outra tarefa; so acompanha/baixa a existente."""
import json, os, re, sys, time, urllib.request, urllib.error
src=open('meshy_basilisco.py',encoding='utf-8').read().split('PROMPT_IMG')[0]; exec(src)
out='modelo_m2'; os.makedirs(out,exist_ok=True); reg=os.path.join(out,'tarefa.json')
print('saldo antes:',req(BASE+'balance').get('balance'),flush=True)
r=req(BASE+'multi-image-to-3d?page_size=5&sort_by=-created_at'); r=r if isinstance(r,list) else r.get('result',[])
if r and not os.path.exists(reg): json.dump({'tarefa':r[0]['id'],'recuperada':True},open(reg,'w'))   # nunca pagar duas vezes
if os.path.exists(reg): tid=json.load(open(reg))['tarefa']
else:
    imgs=['vistas/envio/%s.jpg'%n for n in ('1_frente','2_lado','3_costas','4_lado_direito')]
    corpo={'image_urls':[data_uri(p) for p in imgs],'ai_model':'meshy-7.5','should_texture':True,'enable_pbr':True,'texture_resolution':'4k',
           'should_remesh':False,'image_enhancement':False,'target_formats':['glb']}
    try: tid=req(BASE+'multi-image-to-3d',corpo)['result']
    except urllib.error.HTTPError as e: print('ERRO',e.code,e.read().decode()[:500]); sys.exit(2)
    json.dump({'tarefa':tid,'imagens':imgs,'modelo':'meshy-7.5'},open(reg,'w'),indent=1)
print('tarefa criada',flush=True); t=esperar('multi-image-to-3d',tid)
if t['status']=='SUCCEEDED':
    for f,u in t['model_urls'].items():
        if u: urllib.request.urlretrieve(u,os.path.join(out,'CR_Basilisco_m2.'+f.replace('pre_remeshed_glb','pre.glb'))); print('baixado',f,flush=True)
    for n,u in (t.get('texture_urls') or [{}])[0].items():
        if u: urllib.request.urlretrieve(u,os.path.join(out,'T_%s.png'%n))
    if t.get('thumbnail_url'): urllib.request.urlretrieve(t['thumbnail_url'],os.path.join(out,'thumb.png'))
d=json.load(open(reg)); d.update(status=t['status'],creditos=t.get('consumed_credits')); json.dump(d,open(reg,'w'),indent=1)
print('saldo depois:',req(BASE+'balance').get('balance')); print('FIM')
