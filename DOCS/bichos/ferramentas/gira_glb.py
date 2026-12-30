# gira_glb (28/12): gira 180 graus (eixo Y proprio) cada osso de um GLB, sem mexer na malha. Serve para o corpo enviado por id usar os movimentos feitos para o modelo que entrou pelo Import 3D.
#   python gira_glb.py entrada.glb saida.glb
import json, struct, sys, numpy as np
b = open(sys.argv[1], 'rb').read(); n = struct.unpack('<I', b[12:16])[0]; g = json.loads(b[20:20 + n]); o = 20 + n; m = struct.unpack('<I', b[o:o + 4])[0]; bin_ = bytearray(b[o + 8:o + 8 + m])
def mul(a, c): ax, ay, az, aw = a; bx, by, bz, bw = c; return [aw*bx+ax*bw+ay*bz-az*by, aw*by-ax*bz+ay*bw+az*bx, aw*bz+ax*by-ay*bx+az*bw, aw*bw-ax*bx-ay*by-az*bz]
J = set(j for s in g['skins'] for j in s['joints']); pai = {c: i for i, x in enumerate(g['nodes']) for c in x.get('children', [])}; Y = [0, 1, 0, 0]; Yi = [0, -1, 0, 0]
for i, x in enumerate(g['nodes']):
    assert 'matrix' not in x or (i not in J and pai.get(i) not in J), 'no com matrix'
    q, t = x.get('rotation', [0, 0, 0, 1]), x.get('translation', [0, 0, 0]); mexe = False
    if pai.get(i) in J: q = mul(Yi, q); t = [-t[0], t[1], -t[2]]; mexe = True
    if i in J: q = mul(q, Y); mexe = True
    if mexe: x['rotation'] = [float(v) for v in q]; x['translation'] = [float(v) for v in t]
D = np.diag([-1., 1., -1., 1.]).astype('f4'); feitos = set()
for s in g['skins']:
    a = g['accessors'][s['inverseBindMatrices']]
    if s['inverseBindMatrices'] in feitos: continue
    feitos.add(s['inverseBindMatrices']); v = g['bufferViews'][a['bufferView']]; k = v.get('byteOffset', 0) + a.get('byteOffset', 0); M = np.frombuffer(bytes(bin_[k:k + 64 * a['count']]), 'f4').reshape(-1, 4, 4)   # guardado por coluna: linha i da matriz numpy = coluna i
    N = np.stack([(D @ q.T).T for q in M]).astype('f4'); bin_[k:k + 64 * a['count']] = N.tobytes(); a.pop('min', None); a.pop('max', None)
# confere: osso no mundo x inversa = igual ao de antes
def mat(x):
    x_ = x.get('rotation', [0, 0, 0, 1]); a_, b_, c_, d_ = x_; R = np.array([[1-2*(b_*b_+c_*c_), 2*(a_*b_-c_*d_), 2*(a_*c_+b_*d_)], [2*(a_*b_+c_*d_), 1-2*(a_*a_+c_*c_), 2*(b_*c_-a_*d_)], [2*(a_*c_-b_*d_), 2*(b_*c_+a_*d_), 1-2*(a_*a_+b_*b_)]]); T = np.eye(4); T[:3, :3] = R * np.array(x.get('scale', [1, 1, 1])); T[:3, 3] = x.get('translation', [0, 0, 0]); return T
def mundo(i, nos): return (mundo(pai[i], nos) if i in pai else np.eye(4)) @ mat(nos[i])
s = g['skins'][0]; a = g['accessors'][s['inverseBindMatrices']]; k = g['bufferViews'][a['bufferView']].get('byteOffset', 0) + a.get('byteOffset', 0); I = np.frombuffer(bytes(bin_[k:k + 64 * a['count']]), 'f4').reshape(-1, 4, 4); P = [mundo(j, g['nodes']) @ I[n_].T for n_, j in enumerate(s['joints'])]; erro = max(np.abs(p - P[0]).max() for p in P)
j = json.dumps(g, separators=(',', ':')).encode(); j += b' ' * (-len(j) % 4)
open(sys.argv[2], 'wb').write(struct.pack('<4sII', b'glTF', 2, 28 + len(j) + len(bin_)) + struct.pack('<I4s', len(j), b'JSON') + j + struct.pack('<I4s', len(bin_), b'BIN\0') + bytes(bin_)); print(sys.argv[2].split('/')[-1], 'ossos', len(J), 'movimentos', len(g.get('animations', [])), 'erro', round(float(erro), 5))
