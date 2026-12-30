import sys,ast
for l in sys.stdin:
    if l.startswith('{'):
        d=ast.literal_eval(l); print('%-15s %.2f min %s cav %s ponta %s esc %s'%(d['nome'],d['dur'],d['min'],d['cav'],d['ponta_frente'],d['escorrega']))
    else: print(l.rstrip()[:700])
