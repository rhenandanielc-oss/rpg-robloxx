"""UV e bake da malha de jogo 'Bufalo_Colossal' a partir da fonte 'Bufalo_HIGH_fonte' (mesmo arquivo):
- UV por cartas grandes (uv_regioes.py); rosto/focinho com 2x a densidade, chifres 1,5x; empacota com margem;
- material unico de jogo M_Bufalo_Colossal (especular 0,25, metal 0, verso das faces oculto como no Roblox);
- bake Cycles selecionado->ativo: cor (DIFFUSE so COLOR, sem luz), normal (tangente), rugosidade;
- mestre RES (2048) e versao de jogo 1024 em <dir_tex>.
Uso: blender -b <low.blend> -P 20_uv_bake.py -- <saida.blend> <dir_tex> [res=2048] [extrusao=0.12]"""
import bpy, bmesh, sys, os, time
import numpy as np
A = sys.argv[sys.argv.index("--") + 1:]
OUT, TEX = os.path.abspath(A[0]), os.path.abspath(A[1]); RES = int(A[2]) if len(A) > 2 else 2048; EXT = float(A[3]) if len(A) > 3 else 0.12
os.makedirs(TEX, exist_ok=True); t0 = time.time(); sc = bpy.context.scene
lo = bpy.data.objects["Bufalo_Colossal"]; hi = bpy.data.objects["Bufalo_HIGH_fonte"]; me = lo.data
hi.hide_render = False; hi.hide_viewport = False
zf = np.empty(len(me.polygons), np.int32); me.attributes["ZonaFace"].data.foreach_get("value", zf)
cH = np.empty(len(hi.data.vertices) * 3, np.float32); hi.data.vertices.foreach_get("co", cH); Y0 = float(cH[1::3].min())
def rosto(c): return c.y < Y0 + 3.2 and abs(c.x) < 2.6 and 4.0 < c.z < 11.0
while me.uv_layers: me.uv_layers.remove(me.uv_layers[0])
me.uv_layers.new(name="UV")
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__))); from uv_regioes import uv_regioes, estat
for p in me.polygons: p.material_index = 0
print("UV cartas", uv_regioes(lo, 55.0, 700, 10), "(verts com UV, distorcao p5, p95)", estat(lo), flush=True)
bm = bmesh.new(); bm.from_mesh(me); uvl = bm.loops.layers.uv.active; bm.faces.ensure_lookup_table()
vis = set(); n_esc = {}
for f in bm.faces:
    if f.index in vis: continue
    ilha = []; pilha = [f]; vis.add(f.index)
    while pilha:
        g = pilha.pop(); ilha.append(g)
        for l in g.loops:
            e = l.edge
            for h in e.link_faces:
                if h.index in vis: continue
                ok = True
                for v in e.verts:
                    a = next(x[uvl].uv for x in g.loops if x.vert == v); b = next(x[uvl].uv for x in h.loops if x.vert == v)
                    if (a - b).length > 1e-6: ok = False
                if ok: vis.add(h.index); pilha.append(h)
    fch = sum(1 for g in ilha if zf[g.index] == 1) / len(ilha)
    fr = sum(1 for g in ilha if zf[g.index] == 0 and rosto(g.calc_center_median())) / len(ilha)
    esc = 1.5 if fch > 0.5 else 2.0 if fr > 0.5 else 1.0
    if esc != 1.0:
        cs = [l[uvl].uv.copy() for g in ilha for l in g.loops]; c = sum(cs, cs[0] * 0) / len(cs)
        for g in ilha:
            for l in g.loops: l[uvl].uv = c + (l[uvl].uv - c) * esc
        n_esc[esc] = n_esc.get(esc, 0) + 1
bm.to_mesh(me); bm.free(); print("UV ilhas ampliadas (escala: n)", n_esc)
bpy.context.view_layer.objects.active = lo
bpy.ops.object.mode_set(mode="EDIT"); bpy.ops.mesh.select_all(action="SELECT"); bpy.ops.uv.pack_islands(rotate=True, margin=0.003); bpy.ops.object.mode_set(mode="OBJECT")
lm = bpy.data.materials.new("M_Bufalo_Colossal"); lm.use_nodes = True; nt = lm.node_tree; lb = nt.nodes["Principled BSDF"]
lb.inputs["Specular IOR Level"].default_value = 0.25; lb.inputs["Metallic"].default_value = 0.0; lm.use_backface_culling = True
IM = {}
for nome, cs in (("cor", "sRGB"), ("normal", "Non-Color"), ("rugosidade", "Non-Color")):
    im = bpy.data.images.new("Bufalo_Colossal_%s" % nome, RES, RES, alpha=False, float_buffer=(nome == "normal")); im.colorspace_settings.name = cs; IM[nome] = im
    nd = nt.nodes.new("ShaderNodeTexImage"); nd.image = im; nd.name = nome
nm = nt.nodes.new("ShaderNodeNormalMap"); L = nt.links
L.new(nt.nodes["cor"].outputs["Color"], lb.inputs["Base Color"]); L.new(nt.nodes["rugosidade"].outputs["Color"], lb.inputs["Roughness"])
L.new(nt.nodes["normal"].outputs["Color"], nm.inputs["Color"]); L.new(nm.outputs[0], lb.inputs["Normal"])
me.materials.clear(); me.materials.append(lm)
sc.render.engine = "CYCLES"; sc.cycles.samples = 4
try:
    pr = bpy.context.preferences.addons["cycles"].preferences
    for t in ("OPTIX", "CUDA", "HIP", "ONEAPI"):
        try:
            pr.compute_device_type = t; pr.get_devices()
            if any(d.type == t for d in pr.devices):
                for d in pr.devices: d.use = True
                sc.cycles.device = "GPU"; print("BAKE GPU", t); break
        except Exception: pass
except Exception: pass
bk = sc.render.bake; bk.margin = 8
def assar(nome, tipo, **kw):
    for nd in nt.nodes: nd.select = False
    nt.nodes[nome].select = True; nt.nodes.active = nt.nodes[nome]
    bk.use_selected_to_active = True; bk.cage_extrusion = EXT; bk.max_ray_distance = 3 * EXT
    t = time.time(); bpy.ops.object.bake(type=tipo, **kw); print("BAKE", nome, tipo, round(time.time() - t, 1), "s", flush=True)
for o in sc.objects: o.select_set(False)
hi.select_set(True); lo.select_set(True); bpy.context.view_layer.objects.active = lo
assar("cor", "DIFFUSE", pass_filter={"COLOR"})
assar("normal", "NORMAL", normal_space="TANGENT")
assar("rugosidade", "ROUGHNESS")
for k, im in IM.items():
    im.filepath_raw = os.path.join(TEX, "Bufalo_Colossal_%s_%d.png" % (k, RES)); im.file_format = "PNG"; im.save()
    c = im.copy(); c.scale(1024, 1024); c.filepath_raw = os.path.join(TEX, "Bufalo_Colossal_%s_1024.png" % k); c.file_format = "PNG"; c.save()
    bpy.data.images.remove(c); im.filepath = im.filepath_raw; im.source = "FILE"
sc.render.engine = "BLENDER_EEVEE"; hi.hide_render = True; hi.hide_viewport = True
bpy.ops.wm.save_as_mainfile(filepath=OUT, relative_remap=True); print("BAKE_OK", round(time.time() - t0, 1), "s")
