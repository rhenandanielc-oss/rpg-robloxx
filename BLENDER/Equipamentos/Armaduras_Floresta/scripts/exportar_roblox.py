# Exporta as armaduras para o Roblox: um GLB por conjunto, cada camada um objeto (vira um MeshPart).
# Uso: blender -b armaduras_vN.blend -P exportar_roblox.py -- <pasta saida>
# Objetos com 2 materiais (pelo escuro + pelo claro) sao separados: <nome> e <nome>Claro.
# Posicoes no referencial do personagem R15 (pes em z=0, frente -Y); o Studio reposiciona pelo nome.
import bpy, bmesh, sys, os, json

out = sys.argv[sys.argv.index('--') + 1]
os.makedirs(out, exist_ok=True)
for o in list(bpy.data.objects):
    if o.name.startswith('Manequim'): bpy.data.objects.remove(o, do_unlink=True)

def separar_claro(o):
    me = o.data
    if len(me.materials) < 2: return
    bm = bmesh.new(); bm.from_mesh(me)
    claras = [f for f in bm.faces if f.material_index == 1]
    if not claras: bm.free(); return
    bm2 = bmesh.new(); m = {}
    for f in claras:
        vs = []
        for v in f.verts:
            if v not in m: m[v] = bm2.verts.new(v.co)
            vs.append(m[v])
        bm2.faces.new(vs)
    bmesh.ops.delete(bm, geom=claras, context='FACES')
    bm.to_mesh(me); bm.free()
    me2 = bpy.data.meshes.new(o.name + 'Claro'); bm2.to_mesh(me2); bm2.free()
    me2.materials.append(me.materials[1])
    for p in me2.polygons: p.use_smooth = True
    o2 = bpy.data.objects.new(o.name + 'Claro', me2)
    for c in o.users_collection: c.objects.link(o2)
    me.materials.pop(index=1)

for o in list(bpy.data.objects):
    if o.type == 'MESH': separar_claro(o)

# 16/12 vestir: botas separadas por perna e camadas do elemento do peitoral por ombro, para cada parte seguir o seu membro.
# As copias ficam com o mesmo nome base (o Blender poe .001/.002; o Studio tira o sufixo e decide o membro pela posicao).
def dividir(o, x0, por_face):
    bm = bmesh.new(); bm.from_mesh(o.data); bm.transform(o.matrix_world)
    grupos = {-1: [], 0: [], 1: []}
    if por_face:
        for f in bm.faces: grupos[-1 if f.calc_center_median().x < x0 else 1].append(f)
    else:
        vistos = set()
        for f in bm.faces:
            if f in vistos: continue
            pilha, ilha = [f], []
            vistos.add(f)
            while pilha:
                g = pilha.pop(); ilha.append(g)
                for e in g.edges:
                    for h in e.link_faces:
                        if h not in vistos: vistos.add(h); pilha.append(h)
            cx = sum(g.calc_center_median().x for g in ilha) / len(ilha)
            grupos[-1 if cx < x0 - 0.75 else (1 if cx > x0 + 0.75 else 0)].extend(ilha)
    cheios = [k for k in (-1, 0, 1) if grupos[k]]
    if len(cheios) < 2: bm.free(); return 0
    for k in cheios:
        bm2 = bmesh.new(); m = {}
        for f in grupos[k]:
            vs = []
            for v in f.verts:
                if v not in m: m[v] = bm2.verts.new(v.co)
                vs.append(m[v])
            try: bm2.faces.new(vs)
            except ValueError: pass
        me2 = bpy.data.meshes.new(o.name); bm2.to_mesh(me2); bm2.free()
        for mt in o.data.materials: me2.materials.append(mt)
        for p in me2.polygons: p.use_smooth = True
        o2 = bpy.data.objects.new(o.name, me2)
        for c in o.users_collection: c.objects.link(o2)
    bm.free(); nome = o.name; bpy.data.objects.remove(o, do_unlink=True); return len(cheios)
ELEM = ('penas', 'vento', 'pedra', 'ambar')
for cj in ('lobo', 'urso'):
    ref = [o for o in bpy.data.objects if o.type == 'MESH' and o.name.startswith(cj + '_capuz_E1')]
    x0 = sum((o.matrix_world @ v.co).x for v in ref[0].data.vertices) / len(ref[0].data.vertices) if ref else 0
    for o in list(bpy.data.objects):
        if o.type != 'MESH' or not o.name.startswith(cj + '_'): continue
        cam = o.name.split('_E')[-1].split('_', 1)[-1] if '_E' in o.name else ''
        if o.name.startswith(cj + '_botas_'): n = dividir(o, x0, True)
        elif o.name.startswith(cj + '_peitoral_') and cam.removesuffix('Claro') in ELEM: n = dividir(o, x0, False)
        else: continue
    print('dividido', cj, 'x0', round(x0, 2))

resumo = {}
for cj in ('lobo', 'urso'):
    bpy.ops.object.select_all(action='DESELECT')
    objs = [o for o in bpy.data.objects if o.type == 'MESH' and o.name.startswith(cj + '_')]
    for o in objs:
        o.select_set(True)
        resumo[o.name] = {'tris': sum(len(p.vertices) - 2 for p in o.data.polygons), 'material': o.data.materials[0].name if o.data.materials else ''}
    bpy.context.view_layer.objects.active = objs[0]
    bpy.ops.export_scene.gltf(filepath=os.path.join(out, 'Armadura_%s.glb' % cj.capitalize()), use_selection=True, export_format='GLB',
                              export_apply=True, export_yup=True, export_image_format='AUTO', export_materials='EXPORT')
json.dump(resumo, open(os.path.join(out, 'resumo.json'), 'w'), indent=1)
print('EXPORT ok', len(resumo), 'objetos;', 'maior', max(v['tris'] for v in resumo.values()))
