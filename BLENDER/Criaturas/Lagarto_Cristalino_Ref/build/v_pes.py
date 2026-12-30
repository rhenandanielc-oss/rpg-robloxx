import bpy,sys,os; sys.path.insert(0,os.path.abspath('build')); from cena import *
sc=bpy.context.scene; luz(sc); VIS['a']=(20,35,(2.7,-6.6,.6),4.5); VIS['b']=(0,89.9,(2.7,-6.6,.6),4.5); VIS['c']=(20,35,(2.8,.6,.6),4.5); VIS['d']=(0,89.9,(2.8,.6,.6),4.5)
[vista(sc,v,'review/q/p_%s.png'%v,(900,700)) for v in 'abcd']
