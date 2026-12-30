import bpy,sys,os; sys.path.insert(0,os.path.abspath('build')); from cena import *
sc=bpy.context.scene; luz(sc); VIS['x']=(90,0,(0,-9.4,3.9),4.0); VIS['f']=(0,0,(0,-9.4,3.9),4.0); VIS['t']=(45,12,(0,-9.6,3.9),4.0)
[vista(sc,v,'review/q/c_%s.png'%v,(1200,900)) for v in 'xft']
