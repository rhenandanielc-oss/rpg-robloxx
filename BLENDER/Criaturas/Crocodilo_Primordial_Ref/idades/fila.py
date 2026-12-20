"""As 5 idades em tamanho real do jogo, lado a lado, com um boneco de 5 studs. Uso: blender -b --factory-startup -P fila.py"""
import bpy, os, math, json
from mathutils import Vector as V
D = os.path.dirname(os.path.abspath(__file__)); O = os.path.join(D, "export_r1"); sc = bpy.context.scene
for o in list(bpy.data.objects): bpy.data.objects.remove(o)
x = 0
for n in ("Filhote", "Jovem", "PreAdulto", "Adulto", "Anciao"):
    r = json.load(open(os.path.join(O, "idade_%s.json" % n)))
    with bpy.data.libraries.load(os.path.join(O, "CR_Croc_%s.blend" % n), link=False) as (s, d): d.objects = ["CR_Croc_LOW"]
    o = d.objects[0]; sc.collection.objects.link(o); o.modifiers.clear(); o.parent = None; x += r["largura"] / 2; c = [v.co.y for v in o.data.vertices]
    o.scale = (r["escala"],) * 3; o.location = (x, -min(c) * r["escala"], 0); x += r["largura"] / 2 + 2.2
def cubo(p, t, c):
    bpy.ops.mesh.primitive_cube_add(size=1, location=p); b = bpy.context.object; b.scale = t; m = bpy.data.materials.new("b"); m.use_nodes = True; m.node_tree.nodes["Principled BSDF"].inputs[0].default_value = (*c, 1); b.data.materials.append(m)
for p, t, c in (((0, 0, 3), (2, 1, 2), (.1, .3, .6)), ((-.5, 0, 1), (.95, 1, 2), (.1, .1, .12)), ((.5, 0, 1), (.95, 1, 2), (.1, .1, .12)), ((0, 0, 4.6), (1.2, 1.2, 1.2), (.7, .5, .35)), ((-1.5, 0, 3), (.95, 1, 2), (.7, .5, .35)), ((1.5, 0, 3), (.95, 1, 2), (.7, .5, .35))): cubo((p[0] - 4, p[1] + 1, p[2]), t, c)
bpy.ops.mesh.primitive_plane_add(size=600); g = bpy.context.object; m = bpy.data.materials.new("g"); m.use_nodes = True; m.node_tree.nodes["Principled BSDF"].inputs[0].default_value = (.2, .19, .14, 1); m.node_tree.nodes["Principled BSDF"].inputs["Roughness"].default_value = 1; g.data.materials.append(m)
w = bpy.data.worlds.new("W"); sc.world = w; w.use_nodes = True; w.node_tree.nodes["Background"].inputs[0].default_value = (.5, .55, .6, 1)
s = bpy.data.objects.new("S", bpy.data.lights.new("S", "SUN")); s.data.energy = 3.2; s.rotation_euler = (math.radians(42), 0, math.radians(35)); sc.collection.objects.link(s)
cam = bpy.data.objects.new("C", bpy.data.cameras.new("C")); sc.collection.objects.link(cam); sc.camera = cam; cam.location = (x * .36, -50, 11); cam.rotation_euler = (V((x * .40, 6, 2.5)) - cam.location).to_track_quat("-Z", "Y").to_euler(); cam.data.lens = 32
sc.render.engine = "BLENDER_EEVEE"; sc.view_settings.view_transform = "Standard"; sc.render.resolution_x, sc.render.resolution_y = 1800, 640; sc.render.filepath = os.path.join(os.path.dirname(D), "review", "idades_2012", "fila.png"); bpy.ops.render.render(write_still=True)
