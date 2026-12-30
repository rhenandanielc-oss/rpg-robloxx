# sombra entre as mechas, por ponto da textura (para a brasa da juba lendaria). blender -b Leao_Solar_Ref_E5_rig.blend -t 2 -P build/k3_sombra.py -> export/clipes/ao_adulto.png
import bpy,os
sc=bpy.context.scene; o=bpy.data.objects["Leao_Solar_E4b"]; m=o.data.materials[0]; nt=m.node_tree
im=bpy.data.images.new("AO",1024,1024); im.colorspace_settings.name="Non-Color"; n=nt.nodes.new("ShaderNodeTexImage"); n.image=im
for k in nt.nodes: k.select=False
n.select=True; nt.nodes.active=n
sc.render.engine="CYCLES"; sc.cycles.device="CPU"; sc.cycles.samples=24; sc.world=sc.world or bpy.data.worlds.new("w"); sc.world.light_settings.distance=2.6
for x in bpy.data.objects: x.select_set(x is o); x.hide_render=x is not o
bpy.context.view_layer.objects.active=o; sc.render.bake.margin=6
bpy.ops.object.bake(type="AO"); im.filepath_raw=os.path.abspath("export/clipes/ao_adulto.png"); im.file_format="PNG"; im.save(); print("AO_OK")
