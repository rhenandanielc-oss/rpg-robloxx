import bpy, sys, os; sys.path.insert(0,os.path.abspath('build')); from cena import *
sc=bpy.context.scene; o=bpy.data.objects['Alta']; o.location.z=0; luz(sc); sc.render.resolution_x,sc.render.resolution_y=900,620
W=dict(cabE=(70,8,(0,-22,0),20),cabD=(-70,8,(0,-22,0),20),face=(0,5,(0,-24,-.5),17),bocaE=(40,5,(0,-24,-1),14),bocain=(0,-5,(0,-24,-2),10),topoF=(90,89.9,(0,-15,0),32),topoT=(90,89.9,(0,14,0),34),dorsoE=(75,40,(0,-4,2),26),dorsoD=(-75,40,(0,-4,2),26),garg=(40,-35,(0,-17,0),28),nadF=(90,75,(14,-9,-3),22),leque=(90,80,(0,25,0),28),placas=(0,15,(0,0,3),16),olhoE=(65,10,(4,-19.5,1),7))
VIS.update(W)
for k in W: vista(sc,k,'review/q/c1_%s.png'%k)
luz(sc,'BLENDER_EEVEE'); sc.eevee.taa_render_samples=8
for k in('cabE','dorsoE','bocaE','olhoE'): vista(sc,k,'review/q/c1c_%s.png'%k)
print('PRONTO')
