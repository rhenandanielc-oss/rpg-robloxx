"""ver <blend>: blender -b x.blend -P build/ver.py -- saida_prefixo motor(W|T|E) vista1,vista2 [LxA]"""
import bpy,sys,os; sys.path.insert(0,os.path.abspath('build')); from cena import *
a=sys.argv[sys.argv.index('--')+1:]; sc=bpy.context.scene; luz(sc,'BLENDER_EEVEE' if a[1]=='E' else 'BLENDER_WORKBENCH',tex=a[1]=='T')
if a[1]=='E': sc.eevee.taa_render_samples=24
if 'noite' in a: b_=sc.world.node_tree.nodes['Background']; b_.inputs[0].default_value=(.05,.06,.10,1); b_.inputs[1].default_value=.6; [setattr(o.data,'energy',o.data.energy*.12) for o in sc.objects if o.type=='LIGHT']; a.remove('noite')
r=tuple(int(x) for x in a[3].split('x')) if len(a)>3 else None
for v in a[2].split(','): vista(sc,v,a[0]+v+'.png',r)
print('PRONTO')
