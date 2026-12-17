# Impressao digital (vertices arredondados) de cada objeto de um conjunto, para provar que o outro conjunto nao mudou.
import bpy, sys, hashlib
alvo = sys.argv[sys.argv.index('--') + 1]
for o in sorted(bpy.data.objects, key=lambda o: o.name):
    if o.type == 'MESH' and o.name.startswith(alvo + '_'):
        h = hashlib.md5()
        for v in o.data.vertices: h.update(('%.4f,%.4f,%.4f;' % tuple(o.matrix_world @ v.co)).encode())
        print('HASH', o.name, len(o.data.vertices), h.hexdigest()[:12])
