"""Clipes do Bufalo Colossal (rig R4 aprovado), adaptado do gerador aprovado do Urso v2 (anim_urso.py), NO LUGAR (o jogo
move o modelo). Cada quadro define alvos IK das 4 patas (no boleto, mundo), rotacoes de coluna/pescoco/cabeca/cauda etc. e
o deslocamento da Raiz; o IK resolve as patas e a pose final de cada osso vai para uma acao FK 'Bufalo_<clipe>' e para JSON
(mesmo formato do Urso/Crocodilo, ponte JSON -> KeyframeSequence no Studio).
Ungulado: cadeia de 3 ossos por pata (dianteira Braco-Antebraco-Canela, carpo dobra para a frente; traseira
Coxa-Perna-CanelaTras, jarrete para tras); a Quartela copia a orientacao do alvo (casco plano no apoio, rola no balanco).
Andar em sequencia lateral de 4 tempos, pe apoiado amarrado ao deslocamento integrado S(t) (nao escorrega), cabeca acena no
ritmo das dianteiras, corcova/capa e cauda com atraso. Velocidade e PROPOSTA/parametro tecnico (nao e regra do jogo).
QA por clipe: erro do IK, escorregao do casco apoiado no mundo, altura minima dos cascos, emenda do loop.
Uso: blender -b rig4/Bufalo_R4_rig.blend -P 60_clipes.py -- <saida_dir> [Repouso,Andar]"""
import bpy, sys, os, math, json
import numpy as np
from mathutils import Vector as V, Matrix, Quaternion
ARGS = sys.argv[sys.argv.index("--") + 1:]
OUT = os.path.abspath(ARGS[0]); os.makedirs(OUT, exist_ok=True)
sc = bpy.context.scene; FPS = 30; sc.render.fps = FPS
arm = bpy.data.objects["Bufalo_Rig"]; PB = arm.pose.bones; BD = arm.data.bones
MALHAS = [bpy.data.objects[n] for n in ("Bufalo_Colossal", "Bufalo_Colossal_Rigidos")]
def suave(x): x = max(0.0, min(1.0, x)); return x * x * (3 - 2 * x)
def onda(t, T, fase=0.0): return math.sin(2 * math.pi * (t / T + fase))
R = math.radians; X, Y, Z = V((1, 0, 0)), V((0, 1, 0)), V((0, 0, 1))
# ------------------------------------------------------------------ IK (alvo no boleto = cabeca da Quartela)
PATAS = {"QuartelaE": ("dian", "CanelaE", "AntebracoE"), "QuartelaD": ("dian", "CanelaD", "AntebracoD"),
         "QuartelaTrasE": ("tras", "CanelaTrasE", "PernaE"), "QuartelaTrasD": ("tras", "CanelaTrasD", "PernaD")}
ALVO, POLO, REP = {}, {}, {}
for pe, (par, fim, meio) in PATAS.items():
    a_ = bpy.data.objects.new("IK_" + pe, None); sc.collection.objects.link(a_); a_.location = BD[pe].head_local.copy()
    a_.rotation_mode = "QUATERNION"; a_.rotation_quaternion = BD[pe].matrix_local.to_quaternion()
    j = BD[meio].tail_local; p_ = bpy.data.objects.new("Polo_" + pe, None); sc.collection.objects.link(p_)
    p_.location = j + V((0, -3.0 if par == "dian" else 3.0, 0))          # carpo para a frente; jarrete para tras
    c = PB[fim].constraints.new("IK"); c.target = a_; c.pole_target = p_; c.chain_count = 3; c.use_stretch = False
    cr = PB[pe].constraints.new("COPY_ROTATION"); cr.target = a_
    ALVO[pe], POLO[pe], REP[pe] = a_, p_, a_.location.copy()
ROT0 = {k: o.rotation_quaternion.copy() for k, o in ALVO.items()}; POLO_REP = {k: o.location.copy() for k, o in POLO.items()}
bpy.context.view_layer.update()
for pe, (par, fim, meio) in PATAS.items():                            # angulo de polo que reproduz o repouso
    c = PB[fim].constraints["IK"]; topo = BD[meio].parent.name
    alvo_j = [BD[topo].tail_local.copy(), BD[meio].tail_local.copy()]
    def erro(a_):
        c.pole_angle = a_; bpy.context.view_layer.update(); return (PB[topo].tail - alvo_j[0]).length + (PB[meio].tail - alvo_j[1]).length
    melhor = min((erro(R(g)), R(g)) for g in range(-180, 180, 5))[1]
    for passo_ in (2.5, 1.0, 0.25): melhor = min((erro(melhor + R(d)), melhor + R(d)) for d in (-passo_, 0, passo_))[1]
    c.pole_angle = melhor; print("POLO", pe, round(math.degrees(melhor), 2), "erro", round(erro(melhor), 4))
def rot_mundo(nome, eixos):
    r = BD[nome].matrix_local.to_3x3(); q = Matrix.Identity(3)
    for eixo, ang in eixos: q = Matrix.Rotation(ang, 3, eixo) @ q
    return (r.inverted() @ q @ r).to_quaternion()
def zerar():
    for pb in PB: pb.rotation_mode = "QUATERNION"; pb.rotation_quaternion = (1, 0, 0, 0); pb.location = (0, 0, 0)
    for k, o in ALVO.items(): o.location = REP[k].copy(); o.rotation_quaternion = ROT0[k].copy()
    for k, o in POLO.items(): o.location = POLO_REP[k].copy()
# ------------------------------------------------------------------ locomocao (do Urso: apoio amarrado a S(t))
class Perfil:
    def __init__(self, vfun, t0=-3.0, t1=8.0, dt=1 / 600):
        self.t0, self.dt = t0, dt; n = int((t1 - t0) / dt) + 1; acc = 0.0; self.S = []
        for i in range(n): self.S.append(acc); acc += vfun(t0 + i * dt) * dt
    def s(self, t):
        x = (t - self.t0) / self.dt; i = max(0, min(len(self.S) - 2, int(x))); return self.S[i] + (self.S[i + 1] - self.S[i]) * (x - i)
def passo_var(t, fase, T, apoio, alt, L, perf, eixo=Y):
    phi = t / T + fase; n_ = math.floor(phi); f = phi - n_; tc = (n_ - fase) * T
    if f < apoio: return eixo * (-L / 2 + perf.s(t) - perf.s(tc)), 0.0
    tl = tc + apoio * T; y0 = -L / 2 + perf.s(tl) - perf.s(tc); y1 = -L / 2
    u = (f - apoio) / (1 - apoio); s = suave(u)
    return eixo * (y0 + (y1 - y0) * s) + V((0, 0, alt * math.sin(math.pi * u) ** 0.8)), u
BASE_Z = -0.25                                  # corpo levemente baixo nos clipes em pe (folga da dianteira, quase reta no repouso)
T_AND, L_AND, AP_AND, ALT_AND = 1.6, 3.0, 0.64, 0.55
V_AND = L_AND / (AP_AND * T_AND); PERF_AND = Perfil(lambda t: V_AND)
FASE_ANDAR = {"QuartelaTrasE": 0.0, "QuartelaE": 0.25, "QuartelaTrasD": 0.5, "QuartelaD": 0.75}   # sequencia lateral
def rola_casco(u, alt):
    """casco: no balanco a pinça aponta para baixo (dobra do boleto) e volta plana antes do pouso"""
    return R(25) * math.sin(math.pi * min(1.0, u * 1.15)) if u > 0 else 0.0     # + = pinca sobe para tras (sinal medido); 48 graus parecia espeto
# ------------------------------------------------------------------ clipes: t -> (rots, raiz, pes, ext)
def c_repouso(t):
    T = 5.0; r = {}; b = onda(t, T); b2 = onda(t, T, 0.35); peso = onda(t, 2 * T)       # 2 ciclos de peso por loop de 10 s
    r["Coluna1"] = [(X, R(0.5) * b)]; r["Coluna2"] = [(X, R(-0.7) * b)]                   # respiracao: torax sobe e desce
    r["Coluna3"] = [(X, R(0.4) * b2)]; r["Corcova"] = [(X, R(1.2) * onda(t, T, 0.55))]
    r["Pelve"] = [(Y, R(0.8) * peso)]                                                      # transfere o peso de uma traseira a outra
    r["Pescoco"] = [(X, R(-0.8) * b), (Z, R(2.2) * onda(t, 2 * T, 0.2))]
    r["Pescoco2"] = [(Z, R(1.6) * onda(t, 2 * T, 0.28))]
    r["Cabeca"] = [(X, R(1.2) * b2), (Z, R(2.0) * onda(t, 2 * T, 0.35))]
    r["Mandibula"] = [(X, R(1.0) * max(0.0, onda(t, T, 0.1)))]                             # boca quase fechada, solta com a respiracao
    r["Barba"] = [(X, R(2.5) * onda(t, T, 0.6))]
    cauda = R(4) * onda(t, T, 0.1)
    for i, c in enumerate(("Cauda1", "Cauda2", "Cauda3", "Cauda4")): r[c] = [(Z, cauda * (0.5 + 0.25 * i) * math.cos(0.4 * i))]
    return r, V((0.03 * peso, 0, 0.035 * b)), {}, {}
def c_andar(t):
    r = {}; pes = {}; ext = {"rot_pe": {}, "apoio": {}}; u = t / T_AND
    for k_, fase in FASE_ANDAR.items():
        d, uu = passo_var(t, fase, T_AND, AP_AND, ALT_AND, L_AND, PERF_AND)
        pes[k_] = d; ext["rot_pe"][k_] = rola_casco(uu, ALT_AND); ext["apoio"][k_] = uu == 0
    sw = math.sin(2 * math.pi * u); bob = math.cos(4 * math.pi * u)
    # massa: pelve rola com as traseiras, cernelha/corcova com as dianteiras (fase oposta); peito oscila pouco (animal pesado)
    r["Pelve"] = [(Y, R(2.6) * sw), (Z, R(1.6) * sw)]
    r["Coluna1"] = [(Y, R(-1.2) * sw)]
    r["Coluna2"] = [(Y, R(-1.0) * sw), (Z, R(-1.2) * sw)]
    r["Coluna3"] = [(Y, R(1.8) * math.sin(2 * math.pi * (u + 0.25))), (X, R(0.8) * bob)]
    r["Corcova"] = [(X, R(2.0) * math.cos(4 * math.pi * (u - 0.08))), (Y, R(1.5) * math.sin(2 * math.pi * (u + 0.15)))]   # capa com atraso
    # cabeca acena com cada dianteira (2x por ciclo), baixa como o bisao, pescoco compensa o rolar da cernelha
    acen = math.cos(4 * math.pi * (u - 0.25 - 0.06))
    r["Pescoco"] = [(X, R(3.0) + R(2.2) * acen), (Z, R(-1.8) * math.sin(2 * math.pi * (u + 0.25)))]
    r["Pescoco2"] = [(X, R(1.0) * acen)]
    r["Cabeca"] = [(X, R(-1.5) * acen), (Z, R(-1.0) * math.sin(2 * math.pi * (u + 0.3)))]
    r["Barba"] = [(X, R(4) * math.cos(4 * math.pi * (u - 0.35)))]
    for lado in "ED":                                                                       # escapula acompanha a dianteira
        r["Escapula" + lado] = [(X, R(5) * math.cos(2 * math.pi * ((u + FASE_ANDAR["Quartela" + lado]) % 1.0)))]
    for i, c in enumerate(("Cauda1", "Cauda2", "Cauda3", "Cauda4")):
        r[c] = [(Z, R(3.0 + 1.5 * i) * math.sin(2 * math.pi * (u - 0.1 * (i + 1))))]
    return r, V((0.06 * sw, 0, -0.06 + 0.07 * bob)), pes, ext
CLIPES = {"Repouso": (c_repouso, 10.0, True, 0.0), "Andar": (c_andar, T_AND, True, V_AND)}
QUAIS = ARGS[1].split(",") if len(ARGS) > 1 else list(CLIPES)
# ------------------------------------------------------------------ QA: cascos (vertices da peca rigida por Quartela)
RIG = MALHAS[1]; gr = {g.index: g.name for g in RIG.vertex_groups}; CASCO_V = {k: [] for k in PATAS}
for v in RIG.data.vertices:
    for g in v.groups:
        if gr[g.group] in CASCO_V and g.weight > 0.5: CASCO_V[gr[g.group]].append(v.index)
def cascos():
    dg = bpy.context.evaluated_depsgraph_get(); ev = RIG.evaluated_get(dg); m = ev.to_mesh()
    c = np.empty(len(m.vertices) * 3); m.vertices.foreach_get("co", c); c = c.reshape(-1, 3); ev.to_mesh_clear()
    return {k: c[idx] for k, idx in CASCO_V.items()}
manifesto = {}; QUADROS = {}
for nome in QUAIS:
    fn, dur, loop, vel = CLIPES[nome]; nq = int(round(dur * FPS)) + (0 if loop else 1)
    quadros = []; erro_ik = 0.0; zmin = {k: 9.0 for k in PATAS}; desl = {k: 0.0 for k in PATAS}; prev = None; ERRO_PATA = {}; ap_prev = {}
    for qi in range(nq + (1 if loop else 0)):                       # loop: quadro extra em t = duracao so para medir a emenda
        t = qi / FPS; zerar(); rots, raiz, pes, ext = fn(t); raiz = raiz + V((0, 0, BASE_Z))
        PB["Raiz"].location = BD["Raiz"].matrix_local.to_3x3().inverted() @ raiz
        for nm, eixos in rots.items(): PB[nm].rotation_quaternion = rot_mundo(nm, eixos)
        for k, d in pes.items(): ALVO[k].location = REP[k] + d
        for k, a_ in ext.get("rot_pe", {}).items(): ALVO[k].rotation_quaternion = Quaternion(X, a_) @ ROT0[k]
        bpy.context.view_layer.update()
        # casco em balanco nunca abaixo do chao: a dobra do boleto gira o talao para baixo antes de a pata subir;
        # mede o ponto mais baixo do casco e sobe o alvo o que faltar (2 iteracoes)
        for _it in range(2):
            cs0 = cascos(); mexeu = False
            for k in PATAS:
                if ext.get("apoio", {}).get(k, True): continue
                zb = float(cs0[k][:, 2].min())
                if zb < 0.0: ALVO[k].location.z += -zb + 0.005; mexeu = True
            if not mexeu: break
            bpy.context.view_layer.update()
        pose = {pb.name: arm.convert_space(pose_bone=pb, matrix=pb.matrix, from_space="POSE", to_space="LOCAL").copy() for pb in PB}
        if loop and qi == nq: pose_fim = pose; break
        for k in PATAS:
            e_ = (PB[k].head - ALVO[k].location).length; erro_ik = max(erro_ik, e_)
            if e_ > ERRO_PATA.get(k, (0, 0))[0]: ERRO_PATA[k] = (round(e_, 4), qi)
        cs = cascos()
        for k, c_ in cs.items():
            zmin[k] = min(zmin[k], float(c_[:, 2].min()))
            if prev is not None:
                # escorregao NO MUNDO de casco apoiado (apoio no gerador nos dois quadros): o modelo anda -Y a vel*dt
                apo = ext.get("apoio", {}).get(k, True)
                if apo and ap_prev.get(k, True):
                    baixo = c_[:, 2] < 0.05; mov = (c_[baixo] - prev[k][baixo]); mov[:, 1] -= vel / FPS
                    desl[k] = max(desl[k], float(np.abs(mov[:, :2]).max()) if len(mov) else 0.0)
        prev = cs; ap_prev = dict(ext.get("apoio", {})); quadros.append(pose)
    emenda = 0.0
    if loop:
        a0 = quadros[0]
        emenda = max((a0[n].to_quaternion().rotation_difference(pose_fim[n].to_quaternion()).angle) for n in a0)
    manifesto[nome] = {"duracao": dur, "loop": loop, "quadros": nq, "velocidade_studs_s_PROPOSTA": round(vel, 2), "erro_ik_max": round(erro_ik, 4),
                       "erro_ik_por_pata": ERRO_PATA, "casco_z_min": {k: round(v, 3) for k, v in zmin.items()},
                       "escorregao_casco_apoiado_max": {k: round(v, 4) for k, v in desl.items()}, "emenda_loop_graus_t_dur_x_t0": round(math.degrees(emenda), 2)}
    print("CLIPE", nome, json.dumps(manifesto[nome]), flush=True)
    dado = {"nome": "Bufalo_" + nome, "fps": FPS, "loop": loop, "quadros": nq, "duracao": dur, "velocidade": round(vel, 3), "ossos": {}}
    for pb in PB:
        seq = []
        for pose in quadros:
            m = pose[pb.name]; q = m.to_quaternion(); tt = m.translation
            seq += [round(q.x, 5), round(q.y, 5), round(q.z, 5), round(q.w, 5), round(tt.x, 5), round(tt.y, 5), round(tt.z, 5)]
        dado["ossos"][pb.name] = seq
    with open(os.path.join(OUT, "Bufalo_%s.json" % nome), "w") as fh: json.dump(dado, fh, separators=(",", ":"))
    QUADROS[nome] = quadros
for pb in PB:
    for c in pb.constraints: c.mute = True
if not arm.animation_data: arm.animation_data_create()
for nome, quadros in QUADROS.items():
    act = bpy.data.actions.get("Bufalo_" + nome) or bpy.data.actions.new("Bufalo_" + nome); arm.animation_data.action = act
    act["loop"] = CLIPES[nome][2]; act["velocidade_PROPOSTA"] = CLIPES[nome][3]
    for qi, pose in enumerate(quadros):
        for pb in PB:
            m = pose[pb.name]; pb.rotation_quaternion = m.to_quaternion(); pb.location = m.translation
            pb.keyframe_insert("rotation_quaternion", frame=qi + 1); pb.keyframe_insert("location", frame=qi + 1)
    act.use_fake_user = True
arm.animation_data.action = None; zerar()
for o in list(ALVO.values()) + list(POLO.values()): bpy.data.objects.remove(o)
for pb in PB:
    for c in list(pb.constraints): pb.constraints.remove(c)
json.dump(manifesto, open(os.path.join(OUT, "manifesto_clipes.json"), "w", encoding="utf-8"), indent=1, ensure_ascii=False)
bpy.ops.wm.save_as_mainfile(filepath=os.path.join(OUT, "Bufalo_Clipes_L1.blend")); print("ANIM_OK", list(QUADROS))
