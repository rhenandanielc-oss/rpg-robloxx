import json; src=open('meshy_basilisco.py',encoding='utf-8').read().split('PROMPT_IMG')[0]; exec(src)
print('saldo',req(BASE+'balance').get('balance'))
r=req(BASE+'multi-image-to-3d?page_size=5&sort_by=-created_at'); r=r if isinstance(r,list) else r.get('result',r)
for t in r: print(t['id'],t['status'],t.get('progress'),t.get('created_at'),t.get('consumed_credits'))
