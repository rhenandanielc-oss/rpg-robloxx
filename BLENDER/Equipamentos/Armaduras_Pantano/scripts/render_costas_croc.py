# Close das costas do capuz do Crocodilo (de tras e de tras-lados), para ver o vao entre a touca e o cranio.
import bpy, sys, os
from mathutils import Vector
exec(open(os.path.join(os.path.dirname(bpy.data.filepath), '..', 'scripts', 'render_cabeca_croc.py'), encoding='utf-8').read().split('alvo = Vector')[0])
alvo = Vector((x0, 0.1, 5.7))
for nome, d in (('ct0', (0, 1, 0.15)), ('ct35', (0.57, 0.82, 0.15)), ('ctm35', (-0.57, 0.82, 0.15)), ('ct70', (0.94, 0.34, 0.15))):
    cam.location = alvo + Vector(d).normalized() * 20; cam.data.ortho_scale = 3.0
    cam.rotation_euler = (alvo - cam.location).to_track_quat('-Z', 'Y').to_euler()
    sc.render.filepath = out + '_' + nome + '.png'; bpy.ops.render.render(write_still=True)
