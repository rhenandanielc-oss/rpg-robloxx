# junta_tex (28/12): poe varias imagens num GLB so (uma pecinha por imagem, com o nome dela). O Roblox recebe um arquivo e devolve o numero de cada imagem.
#   python junta_tex.py Urso lista.txt      -> Envio_2712/Urso/envio/Urso_Tex1.glb, Urso_Tex2.glb...  (ate 18 MB cada)
import json, struct, sys, pathlib
from PIL import Image
R = pathlib.Path(__file__).resolve().parents[3]; an = sys.argv[1]; nomes = open(sys.argv[2]).read().split('\n')[1].split(); B = R / f'BLENDER/Criaturas/Envio_2712/{an}'
def glb(lista, saida):
    bin_ = bytearray(); views = []; acc = []; g = dict(asset=dict(version='2.0'), scene=0, scenes=[dict(nodes=[])], nodes=[], meshes=[], materials=[], textures=[], images=[], samplers=[{}])
    def add(b, alvo=None):
        while len(bin_) % 4: bin_.append(0)
        v = dict(buffer=0, byteOffset=len(bin_), byteLength=len(b)); bin_.extend(b)
        if alvo: v['target'] = alvo
        views.append(v); return len(views) - 1
    for i, n in enumerate(lista):
        x = i * 3.0; P = [(x, 0, 0), (x + 2, 0, 0), (x + 1, 0, 2), (x + 1, 2, 1)]; F = [0, 2, 1, 0, 1, 3, 1, 2, 3, 2, 0, 3]; U = [(0, 0), (1, 0), (0, 1), (1, 1)]
        N = [(0, 1, 0)] * 4; p = add(b''.join(struct.pack('<3f', *q) for q in P), 34962); nn = add(b''.join(struct.pack('<3f', *q) for q in N), 34962); u = add(b''.join(struct.pack('<2f', *q) for q in U), 34962); f = add(struct.pack('<12H', *F), 34963); im = add((B / 'tex' / (n + '.png')).read_bytes())
        k = len(acc); acc += [dict(bufferView=p, componentType=5126, count=4, type='VEC3', min=[min(q[j] for q in P) for j in range(3)], max=[max(q[j] for q in P) for j in range(3)]), dict(bufferView=nn, componentType=5126, count=4, type='VEC3'), dict(bufferView=u, componentType=5126, count=4, type='VEC2'), dict(bufferView=f, componentType=5123, count=12, type='SCALAR')]
        g['images'].append(dict(bufferView=im, mimeType='image/png', name=n)); g['textures'].append(dict(source=i, sampler=0)); alfa = Image.open(B / 'tex' / (n + '.png')).mode in ('RGBA', 'LA')
        g['materials'].append(dict(name=n, pbrMetallicRoughness=dict(baseColorTexture=dict(index=i), metallicFactor=0, roughnessFactor=1), **(dict(alphaMode='BLEND') if alfa else {})))
        g['meshes'].append(dict(name=n, primitives=[dict(attributes=dict(POSITION=k, NORMAL=k + 1, TEXCOORD_0=k + 2), indices=k + 3, material=i)])); g['nodes'].append(dict(name=n, mesh=i)); g['scenes'][0]['nodes'].append(i)
    g['bufferViews'] = views; g['accessors'] = acc
    while len(bin_) % 4: bin_.append(0)
    g['buffers'] = [dict(byteLength=len(bin_))]; j = json.dumps(g, separators=(',', ':')).encode(); j += b' ' * (-len(j) % 4)
    saida.write_bytes(struct.pack('<4sII', b'glTF', 2, 12 + 8 + len(j) + 8 + len(bin_)) + struct.pack('<I4s', len(j), b'JSON') + j + struct.pack('<I4s', len(bin_), b'BIN\0') + bytes(bin_)); print(saida.name, len(lista), 'imagens', round(saida.stat().st_size / 1e6, 1), 'MB')
grupo = []; soma = 0; k = 1
for n in nomes:
    t = (B / 'tex' / (n + '.png')).stat().st_size
    if grupo and soma + t > 17.5e6: glb(grupo, B / 'envio' / f'{an}_Tex{k}.glb'); k += 1; grupo = []; soma = 0
    grupo.append(n); soma += t
glb(grupo, B / 'envio' / f'{an}_Tex{k}.glb')
