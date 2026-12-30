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


# ================================================================== LOTE 3 REVISADO (10/11): deitado pela referencia do usuario
# Referencia: REFERENCIAS/planicies-douradas/bufalo-colossal/bufalo-colossal-deitado-referencia.png (descanso esternal:
# peito e ventre no chao, bacia acomodada, dianteiras dobradas sob o peito, traseiras recolhidas junto ao flanco com o
# casco a frente, cabeca erguida, cauda no chao). Duracoes e tolerancias = [PROPOSTA]/parametro tecnico.
# Estado do corpo por pesos: bk = ajoelhado (frente baixa, garupa alta), bl = deitado; patas por fator de dobra 0..1.
LADO = {"QuartelaE": 1, "QuartelaD": -1, "QuartelaTrasE": 1, "QuartelaTrasD": -1}
DOBRA = {"QuartelaE": V((3.30, -7.3, 0.55)), "QuartelaD": V((-3.55, -7.0, 0.55)),          # boleto dobrado (mundo): canela sob o antebraco
         "QuartelaTrasE": V((3.75, 6.2, 0.80)), "QuartelaTrasD": V((-4.15, 6.5, 0.80))}     # traseira: canela no chao, casco a frente, junto ao flanco
ROT_DOBRA = {"QuartelaE": R(140), "QuartelaD": R(140), "QuartelaTrasE": R(-40), "QuartelaTrasD": R(-40)}
POLO_DOBRA = {"QuartelaE": V((0, -1.5, -2.4)), "QuartelaD": V((0, -1.5, -2.4)),           # carpo a frente e baixo
              "QuartelaTrasE": V((0.6, 1.5, -3.8)), "QuartelaTrasD": V((-0.6, 1.5, -3.8))} # jarrete atras e no chao
AJ_PITCH, AJ_DZ = R(5.4), -0.75                 # ajoelhado: frente na MESMA altura do deitado (carpos no chao), garupa fica
DEIT_DZ, DEIT_PITCH, DEIT_ROLL = -2.9, R(-4.0), R(3.0)   # deitado: recalibrados (peito e ventre no chao) antes de amostrar
CADEIA = {k: (BD[m].parent.name, m, f_, k) for k, (_p, f_, m) in PATAS.items()}   # topo, meio, fim, quartela
FK_DOBRA = {}; CORR = {}                        # CORR: correcao de casco em transicao (partida quente)                                   # angulos (X mundo) da dobra final, calibrados por geometria (resolver_dobra)
def arco(p0, p1, s, h): return p0.lerp(p1, s) + V((0, 0, h * math.sin(math.pi * s)))
def pata(k_, f, pes, ext, de=None, h=None):
    """f = dobra 0 (em pe, em REP+de) .. 1 (dobrada); apoio so em pe parado (f == 0)"""
    base = de if de is not None else V((0, 0, 0)); alvo = DOBRA[k_] - REP[k_]
    if h is None: h = 0.95 if PATAS[k_][0] == "dian" else 1.5                 # traseira sai da dobra com arco maior (casco nao raspa)
    pes[k_] = arco(base, alvo, f, h); ext["rot_pe"][k_] = ROT_DOBRA[k_] * f; ext["polo"][k_] = POLO_DOBRA[k_] * f
    ext["apoio"][k_] = f <= 0.0
    # dobra: f = 1 -> FK puro (angulos calibrados); 0 < f < 1 -> interpolacao dos ANGULOS entre a solucao do IK em pe
    # (alvo em REP+base, calculada no proprio quadro) e a dobra (aplicar_dobra); misturar influencia de IK trocava de solucao
    ext.setdefault("fk", {})[k_] = 1.0 if f >= 1.0 else 0.0; ext.setdefault("fk_rot", {}); ext.setdefault("dobra", {})
    if f >= 1.0:
        for b_ in CADEIA[k_]: ext["fk_rot"][b_] = FK_DOBRA.get(b_, 0.0)
    elif f > 0.0: ext["dobra"][k_] = (f, base.copy())
def corpo(r, bk, bl):
    """bk ajoelhado, bl deitado (0..1); deitado vence ajoelhado"""
    pitch = AJ_PITCH * bk * (1 - bl) + DEIT_PITCH * bl; dz = AJ_DZ * bk * (1 - bl) + DEIT_DZ * bl
    r["Raiz"] = [(X, pitch), (Y, DEIT_ROLL * bl)]
    return dz
def cabeca_deitada(r, k, extra=0.0):
    """cabeca erguida e relaxada (como a referencia): pescoco sobe, focinho volta para a frente"""
    r["Pescoco"] = r.get("Pescoco", []) + [(X, R(-20) * k + extra)]; r["Pescoco2"] = r.get("Pescoco2", []) + [(X, R(-8) * k)]
    r["Cabeca"] = r.get("Cabeca", []) + [(X, R(12) * k)]
def cauda_deitada(r, k):
    """cauda pousa no chao e curva para o lado (para fora da garupa)"""
    for i, (c, a, b) in enumerate((("Cauda1", 8, 6), ("Cauda2", 10, 16), ("Cauda3", 4, 18), ("Cauda4", -4, 14))):   # medido: ponta a ~0,3 do chao (mais X levanta a cauda)
        r[c] = r.get(c, []) + [(X, R(a) * k), (Z, R(b) * k)]
def soma_repouso(r, raiz, k):
    """mistura a pose do quadro 0 do Repouso com peso k (emenda de posicao com o Repouso, que nao e a pose neutra)"""
    rr, rz, _p, _e = c_repouso(0.0)
    for n, l in rr.items(): r[n] = r.get(n, []) + [(e, a * k) for e, a in l]
    return raiz + rz * k
DUR_DEITAR = 4.0
def c_deitar(t):
    """fareja e transfere o peso para tras -> ajoelha (E depois D) com a frente descendo junto -> traseiras recolhem
    e a bacia desce -> acomodacao final (pequeno assento) -> cabeca sobe"""
    r = {}; pes = {}; ext = {"rot_pe": {}, "apoio": {}, "polo": {}}
    fa = janela(t, 0.0, 1.5, 0.45, 0.6)
    fE = suave((t - 0.70) / 0.85); fD = suave((t - 0.90) / 0.85)
    bk = suave((t - 0.95) / 0.85)                              # a frente desce enquanto os carpos flexionam (dobra e descida juntas; antes os carpos ficavam no ar)
    bl = suave((t - 1.70) / 1.35)                              # bacia desce JUNTO com a dobra das traseiras (peso continua nelas)
    fTE = suave((t - 1.70) / 1.35); fTD = suave((t - 1.78) / 1.35)
    ass = janela(t, 3.0, 3.75, 0.25, 0.45)                     # assenta (pelo comprime) e acomoda
    for k_, f in (("QuartelaE", fE), ("QuartelaD", fD), ("QuartelaTrasE", fTE), ("QuartelaTrasD", fTD)): pata(k_, f, pes, ext)
    dz = corpo(r, bk, bl)
    kc = suave((t - 2.7) / 1.0)
    r["Pescoco"] = [(X, R(16) * fa)]; r["Pescoco2"] = [(X, R(8) * fa)]; r["Cabeca"] = [(X, R(5) * fa)]
    cabeca_deitada(r, kc)
    r["Pelve"] = [(X, R(-3) * janela(t, 1.7, 3.1, 0.4, 0.6))]  # bacia "senta" enquanto desce (+X baixava a frente e enfiava o peito)
    cauda_deitada(r, suave((t - 2.6) / 1.1))
    raiz = soma_repouso(r, V((0, 0.15 * fa * (1 - bk), dz - 0.06 * ass)), 1 - suave(t / 0.6))   # parte do quadro 0 do Repouso
    return r, raiz, pes, ext
def pose_deitado_final(r, pes, ext):
    for k_ in PATAS: pata(k_, 1.0, pes, ext)
    dz = corpo(r, 0.0, 1.0); cabeca_deitada(r, 1.0); cauda_deitada(r, 1.0); return dz
def c_deitado(t):
    """deitado (6 s loop): respiracao no torax (sem levantar o corpo), cabeca oscila de leve, cauda quase parada"""
    r = {}; pes = {}; ext = {"rot_pe": {}, "apoio": {}, "polo": {}}; dz = pose_deitado_final(r, pes, ext)
    b = onda(t, 3.0)
    r["Coluna1"] = [(X, R(0.5) * b)]; r["Coluna2"] = [(X, R(-0.7) * b)]; r["Corcova"] = [(X, R(0.8) * onda(t, 3.0, 0.4))]
    r["Pescoco"] = r["Pescoco"] + [(Z, R(2.5) * onda(t, 6.0)), (X, R(0.8) * b)]
    r["Cabeca"] = r["Cabeca"] + [(Z, R(2.0) * onda(t, 6.0, 0.08)), (X, R(-0.6) * b)]
    r["Mandibula"] = [(X, R(0.8) * (0.5 - 0.5 * math.cos(2 * math.pi * t / 3.0)))]        # boca fechada; so solta com a respiracao
    r["Barba"] = [(X, R(1.5) * onda(t, 3.0, 0.5))]
    r["Cauda4"] = r["Cauda4"] + [(Z, R(4) * onda(t, 6.0))]; r["Cauda3"] = r["Cauda3"] + [(Z, R(2) * onda(t, 6.0, -0.05))]
    return r, V((0, 0, dz)), pes, ext
DUR_LEVANTAR = 3.8
def c_levantar(t):
    """balanco de impulso (cabeca vai a frente e baixo) -> traseiras saem da dobra e plantam -> garupa sobe (ajoelhado nos
    carpos) -> dianteira E vai a frente e planta -> corpo sobe com a D estendendo -> E recua ao lugar; termina no repouso"""
    r = {}; pes = {}; ext = {"rot_pe": {}, "apoio": {}, "polo": {}}
    bal = janela(t, 0.0, 1.5, 0.45, 0.5)                       # balanco: pescoco a frente/baixo
    fTE = 1 - suave((t - 0.55) / 0.85); fTD = 1 - suave((t - 0.65) / 0.85)   # traseiras estendem JUNTO com a garupa subindo
    sobe_tras = suave((t - 0.60) / 0.95)                       # deitado -> ajoelhado (garupa sobe)
    fE = 1 - suave((t - 1.45) / 0.8); fD = 1 - suave((t - 1.90) / 1.0)   # 0,5 s fazia o casco viajar 0,85 stud/quadro
    sobe_frente = suave((t - 1.85) / 0.95)                     # ajoelhado -> em pe
    passoE = V((0, -0.7, 0)) * (1 - suave((t - 3.0) / 0.45))   # E planta a frente e depois recua ao lugar (com arco)
    hE = 0.5 * math.sin(math.pi * min(1, max(0, (t - 3.0) / 0.45)))
    pata("QuartelaE", fE, pes, ext, de=passoE + V((0, 0, hE)) if fE <= 0 else passoE)
    if 3.0 <= t <= 3.45: ext["apoio"]["QuartelaE"] = False
    pata("QuartelaD", fD, pes, ext); pata("QuartelaTrasE", fTE, pes, ext); pata("QuartelaTrasD", fTD, pes, ext)
    bl = 1 - sobe_tras; bk = sobe_tras * (1 - sobe_frente)
    dz = corpo(r, bk, bl)
    kc = 1 - suave((t - 0.2) / 0.6)                            # sai da cabeca de descanso
    cabeca_deitada(r, kc); cauda_deitada(r, 1 - suave((t - 0.6) / 1.0))
    r["Pescoco"] = r["Pescoco"] + [(X, R(14) * bal - R(8) * janela(t, 1.9, 3.2, 0.4, 0.6))]   # impulso; depois ergue no empurrao
    r["Cabeca"] = r["Cabeca"] + [(X, R(4) * bal)]
    r["Pelve"] = [(X, R(-3) * janela(t, 0.8, 1.9, 0.4, 0.5))]
    raiz = soma_repouso(r, V((0, -0.25 * bal, dz)), suave((t - (DUR_LEVANTAR - 0.6)) / 0.6))       # chega ao quadro 0 do Repouso
    return r, raiz, pes, ext
PASTA_PESC, PASTA_DZ, PASTA_PITCH = R(42), -0.45, R(6.8)   # pescoco fixo; inclinacao da frente calibrada (focinho no capim)
PASSO_PASTA = V((0, -0.6, 0))
def c_pastar(t):
    """pastando (4 s loop): cabeca no capim, puxoes curtos, busca lateral lenta e mastigacao discreta"""
    r = {}; pes = {"QuartelaE": PASSO_PASTA.copy()}; ext = {"rot_pe": {}, "apoio": {k: True for k in PATAS}}
    pux = max(0.0, math.sin(2 * math.pi * t / 1.0)) ** 3; mast = 0.5 - 0.5 * math.cos(2 * math.pi * t / 0.5)
    r["Raiz"] = [(X, PASTA_PITCH)]
    # flexao distribuida: base do pescoco e cabeca levam mais, Pescoco2 menos (0,30 esticava a crista do pescoco 0,76 -> 1,96)
    r["Coluna3"] = [(X, R(3))]; r["Pescoco"] = [(X, PASTA_PESC * 0.58), (Z, R(5) * onda(t, 4.0))]
    r["Pescoco2"] = [(X, PASTA_PESC * 0.14)]; r["Cabeca"] = [(X, PASTA_PESC * 0.28 - R(4) * pux), (Z, R(3) * onda(t, 4.0, 0.06))]
    r["Mandibula"] = [(X, R(5) * mast)]; r["Barba"] = [(X, R(3) * onda(t, 1.0))]
    r["Pelve"] = [(Y, R(0.8) * onda(t, 4.0))]
    for i, c in enumerate(("Cauda1", "Cauda2", "Cauda3", "Cauda4")): r[c] = [(Z, R(6) * (0.4 + 0.25 * i) * onda(t, 2.0, -0.1 * i))]
    return r, V((0, 0, PASTA_DZ + 0.04 * pux)), pes, ext
def escala_pose(pose, k):
    r, raiz, pes, ext = pose
    return {n: [(e, a * k) for e, a in l] for n, l in r.items()}, raiz * k, {n: d * k for n, d in pes.items()}, ext
DUR_PE = 1.5
def c_pastar_entrar(t):
    """repouso -> cabeca desce; a dianteira E da um passo curto a frente (casco sai do chao); termina no quadro 0 do Pastar"""
    k = suave(t / DUR_PE); r, raiz, pes, ext = escala_pose(c_pastar(0.0), k)
    s = suave((t - 0.25) / 0.6); h = 0.45 * math.sin(math.pi * min(1, max(0, (t - 0.25) / 0.6)))
    pes["QuartelaE"] = PASSO_PASTA * s + V((0, 0, h)); ext = {"rot_pe": {"QuartelaE": rola_casco(min(1, max(0, (t - 0.25) / 0.6)) if 0.25 < t < 0.85 else 0.0, 0.45)},
                                                          "apoio": {k_: True for k_ in PATAS}}
    ext["apoio"]["QuartelaE"] = not (0.25 < t < 0.85)
    return r, soma_repouso(r, raiz, 1 - k), pes, ext
def c_pastar_sair(t):
    """Pastar quadro 0 -> repouso: cabeca sobe primeiro, depois a E recua com arco"""
    k = 1 - suave(t / 1.2); r, raiz, pes, ext = escala_pose(c_pastar(0.0), k)
    u = min(1, max(0, (t - 0.55) / 0.6)); s = suave(u); h = 0.45 * math.sin(math.pi * u)
    pes["QuartelaE"] = PASSO_PASTA * (1 - s) + V((0, 0, h))
    ext = {"rot_pe": {"QuartelaE": rola_casco(u, 0.45) if 0 < u < 1 else 0.0}, "apoio": {k_: True for k_ in PATAS}}
    ext["apoio"]["QuartelaE"] = not (0 < u < 1)
    return r, soma_repouso(r, raiz, 1 - k), pes, ext
def c_sacudir(t):
    """sacode da frente para tras (1,8 s, ~3,8 Hz: animal grande): cabeca/pescoco -> cernelha/capa -> garupa -> cauda,
    com atraso e amortecimento; tronco pesado (amplitude pequena), cascos plantados"""
    r = {}; f = 3.8
    def tr(t0, amp, dur=1.05): return amp * math.sin(2 * math.pi * f * (t - t0)) * janela(t, t0, t0 + dur, 0.18, 0.55)
    r["Pescoco"] = [(Y, tr(0.10, R(8))), (Z, tr(0.13, R(5)))]; r["Pescoco2"] = [(Y, tr(0.14, R(5)))]; r["Cabeca"] = [(Y, tr(0.18, R(8)))]
    r["Coluna3"] = [(Y, tr(0.26, R(3)))]; r["Corcova"] = [(Y, tr(0.32, R(5))), (X, tr(0.35, R(2.5)))]; r["Coluna2"] = [(Y, tr(0.42, R(2.2)))]
    r["Coluna1"] = [(Y, tr(0.55, R(1.8)))]; r["Pelve"] = [(Y, tr(0.66, R(1.8)))]
    r["Barba"] = [(Y, tr(0.24, R(12)))]; r["Mandibula"] = [(X, R(3) * janela(t, 0.1, 1.2, 0.2, 0.4))]
    for i, c in enumerate(("Cauda1", "Cauda2", "Cauda3", "Cauda4")): r[c] = [(Z, tr(0.78 + 0.05 * i, R(9 + 4 * i), 0.95))]
    abaixa = janela(t, 0.0, 1.6, 0.3, 0.5)
    return r, soma_repouso(r, V((0, 0, -0.10 * abaixa)), 1.0), {}, {"apoio": {k: True for k in PATAS}}
def c_susto(t):
    """susto (1,6 s): atencao (cabeca sobe em 0,2 s), peso recua para as traseiras sobre cascos plantados, acomoda e volta"""
    r = {}; i = suave(t / 0.2) * (1 - suave((t - 0.45) / 0.95)); a = janela(t, 0.5, 1.6, 0.25, 0.55)
    r["Pescoco"] = [(X, R(-14) * i)]; r["Pescoco2"] = [(X, R(-6) * i)]; r["Cabeca"] = [(X, R(-7) * i), (Z, R(6) * a)]
    r["Coluna3"] = [(X, R(-3) * i)]; r["Corcova"] = [(X, R(-2.5) * i)]; r["Barba"] = [(X, R(-7) * i)]
    r["Raiz"] = [(X, R(-3.0) * i)]
    for c in ("Cauda1", "Cauda2"): r[c] = [(X, R(-12) * i)]
    return r, soma_repouso(r, V((0, 0.45 * i, -0.26 * i)), 1.0), {}, {"apoio": {k: True for k in PATAS}}
# ------------------------------------------------------------------ calibracao e regioes (antes de amostrar)
_gr = {g.index: g.name for g in MALHAS[0].vertex_groups}
_dom = [(_gr[max(v.groups, key=lambda g: g.weight).group] if v.groups else "") for v in MALHAS[0].data.vertices]
_co0 = np.array([v.co[:] for v in MALHAS[0].data.vertices])
_perna = ("Braco", "Antebraco", "Canela", "Quartela", "Coxa", "Perna")
TRONCO_IDX = np.array([i for i, n in enumerate(_dom) if not any(s in n for s in _perna + ("Cauda", "Cabeca", "Mandibula", "Barba"))])
PEITO_IDX = TRONCO_IDX[_co0[TRONCO_IDX, 1] < -3.0]; VENTRE_IDX = TRONCO_IDX[_co0[TRONCO_IDX, 1] > 0.0]
CABECA_IDX = np.array([i for i, n in enumerate(_dom) if n in ("Cabeca", "Mandibula", "Barba")])
CAUDA_IDX = np.array([i for i, n in enumerate(_dom) if "Cauda" in n])
def aplicar(fn, t):
    zerar(); rots, raiz, pes, ext = fn(t); raiz = raiz + V((0, 0, BASE_Z))
    PB["Raiz"].location = BD["Raiz"].matrix_local.to_3x3().inverted() @ raiz
    for nm, eixos in rots.items(): PB[nm].rotation_quaternion = rot_mundo(nm, eixos)
    for k, d in pes.items(): ALVO[k].location = REP[k] + d
    for k, a_ in ext.get("rot_pe", {}).items(): ALVO[k].rotation_quaternion = Quaternion(X, a_) @ ROT0[k]
    for k, d_ in ext.get("polo", {}).items(): POLO[k].location = POLO_REP[k] + d_
    for k in PATAS:
        w_ = ext.get("fk", {}).get(k, 0.0); PB[PATAS[k][1]].constraints["IK"].influence = 1 - w_; [c_ for c_ in PB[k].constraints if c_.type == "COPY_ROTATION"][0].influence = 1 - w_
    for b_, a_ in ext.get("fk_rot", {}).items(): PB[b_].rotation_quaternion = rot_mundo(b_, [(X, a_)]) @ PB[b_].rotation_quaternion
    bpy.context.view_layer.update(); aplicar_dobra(ext)
def pele():
    dg = bpy.context.evaluated_depsgraph_get(); ev = MALHAS[0].evaluated_get(dg); m = ev.to_mesh()
    c = np.empty(len(m.vertices) * 3); m.vertices.foreach_get("co", c); ev.to_mesh_clear(); return c.reshape(-1, 3)
def pele_z(idx): return float(pele()[idx, 2].min())
def aplicar_dobra(ext):
    """patas em transicao: 1) IK com o alvo em pe (REP+base), le as rotacoes locais da cadeia; 2) desliga o IK e poe
    slerp(rot_IK, rot_dobra, s(f)) com s suave; o arco do casco sai da propria interpolacao das juntas"""
    tr = ext.get("dobra", {})
    if not tr: return
    for k_, (f, base) in tr.items():
        PB[PATAS[k_][1]].constraints["IK"].influence = 1.0; [c_ for c_ in PB[k_].constraints if c_.type == "COPY_ROTATION"][0].influence = 1.0
        # IK de partida: a pata SOBE como no balanco da caminhada (arco + dobra do boleto) e vai em direcao a dobra
        sobe = suave(min(1.0, f / 0.3)) * (1 - suave((f - 0.75) / 0.25))   # fica no alto ate o FK dominar (descer antes enfiava a pinca)
        lev = (1.0 if PATAS[k_][0] == "dian" else 0.0) * sobe          # traseira: casco corre rente ao chao sustentando a garupa (subir deixava o corpo "flutuando")
        ALVO[k_].location = REP[k_] + base.lerp(DOBRA[k_] - REP[k_], suave(f)) + V((0, 0, lev))
        ALVO[k_].rotation_quaternion = Quaternion(X, (R(45) if PATAS[k_][0] == "dian" else 0.0) * sobe) @ ROT0[k_]
        POLO[k_].location = POLO_REP[k_] + POLO_DOBRA[k_] * suave(f)
    bpy.context.view_layer.update()
    qik = {b_: arm.convert_space(pose_bone=PB[b_], matrix=PB[b_].matrix, from_space="POSE", to_space="LOCAL").to_quaternion() for k_ in tr for b_ in CADEIA[k_]}
    for k_, (f, base) in tr.items():
        PB[PATAS[k_][1]].constraints["IK"].influence = 0.0; [c_ for c_ in PB[k_].constraints if c_.type == "COPY_ROTATION"][0].influence = 0.0
        topo, meio, fim, qt = CADEIA[k_]
        # ordem anatomica: as juntas de baixo dobram primeiro (o talao sobe e o casco sai do chao antes de a pata recolher);
        # ao estender (f caindo), as de baixo estendem por ultimo (o casco pousa no fim)
        f0 = 0.15 if PATAS[k_][0] == "dian" else 0.6                       # traseira: IK (casco no chao) ate a garupa quase assentar
        sb = {b_: suave(max(0.0, (f - f0) / (1 - f0))) for b_ in CADEIA[k_]}
        for b_ in CADEIA[k_]: PB[b_].rotation_quaternion = qik[b_].slerp(rot_mundo(b_, [(X, FK_DOBRA.get(b_, 0.0))]), sb[b_])
    bpy.context.view_layer.update()
    # casco em transicao nunca abaixo do chao: correcao em canela/quartela com PARTIDA QUENTE (a do quadro anterior) e
    # variacao limitada a 0,75 grau por passo, 4 passos por quadro (<= 3 graus/quadro): continua no tempo; relaxa a zero
    # quando o casco esta folgado
    for k_ in tr: CORR.setdefault(k_, [0.0, 0.0])
    def _aplica(k_, c):
        topo, meio, fim, qt = CADEIA[k_]; f = tr[k_][0]; we = min(1.0, f / 0.15, (1.0 - f) / 0.15)   # some nas pontas (sem salto ao trocar de modo)
        for b_, a_ in ((qt, c[0]), (fim, c[1])): PB[b_].rotation_quaternion = rot_mundo(b_, [(X, a_ * we)]) @ BASE_Q[b_]
    BASE_Q = {b_: PB[b_].rotation_quaternion.copy() for k_ in tr for b_ in CADEIA[k_]}
    for k_ in tr: _aplica(k_, CORR[k_])
    bpy.context.view_layer.update()
    for it in range(8):
        cs = cascos(); mud = False
        for k_ in tr:
            z0 = float(cs[k_][:, 2].min()); c = CORR[k_]
            if z0 < -0.02:
                melhor = None
                for i_ in (0, 1):
                    for sg in (1.0, -1.0):
                        t_ = list(c); t_[i_] += R(1.5) * sg; _aplica(k_, t_); bpy.context.view_layer.update(); z_ = float(cascos()[k_][:, 2].min())
                        if melhor is None or z_ > melhor[0]: melhor = (z_, t_)
                CORR[k_] = melhor[1]; mud = True
            elif z0 > 0.12 and (abs(c[0]) > 1e-4 or abs(c[1]) > 1e-4):
                CORR[k_] = [a_ - math.copysign(min(abs(a_), R(1.0)), a_) for a_ in c]; mud = True
            _aplica(k_, CORR[k_])
        bpy.context.view_layer.update()
        if not mud: break
# L4r: regioes a livrar do chao no Espojar (osso do topo a girar, limite de z da regiao; pata -0,10 = pelo pode tocar, cabeca +0,10)
CORR_L = {}
CASCO_L = {"dianE": "QuartelaE", "dianD": "QuartelaD", "trasE": "QuartelaTrasE", "trasD": "QuartelaTrasD"}
_SEM_LIVRAR = bool(os.environ.get("BUFALO_SEM_LIVRAR"))   # so diagnostico
LIVRAR = {"dianE": ("BracoE", -0.10), "dianD": ("BracoD", -0.10), "trasE": ("CoxaE", -0.10), "trasD": ("CoxaD", -0.10)}   # -0,25 nao reduziu o estiramento e deixou o casco entrar -0,25   # cabeca: erguer continuo no clipe (a correcao reativa dava tranco)
REG_L = {nm: np.array([i for i, n in enumerate(_dom) if n in grupo]) for nm, grupo in (
    ("dianE", ("BracoE", "AntebracoE", "CanelaE", "QuartelaE")), ("dianD", ("BracoD", "AntebracoD", "CanelaD", "QuartelaD")),
    ("trasE", ("CoxaE", "PernaE", "CanelaTrasE", "QuartelaTrasE")), ("trasD", ("CoxaD", "PernaD", "CanelaTrasD", "QuartelaTrasD")),
    ("cabeca", ("Cabeca", "Mandibula", "Barba")))}
def calibrar_deitado(alvo_peito=-0.20, alvo_ventre=-0.12):
    """2 parametros (descida e inclinacao) para o PEITO e o VENTRE/bacia tocarem o chao (pelo levemente comprimido):
    z_regiao ~ z + dz + pitch*(y - 0.5); 6 iteracoes de Newton no modelo linear com o y do ponto mais baixo"""
    global DEIT_DZ, DEIT_PITCH
    for it in range(6):
        aplicar(c_deitado, 0.0); c = pele()
        ip = PEITO_IDX[np.argmin(c[PEITO_IDX, 2])]; iv = VENTRE_IDX[np.argmin(c[VENTRE_IDX, 2])]
        zp, yp, zv, yv = c[ip, 2], c[ip, 1], c[iv, 2], c[iv, 1]
        A = np.array([[1, yp - 0.5], [1, yv - 0.5]]); d = np.linalg.solve(A, [alvo_peito - zp, alvo_ventre - zv])
        DEIT_DZ += float(d[0]); DEIT_PITCH += float(d[1])
    aplicar(c_deitado, 0.0); c = pele()
    print("CALIB deitado DZ", round(DEIT_DZ, 3), "pitch", round(math.degrees(DEIT_PITCH), 2), "peito z", round(float(c[PEITO_IDX, 2].min()), 3),
          "ventre z", round(float(c[VENTRE_IDX, 2].min()), 3), "cabeca z", round(float(c[CABECA_IDX, 2].min()), 3), "cauda z", round(float(c[CAUDA_IDX, 2].min()), 3))
def _circ(P0, P1, l0, l1, lado):
    """ponto J com |P0J| = l0 e |JP1| = l1 no plano (y, z); lado = +1 joelho para tras (+y), -1 para a frente"""
    d = (P1 - P0); L = max(1e-6, d.length); L = min(L, l0 + l1 - 1e-3); a = (l0 * l0 - l1 * l1 + L * L) / (2 * L); h = math.sqrt(max(0.0, l0 * l0 - a * a))
    u = d.normalized(); per = V((0, -u.z, u.y)) if (-u.z) * lado > 0 else V((0, u.z, -u.y))
    return P0 + u * a + per * h
def resolver_dobra():
    """com o corpo deitado: dianteira = carpo no chao a frente do ombro, canela dobrada para tras sob o antebraco, casco
    voltado para tras/cima; traseira = jarrete no chao atras do quadril, canela deitada a frente, casco a frente.
    Mira cada osso da cadeia (rotacao em X mundo) no ponto desejado, de cima para baixo, 3 passadas."""
    for passada in range(3):
        aplicar(c_deitado, 0.0)
        for k_, (topo, meio, fim, qt) in CADEIA.items():
            H = PB[topo].head.copy(); x = H.x; dian = PATAS[k_][0] == "dian"
            if dian:
                C = V((x, H.y - 1.0, 0.75)); J1 = _circ(V((0, H.y, H.z)), V((0, C.y, C.z)), BD[topo].length, BD[meio].length, +1)
                F = V((x, C.y + 1.55, 0.55)); dq = V((0, 0.80, 0.45))
                alvos = [(topo, J1), (meio, C), (fim, F)]
            else:
                K = V((x, H.y - 0.2, 1.75)); J1 = _circ(V((0, H.y, H.z)), V((0, K.y, K.z)), BD[topo].length, BD[meio].length, -1)
                # jarrete a 1,75: a pele da canela e grossa (0,95 enterrava 0,84)
                F = V((x, K.y - 3.0, 1.45)); dq = V((0, -0.80, -1.05))    # boleto flexionado: casco com a sola para baixo (com a quartela horizontal o talao entrava 0,8 no chao)
                alvos = [(topo, J1), (meio, K), (fim, F)]
            for b_, alvo in alvos + [(qt, None)]:
                bpy.context.view_layer.update(); pb = PB[b_]; cur = pb.tail - pb.head
                des = (dq if alvo is None else (alvo - pb.head)); da = math.atan2(des.z, des.y) - math.atan2(cur.z, cur.y)
                da = (da + math.pi) % (2 * math.pi) - math.pi; FK_DOBRA[b_] = FK_DOBRA.get(b_, 0.0) + da
                pb.rotation_quaternion = rot_mundo(b_, [(X, da)]) @ pb.rotation_quaternion
            DOBRA[k_] = PB[qt].head.copy()                       # o alvo do IK na transicao converge para o boleto do FK
    aplicar(c_deitado, 0.0)
    for k_, (topo, meio, fim, qt) in CADEIA.items():
        print("DOBRA", k_, {b_: round(math.degrees(FK_DOBRA[b_]), 1) for b_ in (topo, meio, fim, qt)}, "boleto", tuple(round(v, 2) for v in PB[qt].head),
              "casco_z", round(float(cascos_z(k_)), 3))
def cascos_z(k_):
    dg = bpy.context.evaluated_depsgraph_get(); ev = MALHAS[1].evaluated_get(dg); m = ev.to_mesh()
    c = np.empty(len(m.vertices) * 3); m.vertices.foreach_get("co", c); ev.to_mesh_clear(); c = c.reshape(-1, 3)
    gi = {g.name: g.index for g in MALHAS[1].vertex_groups}[k_]
    idx = [v.index for v in MALHAS[1].data.vertices if any(g.group == gi and g.weight > 0.5 for g in v.groups)]
    return c[idx, 2].min()
def calibrar_ajoelhado(alvo=0.02):
    """ajoelhado: dianteiras dobradas (FK), traseiras em pe (IK em REP); inclinacao em que o ponto mais baixo das
    dianteiras dobradas (pele abaixo do cotovelo e casco) toca o chao; a descida acompanha para o quadril nao mudar de altura"""
    global AJ_PITCH, AJ_DZ
    yq = BD["CoxaE"].head_local.y - PIVO.y
    idx = np.array([i for i, n in enumerate(_dom) if n in ("AntebracoE", "AntebracoD", "CanelaE", "CanelaD", "QuartelaE", "QuartelaD")])
    def pose_aj(t_):
        r = {}; pes = {}; ext = {"rot_pe": {}, "apoio": {}, "polo": {}}
        for k_ in PATAS: pata(k_, 1.0 if PATAS[k_][0] == "dian" else 0.0, pes, ext)
        dz = corpo(r, 1.0, 0.0); return r, V((0, 0, dz)), pes, ext
    lo_, hi_ = R(0), R(16)
    for _ in range(14):
        AJ_PITCH = (lo_ + hi_) / 2; AJ_DZ = -yq * AJ_PITCH; aplicar(pose_aj, 0.0)
        z_ = min(pele_z(idx), float(cascos_z("QuartelaE")), float(cascos_z("QuartelaD")))
        if z_ > alvo: lo_ = AJ_PITCH
        else: hi_ = AJ_PITCH
    AJ_PITCH = hi_; AJ_DZ = -yq * AJ_PITCH; print("CALIB ajoelhado pitch", round(math.degrees(AJ_PITCH), 2), "dz", round(AJ_DZ, 3))
def calibrar_pastar(alvo=0.25):
    """inclinacao da frente em que o ponto mais baixo da cabeca (focinho/barba) chega a 'alvo'"""
    global PASTA_PITCH
    lo_, hi_ = R(0), R(16)
    for _ in range(14):
        PASTA_PITCH = (lo_ + hi_) / 2; aplicar(c_pastar, 0.0)
        if pele_z(CABECA_IDX) > alvo: lo_ = PASTA_PITCH
        else: hi_ = PASTA_PITCH
    PASTA_PITCH = hi_; aplicar(c_pastar, 0.0); print("CALIB pastar inclinacao graus", round(math.degrees(PASTA_PITCH), 2), "cabeca z", round(pele_z(CABECA_IDX), 3))
CLIPES.update({"Deitar": (c_deitar, DUR_DEITAR, False, 0.0, None, 0.0), "Deitado": (c_deitado, 6.0, True, 0.0, None, 0.0),
               "Levantar": (c_levantar, DUR_LEVANTAR, False, 0.0, None, 0.0), "PastarEntrar": (c_pastar_entrar, DUR_PE, False, 0.0, None, 0.0),
               "Pastar": (c_pastar, 4.0, True, 0.0, None, 0.0), "PastarSair": (c_pastar_sair, 1.2, False, 0.0, None, 0.0),
               "Sacudir": (c_sacudir, 1.8, False, 0.0, None, 0.0), "Susto": (c_susto, 1.6, False, 0.0, None, 0.0)})
if os.environ.get("BUFALO_L4"):                    # lote 4 (realismo + vivencia): so com a variavel; sem ela os aprovados nao mudam
    exec(open(os.path.join(os.path.dirname(os.path.abspath(__file__)), "lote4_vivencia.py"), encoding="utf-8").read())
if os.environ.get("BUFALO_L5"):                    # lote 5 (combate basico): so com a variavel (depois do L4)
    exec(open(os.path.join(os.path.dirname(os.path.abspath(__file__)), "lote5_combate.py"), encoding="utf-8").read())
if os.environ.get("BUFALO_DEITAR_R4"):             # Deitar r4 (descansa antes): so com a variavel
    exec(open(os.path.join(os.path.dirname(os.path.abspath(__file__)), "deitar_r4.py"), encoding="utf-8").read())
if os.environ.get("BUFALO_L6"):                    # lote 6 (transicoes de marcha + nado): so com a variavel (depois do L4)
    exec(open(os.path.join(os.path.dirname(os.path.abspath(__file__)), "lote6_transicoes_nado.py"), encoding="utf-8").read())
if os.environ.get("BUFALO_MONTARIA"):              # montaria (M2): so com a variavel; a execucao padrao nao muda
    exec(open(os.path.join(os.path.dirname(os.path.abspath(__file__)), "montaria", "clipes_montaria.py"), encoding="utf-8").read())
QUAIS = ARGS[1].split(",") if len(ARGS) > 1 else list(CLIPES)
if any(n in QUAIS for n in ("Deitar", "Deitado", "Levantar", "Espojar", "Morte")) or any(n.startswith(("Montar_", "Desmontar_")) for n in QUAIS):
    calibrar_deitado(); resolver_dobra(); calibrar_deitado(); resolver_dobra(); calibrar_deitado(); calibrar_ajoelhado()
if any(n.startswith("Pastar") or n == "Beber" for n in QUAIS): calibrar_pastar()
# ------------------------------------------------------------------ QA: cascos (vertices da peca rigida por Quartela)
RIG = MALHAS[1]; gr = {g.index: g.name for g in RIG.vertex_groups}; CASCO_V = {k: [] for k in PATAS}
for v in RIG.data.vertices:
    for g in v.groups:
        if gr[g.group] in CASCO_V and g.weight > 0.5: CASCO_V[gr[g.group]].append(v.index)
def cascos():
    dg = bpy.context.evaluated_depsgraph_get(); ev = RIG.evaluated_get(dg); m = ev.to_mesh()
    c = np.empty(len(m.vertices) * 3); m.vertices.foreach_get("co", c); c = c.reshape(-1, 3); ev.to_mesh_clear()
    return {k: c[idx] for k, idx in CASCO_V.items()}
manifesto = {}; QUADROS = {}; APOIOS = {}
for nome in QUAIS:
    fn, dur, loop, vel, vfun, giro = CLIPES[nome]; nq = int(round(dur * FPS)) + (0 if loop else 1)
    APO = []; quadros = []; erro_ik = 0.0; zmin = {k: 9.0 for k in PATAS}; desl = {k: 0.0 for k in PATAS}; prev = None; ERRO_PATA = {}; ap_prev = {}
    for qi in range(nq + (1 if loop else 0)):                       # loop: quadro extra em t = duracao so para medir a emenda
        if qi == 0: CORR.clear(); CORR_L.clear()
        t = qi / FPS; zerar(); rots, raiz, pes, ext = fn(t); raiz = raiz + V((0, 0, BASE_Z))
        PB["Raiz"].location = BD["Raiz"].matrix_local.to_3x3().inverted() @ raiz
        for nm, eixos in rots.items(): PB[nm].rotation_quaternion = rot_mundo(nm, eixos)
        for k, d in pes.items(): ALVO[k].location = REP[k] + d
        for k, a_ in ext.get("rot_pe", {}).items(): ALVO[k].rotation_quaternion = Quaternion(X, a_) @ ROT0[k]
        for k, g_ in ext.get("giro_pe", {}).items(): ALVO[k].rotation_quaternion = Quaternion(Z, g_) @ ALVO[k].rotation_quaternion
        for k, d_ in ext.get("polo", {}).items(): POLO[k].location = POLO_REP[k] + d_
        for k in PATAS:
            w_ = ext.get("fk", {}).get(k, 0.0); PB[PATAS[k][1]].constraints["IK"].influence = 1 - w_; [c_ for c_ in PB[k].constraints if c_.type == "COPY_ROTATION"][0].influence = 1 - w_
        for b_, a_ in ext.get("fk_rot", {}).items(): PB[b_].rotation_quaternion = rot_mundo(b_, [(X, a_)]) @ PB[b_].rotation_quaternion
        bpy.context.view_layer.update(); aplicar_dobra(ext)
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
        if ext.get("assentar") and ext["assentar"][1] > 1e-4:          # L4: pele mais baixa no alvo (corpo deitado de lado/rolando)
            alvo_, w_ = ext["assentar"][:2]; modo_ = ext["assentar"][2] if len(ext["assentar"]) > 2 else "pele"
            # L4r: modo "tronco" = assenta pelo TRONCO (flanco/ombro/dorso conforme a fase) e AFASTA patas e cabeca do chao com correcao
            # continua (partida quente) -- no L4 o modo "pele" deixava a dianteira/focinho escorarem o corpo no ar
            if modo_ == "tronco":
                for nm_, (b_, lim_) in LIVRAR.items(): CORR_L.setdefault(nm_, [0.0, 0.0])
                def _aplica_l():
                    for nm_, (b_, lim_) in LIVRAR.items():
                        cx_, cy_ = CORR_L[nm_]; PB[b_].rotation_quaternion = rot_mundo(b_, [(X, cx_ * w_), (Y, cy_ * w_)]) @ BASE_L[b_]
                    bpy.context.view_layer.update()
                BASE_L = {b_: PB[b_].rotation_quaternion.copy() for nm_, (b_, lim_) in LIVRAR.items()}
            for _it in range(6 if modo_ == "tronco" else 3):
                if modo_ == "tronco": _aplica_l()
                c_ = pele(); idx_ = TRONCO_IDX if modo_ == "tronco" else slice(None)
                dz_ = (alvo_ - float(c_[idx_, 2].min())) * w_
                if abs(dz_) >= 0.005:
                    raiz = raiz + V((0, 0, dz_)); PB["Raiz"].location = BD["Raiz"].matrix_local.to_3x3().inverted() @ raiz; bpy.context.view_layer.update(); c_ = pele()
                if modo_ != "tronco":
                    if abs(dz_) < 0.005: break
                    continue
                mud_ = False
                cs_ = cascos()
                def _zreg(nm_, c__):                                     # pele da regiao e, nas patas, tambem o casco rigido
                    z__ = float(c__[REG_L[nm_], 2].min())
                    if nm_ in CASCO_L: z__ = min(z__, float(cascos()[CASCO_L[nm_]][:, 2].min()))
                    return z__
                for nm_, (b_, lim_) in ({} if _SEM_LIVRAR else LIVRAR).items():   # pata/cabeca abaixo do limite: gira o osso do topo (2 graus/passo)
                    zr_ = _zreg(nm_, c_)
                    if zr_ < lim_:
                        melhor_ = None; c0_ = list(CORR_L[nm_])
                        for ei_ in (0, 1):
                            for sg_ in (1.0, -1.0):
                                CORR_L[nm_] = list(c0_); CORR_L[nm_][ei_] += R(2.0) * sg_; _aplica_l(); z_ = _zreg(nm_, pele())   # versao C: sem limite (limitar deixou a pata de baixo entrar ate -1,3)
                                if melhor_ is None or z_ > melhor_[0]: melhor_ = (z_, list(CORR_L[nm_]))
                        CORR_L[nm_] = melhor_[1]; mud_ = True
                    elif zr_ > lim_ + 0.6 and (abs(CORR_L[nm_][0]) > 1e-4 or abs(CORR_L[nm_][1]) > 1e-4):   # folga: relaxa a correcao
                        CORR_L[nm_] = [a_ - math.copysign(min(abs(a_), R(1.0)), a_) for a_ in CORR_L[nm_]]; mud_ = True
                if not mud_ and abs(dz_) < 0.005: break
            if modo_ == "tronco": _aplica_l()
        pose = {pb.name: arm.convert_space(pose_bone=pb, matrix=pb.matrix, from_space="POSE", to_space="LOCAL").copy() for pb in PB}
        if loop and qi == nq: pose_fim = pose; break
        for k in PATAS:
            if ext.get("fk", {}).get(k, 0.0) > 0.01 or k in ext.get("dobra", {}): continue   # pata em FK/dobra: sem alvo de IK a medir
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
        APO.append({k: bool(ext.get("apoio", {}).get(k, True)) for k in PATAS})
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
    dado["apoio"] = {k: [int(x[k]) for x in APO] for k in PATAS}; APOIOS[nome] = dado["apoio"]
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
    act["apoio_json"] = json.dumps(APOIOS[nome]); act["loop"] = CLIPES[nome][2]; act["velocidade_PROPOSTA"] = CLIPES[nome][3]; act["giro_graus_s_PROPOSTA"] = CLIPES[nome][5]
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
