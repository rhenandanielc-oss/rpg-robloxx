import bpy,sys,os; sys.path.insert(0,os.path.abspath('build')); from cena import *; import cavaleiro
sc=bpy.context.scene; luz(sc,'BLENDER_EEVEE'); sc.eevee.taa_render_samples=16; rg=bpy.data.objects['Lagarto_Rig']; VIS.update(s1=(50,22,(0,-.6,5.6),9),s2=(90,4,(0,-.6,5.2),10),s3=(0,12,(0,-.6,5.2),10),s4=(140,30,(0,-.6,5.4),10),s5=(60,-25,(0,-.6,4),10),c1=(48,14,(0,-1,5),20),c2=(0,8,(0,0,5.5),16),c3=(90,5,(0,-.5,5.5),21))
cav=cavaleiro.poe(rg)
for o in cav[1:]: o.hide_render=True
for v in('s1','s2','s3','s4','s5'): vista(sc,v,'review/q/%s.png'%v,(760,560))
for o in cav[1:]: o.hide_render=False
for v in('c1','c2','c3'): vista(sc,v,'review/q/%s.png'%v,(760,560))
