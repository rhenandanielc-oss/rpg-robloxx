"""Mao no Blender: esculpe com eventos de mouse simulados DENTRO da janela do Blender (nao usa o mouse do PC).
Le comandos de build/fila/*.py (variaveis: traco, pincel, vista, foto, bpy, V) e responde em build/fila/*.ok"""
import bpy, os, glob, traceback, math
from mathutils import Vector as V
from bpy_extras.view3d_utils import location_3d_to_region_2d as l2r
ALVO = os.environ.get("ALVO", "Basilisco_Cabeca"); os.environ["ALVO"] = ALVO
FILA = os.path.join(os.path.dirname(os.path.abspath(__file__)), "fila"); os.makedirs(FILA, exist_ok=True)
acoes = []; atual = [None]
def ctx():
    w = bpy.context.window_manager.windows[0]; a = max((a for a in w.screen.areas if a.type == 'VIEW_3D'), key=lambda a: a.width * a.height)
    return w, a, next(r for r in a.regions if r.type == 'WINDOW')
def com(f):
    w, a, r = ctx()
    with bpy.context.temp_override(window=w, area=a, region=r, space_data=a.spaces.active): return f(w, a, r)
PIN = {"barro": "Clay Strips", "puxar": "Grab", "inflar": "Inflate/Deflate", "sulco": "Crease Sharp", "vinco": "Crease Polish", "alisar": "Smooth", "raspar": "Scrape/Fill", "aresta": "Pinch/Magnify", "desenho": "Draw Sharp", "bolha": "Blob", "camada": "Layer", "plano": "Flatten/Contrast", "macio": "Draw", "argila": "Clay", "gancho": "Snake Hook"}
def pincel(nome, tam, forca, menos=False):
    def f(): 
        com(lambda w, a, r: bpy.ops.brush.asset_activate(asset_library_type='ESSENTIALS', relative_asset_identifier="brushes/essentials_brushes-mesh_sculpt.blend/Brush/" + PIN[nome]))
        s = bpy.context.scene.tool_settings.sculpt; u = s.unified_paint_settings; u.use_unified_size = True; u.use_unified_strength = True; u.size = int(tam); u.strength = forca; b = s.brush
        if b is None:
            f.t = getattr(f, 't', 0) + 1
            if f.t < 200: acoes[0:0] = [None] * 10 + [f]; return   # biblioteca de pinceis ainda carregando
        b.use_locked_size = 'VIEW'
        if hasattr(b, "direction"):
            it = [i.identifier for i in b.bl_rna.properties["direction"].enum_items]
            try: b.direction = 'SUBTRACT' if menos else 'ADD'
            except TypeError: pass
    acoes.append(f)
def vista(tipo=None, giro=None, zoom=None, centro=None):
    def f():
        def g(w, a, r):
            rv = a.spaces.active.region_3d
            if tipo: bpy.ops.view3d.view_axis(type=tipo)
            if giro:
                from mathutils import Euler; rv.view_rotation = Euler([math.radians(x) for x in giro]).to_quaternion()
            rv.view_perspective = 'ORTHO'
            if zoom: rv.view_distance = zoom
            if centro: rv.view_location = V(centro)
            rv.update(); a.tag_redraw()
        com(g)
    acoes.append(f); acoes.append(None); acoes.append(None)
def ev(t, v, p, press=1.0, **k):
    def f():
        w, a, r = ctx(); q = l2r(r, a.spaces.active.region_3d, V(p)); 
        if t == 'LEFTMOUSE' and v == 'PRESS' and not (60 < q.x < r.width - 8 and 120 < q.y < r.height - 60): ev.fora = True
        if ev.fora:
            if v == 'RELEASE': ev.fora = False; ev.n += 1
            return
        w.event_simulate(type=t, value=v, x=int(min(max(q.x, 56), r.width - 4) + r.x), y=int(min(max(q.y, 116), r.height - 56) + r.y), **k)
    return f
ev.fora = False; ev.n = 0
def traco(pts, passos=10, **k):
    """arrasta o mouse pelos pontos do mundo (curva suave por Catmull-Rom)"""
    P = [V(p) for p in pts]; Q = [P[0] * 2 - P[1]] + P + [P[-1] * 2 - P[-2]] if len(P) > 1 else [P[0]]; out = []
    if len(P) == 1: out = P * 3
    else:
        for i in range(1, len(Q) - 2):
            a, b, c, d = Q[i - 1:i + 3]
            for j in range(passos):
                t = j / passos; out.append(0.5 * ((2 * b) + (c - a) * t + (2 * a - 5 * b + 4 * c - d) * t * t + (3 * b - a - 3 * c + d) * t ** 3))
        out.append(P[-1])
    acoes.append(ev('MOUSEMOVE', 'NOTHING', out[0], **k)); acoes.append(ev('LEFTMOUSE', 'PRESS', out[0], **k))
    for p in out[1:]: acoes.append(ev('MOUSEMOVE', 'NOTHING', p, **k))
    acoes.append(ev('LEFTMOUSE', 'RELEASE', out[-1], **k)); acoes.append(None)
def foto(arq):
    def f(): com(lambda w, a, r: bpy.ops.screen.screenshot_area(filepath=os.path.join(os.path.dirname(FILA), "..", "review", os.environ.get("PASTA", "cabeca"), arq)))
    acoes.append(None); acoes.append(None); acoes.append(f)
def p(x, y, prof=-3.0):
    """ponto da referencia (pixels de ref/cabeca_crop.png) -> mundo, na frente da cabeca (vista lateral)"""
    return ((x - 560) * 0.005, prof, (340 - y) * 0.005)
def clique(q):
    acoes.append(ev('MOUSEMOVE', 'NOTHING', q)); acoes.append(ev('LEFTMOUSE', 'PRESS', q)); acoes.append(ev('LEFTMOUSE', 'RELEASE', q))
def agora(f):
    """roda f na sua vez da fila e poe os tracos que ela criar logo a seguir (f pode medir a malha ja esculpida)"""
    def g():
        n = len(acoes); f(); novos = acoes[n:]; del acoes[n:]; acoes[0:0] = novos
    acoes.append(g)
def arvore():
    from mathutils.bvhtree import BVHTree
    me = bpy.data.objects[ALVO].data; me.calc_loop_triangles()
    return BVHTree.FromPolygons([v.co.copy() for v in me.vertices], [tuple(t.vertices) for t in me.loop_triangles])
U = 0.0424
def W(x, y, d=-20.0):
    """pixels de ref/basilisco_painel.png -> mundo do corpo (chao y=262)"""
    return V(((x - 300) * U, d, (262 - y) * U))
def px(u):
    """tamanho u (studs) em pixels da tela na vista atual"""
    w, a, r = ctx(); rv = a.spaces.active.region_3d; c = rv.view_location; e = rv.view_rotation @ V((1, 0, 0)); return max(4, int((l2r(r, rv, c + e * u) - l2r(r, rv, c)).length))
def varre(direcao, eixo_a, eixo_b, faixa_a, faixa_b, passo, tam, forca, minimo=0.55, livre=None, n=2, sorte=.2, pin="bolha"):
    """clica escamas numa grade: raio na direcao da vista, um clique por escama onde a pele olha para a vista"""
    import random
    def f():
        T = arvore(); d = V(direcao); A = V(eixo_a); B = V(eixo_b); pincel(pin, px(tam), forca); j = 0; b = faixa_b[0]; k = 0
        while b <= faixa_b[1]:
            a = faixa_a[0] + (passo / 2 if j % 2 else 0)
            while a <= faixa_a[1]:
                q = A * (a + random.uniform(-sorte, sorte) * passo) + B * (b + random.uniform(-sorte, sorte) * passo) - d * 40
                loc, nn, _, _ = T.ray_cast(q, d)
                if loc is not None and -nn.dot(d) > minimo and not (livre and livre(loc)):
                    for _ in range(n): clique(loc)
                    k += 1
                a += passo
            b += passo * .86; j += 1
        print("ESCAMAS", tam, k, "fora da tela", ev.n, flush=True)
    agora(f)
def faz(f): acoes.append(f)
def tique():
    try:
        if acoes:
            f = acoes.pop(0)
            if f: f()
            return 0.005
        if atual[0]:
            open(atual[0] + ".ok", "a").write("ok\n"); atual[0] = None
        c = sorted(p for p in glob.glob(FILA + "/*.py") if not os.path.exists(p + ".ok"))
        if c:
            atual[0] = c[0]; g = dict(bpy=bpy, V=V, traco=traco, pincel=pincel, vista=vista, foto=foto, faz=faz, com=com, p=p, W=W, px=px, varre=varre, clique=clique, agora=agora, arvore=arvore, ctx=ctx, math=math, acoes=acoes, RAIZ=os.path.dirname(os.path.dirname(FILA)))
            exec(compile(open(c[0], encoding="utf8").read(), c[0], "exec"), g)
    except Exception:
        acoes.clear(); open((atual[0] or FILA + "/x") + ".ok", "a").write(traceback.format_exc()); atual[0] = None
    return 0.05
exec(open(os.path.join(os.path.dirname(FILA), "abrir_escultura.py"), encoding="utf8").read())
bpy.app.timers.register(tique, first_interval=3.0)
