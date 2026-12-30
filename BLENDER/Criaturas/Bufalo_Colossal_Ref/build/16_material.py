"""Material natural: albedo corrigido (tex/), metal 0, especular 0,25 (o especular do Meshy deixa o pelo cinza),
rugosidade: pelo ~0,85, chifre ~0,45 (queratina com brilho discreto), casco ~0,6, pela mascara de zonas (R chifre, G casco).
Normal do Meshy mantida. Caminhos relativos ao .blend; imagens nao empacotadas (arquivo de trabalho).
Uso: blender -b <entrada.blend> -P 16_material.py -- <albedo.png> <mascara_zonas.png> <saida.blend>"""
import bpy, sys, os
A = sys.argv[sys.argv.index("--") + 1:]; ALB, MZ, SAIDA = [os.path.abspath(a) for a in A[:3]]
ob = bpy.data.objects["Bufalo_Meshy"]; mat = ob.data.materials[0]; mat.name = "Bufalo_Pelo"; nt = mat.node_tree; N = nt.nodes; L = nt.links
bsdf = next(n for n in N if n.type == "BSDF_PRINCIPLED")
for n in list(N):
    if n.type == "TEX_IMAGE" and n.outputs["Color"].links and n.outputs["Color"].links[0].to_socket == bsdf.inputs["Base Color"]: alb = n
alb.image = bpy.data.images.load(ALB, check_existing=True); alb.image.colorspace_settings.name = "sRGB"
for s in ("Metallic",):
    for l in list(bsdf.inputs[s].links): nt.links.remove(l)
    bsdf.inputs[s].default_value = 0.0
for l in list(bsdf.inputs["Roughness"].links): nt.links.remove(l)
bsdf.inputs["Specular IOR Level"].default_value = 0.25
mz = N.new("ShaderNodeTexImage"); mz.image = bpy.data.images.load(MZ, check_existing=True); mz.image.colorspace_settings.name = "Non-Color"
mz.location = (alb.location.x, alb.location.y - 600)
L.new(alb.inputs["Vector"].links[0].from_socket if alb.inputs["Vector"].links else N.new("ShaderNodeUVMap").outputs[0], mz.inputs["Vector"]) if alb.inputs["Vector"].links else None
sep = N.new("ShaderNodeSeparateColor"); L.new(mz.outputs["Color"], sep.inputs[0])
m1 = N.new("ShaderNodeMix"); m1.data_type = "FLOAT"; m1.inputs["A"].default_value = 0.85; m1.inputs["B"].default_value = 0.60
L.new(sep.outputs["Green"], m1.inputs["Factor"])
m2 = N.new("ShaderNodeMix"); m2.data_type = "FLOAT"; m2.inputs["B"].default_value = 0.45
L.new(m1.outputs["Result"], m2.inputs["A"]); L.new(sep.outputs["Red"], m2.inputs["Factor"]); L.new(m2.outputs["Result"], bsdf.inputs["Roughness"])
bpy.ops.file.unpack_all(method="USE_LOCAL") if False else None
for im in bpy.data.images:
    if im.packed_file and im.name not in (alb.image.name, mz.image.name): pass
bpy.ops.wm.save_as_mainfile(filepath=SAIDA, relative_remap=True)
print("MATERIAL_OK", SAIDA, [(im.name, im.filepath, bool(im.packed_file)) for im in bpy.data.images])
