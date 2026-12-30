import bpy,sys,os,numpy as np
o=bpy.data.objects['Baixa']; u=np.empty(len(o.data.loops)*2); o.data.uv_layers.active.data.foreach_get('uv',u); np.save(os.path.abspath('review/q/uv.npy'),u.reshape(-1,3,2)); print('PRONTO')
