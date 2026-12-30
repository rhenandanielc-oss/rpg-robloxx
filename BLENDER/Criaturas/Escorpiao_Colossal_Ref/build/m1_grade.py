"""vistas com grade em unidades do modelo (metadados em .txt; a grade entra com grade2.py). blender -b X.blend -P build/m1_grade.py -- nome:eixo:cx,cy,cz:escala ..."""
import bpy, sys, os
from mathutils import Vector as V
s=bpy.context.scene; s.render.engine='BLENDER_WORKBENCH'; sh=s.display.shading; sh.light='STUDIO'; sh.color_type='SINGLE'; sh.single_color=(.7,.62,.55); sh.show_cavity=True; sh.cavity_type='BOTH'; sh.show_specular_highlight=False; sh.background_type='VIEWPORT'; sh.background_color=(.9,.9,.9)
s.view_settings.view_transform='Standard'; cam=bpy.data.objects.new('CG',bpy.data.cameras.new('CG')); s.collection.objects.link(cam); s.camera=cam; cam.data.type='ORTHO'; cam.data.clip_end=1000; W,H=1000,1000; s.render.resolution_x,s.render.resolution_y=W,H
D={'cima':((0,0,1),(0,1,0)),'baixo':((0,0,-1),(0,1,0)),'lado':((1,0,0),(0,0,1)),'dir':((-1,0,0),(0,0,1)),'frente':((0,-1,0),(0,0,1)),'costas':((0,1,0),(0,0,1))}
from mathutils import Matrix as M
for a in sys.argv[sys.argv.index('--')+1:]:
    n,e,c,k,*ob=a.split(':');
    if ob:
        for q in bpy.data.objects:
            if q.type=='MESH': q.hide_render=q.name!=ob[0]
    c=V([float(x) for x in c.split(',')]); k=float(k); d,u=[V(x) for x in D[e]]; r=u.cross(d); m=M((r,u,d)).transposed().to_4x4(); cl=0.0
    m.translation=c+d*(3 if k<5 else 200); cam.matrix_world=m; cam.data.ortho_scale=k; s.render.filepath=os.path.abspath('review/q/g_%s.png'%n); bpy.ops.render.render(write_still=True)
    open('review/q/g_%s.txt'%n,'w').write(repr((tuple(c.dot(r) for _ in [0])+tuple(c.dot(u) for _ in [0]),tuple(r),tuple(u),k)))
