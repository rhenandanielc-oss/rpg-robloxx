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
    Lf = L if callable(L) else (lambda _t: L)
    phi = t / T + fase; n_ = math.floor(phi); f = phi - n_; tc = (n_ - fase) * T
    if f < apoio: return eixo * (-Lf(tc) / 2 + perf.s(t) - perf.s(tc)), 0.0
    tl = tc + apoio * T; y0 = -Lf(tc) / 2 + perf.s(tl) - perf.s(tc); y1 = -Lf(tc + T) / 2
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
# ================================================================== LOTE 2 (10/11): trote, corrida, arrancada, frenagem, virar
# Parametros tecnicos [PROPOSTA] (nao sao regras do jogo): velocidades, velocidade de curva, duracoes.
def janela(t, a, b, sub=0.2, des=0.2): return suave((t - a) / sub) * (1 - suave((t - (b - des)) / des))
class PerfDesloc:
    def __init__(self, p, d): self.p, self.d = p, d
    def s(self, t): return self.p.s(t + self.d)
T_TRO, L_TRO, AP_TRO, ALT_TRO = 0.9, 3.4, 0.50, 0.70
V_TRO = L_TRO / (AP_TRO * T_TRO); PERF_TRO = Perfil(lambda t: V_TRO)
FASE_TROTE = {"QuartelaTrasE": 0.0, "QuartelaD": 0.0, "QuartelaTrasD": 0.5, "QuartelaE": 0.5}           # pares diagonais
T_GAL, L_GAL, AP_GAL, ALT_GAL = 0.60, 3.6, 0.38, 0.85     # 18 quadros exatos (0,62 deixava emenda de 11 graus)
V_GAL = L_GAL / (AP_GAL * T_GAL); PERF_GAL = Perfil(lambda t: V_GAL)
FASE_GALOPE = {"QuartelaTrasE": 0.0, "QuartelaTrasD": 0.12, "QuartelaD": 0.46, "QuartelaE": 0.58}        # galope rotatorio
Z_GAL = -0.55                                    # corpo mais baixo na carga (alcance da dianteira, quase reta no repouso)
# a dianteira chega ao limite de alcance no FIM do apoio (pata estendida para tras): centro da passada das dianteiras
# um pouco a frente nos clipes do lote 2 (o Andar aprovado fica igual)
CENTRO = {"QuartelaE": -0.5, "QuartelaD": -0.5, "QuartelaTrasE": 0.0, "QuartelaTrasD": 0.0}
def pernas(t, fases, T, ap, alt, L, perf, ext, pes, k_alt=1.0, kc=None):
    """kc(t): fator do CENTRO; so muda no balanco (valor do pouso vale o apoio inteiro), senao o casco apoiado escorrega"""
    for k_, fase in fases.items():
        d, uu = passo_var(t, fase, T, ap, alt * k_alt, L, perf); c_ = 1.0
        if kc:
            phi = t / T + fase; tc = (math.floor(phi) - fase) * T; c_ = kc(tc) if uu == 0 else kc(tc) + (kc(tc + T) - kc(tc)) * suave(uu)
        pes[k_] = d + V((0, CENTRO[k_] * c_, 0))
        ext["rot_pe"][k_] = rola_casco(uu, alt) * min(1.0, k_alt * 1.5); ext["apoio"][k_] = uu == 0
def cauda(r, u, amp, atraso=0.12):
    for i, c in enumerate(("Cauda1", "Cauda2", "Cauda3", "Cauda4")): r[c] = [(Z, R(amp * (0.6 + 0.3 * i)) * math.sin(2 * math.pi * (u - atraso * (i + 1))))]
def c_trote(t):
    r = {}; pes = {}; ext = {"rot_pe": {}, "apoio": {}}; u = t / T_TRO
    pernas(t, FASE_TROTE, T_TRO, AP_TRO, ALT_TRO, L_TRO, PERF_TRO, ext, pes)
    b2 = math.cos(4 * math.pi * u); sw = math.sin(2 * math.pi * u)
    r["Pelve"] = [(Y, R(1.6) * sw)]; r["Coluna3"] = [(Y, R(-1.4) * sw), (X, R(1.0) * b2)]
    r["Corcova"] = [(X, R(3.0) * math.cos(4 * math.pi * (u - 0.1)))]
    r["Pescoco"] = [(X, R(5.0) + R(2.0) * math.cos(4 * math.pi * (u - 0.15)))]; r["Cabeca"] = [(X, R(-1.5) * b2)]
    r["Barba"] = [(X, R(5) * math.cos(4 * math.pi * (u - 0.3)))]
    for lado in "ED": r["Escapula" + lado] = [(X, R(6) * math.cos(2 * math.pi * ((u + FASE_TROTE["Quartela" + lado]) % 1.0)))]
    cauda(r, u, 6)
    return r, V((0, 0, -0.18 + 0.12 * b2)), pes, ext
def corpo_galope(r, u, k=1.0):
    fl = math.sin(2 * math.pi * (u - 0.15)) * k
    r["Pelve"] = [(X, R(6) * fl)]; r["Coluna1"] = [(X, R(-4) * fl)]; r["Coluna2"] = [(X, R(-3) * fl)]
    r["Coluna3"] = [(X, R(2.5) * fl)]; r["Corcova"] = [(X, R(4) * math.sin(2 * math.pi * (u - 0.3)) * k)]
    # carga: cabeca BAIXA a frente (chifres apontados), compensando a oscilacao da cernelha para manter a mira
    r["Pescoco"] = [(X, R(10) * k - R(2.5) * fl)]; r["Pescoco2"] = [(X, R(4) * k)]; r["Cabeca"] = [(X, R(4) * k - R(2) * fl)]
    r["Barba"] = [(X, R(8) * math.sin(2 * math.pi * (u - 0.4)) * k)]
    for lado in "ED": r["Escapula" + lado] = [(X, R(9) * math.cos(2 * math.pi * ((u + FASE_GALOPE["Quartela" + lado]) % 1.0)) * k)]
    cauda(r, u, 9 * k, 0.1)
def c_corrida(t):
    r = {}; pes = {}; ext = {"rot_pe": {}, "apoio": {}}; u = t / T_GAL
    pernas(t, FASE_GALOPE, T_GAL, AP_GAL, ALT_GAL, L_GAL, PERF_GAL, ext, pes); corpo_galope(r, u)
    return r, V((0, 0, Z_GAL + 0.22 * math.sin(2 * math.pi * (u - 0.05)))), pes, ext
# arrancada: firma (11 quadros, cabeca baixa, peso para tras) e 3 ciclos de galope crescendo; ultimo quadro = quadro 0 da Corrida
T0_ARR = 11 / 30; DUR_ARR = T0_ARR + 3 * T_GAL
def k_arr(t): return suave((t - T0_ARR) / (2 * T_GAL))
PERF_ARR = Perfil(lambda t: V_GAL * k_arr(t)); PERF_ARR_G = PerfDesloc(PERF_ARR, T0_ARR)
def c_arrancada(t):
    r = {}; pes = {}; ext = {"rot_pe": {}, "apoio": {}}; k = k_arr(t); ag = janela(t, 0.0, T0_ARR + 0.10, 0.22, 0.16); tt = t - T0_ARR
    pernas(tt, FASE_GALOPE, T_GAL, AP_GAL, ALT_GAL, lambda x: L_GAL * k_arr(x + T0_ARR), PERF_ARR_G, ext, pes, k_alt=k, kc=lambda x: k_arr(x + T0_ARR))
    corpo_galope(r, tt / T_GAL, k)
    r["Pelve"] = r["Pelve"] + [(X, R(5) * ag)]; r["Pescoco"] = r["Pescoco"] + [(X, R(8) * ag)]
    z = Z_GAL * k + 0.22 * k * math.sin(2 * math.pi * (tt / T_GAL - 0.05)) - 0.20 * ag
    return r, V((0, 0.25 * ag, z)), pes, ext
# frenagem: comeca no quadro 0 da Corrida; passada encolhe ate parar; peso senta nas traseiras e volta ao repouso
DUR_FRE = 1.6
def k_fre(t): return 1 - suave(t / 1.05)
PERF_FRE = Perfil(lambda t: V_GAL * k_fre(t))
def c_frenagem(t):
    r = {}; pes = {}; ext = {"rot_pe": {}, "apoio": {}}; k = k_fre(t); s = janela(t, 0.35, DUR_FRE, 0.25, 0.6)
    pernas(t, FASE_GALOPE, T_GAL, AP_GAL, ALT_GAL, lambda x: L_GAL * k_fre(x), PERF_FRE, ext, pes, k_alt=max(k, 0.0) ** 0.7, kc=k_fre)
    corpo_galope(r, t / T_GAL, k)
    r["Pelve"] = r["Pelve"] + [(X, R(-6) * s)]; r["Coluna1"] = r["Coluna1"] + [(X, R(6) * s)]   # traseiro senta; frente nao sobe (alcance)
    r["Pescoco"] = r["Pescoco"] + [(X, R(-6) * s)]; r["Cabeca"] = r["Cabeca"] + [(X, R(-4) * s)]
    kz = 1 - suave((t - 0.45) / 1.0)                                   # corpo continua baixo enquanto as patas ainda estao abertas
    z = Z_GAL * kz + 0.22 * k * math.sin(2 * math.pi * (t / T_GAL - 0.05)) - 0.25 * s
    return r, V((0, 0.08 * s, z)), pes, ext
GIRO_GS = 15.0; GIRO = R(GIRO_GS)               # curva larga: 15 graus/s a 2,93 studs/s = raio ~11 studs (PROPOSTA; curvas fechadas sao fraqueza oficial)
PIVO = BD["Raiz"].head_local.copy()
def c_virar(sinal):
    """andando em curva larga: o jogo gira o modelo a sinal*GIRO em torno da Raiz e o desloca a V_AND. Casco apoiado =
    ponto fixo no mundo visto do corpo: arco em torno do centro instantaneo de rotacao (a V_AND/omega da Raiz)."""
    w = GIRO * sinal; T, ap = T_AND, AP_AND
    ICR = PIVO + V((V_AND / w, 0, 0))                                   # +X (esquerda) quando w > 0
    def no_arco(k_, ang):                                                # casco apoiado no meio do apoio = REP + centro
        p_ = REP[k_] + V((0, CENTRO[k_], 0)) - ICR; c_, s_ = math.cos(ang), math.sin(ang)
        return V((ICR.x + p_.x * c_ - p_.y * s_, ICR.y + p_.x * s_ + p_.y * c_, REP[k_].z)) - REP[k_]
    def f(t):
        r = {}; pes = {}; ext = {"rot_pe": {}, "apoio": {}, "giro_pe": {}}
        for k_, fase in FASE_ANDAR.items():
            phi = t / T + fase; n_ = math.floor(phi); fr = phi - n_; tc = (n_ - fase) * T; tm = tc + ap * T / 2
            meia = w * ap * T / 2
            if fr < ap:
                pes[k_] = no_arco(k_, -w * (t - tm)); uu = 0.0; ext["giro_pe"][k_] = -w * (t - tm)
            else:
                uu = (fr - ap) / (1 - ap); p0 = no_arco(k_, -meia); p1 = no_arco(k_, meia)
                ext["giro_pe"][k_] = -meia + 2 * meia * suave(uu)
                pes[k_] = p0.lerp(p1, suave(uu)) + V((0, 0, ALT_AND * math.sin(math.pi * uu) ** 0.8))
            ext["rot_pe"][k_] = rola_casco(uu, ALT_AND); ext["apoio"][k_] = uu == 0
        rr, raiz, _p, _e = c_andar(t); raiz = raiz + V((0, 0, -0.15))   # um pouco mais baixo: alcance da dianteira de fora
        for k_, v_ in rr.items(): r[k_] = list(v_)
        r["Pescoco"] = r.get("Pescoco", []) + [(Z, R(10) * sinal)]; r["Cabeca"] = r.get("Cabeca", []) + [(Z, R(6) * sinal)]
        r["Coluna2"] = r.get("Coluna2", []) + [(Z, R(2.5) * sinal)]; r["Pelve"] = r.get("Pelve", []) + [(Z, R(-4) * sinal), (Y, R(2) * sinal)]
        r["Coluna3"] = r.get("Coluna3", []) + [(Y, R(1.5) * sinal)]        # inclina para dentro da curva
        return r, raiz, pes, ext
    return f
# nome: (funcao, duracao, loop, velocidade de exibicao [PROPOSTA], v(t) para QA/render, giro graus/s [PROPOSTA])
CLIPES = {"Repouso": (c_repouso, 10.0, True, 0.0, None, 0.0), "Andar": (c_andar, T_AND, True, V_AND, None, 0.0),
          "Trote": (c_trote, T_TRO, True, V_TRO, None, 0.0), "Corrida": (c_corrida, T_GAL, True, V_GAL, None, 0.0),
          "Arrancada": (c_arrancada, DUR_ARR, False, 0.0, lambda t: V_GAL * k_arr(t), 0.0),
          "Frenagem": (c_frenagem, DUR_FRE, False, 0.0, lambda t: V_GAL * k_fre(t), 0.0),
          "VirarE": (c_virar(1), T_AND, True, V_AND, None, GIRO_GS), "VirarD": (c_virar(-1), T_AND, True, V_AND, None, -GIRO_GS)}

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
    fn, dur, loop, vel, vfun, giro = CLIPES[nome]; nq = int(round(dur * FPS)) + (0 if loop else 1)
    quadros = []; erro_ik = 0.0; zmin = {k: 9.0 for k in PATAS}; desl = {k: 0.0 for k in PATAS}; prev = None; ERRO_PATA = {}; ap_prev = {}
    for qi in range(nq + (1 if loop else 0)):                       # loop: quadro extra em t = duracao so para medir a emenda
        t = qi / FPS; zerar(); rots, raiz, pes, ext = fn(t); raiz = raiz + V((0, 0, BASE_Z))
        PB["Raiz"].location = BD["Raiz"].matrix_local.to_3x3().inverted() @ raiz
        for nm, eixos in rots.items(): PB[nm].rotation_quaternion = rot_mundo(nm, eixos)
        for k, d in pes.items(): ALVO[k].location = REP[k] + d
        for k, a_ in ext.get("rot_pe", {}).items(): ALVO[k].rotation_quaternion = Quaternion(X, a_) @ ROT0[k]
        for k, g_ in ext.get("giro_pe", {}).items(): ALVO[k].rotation_quaternion = Quaternion(Z, g_) @ ALVO[k].rotation_quaternion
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
                    vq = (vfun(t - 0.5 / FPS) if vfun else vel); ang = math.radians(giro) / FPS
                    cw = c_ - np.array(PIVO); ca, sa = math.cos(ang), math.sin(ang)
                    cw = np.stack([cw[:, 0] * ca - cw[:, 1] * sa, cw[:, 0] * sa + cw[:, 1] * ca, cw[:, 2]], 1) + np.array(PIVO)
                    baixo = c_[:, 2] < 0.05; mov = (cw[baixo] - prev[k][baixo]); mov[:, 1] -= vq / FPS
                    desl[k] = max(desl[k], float(np.abs(mov[:, :2]).max()) if len(mov) else 0.0)
        prev = cs; ap_prev = dict(ext.get("apoio", {})); quadros.append(pose)
    emenda = 0.0
    if loop:
        a0 = quadros[0]
        emenda = max((a0[n].to_quaternion().rotation_difference(pose_fim[n].to_quaternion()).angle) for n in a0)
    manifesto[nome] = {"duracao": dur, "loop": loop, "quadros": nq, "velocidade_studs_s_PROPOSTA": round(vel, 2), "erro_ik_max": round(erro_ik, 4),
                       "erro_ik_por_pata": ERRO_PATA, "casco_z_min": {k: round(v, 3) for k, v in zmin.items()},
                       "escorregao_casco_apoiado_max": {k: round(v, 4) for k, v in desl.items()}, "emenda_loop_graus_t_dur_x_t0": round(math.degrees(emenda), 2),
                       "giro_graus_s_PROPOSTA": giro, "v_max_perfil": round(max(vfun(q_ / FPS) for q_ in range(nq)), 2) if vfun else None}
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
    act["loop"] = CLIPES[nome][2]; act["velocidade_PROPOSTA"] = CLIPES[nome][3]; act["giro_graus_s_PROPOSTA"] = CLIPES[nome][5]
    if CLIPES[nome][4]: act["v_perfil"] = [round(CLIPES[nome][4](q_ / FPS), 4) for q_ in range(len(quadros))]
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
bpy.ops.wm.save_as_mainfile(filepath=os.path.join(OUT, os.environ.get("BUFALO_ANIM_ARQ", "Bufalo_Clipes_L1.blend"))); print("ANIM_OK", list(QUADROS))
