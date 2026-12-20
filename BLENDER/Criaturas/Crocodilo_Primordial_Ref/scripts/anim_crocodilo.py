"""Clipes do Crocodilo Primordial (procedurais, no lugar; o jogo move o modelo). Cada quadro: alvos IK dos pes, coluna,
cauda, cabeca e mandibula; o IK resolve as patas e a pose final de cada osso e gravada em FK (acao 'Croc_<clipe>'),
pronta para o JSON do Studio. Principios do padrao de movimento do projeto: cauda em onda base->ponta com atraso,
corpo ondulando lateralmente, antecipacao -> golpe -> recuperacao nos ataques; pe apoiado nao escorrega na velocidade
informada (v = passo / tempo de apoio).
Uso: blender -b CR_Crocodilo_Rig.blend -P anim_crocodilo.py -- <saida_dir> [clipes,separados]"""
import bpy, sys, os, math, json
from mathutils import Vector as V, Matrix, Quaternion
A = sys.argv[sys.argv.index("--") + 1:]
OUT = os.path.abspath(A[0]); os.makedirs(OUT, exist_ok=True)
sc = bpy.context.scene; FPS = 30; sc.render.fps = FPS
arm = bpy.data.objects["CR_Croc_Rig"]; PB = arm.pose.bones; BD = arm.data.bones
ANG_BOCA = math.radians(arm["ang_boca"])            # o Meshy veio com a boca aberta ~14 graus (repouso do rig)
FECHADA = -1.00 * ANG_BOCA                           # Lote 1 (rig v2: arcadas separadas pela topologia): fecha 100%
ABRE_MAX = 12.0                                      # graus alem da boca do Meshy (~14 = a da referencia); conferido sem fios
PATAS = {"MaoE": ("dian", 1, 0.0), "PeD": ("tras", -1, 0.0), "MaoD": ("dian", -1, 0.5), "PeE": ("tras", 1, 0.5)}  # pares diagonais
ALVO = {k: bpy.data.objects["IK_" + k] for k in PATAS}
REPOUSO = {k: o.location.copy() for k, o in ALVO.items()}
# a traseira direita do Meshy esta aberta para o lado (x -3,6 contra 2,7 da esquerda) e quase esticada: a base dela vai
# 0,6 para dentro em todos os clipes (mais alcance e mais simetria; a malha nao e reposicionada)
BASE = {"PeD": V((0.6, 0.0, 0.0))}
if "proporcoes" in arm:   # P1 07/12: tronco mais longo = coluna com alavanca maior ate o ombro; com o corpo arfando a
    # dianteira passava do alcance (MaoE ate 0,26 de erro; Frenagem escorregava 1,9 studs/s). Base das dianteiras um pouco
    # mais para tras/dentro (sob o ombro) da folga ao IK sem mudar passada, tempos ou velocidade.
    BASE.update({"MaoE": V((-0.15, 0.20, 0.0)), "MaoD": V((0.0, 0.20, 0.0))})
for k, d in BASE.items(): REPOUSO[k] = REPOUSO[k] + d
ROT0 = {k: o.rotation_quaternion.copy() for k, o in ALVO.items()}
CAUDA = ["Cauda%d" % i for i in range(1, 9)]
def suave(x): x = max(0.0, min(1.0, x)); return x * x * (3 - 2 * x)
def rot_mundo(nome, eixos):
    """rotacao em eixos do MUNDO (X = arfagem, Z = guinada, Y = rolagem) convertida para o espaco local do osso"""
    r = BD[nome].matrix_local.to_3x3(); q = Matrix.Identity(3)
    for eixo, ang in eixos:
        q = Matrix.Rotation(ang, 3, eixo) @ q
    return (r.inverted() @ q @ r).to_quaternion()
def zerar():
    for pb in PB:
        pb.rotation_mode = "QUATERNION"; pb.rotation_quaternion = (1, 0, 0, 0); pb.location = (0, 0, 0)
    for k, o in ALVO.items(): o.location = REPOUSO[k].copy(); o.rotation_quaternion = ROT0[k].copy()
def passo(fase, L, apoio, alt, dobra=22.0):
    """deslocamento do pe no ciclo (0..1): apoio = recua de -L/2 a +L/2 (frente = -Y); balanco = sobe e avanca.
    Arfagem do pe: dedos descem na saida (calcanhar sobe) e sobem antes de pousar; plano no apoio."""
    f = fase % 1.0
    if f < apoio:
        return V((0, -L / 2 + L * f / apoio, 0)), 0.0
    u = (f - apoio) / (1 - apoio); s = suave(u)
    lev = alt * math.sin(math.pi * u)
    if u < 0.6:   # dedos descem so o que a elevacao permite (ponta nunca abaixo do chao; pe ~1,3 de comprimento)
        arf = min(dobra * math.sin(math.pi * min(1.0, u / 0.6)), 0.85 * math.degrees(math.asin(min(1.0, lev / 1.3))))
    else:         # dedos sobem antes de pousar e voltam a zero aos 90% (laco fecha sem salto, inclusive na corrida de 16 quadros)
        arf = -0.45 * dobra * math.sin(math.pi * min(1.0, (u - 0.6) / 0.3))
    return V((0, L / 2 - L * s, lev)), arf
def onda_cauda(t, T, amp_base, amp_ponta, atraso=0.10, eixo="Z", fase0=0.0):
    out = {}
    for i, nm in enumerate(CAUDA):
        k = i / 7; a = amp_base + (amp_ponta - amp_base) * k
        out[nm] = [(V((0, 0, 1)) if eixo == "Z" else V((1, 0, 0)), math.radians(a) * math.sin(2 * math.pi * (t / T - atraso * i) + fase0))]
    return out

# ------------------------------------------------------------------ definicao dos clipes: t (s) -> pose
def clipe_repouso(t):
    T = 4.0; r = {}
    r.update(onda_cauda(t, T, 0.6, 2.4, 0.10))                     # Lote 1: cauda calma; P1 07/12: atraso 0,06->0,10 (onda, nao peca rigida), ponta 2,2->2,4
    r["Coluna1"] = [(V((0, 0, 1)), math.radians(0.5) * math.sin(2 * math.pi * t / T))]
    r["Cabeca"] = [(V((1, 0, 0)), math.radians(-1.0) * math.sin(2 * math.pi * t / T)), (V((0, 0, 1)), math.radians(2.0) * math.sin(2 * math.pi * t / T + 1))]
    r["Mandibula"] = [(V((1, 0, 0)), FECHADA + math.radians(0.6) * (0.5 + 0.5 * math.sin(2 * math.pi * t / T)))]
    return r, V((0, 0, 0.035 * math.sin(2 * math.pi * t / T))), {}
RECUO_DIAN = 0.30
def marcha(T, L, apoio, alt, flex_col, amp_cauda, bob):
    def f(t):
        u = t / T; r = {}; pes = {}
        for k, (par, sx, fase) in PATAS.items():
            d, arf = passo(u + fase, L, apoio, alt)
            # dianteiras: passo centrado 0,3 mais para tras (sob o ombro). Pousar no ponto mais a frente com a pata quase
            # esticada fazia o IK girar o antebraco 26,7 graus num quadro (retorno do laco da Corrida); mesma passada e velocidade
            if par == "dian": d = d + V((0, RECUO_DIAN, 0))
            pes[k] = (d, arf)
        ang = math.radians(flex_col) * math.sin(2 * math.pi * u)
        r["Pelve"] = [(V((0, 0, 1)), -ang * 0.6)]
        r["Coluna1"] = [(V((0, 0, 1)), ang * 0.7)]; r["Coluna2"] = [(V((0, 0, 1)), ang * 0.6)]
        r["Pescoco"] = [(V((0, 0, 1)), -ang * 0.8)]; r["Cabeca"] = [(V((0, 0, 1)), -ang * 0.5)]
        r.update(onda_cauda(t, T, amp_cauda * 0.4, amp_cauda, 0.13, fase0=-0.6))   # P1 07/12: base 0,5->0,4, atraso 0,09->0,13 (onda base->ponta)
        r["Mandibula"] = [(V((1, 0, 0)), FECHADA)]
        raiz = V((0, 0, bob * math.cos(4 * math.pi * u)))
        return r, raiz, pes
    return f
def clipe_nado(t):
    """crocodilo nadando: patas encostadas nos flancos apontando para tras (dedos para tras), propulsao so pela cauda em
    onda base->ponta com atraso; a ondulacao comeca no meio do tronco; pescoco/cabeca cancelam a guinada (olhar estavel)"""
    T = 2.0; u = t / T; r = {}; pes = {}
    for k, (par, sx, fase) in PATAS.items():
        if par == "dian": pes[k] = (V((-0.55 * sx, 2.10, 1.35)), 140.0)      # dedos para tras, sola para cima e para fora
        else: pes[k] = (V((-0.30 * sx, 2.00, 1.20)), 140.0)
    r.update(onda_cauda(t, T, 11.0, 28.0, 0.15))                    # P1 07/12: era 10/24/0,12 (cauda empurra mais, onda mais longa)
    ang = math.radians(5.0) * math.sin(2 * math.pi * u + 0.9)
    r["Pelve"] = [(V((0, 0, 1)), -ang * 0.8)]
    r["Coluna1"] = [(V((0, 0, 1)), ang * 0.6)]; r["Coluna2"] = [(V((0, 0, 1)), ang * 0.3)]
    r["Pescoco"] = [(V((0, 0, 1)), -ang * 0.6)]; r["Cabeca"] = [(V((0, 0, 1)), -ang * 0.3), (V((1, 0, 0)), math.radians(-2))]
    r["Mandibula"] = [(V((1, 0, 0)), FECHADA)]
    return r, V((0, 0, 0.03 * math.sin(4 * math.pi * u))), pes
def clipe_mordida(t):
    """antecipacao (recolhe e abre) -> bote com estalo da mandibula -> recuperacao"""
    r = {}; abre, fecha_ = 0.0, 0.0
    a = suave(t / 0.30); b = suave((t - 0.30) / 0.12); c = suave((t - 0.55) / 0.45)
    boca = (1 - b) * (math.radians(ABRE_MAX) * a) + b * FECHADA             # estalo ate 80% (100% atravessa o focinho)
    if t < 0.30: boca = FECHADA * (1 - a) + math.radians(ABRE_MAX) * a
    r["Mandibula"] = [(V((1, 0, 0)), boca)]
    erg = math.radians(-9) * a * (1 - b) + math.radians(4) * b * (1 - c)        # cabeca sobe na antecipacao, baixa no bote
    r["Cabeca"] = [(V((1, 0, 0)), erg)]; r["Pescoco"] = [(V((1, 0, 0)), erg * 0.5)]
    avanco = -0.25 * a * (1 - b) * -1 + (-0.9) * b * (1 - c)                      # recua 0,25 e da o bote 0,9 para a frente
    r.update({nm: [(V((0, 0, 1)), math.radians(3) * (i / 7) * math.sin(2 * math.pi * t))] for i, nm in enumerate(CAUDA)})
    return r, V((0, avanco, -0.05 * a * (1 - b))), {}
def clipe_ameaca(t):
    """ergue o corpo e a cabeca, abre muito a boca e segura (sibilo), tremor leve, fecha no fim"""
    r = {}; a = suave(t / 0.45); f = 1 - suave((t - 1.65) / 0.35)
    k = a * f
    boca = FECHADA * (1 - k) + math.radians(ABRE_MAX) * k + math.radians(0.6) * k * math.sin(2 * math.pi * t * 9)
    r["Mandibula"] = [(V((1, 0, 0)), boca)]
    r["Cabeca"] = [(V((1, 0, 0)), math.radians(-12) * k)]; r["Pescoco"] = [(V((1, 0, 0)), math.radians(-6) * k)]
    r["Coluna2"] = [(V((1, 0, 0)), math.radians(-3) * k)]
    r.update(onda_cauda(t, 0.9, 3.0 * k, 12.0 * k, 0.1))
    return r, V((0, 0, 0.35 * k)), {}

# ================================================================== Lote 2: locomocao, transicoes e agua
from mathutils import Matrix as _M
def _interp(x, pts):
    if x <= pts[0][0]: return pts[0][1]
    for (a, b), (c, d) in zip(pts, pts[1:]):
        if x <= c: return b + (d - b) * (x - a) / (c - a)
    return pts[-1][1]
GAIT_F = [(0.0, 0.0), (0.4, 0.40), (1.85, 1 / 1.5), (8.75, 30 / 16)]       # ciclos/s (Andar e Corrida atuais nos extremos)
GAIT_DUTY = [(0.0, 0.70), (1.85, 0.65), (8.75, 0.45)]
GAIT_ALT = [(0.0, 0.35), (1.85, 0.42), (8.75, 0.55)]
GAIT_FLEX = [(0.0, 0.0), (1.85, 7.0), (8.75, 11.0)]            # parado: coluna e cauda voltam ao neutro (emenda com o Repouso)
GAIT_CAUDA = [(0.0, 0.0), (1.85, 15.0), (8.75, 20.0)]   # P1 07/12 (era 12/18), igual ao Andar/Corrida
PIVO = V((0, (REPOUSO["MaoE"].y + REPOUSO["PeE"].y + REPOUSO["MaoD"].y + REPOUSO["PeD"].y) / 4, 0))   # centro entre as patas
R_GIRO = 4.0                                                     # raio efetivo (pe-pivo) para cadencia no giro
LIM_APOIO = {"dian": 1.10, "tras": 1.15}                         # pe apoiado levanta ao passar disto atras do neutro (alcance)
LIM_FRENTE = {"dian": 0.80, "tras": 1.00}                        # pouso no maximo isto a frente do neutro
def NEUTRO(k):
    return REPOUSO[k] + (V((0, RECUO_DIAN, 0)) if PATAS[k][0] == "dian" else V((0, 0, 0)))
def _arf(u, dobra=22.0, lev=0.3):
    if u < 0.6: return min(dobra * math.sin(math.pi * min(1.0, u / 0.6)), 0.85 * math.degrees(math.asin(min(1.0, lev / 1.3))))
    return -0.45 * dobra * math.sin(math.pi * min(1.0, (u - 0.6) / 0.3))
def corpo_gait(r, t, fase_mae, u_eq, freq, sinal_curva=0.0):
    """coluna/cabeca/cauda acompanhando a marcha (mesma linguagem do Andar/Corrida) + curva constante opcional"""
    ang = math.radians(_interp(u_eq, GAIT_FLEX)) * math.sin(2 * math.pi * fase_mae)
    cv = math.radians(9.0) * sinal_curva
    r["Pelve"] = [(V((0, 0, 1)), -ang * 0.6 - cv * 0.3)]
    r["Coluna1"] = [(V((0, 0, 1)), ang * 0.7 + cv * 0.5)]; r["Coluna2"] = [(V((0, 0, 1)), ang * 0.6 + cv * 0.5)]
    r["Pescoco"] = [(V((0, 0, 1)), -ang * 0.8 + cv * 0.8)]; r["Cabeca"] = [(V((0, 0, 1)), -ang * 0.5 + cv * 0.6)]
    amp = _interp(u_eq, GAIT_CAUDA)
    for i, nm in enumerate(CAUDA):
        a = math.radians(amp * (0.4 + 0.6 * i / 7)) * math.sin(2 * math.pi * (fase_mae - 0.13 * i) - 0.6)
        r[nm] = [(V((0, 0, 1)), a - cv * 0.6 * (i / 7))]          # P1 07/12: cauda segue a curva (0,35->0,6) e onda com mais atraso
    r["Mandibula"] = [(V((1, 0, 0)), FECHADA)]

# ---- viradas no lugar (laco): o jogo gira o modelo em torno do PIVO; o pe apoiado gira ao contrario no espaco do modelo
def virada(sentido, T=1.5, theta=13.0, apoio=0.65, alt=0.40):      # 24 e 16 graus/apoio passavam do alcance das dianteiras
    th = math.radians(theta); w = sentido * th / (apoio * T)          # rad/s de sincronizacao
    def f(t):
        u = t / T; r = {}; pes = {}; apoiados = set()
        for k, (par, sx, fase) in PATAS.items():
            fk = (u + fase) % 1.0; N = REPOUSO[k]          # viradas: pe no repouso (o recuo das dianteiras e da Corrida)
            if par == "dian": N = N + V((-0.25 * sx, 0, 0))   # dianteiras 0,25 para dentro: o fim do apoio passava do alcance (MaoE q29)
            if fk < apoio:
                a = sentido * (th / 2 - th * fk / apoio); lev = 0.0; arf = 0.0; apoiados.add(k)
            else:
                v_ = (fk - apoio) / (1 - apoio); a = sentido * (-th / 2 + th * suave(v_)); lev = alt * math.sin(math.pi * v_); arf = _arf(v_, lev=lev)
            Pm = PIVO + _M.Rotation(a, 3, "Z") @ (N - PIVO) + V((0, 0, lev))
            pes[k] = (Pm - REPOUSO[k], arf, a)                 # guinada do pe = mesmo angulo: a sola fica parada no mundo
        corpo_gait(r, t, u, 1.0, 1 / T, sentido)
        Tm = _M.Translation(PIVO) @ _M.Rotation(w * t, 4, "Z") @ _M.Translation(-PIVO)
        return r, V((0, 0, 0.03 * math.cos(4 * math.pi * u))), pes, {"T": Tm, "apoio": apoiados}
    return f, math.degrees(w)

# ---- planejador de passos para transicoes (nao laco): perfil(t) -> (v studs/s para a frente, w rad/s)
def planejado(dur, perfil, extra=None, inicio=None):
    """inicio = (L, apoio, alt, T) do laco de origem: os pes comecam no estado da fase 0 desse laco (emenda sem salto)"""
    nq = int(round(dur * FPS)) + 1; dt = 1.0 / FPS
    poses = []; pos = V((0, 0, 0)); psi = 0.0; s_ = 0.0
    for i in range(nq + 40):                                      # +40 quadros para prever pousos no fim
        t = i * dt; v, w = perfil(min(t, dur)); poses.append((pos.copy(), psi, v, w, s_))
        pos = pos + _M.Rotation(psi, 3, "Z") @ V((0, -v, 0)) * dt; psi += w * dt; s_ += v * dt
    def Tm(i):
        p_, ps, _, _, _ = poses[max(0, min(len(poses) - 1, i))]; return _M.Translation(p_) @ _M.Rotation(ps, 4, "Z")
    trilha = {}                                                   # pe -> lista por quadro (pos_modelo, arfagem, apoiado)
    fase_mae = []
    i_parado = next((i for i in range(nq) if abs(poses[i][2]) < 0.05 and abs(poses[i][3]) < 0.01 and i > 0), None)
    for k, (par, sx, fase) in PATAS.items():
        N = NEUTRO(k); fi = fase; Pw = Tm(0) @ N; sw = None; out = []; acomodou = False
        if inicio:                                                # estado do laco de origem na fase 0
            L0, ap0, alt0, T0 = inicio; d0, _ = passo(fase, L0, ap0, alt0)
            if fase % 1.0 < ap0: Pw = Tm(0) @ (N + d0)
            else:
                n_sw = (1 - ap0) * T0 * FPS; u0 = (fase % 1.0 - ap0) / (1 - ap0); i0 = -int(round(u0 * n_sw)); i1 = i0 + max(4, int(round(n_sw)))
                sw = [i0, i1, Tm(0) @ (N + V((0, L0 / 2, 0))), Tm(i1) @ (N + V((0, -L0 / 2, 0))), alt0]
        for i in range(nq):
            v, w = poses[i][2], poses[i][3]; u_eq = max(abs(v), abs(w) * R_GIRO)
            fq = _interp(u_eq, GAIT_F); duty = _interp(u_eq, GAIT_DUTY); alt = _interp(u_eq, GAIT_ALT)
            if sw is None:
                exc = (Tm(min(i + 1, nq - 1)).inverted() @ Pw - N).y   # quanto o pe apoiado estara para tras do neutro no proximo quadro
                forcar = exc > (1.00 if k == "PeD" else LIM_APOIO[par])   # PeD: menos alcance (aberta no Meshy)
                if fq > 0.05 or forcar:
                    fi += fq * dt
                    if fi % 1.0 >= duty or forcar:                # entra no balanco
                        # pousa meio passo a frente do neutro NO INSTANTE do pouso (testado: mirar o meio do proximo apoio com a
                        # cadencia atual jogava o pe 3,3 a frente durante a aceleracao)
                        dur_sw = min(0.5, max(0.12, (1 - duty) / max(fq, 0.8))); i_land = i + max(4, int(round(dur_sw * FPS)))
                        v_l, w_l = poses[i_land][2], poses[i_land][3]; u_l = max(abs(v_l), abs(w_l) * R_GIRO)
                        f_l = _interp(u_l, GAIT_F); d_l = _interp(u_l, GAIT_DUTY)
                        meio = min(LIM_FRENTE[par], (v_l * d_l / (2 * f_l)) if f_l > 0.05 else 0.0)   # desacelerando: nao pousa alem do alcance
                        sw = [i, i_land, Pw.copy(), Tm(i_land) @ (N + V((0, -meio, 0))), alt]
                else:
                    fi = math.floor(fi) + min(fi % 1.0, duty * 0.999)   # parado: nao comeca balanco novo
                    # acomodacao: parado, o pe fora do neutro da um passo curto ate ele (pares diagonais em tempos diferentes)
                    Pm_ = Tm(i).inverted() @ Pw
                    if (not acomodou and i_parado is not None and i >= i_parado + int(round((0.0 if fase < 0.25 else 0.40) * FPS))
                            and (Pm_ - N).length > 0.25):
                        acomodou = True; sw = [i, i + int(round(0.35 * FPS)), Pw.copy(), Tm(i + int(round(0.35 * FPS))) @ N, 0.30]
                if sw is None:
                    out.append((Tm(i).inverted() @ Pw, 0.0, True)); continue
            i0, i1, P0, P1, alt_ = sw
            uu = min(1.0, (i - i0) / max(1, i1 - i0)); lev = alt_ * math.sin(math.pi * uu)
            Pw_i = P0.lerp(P1, suave(uu)) + V((0, 0, lev))
            out.append((Tm(i).inverted() @ Pw_i, _arf(uu, lev=lev), False))
            if uu >= 1.0:
                Pw = P1.copy(); sw = None; fi = math.ceil(fi - 1e-6) + 1e-6
        trilha[k] = out
    fm = 0.0
    for i in range(nq):
        v, w = poses[i][2], poses[i][3]; u_eq = max(abs(v), abs(w) * R_GIRO); fm += _interp(u_eq, GAIT_F) * dt; fase_mae.append(fm)
    desloc = [round(poses[i][4], 4) for i in range(nq)]
    def f(t):
        i = min(nq - 1, int(round(t * FPS))); r = {}; pes = {}; apoiados = set()
        v, w = poses[i][2], poses[i][3]; u_eq = max(abs(v), abs(w) * R_GIRO)
        for k in PATAS:
            Pm, arf, ap = trilha[k][i]; pes[k] = (Pm - REPOUSO[k], arf)
            if ap: apoiados.add(k)
        corpo_gait(r, t, fase_mae[i], u_eq, 0)
        acel = (poses[min(i + 1, nq - 1)][2] - poses[max(i - 1, 0)][2]) * FPS / 2
        # acelerando: peito baixa (ate 6 graus); freando: sobe so 2 (mais que isso levanta o ombro e tira o alcance das dianteiras)
        r["Pelve"] = r["Pelve"] + [(V((1, 0, 0)), math.radians(max(-2, min(4, 0.9 * acel))))]
        bob = 0.03 + 0.05 * min(1.0, u_eq / 8.75)
        raiz = V((0, 0, bob * math.cos(4 * math.pi * fase_mae[i])))
        info = {"T": Tm(i), "apoio": apoiados, "desloc": desloc}
        if extra: r, raiz, pes = extra(t, r, raiz, pes)
        return r, raiz, pes, info
    return f, desloc

def p_rampa(v0, v1, t0, t1):
    return lambda t: (v0 + (v1 - v0) * suave((t - t0) / (t1 - t0)), 0.0)

# ---- agua: patas recolhidas (mesma pose do Nado), pernas abertas para boiar
def pes_recolhidos():
    return {k: ((V((-0.55 * sx, 2.10, 1.35)) if par == "dian" else V((-0.30 * sx, 2.00, 1.20))), 140.0) for k, (par, sx, f_) in PATAS.items()}
def nado_corpo(r, t, T, amp_b, amp_p, curva=0.0, flex=5.0):
    u = t / T
    r.update(onda_cauda(t, T, amp_b, amp_p, 0.12))
    cv = math.radians(8.0) * curva
    for i, nm in enumerate(CAUDA): r[nm] = [(r[nm][0][0], r[nm][0][1] - cv * (0.25 + 0.5 * i / 7))]   # P1 07/12: mesma curva total, crescendo para a ponta (antes 0,5 em todos)
    ang = math.radians(flex) * math.sin(2 * math.pi * u + 0.9)
    r["Pelve"] = [(V((0, 0, 1)), -ang * 0.8 - cv * 0.3)]
    r["Coluna1"] = [(V((0, 0, 1)), ang * 0.6 + cv * 0.5)]; r["Coluna2"] = [(V((0, 0, 1)), ang * 0.3 + cv * 0.5)]
    r["Pescoco"] = [(V((0, 0, 1)), -ang * 0.6 + cv * 0.7)]; r["Cabeca"] = [(V((0, 0, 1)), -ang * 0.3 + cv * 0.5), (V((1, 0, 0)), math.radians(-2))]
    r["Mandibula"] = [(V((1, 0, 0)), FECHADA)]
def remada(t, T, sentido=0.0):
    """Lote R1 (referencia real): devagar o crocodilo abre as patas para se equilibrar e guiar; as TRASEIRAS remam (puxada
    para tras com o pe aberto, volta recolhida e de lado); as dianteiras ficam abertas, so corrigindo. Na curva lenta a
    traseira de FORA rema mais forte e a dianteira de DENTRO segura (pivo)."""
    pes = {}
    for k, (par, sx, fase) in PATAS.items():
        fora = 1.0 + 0.8 * sentido * sx if sentido else 1.0          # sentido +1 (esquerda): pata direita (sx -1) e a de fora
        if par == "dian":
            seg = 1.0 - 0.6 * max(0.0, -sentido * sx) if sentido else 1.0
            c_ = 0.06 * seg * math.sin(2 * math.pi * (t / T + fase))
            pes[k] = (V((0.45 * sx, 0.6 + c_, 0.9)), 55.0)
        else:
            u = (t / T + (0.0 if sx > 0 else 0.5)) % 1.0              # traseiras alternadas
            if u < 0.45:                                              # puxada: pe aberto vai para tras
                v = suave(u / 0.45); y = -0.25 + 0.75 * v; x = 0.45; z = 0.75 - 0.10 * math.sin(math.pi * v); ang = 55.0
            else:                                                     # volta: recolhida rente ao corpo
                v = suave((u - 0.45) / 0.55); y = 0.5 - 0.75 * v; x = 0.45 - 0.20 * math.sin(math.pi * v); z = 0.75 + 0.15 * math.sin(math.pi * v); ang = 55.0 + 60.0 * math.sin(math.pi * v)
            amp = min(1.25, fora)
            pes[k] = (V((x * sx, 0.7 + (y - 0.125) * amp, z)), ang)
    return pes
def clipe_nado_parado(t):
    """boiando: patas abertas para os lados, as traseiras remam devagar (alternadas) para manter a posicao; cauda so corrige
    (onda lenta e curta), cabeca parada"""
    T = 3.0; r = {}
    nado_corpo(r, t, T, 3.0, 9.0, 0.0, 2.0)
    return r, V((0, 0, 0.03 * math.sin(2 * math.pi * t / T))), remada(t, T)
def curva_lenta(sentido, T=3.0):
    """curva devagar (referencia real): patas abertas guiando, traseira de fora rema forte, cauda varre de leve para o lado"""
    def f(t):
        r = {}; nado_corpo(r, t, T, 4.0, 12.0, 0.6 * sentido, 2.5)
        return r, V((0, 0, 0.03 * math.sin(2 * math.pi * t / T))), remada(t, T, sentido)
    return f
def curva_aquatica(sentido, T=2.0):
    def f(t):
        r = {}; nado_corpo(r, t, T, 11.0, 28.0, sentido, 4.0)       # P1 07/12: era 10/24
        return r, V((0, 0, 0.03 * math.sin(4 * math.pi * t / T))), pes_recolhidos()
    return f
def mergulho(subindo):
    """superficie -> submerso (ou o contrario). Corpo arfa (nariz desce/sobe) pela Raiz; a profundidade e do jogo"""
    dur = 1.5
    def f(t):
        k = suave(t / dur); r = {}
        nado_corpo(r, t, 1.2, 12.0, 28.0, 0.0, 4.0)                    # cauda forte (impulso)
        arf_c = 18.0 * suave(t / 0.8) if not subindo else -14.0 * math.sin(math.pi * min(1.0, t / dur))   # nariz desce / sobe
        r["Raiz"] = [(V((1, 0, 0)), math.radians(arf_c))]
        r["Cabeca"] = r["Cabeca"] + [(V((1, 0, 0)), math.radians(6.0 if not subindo else -8.0) * math.sin(math.pi * min(1.0, t / dur)))]
        return r, V((0, 0, (-0.35 * k) if not subindo else (-0.35 * (1 - k)))), pes_recolhidos()
    return f, dur
def entrada_agua(t_ref=None):
    """anda devagar ate a agua, desacelera, recolhe as patas e passa a propulsao para a cauda"""
    dur = 2.2
    # testado na cena de margem (review/L2b): desacelerar ate 0 parava o corpo em cima da rampa (cauda e quadril entravam na
    # margem). Mantem a passada do Andar ate as patas sairem do chao; depois disso a velocidade e do jogo (nado).
    fp, desloc = planejado(dur, lambda t: (1.85, 0.0), inicio=(1.8, 0.65, 0.42, 1.5))
    rec = pes_recolhidos()
    def f(t):
        r, raiz, pes, info = fp(t); b = suave((t - 1.0) / 0.8)
        for k in PATAS:
            d0, a0 = pes[k]; d1, a1 = rec[k]; pes[k] = (d0.lerp(d1, b), a0 + (a1 - a0) * b)
        rn = {}; nado_corpo(rn, t, 2.0, 10.0 * b, 24.0 * b, 0.0, 5.0 * b)
        for nm in CAUDA: r[nm] = [(V((0, 0, 1)), r[nm][0][1] * (1 - b) + rn[nm][0][1])]
        # sem arfagem propria: a inclinacao do corpo vem do alinhamento ao fundo (jogo); testado na cena de margem, a arfagem
        # do clipe brigava com a rampa (IK 0,12 com as patas no chao)
        info["pes_corpo"] = b
        return r, raiz, pes, info          # sem baixar 0,35 no clipe: subir/descer a raiz para boiar e do jogo (emenda com Nado)
    return f, dur, desloc
def saida_agua():
    """nadando -> estende as patas ate o chao, apoia o peso (corpo sobe) e sai andando"""
    dur = 2.4
    fp, desloc = planejado(dur, lambda t: (1.85 * suave((t - 1.2) / 1.0), 0.0))
    rec = pes_recolhidos()
    def f(t):
        r, raiz, pes, info = fp(t); b = suave((t - 0.3) / 0.8)            # 0 recolhida -> 1 no chao
        for k, (par, sx, fase) in PATAS.items():
            d1, a1 = pes[k]; d0, a0 = rec[k]
            atraso = 0.0 if par == "dian" else 0.15                        # dianteiras alcancam o chao antes
            bk = suave((t - 0.3 - atraso) / 0.8)
            lev = 0.35 * math.sin(math.pi * bk) if 0 < bk < 1 else 0.0
            pes[k] = (d0.lerp(d1, bk) + V((0, 0, lev)), a0 + (a1 - a0) * bk)
            if bk < 1.0: info["apoio"].discard(k)
        rn = {}; nado_corpo(rn, t, 2.0, 10.0 * (1 - b), 24.0 * (1 - b), 0.0, 5.0 * (1 - b))
        for nm in CAUDA: r[nm] = [(V((0, 0, 1)), r[nm][0][1] * b + rn[nm][0][1])]
        # sem arfagem propria (testado: nariz para cima empurrava a cauda 1,25 para dentro da rampa); inclinacao = alinhamento ao fundo
        info["pes_corpo"] = 1.0 - b
        return r, raiz, pes, info          # idem: a raiz do jogo desce da altura de boiar ate o fundo
    return f, dur, desloc

CLIPES = {  # nome: (funcao, duracao s, loop, velocidade de deslocamento em studs/s para o jogo)
    "Repouso": (clipe_repouso, 4.0, True, 0.0),
    "Andar": (marcha(1.5, 1.8, 0.65, 0.42, 7.0, 15.0, 0.05), 1.5, True, 1.8 / (0.65 * 1.5)),          # P1 07/12: cauda 12->15
    "Corrida": (marcha(16 / 30, 2.1, 0.45, 0.55, 11.0, 20.0, 0.08), 16 / 30, True, 2.1 / (0.45 * 16 / 30)),   # P1 07/12: cauda 18->20   # ciclo = 16 quadros inteiros
    "Nado": (clipe_nado, 2.0, True, 0.0),
    "Mordida": (clipe_mordida, 1.0, False, 0.0),
    "Ameaca": (clipe_ameaca, 2.0, False, 0.0),
}
EXTRA = {}            # nome -> dados de sincronizacao para o jogo (giro, perfil de deslocamento)
PES_CORPO = {"Nado": 1.0, "NadoParado": 1.0, "CurvaAquaticaEsquerda": 1.0, "CurvaAquaticaDireita": 1.0, "Mergulho": 1.0, "Emersao": 1.0,
             "CurvaLentaEsquerda": 1.0, "CurvaLentaDireita": 1.0}
_vE, _wE = virada(+1); _vD, _wD = virada(-1)
CLIPES["VirarEsquerda"] = (_vE, 1.5, True, 0.0); EXTRA["VirarEsquerda"] = {"giro_graus_s": round(_wE, 2), "pivo_y": round(PIVO.y, 3)}
CLIPES["VirarDireita"] = (_vD, 1.5, True, 0.0); EXTRA["VirarDireita"] = {"giro_graus_s": round(_wD, 2), "pivo_y": round(PIVO.y, 3)}
INI_ANDAR = (1.8, 0.65, 0.42, 1.5); INI_CORRIDA = (2.1, 0.45, 0.55, 16 / 30)   # parametros dos lacos Andar/Corrida
for nome_, dur_, perf_, ini_ in (("Arrancada", 1.4, p_rampa(0.0, 8.75, 0.15, 1.15), None), ("Frenagem", 1.6, p_rampa(8.75, 0.0, 0.0, 0.9), INI_CORRIDA),
                           ("RepousoParaAndar", 1.4, p_rampa(0.0, 1.85, 0.1, 1.0), None), ("AndarParaRepouso", 1.8, p_rampa(1.85, 0.0, 0.0, 1.0), INI_ANDAR),
                           ("AndarParaCorrida", 1.1, p_rampa(1.85, 8.75, 0.0, 0.8), INI_ANDAR), ("CorridaParaAndar", 1.1, p_rampa(8.75, 1.85, 0.0, 0.8), INI_CORRIDA)):
    _f, _d = planejado(dur_, perf_, inicio=ini_)
    if nome_ == "Arrancada":                                       # antecipacao: agacha e baixa a cabeca antes do arranque
        _f0 = _f
        def _f(t, _f0=_f0):
            r, raiz, pes, info = _f0(t); k = math.sin(math.pi * min(1.0, t / 0.35)) if t < 0.35 else 0.0
            r["Cabeca"] = r["Cabeca"] + [(V((1, 0, 0)), math.radians(5) * k)]
            return r, raiz + V((0, 0, -0.12 * k)), pes, info
    if nome_ == "Frenagem":                                        # freia: peito sobe, cabeca e cauda compensam
        _f1 = _f
        def _f(t, _f1=_f1):
            r, raiz, pes, info = _f1(t); k = math.sin(math.pi * min(1.0, t / 1.0)) if t < 1.0 else 0.0
            r["Cabeca"] = r["Cabeca"] + [(V((1, 0, 0)), math.radians(-6) * k)]
            for i, nm in enumerate(CAUDA): r[nm] = r[nm] + [(V((1, 0, 0)), math.radians(2.5) * k)]
            return r, raiz, pes, info
    CLIPES[nome_] = (_f, dur_, False, 0.0); EXTRA[nome_] = {"deslocamento_studs": _d, "v_inicio": round(perf_(0)[0], 2), "v_fim": round(perf_(dur_)[0], 2)}
CLIPES["NadoParado"] = (clipe_nado_parado, 3.0, True, 0.0)
CLIPES["CurvaLentaEsquerda"] = (curva_lenta(+1), 3.0, True, 0.0); EXTRA["CurvaLentaEsquerda"] = {"giro_graus_s_proposto": 12.0, "obs": "nado lento: patas guiando (referencia real)"}
CLIPES["CurvaLentaDireita"] = (curva_lenta(-1), 3.0, True, 0.0); EXTRA["CurvaLentaDireita"] = {"giro_graus_s_proposto": -12.0, "obs": "nado lento: patas guiando (referencia real)"}
CLIPES["CurvaAquaticaEsquerda"] = (curva_aquatica(+1), 2.0, True, 0.0); EXTRA["CurvaAquaticaEsquerda"] = {"giro_graus_s_proposto": 25.0}
CLIPES["CurvaAquaticaDireita"] = (curva_aquatica(-1), 2.0, True, 0.0); EXTRA["CurvaAquaticaDireita"] = {"giro_graus_s_proposto": -25.0}
_m, _md = mergulho(False); CLIPES["Mergulho"] = (_m, _md, False, 0.0)
_e, _ed = mergulho(True); CLIPES["Emersao"] = (_e, _ed, False, 0.0)
_ea, _ead, _eadl = entrada_agua(); CLIPES["EntradaAgua"] = (_ea, _ead, False, 0.0); EXTRA["EntradaAgua"] = {"deslocamento_studs": _eadl}
_sa, _sad, _sadl = saida_agua(); CLIPES["SaidaAgua"] = (_sa, _sad, False, 0.0); EXTRA["SaidaAgua"] = {"deslocamento_studs": _sadl}

# ================================================================== Lote 3: reacoes e vida (pes plantados; so visual, sem regra)
X_, Y_, Z_ = V((1, 0, 0)), V((0, 1, 0)), V((0, 0, 1))
def kf(t, pts):
    """curva por chaves (t, valor) com interpolacao suave entre elas"""
    if t <= pts[0][0]: return pts[0][1]
    for (a, b), (c, d) in zip(pts, pts[1:]):
        if t <= c: return b + (d - b) * suave((t - a) / (c - a))
    return pts[-1][1]
def mix(ra, rb, k):
    """mistura de poses: angulos de A escalados por (1-k) + os de B por k (k=0 e A exato, k=1 e B exato)"""
    return {nm: [(ax, a * (1 - k)) for ax, a in ra.get(nm, [])] + [(ax, a * k) for ax, a in rb.get(nm, [])] for nm in set(ra) | set(rb)}
def soma(r, nm, ax, graus): r.setdefault(nm, []).append((ax, math.radians(graus)))
def soma_cab(r, ax, graus):
    """gira a cabeca e a mandibula juntas (a Mandibula e filha do Pescoco2, nao da Cabeca: girar so a Cabeca abria/cruzava a
    boca; visto no render da pose deitada, dentes de cima passando da arcada de baixo)"""
    soma(r, "Cabeca", ax, graus); soma(r, "_cab", ax, graus)
def boca_acompanha(fn):
    """correcao 04/11: a mandibula agora segue a cabeca em TODOS os clipes (mandibula_segue_cabeca na amostragem); o '_cab'
    so marcava o giro e e descartado para nao somar duas vezes"""
    def f(t):
        r, raiz, pes = fn(t); r.pop("_cab", None)
        return r, raiz, pes
    return f
REP0 = clipe_repouso(0.0)[0]                                       # transicoes do Lote 3 saem/chegam no quadro 0 do Repouso
DESCE = 0.62                                                       # barriga (z 0,71) ~0,09 do chao; 0,66 empurrava o cotovelo D 0,05 para dentro do chao
QUEIXO_P1 = (("Pescoco", 8.0), ("Pescoco2", 10.0), ("Cabeca", -10.5))
if "proporcoes" in arm: DESCE = 0.48                               # 09/12: no P1 0,62 enfiava a barriga 0,25-0,30 no chao
def deitado(t, T=6.0):
    """deitado de barriga: queixo no chao, cauda relaxada em curva leve; respira (corpo so sobe a partir do apoio)"""
    r = {}; u = 2 * math.pi * t / T; resp = 0.5 - 0.5 * math.cos(u)
    soma(r, "Pescoco", X_, 8.0); soma(r, "Pescoco2", X_, 8.0); soma_cab(r, X_, 10.0)
    soma_cab(r, Z_, 1.2 * math.sin(u))
    for i, nm in enumerate(CAUDA):
        soma(r, nm, Z_, 2.5 + 0.8 * i / 7 + (1.5 * (i / 7) * math.sin(u - 0.5 * i / 7) - 1.5 * (i / 7) * math.sin(-0.5 * i / 7)))
        if i >= 3: soma(r, nm, X_, -0.6)                            # ponta encosta no chao
    soma(r, "Coluna1", X_, -0.5 * resp)
    if "proporcoes" in arm:                                        # 09/12 lote Acabamento: no P1 o queixo ficava 0,5-0,9 acima do chao
        for nm_, g_ in QUEIXO_P1: (soma_cab if nm_ == "Cabeca" else soma)(*((r, X_, g_) if nm_ == "Cabeca" else (r, nm_, X_, g_)))
    r["Mandibula"] = [(X_, FECHADA)]
    return r, V((0, 0, -DESCE + 0.02 * resp))
DEIT0 = deitado(0.0)
ABRE_DEIT = 0.35                                                   # dianteiras abertas deitado (passo curto no Deitar/Levantar)
def pes_deitado(k_):
    """k_ (0..1) por pata: desloca as dianteiras para fora (cotovelo nao afunda com o corpo baixo)"""
    return {k: pe_deitado(k, k_.get(k, 0.0)) for k, (par, sx, f_) in PATAS.items() if par == "dian" or "proporcoes" in arm}
def pe_deitado(k, u, lev=0.0):
    """09/12 (P1): as 4 patas se abrem para os lados e viram para fora (corpo largado); antes ficavam em pe sob o corpo"""
    par, sx, f_ = PATAS[k]
    if "proporcoes" not in arm: return (V((ABRE_DEIT * sx * u, 0, lev)), 0.0)
    dx, dy, gz = (0.65, 0.45, 26.0) if par == "dian" else ((0.75, 0.85, 30.0) if sx > 0 else (0.35, 0.85, 30.0))
    return (V((dx * sx * u, dy * u, lev)), 0.0, math.radians(gz) * sx * u)
def passo_lado(t, t0, dur=0.45, alt=0.25):
    """passo curto: 0 -> 1 com elevacao (o pe nao arrasta)"""
    u = max(0.0, min(1.0, (t - t0) / dur)); return suave(u), alt * math.sin(math.pi * u)
def clipe_descanso_deitado(t): r, raiz = deitado(t); return r, raiz, pes_deitado(dict.fromkeys(PATAS, 1.0))
GAPE = math.degrees(ANG_BOCA) + ABRE_MAX                          # cranio sobe = abertura total aprovada: a mandibula fica parada no chao
def clipe_deitado_boca_aberta(t):
    """Lote R1 (referencia real, 'gaping'): deitado ao sol/calor de boca aberta. A mandibula fica apoiada no chao e quem sobe e
    o CRANIO (cabeca); a abertura total e a maxima aprovada da boca. Respira devagar; laco de 6 s. Emenda com
    DescansoDeitado por cruzamento de ~0,6 s (so cabeca e boca mudam)."""
    r, raiz = deitado(t)
    soma(r, "Cabeca", X_, -GAPE)                                   # so o cranio (a mandibula nao recebe este giro)
    soma(r, "Pescoco2", X_, -0.6)                                  # o pivo da cabeca fica atras da dobradica: sem isto o queixo entrava 0,05 no chao
    r["Mandibula"] = [(X_, math.radians(ABRE_MAX) + math.radians(0.8) * math.sin(2 * math.pi * t / 6.0))]
    return r, raiz, pes_deitado(dict.fromkeys(PATAS, 1.0))
def clipe_deitar(t):
    """frente desce primeiro (pelve inclina), depois o quadril; cabeca acompanha e o queixo pousa por ultimo"""
    rz = 0.20 * suave(t / 0.9) + (DESCE - 0.20) * suave((t - 0.7) / 1.0)
    p = 4.3 * suave(t / 0.9) * (1 - suave((t - 0.7) / 1.0))
    r = mix(REP0, DEIT0[0], suave((t - 0.5) / 1.5))
    soma(r, "Pelve", X_, p); soma(r, "Cauda1", X_, -p)                # a cauda nao levanta com a pelve
    pes = {}
    for k, t0 in (("MaoD", 0.0), ("MaoE", 0.2)) + ((("PeE", 1.05), ("PeD", 1.25)) if "proporcoes" in arm else ()):
        u, lev = passo_lado(t, t0); pes[k] = pe_deitado(k, u, lev)
    return r, V((0, 0, -rz)), pes
def clipe_levantar(t):
    """empurra a frente primeiro (cabeca antecipa), depois o quadril; termina no quadro 0 do Repouso"""
    sobe = 0.20 * suave((t - 0.1) / 0.7) + (DESCE - 0.20) * suave((t - 0.6) / 0.9)
    p = -4.3 * suave((t - 0.1) / 0.7) * (1 - suave((t - 0.6) / 0.9))
    r = mix(DEIT0[0], REP0, suave(t / 1.6))
    soma_cab(r, X_, -5.0 * math.sin(math.pi * min(1.0, t / 1.2)))   # cabeca sobe antes do corpo
    soma(r, "Pelve", X_, p); soma(r, "Cauda1", X_, -p)
    pes = {}
    for k, t0 in (("MaoE", 0.2), ("MaoD", 0.4)) + ((("PeE", 0.55), ("PeD", 0.75)) if "proporcoes" in arm else ()):   # com o corpo ja alto, as dianteiras voltam sob o ombro
        u, lev = passo_lado(t, t0, 0.4); pes[k] = pe_deitado(k, 1 - u, lev)
    return r, V((0, 0, -DESCE + sobe)), pes
def clipe_reacao_golpe(t):
    """golpe de frente: tranco para tras e para cima, cabeca recua e desvia, boca abre um pouco, cauda chicoteia; volta ao Repouso"""
    k = suave(t / 0.10) * (1 - suave((t - 0.13) / 0.55)); e = math.exp(-5 * t) * math.sin(2 * math.pi * t / 0.35)
    r = mix(REP0, {}, 0.0)
    soma(r, "Pelve", X_, -1.5 * k); soma(r, "Pescoco", X_, -5.0 * k); soma_cab(r, X_, -10.0 * k)
    soma(r, "Pescoco", Z_, 5.0 * k); soma_cab(r, Z_, 7.0 * k)
    r["Mandibula"] = [(X_, FECHADA + math.radians(8.0) * k)]
    for i, nm in enumerate(CAUDA): soma(r, nm, Z_, 5.0 * (0.3 + i / 7) * e * (1 - suave((t - 0.5) / 0.3)))
    return r, V((0, 0.15 * k, 0.05 * k)), {}   # 0,30 para tras esticava a dianteira E (antebraco 28 graus num quadro)
def clipe_morte(t):
    """incapacitacao visual: tranco, patas cedem, barriga cai com leve rolagem, cabeca tomba de lado, cauda amolece"""
    tr = math.sin(math.pi * min(1.0, t / 0.25)) if t < 0.25 else 0.0
    c = suave((t - 0.25) / 0.5); q = math.exp(-8 * max(0.0, t - 0.75)) * math.sin(2 * math.pi * max(0.0, t - 0.75) / 0.3) if t > 0.75 else 0.0
    h = suave((t - 0.4) / 0.8); s = suave((t - 0.6) / 1.0)
    r = mix(REP0, {}, 0.0)
    r["Raiz"] = [(Y_, math.radians(7.0 * c))]                             # rola um pouco para o lado +X
    soma_cab(r, X_, -8.0 * tr)
    soma(r, "Pescoco", X_, 8.0 * h); soma(r, "Pescoco2", X_, 6.0 * h); soma_cab(r, X_, 2.0 * h)   # mais que isso o focinho tombado entra 0,2 no chao
    soma(r, "Pescoco", Z_, 9.0 * h); soma_cab(r, Z_, 9.0 * h); soma_cab(r, Y_, 8.0 * h)
    r["Mandibula"] = [(X_, FECHADA + math.radians(5.0) * h)]
    for i, nm in enumerate(CAUDA):
        soma(r, nm, Z_, (3.5 + 1.5 * i / 7) * s)
        if i >= 3: soma(r, nm, X_, -1.2 * s)
    return r, V((0, 0, 0.05 * tr - MORTE_DESCE * c + 0.04 * q)), {}
MORTE_DESCE = 0.58
def clipe_comer(t):
    """abaixa a cabeca ate a comida, abre, abocanha; joga a cabeca para cima para engolir (2 vezes); volta ao Repouso"""
    r = mix(REP0, {}, 0.0)
    pesc = kf(t, [(0, 0), (0.45, 6), (0.65, 6), (1.0, -6), (1.25, -9), (1.5, -3), (1.85, -7), (2.1, -2), (2.6, 0)])
    cab = kf(t, [(0, 0), (0.45, 3), (0.65, 2.5), (1.0, -10), (1.25, -15), (1.5, -5), (1.85, -11), (2.1, -3), (2.6, 0)])
    boca = kf(t, [(0, 0), (0.3, 0), (0.5, ABRE_MAX), (0.58, ABRE_MAX), (0.64, 0), (1.05, 0), (1.18, 7), (1.3, 0), (1.75, 0), (1.88, 5), (2.0, 0)])
    guin = 5.0 * math.sin(2 * math.pi * (t - 0.65) / 0.45) * (suave((t - 0.65) / 0.15) * (1 - suave((t - 1.2) / 0.3))) if t > 0.65 else 0.0
    soma(r, "Pescoco", X_, pesc); soma_cab(r, X_, cab); soma_cab(r, Z_, guin)
    soma(r, "Pelve", X_, 1.0 * kf(t, [(0, 0), (0.45, 1), (0.65, 1), (1.0, 0)]))
    r["Mandibula"] = [(X_, FECHADA + (math.radians(ABRE_MAX) - FECHADA) * boca / ABRE_MAX)]   # 0 = fechada 100%, ABRE_MAX = +12
    e = suave(t / 0.4) * (1 - suave((t - 2.4) / 0.6))
    for i, nm in enumerate(CAUDA): soma(r, nm, Z_, 2.5 * e * (i / 7) * math.sin(2 * math.pi * t / 1.5))
    return r, V((0, 0, 0)), {}
def clipe_observar(t):
    """ergue um pouco a cabeca e varre o ambiente: esquerda, segura, direita, segura, volta"""
    r = mix(REP0, {}, 0.0)
    g = kf(t, [(0, 0), (0.7, 1), (1.4, 1), (2.3, -1), (3.0, -1), (3.8, 0)])
    ergue = kf(t, [(0, 0), (0.5, 1), (3.3, 1), (3.9, 0)])
    soma(r, "Coluna2", Z_, 3.0 * g); soma(r, "Pescoco", Z_, 9.0 * g); soma(r, "Pescoco2", Z_, 6.0 * g); soma_cab(r, Z_, 9.0 * g)
    soma(r, "Pescoco", X_, -3.0 * ergue); soma_cab(r, X_, -4.0 * ergue)
    for i, nm in enumerate(CAUDA): soma(r, nm, Z_, -2.0 * g * (i / 7))
    return r, V((0, 0, 0)), {}
def clipe_alerta(t):
    """estimulo de lado: cabeca vira rapido, corpo se ergue nas patas, cauda firme; segura e relaxa de volta"""
    r = mix(REP0, {}, 0.0)
    a = kf(t, [(0, 0), (0.25, 1), (1.8, 1), (2.5, 0)]); g = kf(t, [(0, 0), (0.18, 1), (1.9, 1), (2.5, 0)])
    soma(r, "Pescoco", Z_, 10.0 * g); soma_cab(r, Z_, 12.0 * g); soma(r, "Coluna2", Z_, 3.0 * g)
    soma(r, "Pescoco", X_, -5.0 * a); soma_cab(r, X_, -6.0 * a); soma(r, "Coluna2", X_, -2.0 * a)
    for i, nm in enumerate(CAUDA): soma(r, nm, X_, (2.0 if i == 0 else 0.0) * a); soma(r, nm, Z_, -3.0 * g * (i / 7))
    tremor = 0.4 * a * math.sin(2 * math.pi * t * 7) if 0.3 < t < 1.8 else 0.0
    soma_cab(r, X_, tremor)
    return r, V((0, 0, 0.28 * a)), {}
for nome_, fn_, dur_, loop_, ext_ in (
        ("ReacaoGolpe", clipe_reacao_golpe, 0.8, False, {"eventos": {"impacto": 0.0}, "de": "Repouso", "para": "Repouso"}),
        ("Morte", clipe_morte, 2.4, False, {"eventos": {"patas_cedem": 0.25, "impacto_chao": 0.75}, "de": "Repouso", "para": "(fica no ultimo quadro)"}),
        ("Comer", clipe_comer, 3.0, False, {"eventos": {"abocanha": 0.62, "engole": 1.25, "engole2": 1.95}, "de": "Repouso", "para": "Repouso"}),
        ("Deitar", clipe_deitar, 2.0, False, {"eventos": {"barriga_no_chao": 1.7}, "de": "Repouso", "para": "DescansoDeitado"}),
        ("DescansoDeitado", clipe_descanso_deitado, 6.0, True, {}),
        ("DeitadoBocaAberta", clipe_deitado_boca_aberta, 6.0, True, {"de": "DescansoDeitado (cruzar ~0,6 s)", "para": "DescansoDeitado", "obs": "gaping: sol/calor (referencia real)"}),
        ("Levantar", clipe_levantar, 1.8, False, {"de": "DescansoDeitado", "para": "Repouso"}),
        ("Observar", clipe_observar, 4.0, False, {"de": "Repouso", "para": "Repouso"}),
        ("Alerta", clipe_alerta, 2.5, False, {"eventos": {"vira_para_estimulo": 0.18}, "de": "Repouso", "para": "Repouso"})):
    CLIPES[nome_] = (boca_acompanha(fn_), dur_, loop_, 0.0)
    if ext_: EXTRA[nome_] = ext_
# ================================================================== Lote R2: caca como um crocodilo real (so animacao)
# Referencia: DOCS/criaturas/crocodilo-primordial-referencias-reais.md (IUCN CSG, San Diego Zoo, Londolozi, JEB). Nenhuma
# regra de jogo: o jogo decide quando tocar, quanto anda, dano, agarrao e se o RolarDaMorte vira habilidade.
def boca_frac(f):
    """0 = fechada 100%, 1 = abertura maxima aprovada"""
    return [(X_, FECHADA + (math.radians(ABRE_MAX) - FECHADA) * f)]
def pes_boiando():
    """parado na agua: patas abertas e soltas para os lados (real: boiando de espreita, pernas penduradas abertas)"""
    return {k: ((V((0.75 * sx, 1.15, 1.55)) if par == "dian" else V((0.65 * sx, 1.15, 1.35))), 70.0) for k, (par, sx, f_) in PATAS.items()}   # abertas quase na horizontal (nao penduradas)
def clipe_espreita(t):
    """emboscada: imovel na beira d'agua, so olhos/narinas/cristas para fora (a altura e do jogo); quase nada se mexe -
    so um ajuste muito lento da cauda e a cabeca nivelada com a superficie"""
    T = 6.0; r = {}
    nado_corpo(r, t, T, 0.8, 2.5, 0.0, 0.5)
    r["Cabeca"] = [(Z_, 0.0), (X_, math.radians(-3.0))]; r["Pescoco"] = [(X_, math.radians(-1.0))]
    return r, V((0, 0, 0.01 * math.sin(2 * math.pi * t / T))), pes_boiando()
def clipe_aproximacao_submersa(t):
    """aproximacao submersa e silenciosa: patas coladas no corpo, cauda em onda longa e baixa (sem esforco), corpo e cabeca
    estaveis; a velocidade e a profundidade sao do jogo"""
    T = 3.0; r = {}
    nado_corpo(r, t, T, 4.0, 12.0, 0.0, 1.5)
    r["Cabeca"] = [(Z_, math.radians(-0.4) * math.sin(2 * math.pi * t / T)), (X_, math.radians(-1.0))]
    return r, V((0, 0, 0.0)), pes_recolhidos()
def clipe_bote_aquatico(t):
    """03/12/2026 decisao do usuario "bote baixo na agua": bote RENTE (1,6 s, mesmos eventos). O corpo NAO empina nem sobe
    (raiz sem altura e sem arfagem): a cauda da o impulso, o corpo avanca pouco (0,8), o pescoco/cabeca esticam para a
    frente rente a agua com a cabeca virando ~20 graus de lado; so a mandibula abre (por baixo d'agua) e fecha de estalo no
    fecha_boca (0,62); depois volta a pose da espreita segurando. RETORNO: clipe_bote_aquatico_empinado (abaixo)."""
    r = {}
    ant = suave(t / 0.28) * (1 - suave((t - 0.30) / 0.10))                 # antecipacao: recolhe a cabeca, enrola a cauda
    lan = suave((t - 0.28) / 0.30) * (1 - suave((t - 0.85) / 0.60))        # lancada da cabeca para a frente (rente)
    cauda = math.sin(math.pi * max(0.0, min(1.0, (t - 0.22) / 0.45)))       # chicotada lateral da cauda (impulso)
    for i, nm in enumerate(CAUDA):
        r[nm] = [(Z_, math.radians(-14.0 * ant * (i / 7) + 26.0 * cauda * (0.4 + 0.6 * i / 7) * math.sin(math.pi * (i / 7) + 0.6)))]
    r["Pelve"] = [(Z_, math.radians(-5.0 * cauda))]; r["Coluna1"] = [(Z_, math.radians(4.0 * cauda))]
    vira = suave((t - 0.25) / 0.25) * (1 - suave((t - 0.95) / 0.45))        # cabeca de lado
    soma(r, "Pescoco", Z_, 6.0 * vira)
    soma_cab(r, Y_, 20.0 * vira); soma_cab(r, X_, -3.0)                                    # nivelada como na espreita (focinho na superficie)
    abre = suave((t - 0.30) / 0.20) * (1 - suave((t - 0.56) / 0.06))       # abre na lancada, fecha de estalo
    r["Mandibula"] = boca_frac(abre)
    raiz = V((0, 0.20 * ant - 0.8 * lan, 0.0))                              # so para a frente; nunca para cima
    return r, raiz, pes_recolhidos()
def clipe_bote_aquatico_empinado(t):
    """(ate 03/12/2026) bote saindo da agua (1,6 s): afunda e encolhe a cauda -> chicotada da cauda lanca o corpo para cima/frente com a
    cabeca virada de lado e a boca bem aberta -> fecha no ponto mais alto (agarra) -> volta para a agua segurando"""
    r = {}
    ant = suave(t / 0.30) * (1 - suave((t - 0.30) / 0.10))                 # antecipacao
    sai = suave((t - 0.30) / 0.30) * (1 - suave((t - 0.80) / 0.60))        # corpo fora d'agua
    cauda = math.sin(math.pi * max(0.0, min(1.0, (t - 0.25) / 0.40)))       # chicotada
    for i, nm in enumerate(CAUDA):
        r[nm] = [(Z_, math.radians(-18.0 * ant * (i / 7) + 34.0 * cauda * (0.4 + 0.6 * i / 7) * math.sin(math.pi * (i / 7) + 0.6)))]
    r["Raiz"] = [(X_, math.radians(-22.0 * sai + 4.0 * ant))]                  # nariz sobe para fora d'agua
    r["Pelve"] = [(Z_, math.radians(-6.0 * cauda))]; r["Coluna1"] = [(Z_, math.radians(5.0 * cauda))]
    vira = suave((t - 0.25) / 0.25) * (1 - suave((t - 0.95) / 0.45))        # cabeca de lado (crocodilo "canta" a cabeca)
    soma(r, "Pescoco", Z_, 10.0 * vira); soma(r, "Pescoco", X_, -6.0 * sai)
    soma_cab(r, Y_, 32.0 * vira); soma_cab(r, Z_, 8.0 * vira)
    abre = suave((t - 0.30) / 0.22) * (1 - suave((t - 0.58) / 0.07))       # abre no salto, fecha de estalo no alto
    r["Mandibula"] = boca_frac(abre)
    raiz = V((0, -1.2 * sai, 1.5 * sai - 0.25 * ant))
    return r, raiz, pes_recolhidos()
def mordida_lateral(lado):
    """varrida lateral da cabeca (presa pequena e rapida): vira para o lado oposto e abre, varre de lado e fecha de estalo
    no meio da varrida, volta ao Repouso (lado +1 = morde a esquerda / +X)"""
    def f(t):
        r = mix(REP0, {}, 0.0)
        g = kf(t, [(0, 0), (0.25, -10), (0.42, 22), (0.55, 26), (0.95, 0)]) * lado
        boca = kf(t, [(0, 0), (0.22, 1.0), (0.40, 1.0), (0.47, 0.0), (1.0, 0.0)])
        soma(r, "Pescoco", Z_, 0.55 * g); soma(r, "Pescoco2", Z_, 0.25 * g); soma_cab(r, Z_, 0.45 * g)
        soma(r, "Coluna2", Z_, 0.15 * g); soma(r, "Pescoco", X_, kf(t, [(0, 0), (0.25, -4), (0.5, 2), (0.95, 0)]))
        r["Mandibula"] = boca_frac(boca)
        for i, nm in enumerate(CAUDA): soma(r, nm, Z_, -4.0 * (i / 7) * math.sin(math.pi * min(1.0, t / 0.95)) * lado)
        return r, V((0, 0, 0)), {}
    return f
_ARR = marcha(1.8, 1.0, 0.70, 0.35, 4.0, 6.0, 0.03)
def clipe_arrastar_presa(t):
    """arrasta a presa de re para a agua (laco 1,8 s): caminhada alta para tras, cabeca baixa e boca travada, puxoes de
    cabeca e pescoco a cada passada; a cauda arrasta. Velocidade para tras (jogo): 1,0 / (0,70 * 1,8) studs/s"""
    T = 1.8; r, raiz, pes = _ARR((T - t) % T)                              # o ciclo de passos ao contrario = andar de re
    pux = math.sin(2 * math.pi * 2 * t / T) ** 2                            # 2 puxoes por ciclo
    soma(r, "Pescoco", X_, 6.0 - 5.0 * pux); soma_cab(r, X_, 6.0 - 4.0 * pux)
    soma(r, "Coluna2", X_, -1.5 * pux)
    r["Mandibula"] = boca_frac(0.15)                                        # segurando: quase fechada
    return r, raiz, pes
def clipe_engolir(t):
    """engole jogando a cabeca para tras (2,2 s, da pose Repouso segurando o pedaco): ergue a cabeca, abre um pouco e da
    um tranco para tras/cima (o pedaco escorrega), fecha; repete mais curto; volta"""
    r = mix(REP0, {}, 0.0)
    cab = kf(t, [(0, 0), (0.35, -12), (0.55, -10), (0.70, -32), (0.85, -26), (1.15, -14), (1.35, -30), (1.5, -24), (1.9, -4), (2.2, 0)])
    pes_ = kf(t, [(0, 0), (0.35, -6), (0.70, -12), (0.85, -10), (1.35, -11), (1.9, -2), (2.2, 0)])
    boca = kf(t, [(0, 0), (0.45, 0.0), (0.62, 0.55), (0.76, 0.15), (0.85, 0.0), (1.25, 0.0), (1.34, 0.4), (1.45, 0.0), (2.2, 0.0)])
    soma(r, "Pescoco", X_, pes_); soma(r, "Pescoco2", X_, 0.4 * cab); soma_cab(r, X_, 0.6 * cab)
    soma(r, "Coluna2", X_, 0.08 * cab)
    r["Mandibula"] = boca_frac(boca)
    return r, V((0, 0, 0)), {}
CENTRO_ROLAR = V((0, -4.2, 3.0))                                           # eixo longo do tronco (altura do meio do corpo)
def clipe_rolar_da_morte(t):
    """rolar da morte (laco 1,2 s = 1 volta completa no eixo longo): patas coladas no corpo, cauda dobrada de lado (gira o
    corpo), cabeca alinhada e boca travada. So animacao: agarrao/dano/regra PvP sao do criador."""
    T = 1.2; a = 2 * math.pi * t / T; r = {}
    r["Raiz"] = [(Y_, a)]
    for i, nm in enumerate(CAUDA): r[nm] = [(Z_, math.radians(3.5 + 1.5 * (i / 7)))]       # ~35 graus no total: mais que isso a ponta virava espeto no giro
    r["Pelve"] = [(Z_, math.radians(-6.0))]; r["Coluna1"] = [(Z_, math.radians(3.0))]
    r["Mandibula"] = boca_frac(0.0)
    rel = CENTRO_ROLAR - BD["Raiz"].head_local                           # gira em torno do eixo do tronco, nao da sola
    raiz = rel - _M.Rotation(a, 3, "Y") @ rel
    return r, raiz, pes_recolhidos()
for nome_, fn_, dur_, loop_, ext_ in (
        ("Espreita", clipe_espreita, 6.0, True, {"obs": "emboscada: o jogo deixa so olhos/narinas/cristas fora d'agua"}),
        ("AproximacaoSubmersa", clipe_aproximacao_submersa, 3.0, True, {"obs": "velocidade e profundidade do jogo"}),
        ("BoteAquatico", clipe_bote_aquatico, 1.6, False, {"eventos": {"chicotada": 0.30, "fecha_boca": 0.62, "volta_agua": 1.0},
                                                         "de": "Espreita", "para": "Espreita/RolarDaMorte", "avanco_no_clipe_studs": 0.8}),   # 03/12 rente (era 1,2)
        ("MordidaLateralEsquerda", mordida_lateral(+1), 1.0, False, {"eventos": {"fecha_boca": 0.45}, "de": "Repouso", "para": "Repouso"}),
        ("MordidaLateralDireita", mordida_lateral(-1), 1.0, False, {"eventos": {"fecha_boca": 0.45}, "de": "Repouso", "para": "Repouso"}),
        ("ArrastarPresa", clipe_arrastar_presa, 1.8, True, {"velocidade_re_studs_s": round(1.0 / (0.70 * 1.8), 3), "obs": "anda de re"}),
        ("Engolir", clipe_engolir, 2.2, False, {"eventos": {"tranco1": 0.70, "tranco2": 1.35}, "de": "Repouso", "para": "Repouso"}),
        ("RolarDaMorte", clipe_rolar_da_morte, 1.2, True, {"voltas_por_ciclo": 1, "obs": "so animacao; habilidade/agarrao = decisao do criador"})):
    CLIPES[nome_] = (boca_acompanha(fn_), dur_, loop_, 0.0); EXTRA[nome_] = ext_
PES_CORPO.update({"Espreita": 1.0, "AproximacaoSubmersa": 1.0, "BoteAquatico": 1.0, "RolarDaMorte": 1.0})
# ================================================================== Lote R3: sinais como um crocodilo real (so animacao)
# Referencia: DOCS/criaturas/crocodilo-primordial-referencias-reais.md (San Diego Zoo, Herpetological Bulletin, Nat. Zoo).
# O rig nao tem canal de escala (JSON = rotacao + posicao): o "inflar" aparece pela postura (corpo alto, dorso arqueado).
def hota(r, k, cauda_ang=7.0):
    """postura 'cabeca e cauda para fora' (HOTA) na agua: nariz e cabeca altos, dorso arqueado, cauda erguida em arco"""
    r["Raiz"] = list(r.get("Raiz", [])) + [(X_, math.radians(-6.0 * k))]
    soma(r, "Coluna1", X_, -2.0 * k); soma(r, "Coluna2", X_, -2.0 * k)
    soma(r, "Pescoco", X_, -5.0 * k); soma_cab(r, X_, -8.0 * k)
    for i, nm in enumerate(CAUDA):
        soma(r, nm, X_, cauda_ang * k * (1.0 if i < 4 else -0.6))         # base sobe, ponta volta (arco)
def clipe_ameaca_inflada(t):
    """ameaca real em terra (2,6 s): ergue-se alto nas patas, arqueia e 'infla' o tronco, cabeca alta de boca bem aberta
    (sibilo), cauda chicoteia de lado; termina com um bote curto de estalo e volta ao Repouso"""
    r = mix(REP0, {}, 0.0)
    k = suave(t / 0.45) * (1 - suave((t - 2.15) / 0.40))
    bote = suave((t - 1.70) / 0.12) * (1 - suave((t - 1.95) / 0.35))
    soma(r, "Coluna1", X_, -3.0 * k); soma(r, "Coluna2", X_, -3.5 * k); soma(r, "Pelve", X_, 1.0 * k)
    soma(r, "Pescoco", X_, -7.0 * k + 6.0 * bote); soma_cab(r, X_, -12.0 * k + 8.0 * bote)
    trem = math.radians(0.5) * k * math.sin(2 * math.pi * t * 9)
    abre = suave((t - 0.25) / 0.30) * (1 - suave((t - 1.72) / 0.06))           # aberta no sibilo, fecha de estalo no bote
    r["Mandibula"] = [(X_, FECHADA + (math.radians(ABRE_MAX) - FECHADA) * abre + trem)]
    for i, nm in enumerate(CAUDA): soma(r, nm, Z_, 10.0 * k * (0.3 + 0.7 * i / 7) * math.sin(2 * math.pi * (t / 0.9 - 0.1 * i)))
    return r, V((0, -0.45 * bote, 0.32 * k)), {}          # bote curto: mais que 0,45 esticava a traseira E plantada (IK 0,14)
def clipe_batida_de_cabeca(t):
    """batida de cabeca na agua (2,6 s): assume HOTA (cabeca e cauda para fora), ergue mais a cabeca de boca entreaberta e
    bate a parte de baixo da cabeca na superficie fechando a boca de estalo (jaw clap), quica e relaxa"""
    r = {}; nado_corpo(r, t, 3.0, 1.0, 3.0, 0.0, 0.5)
    k = suave(t / 0.6) * (1 - suave((t - 2.0) / 0.6))
    hota(r, k)
    ergue = suave((t - 0.7) / 0.45) * (1 - suave((t - 1.20) / 0.08))         # sobe devagar, desce de golpe
    quica = math.exp(-9 * max(0.0, t - 1.28)) * math.sin(2 * math.pi * max(0.0, t - 1.28) / 0.25) if t > 1.28 else 0.0
    soma(r, "Pescoco", X_, -10.0 * ergue + 4.0 * quica); soma_cab(r, X_, -14.0 * ergue + 5.0 * quica)
    abre = 0.5 * suave((t - 0.8) / 0.3) * (1 - suave((t - 1.18) / 0.06))
    r["Mandibula"] = [(X_, FECHADA + (math.radians(ABRE_MAX) - FECHADA) * abre)]
    return r, V((0, 0, 0.25 * k)), pes_boiando()
def clipe_bramido(t):
    """bramido (5,6 s; refeito 11/12, usuario achou o antigo estranho/congelado): enche o peito e o corpo sobe um pouco (0-1,0);
    cabeca e cauda saem da agua devagar (0,4-2,0); o dorso treme e a boca abre pouco com o ronco (1,7-3,8, pico ~2,9) enquanto
    a cabeca continua subindo e ja comeca a descer; fecha, o corpo afunda de leve e volta a boiar (3,6-5,5). Nunca fica parado."""
    r = {}; nado_corpo(r, t, 2.8, 2.0, 7.0, 0.0, 1.2)
    k = suave((t - 0.3) / 1.7) * (1 - suave((t - 3.3) / 1.9))
    inspira = suave(t / 1.0) * (1 - suave((t - 2.4) / 1.8))
    brame = suave((t - 1.7) / 1.2) * (1 - suave((t - 2.9) / 1.3))          # uma subida e uma descida, sem patamar
    vib = suave((t - 1.5) / 0.5) * (1 - suave((t - 3.2) / 0.7))
    solta = suave((t - 3.7) / 0.7) * (1 - suave((t - 4.4) / 1.1))             # o ar sai: afunda de leve e volta
    r["Raiz"] = list(r.get("Raiz", [])) + [(X_, math.radians(-3.5 * k + 0.8 * solta))]
    soma(r, "Coluna1", X_, -1.5 * k); soma(r, "Coluna2", X_, -1.5 * k - 0.8 * inspira)
    soma(r, "Pescoco", X_, -4.0 * k - 5.0 * brame + 1.5 * solta); soma_cab(r, X_, -5.0 * k - 6.0 * brame + 2.0 * solta)
    vira = math.sin(2 * math.pi * t / 5.6) * k                                # a cabeca nao fica travada para a frente
    soma(r, "Pescoco", Z_, 2.0 * vira); soma_cab(r, Z_, 2.5 * vira)
    for i, nm in enumerate(CAUDA): soma(r, nm, X_, (7.5 if i < 4 else -4.5) * k * (1.0 + 0.10 * math.sin(2 * math.pi * (t / 1.9 - 0.08 * i))))
    tr = math.radians(0.45) * vib * math.sin(2 * math.pi * t * 7.5)
    for nm in ("Pelve", "Coluna1", "Coluna2"): r[nm] = list(r.get(nm, [])) + [(X_, tr)]
    garganta = math.radians(0.6) * brame * math.sin(2 * math.pi * t * 5)
    r["Mandibula"] = [(X_, FECHADA + (math.radians(ABRE_MAX) - FECHADA) * 0.42 * suave((t - 1.8) / 0.8) * (1 - suave((t - 3.0) / 1.1)) + garganta)]
    return r, V((0, 0, 0.16 * inspira + 0.14 * k - 0.14 * solta + 0.012 * vib * math.sin(2 * math.pi * t * 7.5))), remada(t, 2.8)
for nome_, fn_, dur_, loop_, ext_ in (
        ("AmeacaInflada", clipe_ameaca_inflada, 2.6, False, {"eventos": {"sibilo": 0.30, "bote_curto": 1.72}, "de": "Repouso", "para": "Repouso",
                                                            "obs": "sem canal de escala: inflar = postura alta e dorso arqueado"}),
        ("BatidaDeCabeca", clipe_batida_de_cabeca, 2.6, False, {"eventos": {"batida_agua": 1.20}, "de": "NadoParado/Espreita", "para": "NadoParado",
                                                               "obs": "som de estalo + respingo no evento (jogo)"}),
        ("Bramido", clipe_bramido, 5.6, False, {"eventos": {"vibracao_inicio": 1.50, "vibracao_fim": 3.90, "bramido": 1.50}, "de": "NadoParado", "para": "NadoParado",
                                                "obs": "VFX de gotas no dorso durante a vibracao (desempenho a medir)"})):
    CLIPES[nome_] = (boca_acompanha(fn_), dur_, loop_, 0.0); EXTRA[nome_] = ext_
PES_CORPO.update({"BatidaDeCabeca": 1.0, "Bramido": 1.0})
# ================================================================== 11/12 lote "Morte do crocodilo" (decisao do usuario: em terra
# perde forca nas patas e desaba de barriga (refeito 11/12; antes tombava de lado); na agua para de nadar, vira um pouco e afunda devagar - o afundar e do jogo)
# 11/12 refacao (usuario: "caia deitado da forma que esta", sem virar de lado): desaba DE BARRIGA na pose normal
DESABA = 0.15                                                      # quanto o corpo desce ate a barriga apoiar (medido: no Repouso a barriga ja fica quase rente)
def clipe_morte_terra(t):
    """tranco (cabeca sobe, boca entreabre) -> patas cedem e abrem para os lados -> a barriga desce ate o chao com um pequeno
    quique; cabeca e pescoco baixam ate o queixo apoiar, cauda amolece rente ao chao com uma curva leve. Sem rolar. Ultimo quadro parado."""
    tr = math.sin(math.pi * min(1.0, t / 0.35)) if t < 0.35 else 0.0
    c = suave((t - 0.30) / 1.10)                                    # patas cedem e o corpo desce
    q = math.exp(-7 * max(0.0, t - 1.40)) * math.sin(2 * math.pi * max(0.0, t - 1.40) / 0.40) if t > 1.40 else 0.0   # quique
    h = suave((t - 0.9) / 1.2); s = suave((t - 1.0) / 1.4)
    r = mix(REP0, {}, 0.0)
    soma_cab(r, X_, -9.0 * tr + 7.0 * h)                            # cabeca deita ate o queixo encostar no chao
    soma(r, "Pescoco", X_, 7.0 * h); soma(r, "Pescoco2", X_, 5.0 * h); soma(r, "Pescoco", Z_, 4.0 * h)
    r["Mandibula"] = [(X_, FECHADA + math.radians(6.0) * max(tr, h))]
    for i, nm in enumerate(CAUDA): soma(r, nm, Z_, 3.0 * s * (0.4 + 0.6 * i / 7))   # cauda solta numa curva leve
    pes = {}
    for k, (par, sx, f_) in PATAS.items():                          # patas abertas para os lados (como a fuga de barriga)
        if par == "dian":                                           # dianteiras escorregam para fora, cotovelo abre
            pes[k] = (V((0.75 * sx * c, 0.15 * c, 0.22 * c)), 0.0)
        else:                                                       # traseiras soltam para fora e para tras (girar o pe enterrava os dedos)
            pes[k] = (V((0.55 * sx * c, 0.70 * c, 0.10 * c)), 0.0)
    return r, V((0, 0, 0.05 * tr - DESABA * c + 0.03 * q)), pes
def clipe_morte_agua(t):
    """para de remar (a remada perde forca ate parar), patas soltam abertas, o corpo NAO rola (refacao 11/12), a cabeca afunda e
    a cauda amolece; o corpo comeca a descer (o jogo continua afundando). Ultimo quadro parado."""
    T = 3.0; r = {}; k = suave(t / 1.6)
    nado_corpo(r, t, T, 3.0 * (1 - k), 9.0 * (1 - k), 0.0, 2.0 * (1 - k))
    tr = math.sin(math.pi * min(1.0, t / 0.4)) if t < 0.4 else 0.0
    rl = suave((t - 0.5) / 2.2); h = suave((t - 0.6) / 1.8)
    r["Raiz"] = list(r.get("Raiz", [])) + [(X_, math.radians(4.0 * h))]   # 11/12 refacao: sem rolar (usuario)
    soma_cab(r, X_, -7.0 * tr + 9.0 * h); soma(r, "Pescoco", X_, 6.0 * h); soma(r, "Pescoco", Y_, 6.0 * h)
    r["Mandibula"] = [(X_, FECHADA + math.radians(5.0) * max(tr, h))]
    for i, nm in enumerate(CAUDA): soma(r, nm, X_, -2.5 * h * (i / 7)); soma(r, nm, Z_, 3.0 * h)
    pa, pb_ = remada(t, T), pes_boiando()
    pes = {kk: (pa[kk][0].lerp(pb_[kk][0], k), pa[kk][1] + (pb_[kk][1] - pa[kk][1]) * k) for kk in PATAS}
    return r, V((0, 0, 0.03 * math.sin(2 * math.pi * t / T) * (1 - k) + 0.05 * tr - 0.35 * h)), pes
for nome_, fn_, dur_, ext_ in (
        ("MorteTerra", clipe_morte_terra, 3.0, {"eventos": {"patas_cedem": 0.30, "barriga_no_chao": 1.40}, "de": "Repouso", "para": "(fica no ultimo quadro)"}),
        ("MorteAgua", clipe_morte_agua, 3.0, {"eventos": {"para_de_nadar": 0.20}, "de": "NadoParado/Espreita", "para": "(fica no ultimo quadro; o jogo afunda)"})):
    CLIPES[nome_] = (boca_acompanha(fn_), dur_, False, 0.0); EXTRA[nome_] = ext_
PES_CORPO.update({"MorteTerra": 1.0, "MorteAgua": 1.0})
# ================================================================== 20/12 lote "Idades no jogo": vida do FILHOTE (4 clipes, so o filhote usa)
# So visual, sem mover o modelo (o jogo toca parado, como Observar/Bramido). Conferidos no corpo do filhote (idades/ver_filhote.py).
def _info(k): return {"pes_corpo": k, "T": Matrix.Identity(4), "apoio": ()}
def clipe_filhote_brincar(t):
    """brincar na agua (4,4 s): sacode o corpo de lado a lado, joga a cabeca para cima e morde a agua 3 vezes, balanca (rola) e bate a cauda"""
    T = 1.1; r = {}; env = suave(t / 0.5) * (1 - suave((t - 3.8) / 0.6))
    nado_corpo(r, t, T, 3.0 + 4.0 * env, 9.0 + 11.0 * env, 0.0, 2.0 + 6.0 * env)
    rola = env * 20.0 * math.sin(2 * math.pi * t / 2.2)
    salta = env * (0.5 - 0.5 * math.cos(2 * math.pi * t / T))
    r["Raiz"] = list(r.get("Raiz", [])) + [(Y_, math.radians(rola)), (X_, math.radians(-7.0 * salta))]
    soma(r, "Pescoco", X_, -8.0 * salta); soma_cab(r, X_, -9.0 * salta); soma_cab(r, Z_, 9.0 * env * math.sin(2 * math.pi * t / 2.2 + 0.8))
    b = max(kf(t, [(a, 0), (a + 0.22, 1), (a + 0.34, 1), (a + 0.44, 0)]) for a in (0.55, 1.65, 2.75))
    r["Mandibula"] = boca_frac(b)
    return r, V((0, 0, 0.45 * salta)), remada(t, T), _info(1.0)
def clipe_filhote_rabo(t):
    """morder o proprio rabo (4,0 s): olha para tras, curva o corpo todo e chama a cauda para a frente; morde 2 vezes a ponta que foge e desiste"""
    k = kf(t, [(0, 0), (1.0, 1), (3.1, 1), (3.9, 0)])
    foge = k * (kf(t, [(1.15, 0), (1.35, 1), (1.75, 0)]) + kf(t, [(2.15, 0), (2.35, 1), (2.75, 0)]))      # a ponta escapa quando a boca fecha
    r = mix(REP0, {}, 0.0)
    soma(r, "Raiz", Z_, 6.0 * k); soma(r, "Coluna1", Z_, 11.0 * k); soma(r, "Coluna2", Z_, 13.0 * k)
    soma(r, "Pescoco", Z_, (27.0 + 5.0 * foge) * k); soma(r, "Pescoco2", Z_, (27.0 + 4.0 * foge) * k); soma_cab(r, Z_, (24.0 + 6.0 * foge) * k)
    soma_cab(r, Y_, -10.0 * k); soma_cab(r, X_, 3.0 * k)
    abana = 5.0 * k * math.sin(2 * math.pi * t * 1.5)
    for i, nm in enumerate(CAUDA): soma(r, nm, Z_, -(33.0 if i < 5 else 20.0) * k + (9.0 * foge + abana) * (i / 7))
    b = max(kf(t, [(a, 0), (a + 0.25, 1), (a + 0.33, 1), (a + 0.42, 0)]) for a in (1.0, 2.0))
    r["Mandibula"] = boca_frac(b)
    pes = {}
    for nm, t0, t1 in (("MaoD", 0.25, 3.2), ("MaoE", 0.5, 3.4)):
        a, la = passo_lado(t, t0); c, lc = passo_lado(t, t1); pes[nm] = (V(((1.1 if nm == "MaoD" else 0.3) * (a - c), (0.8 if nm == "MaoD" else 0.0) * (a - c), la + lc)), 0.0)
    return r, V((0.10 * k, 0, -0.22 * k)), pes
def clipe_filhote_rolar(t):
    """rolar de barriga para cima (4,6 s): deita, vira de costas, abana as patas no ar e volta"""
    d = suave(t / 0.6) * (1 - suave((t - 4.0) / 0.6)); g = kf(t, [(0.5, 0), (1.5, 1), (3.1, 1), (4.1, 0)])
    vira = g * 180.0 + 9.0 * kf(t, [(1.4, 0), (1.7, 1), (2.8, 1), (3.1, 0)]) * math.sin(2 * math.pi * (t - 1.4) / 0.8)
    a = math.radians(vira)
    r = mix(REP0, {}, 0.0)
    for nm_, g_ in QUEIXO_P1: (soma_cab if nm_ == "Cabeca" else soma)(*((r, X_, 0.6 * g_ * d * (1 - g)) if nm_ == "Cabeca" else (r, nm_, X_, 0.6 * g_ * d * (1 - g))))
    r["Raiz"] = [(Y_, a)]
    fest = kf(t, [(1.3, 0), (1.7, 1), (2.9, 1), (3.3, 0)])
    soma(r, "Pescoco", X_, 6.0 * g); soma(r, "Pescoco", Z_, 9.0 * fest * math.sin(2 * math.pi * t / 0.8)); soma_cab(r, Z_, 8.0 * fest * math.sin(2 * math.pi * t / 0.8 + 0.6))
    for i, nm in enumerate(CAUDA): soma(r, nm, Z_, 5.0 * fest * math.sin(2 * math.pi * (t / 0.8 - 0.08 * i)) + 1.5 * g)
    r["Mandibula"] = boca_frac(0.45 * fest)
    w, h = LARG_FILHOTE, ALT_FILHOTE
    z = math.sqrt((w * math.sin(a)) ** 2 + ((h[0] if math.cos(a) > 0 else h[1]) * math.cos(a)) ** 2)            # altura do eixo do tronco apoiado no chao
    c0 = CENTRO_ROLAR.z; alto = (z - c0) * g_entre(g) + (-DESCE * d) * (1 - g_entre(g))
    m_ = min(t, 4.6 - t)                                       # a pata de baixo empurra: o corpo sobe o que falta para ela nao furar o chao (medido na malha)
    alto += kf(m_, [(0, 0), (0.2, 0.3), (0.3, 0.65), (0.4, 0.6), (0.52, 0.05), (0.7, 0.05), (0.8, 0.65), (0.9, 1.1), (1.0, 1.0), (1.1, 0.45), (1.2, 0)])
    rel = CENTRO_ROLAR - BD["Raiz"].head_local; raiz = rel - _M.Rotation(a, 3, "Y") @ rel + V((0, 0, alto))
    pes = {}; kk = kf(t, [(0.15, 0), (0.6, 1), (4.0, 1), (4.45, 0)]); enc = pes_recolhidos()      # patas encolhidas enquanto vira
    for nm, (par, sx, fase) in PATAS.items():
        rema = fest * math.sin(2 * math.pi * (t / 0.55 + fase))
        rec = V((0.10 * sx, (0.5 if par == "dian" else 0.6) + 0.45 * rema, 1.35 + 0.35 * fest * math.cos(2 * math.pi * (t / 0.55 + fase))))
        ar = kf(t, [(1.1, 0), (1.6, 1), (3.0, 1), (3.5, 0)]); re, ra = enc[nm][0], enc[nm][1]
        pes[nm] = ((re * (1 - ar) + rec * ar) * kk, (ra * (1 - ar) + 45.0 * ar) * kk)
    return r, raiz, pes, _info(kk)
LARG_FILHOTE, ALT_FILHOTE = 2.6, (2.45, 2.35)                  # meia largura e meia altura (de pe, de costas) do tronco em volta do CENTRO_ROLAR
def g_entre(g): return suave(g / 0.25)
def clipe_filhote_chamar(t):
    """chamar o dono (2,8 s): ergue a frente, 3 chamados curtos de boca aberta, abana a cauda e bate a pata da frente"""
    k = kf(t, [(0, 0), (0.45, 1), (2.2, 1), (2.75, 0)])
    ch = max(kf(t, [(a, 0), (a + 0.12, 1), (a + 0.28, 0.8), (a + 0.42, 0)]) for a in (0.5, 1.05, 1.6))
    r = mix(REP0, {}, 0.0)
    soma(r, "Coluna2", X_, -2.5 * k); soma(r, "Pescoco", X_, -11.0 * k - 3.0 * ch); soma_cab(r, X_, -9.0 * k - 5.0 * ch)
    soma_cab(r, Y_, 9.0 * k * math.sin(2 * math.pi * t / 1.4))
    for i, nm in enumerate(CAUDA): soma(r, nm, Z_, 9.0 * k * (0.4 + 0.6 * i / 7) * math.sin(2 * math.pi * (t / 0.55 - 0.05 * i)))
    soma(r, "Pelve", Z_, -3.0 * k * math.sin(2 * math.pi * t / 0.55)); soma(r, "Cauda1", Z_, 3.0 * k * math.sin(2 * math.pi * t / 0.55))
    r["Mandibula"] = boca_frac(0.75 * ch)
    bate = max(math.sin(math.pi * max(0.0, min(1.0, (t - a) / 0.34))) for a in (0.75, 1.3))
    return r, V((0, 0, 0.04 * k + 0.03 * ch)), {"MaoE": (V((0, -0.35 * bate, 0.75 * bate)), -12.0 * bate)}
for nome_, fn_, dur_, ext_ in (
        ("FilhoteBrincar", clipe_filhote_brincar, 4.4, {"de": "NadoParado/Espreita", "para": "NadoParado", "eventos": {"morde_agua": 0.99, "morde_agua2": 2.09, "morde_agua3": 3.19}}),
        ("FilhoteRabo", clipe_filhote_rabo, 4.0, {"de": "Repouso", "para": "Repouso", "eventos": {"morde": 1.42, "morde2": 2.42}}),
        ("FilhoteRolar", clipe_filhote_rolar, 4.6, {"de": "Repouso", "para": "Repouso", "eventos": {"de_costas": 1.5, "volta": 3.1}}),
        ("FilhoteChamar", clipe_filhote_chamar, 2.8, {"de": "Repouso", "para": "Repouso", "eventos": {"chama": 0.5, "chama2": 1.05, "chama3": 1.6}})):
    def _sem_cab(fn):
        def f(t):
            x = fn(t); x[0].pop("_cab", None); return x
        return f
    CLIPES[nome_] = (_sem_cab(fn_), dur_, False, 0.0); EXTRA[nome_] = ext_
PES_CORPO["FilhoteBrincar"] = 1.0
# ================================================================== Lote R4: margem como um crocodilo real (so animacao)
# Referencia: Reptilis, Trishansoz, IUCN CSG - o "rastejo de barriga" e a fuga rapida para a agua: barriga e cauda deslizando,
# patas abertas para os lados e pes virados para fora empurrando em diagonal; em barranco ingreme escorrega com as patas
# arrastadas e a cauda empurrando de lado a lado.
BARRIGA = 0.63                                                     # corpo baixa ate a barriga raspar o chao
_FUGA = marcha(0.8, 1.6, 0.55, 0.30, 15.0, 22.0, 0.02)
FUGA_V = 1.6 / (0.55 * 0.8)
def clipe_fuga_de_barriga(t):
    """fuga de barriga (laco 0,8 s): barriga no chao, patas bem abertas para os lados com os cotovelos altos empurrando em
    pares diagonais rapidos, tronco em S forte, cabeca baixa para a frente; a cauda arrasta varrendo"""
    r, raiz, pes = _FUGA(t)
    for k, (par, sx, f_) in PATAS.items():
        d, arf = pes[k]; pes[k] = (d + V((0.55 * sx if par == "dian" else 0.45 * sx, 0.0, 0.0)), arf)   # patas abertas (sprawl)
    soma(r, "Pescoco", X_, 5.0); soma_cab(r, X_, 3.0)
    return r, raiz + V((0, 0, -BARRIGA)), pes
def clipe_escorregar_barranco(t):
    """escorregar no barranco (laco 1,2 s): de barriga, patas arrastadas para tras rente ao corpo (sem passo), a cauda
    varre forte de lado a lado empurrando, tronco ondula junto; a descida pela rampa e do jogo"""
    T = 1.2; u = t / T; r = {}
    r.update(onda_cauda(t, T, 8.0, 26.0, 0.10))
    ang = math.radians(6.0) * math.sin(2 * math.pi * u + 0.8)
    r["Pelve"] = [(Z_, -ang * 0.8)]; r["Coluna1"] = [(Z_, ang * 0.6)]; r["Coluna2"] = [(Z_, ang * 0.4)]
    r["Pescoco"] = [(Z_, -ang * 0.5), (X_, math.radians(5.0))]
    soma_cab(r, X_, 2.0); soma_cab(r, Z_, -math.degrees(ang) * 0.3)
    r["Mandibula"] = [(X_, FECHADA)]
    pes = {}
    for k, (par, sx, f_) in PATAS.items():
        rasto = 0.06 * math.sin(2 * math.pi * (u + (0.0 if sx > 0 else 0.5)))      # o pe so balanca com o corpo
        pes[k] = ((V((0.40 * sx, 1.35 + rasto, 0.05)) if par == "dian" else V((0.30 * sx, 1.20 + rasto, 0.02))), 140.0)   # dedos para tras, sola para cima (arrastada, nao finca)
    return r, V((0, 0, -BARRIGA - 0.02 + 0.015 * math.sin(4 * math.pi * u))), pes
for nome_, fn_, dur_, loop_, vel_, ext_ in (
        ("FugaDeBarriga", clipe_fuga_de_barriga, 0.8, True, FUGA_V, {"obs": "fuga rapida para a agua (barriga no chao)"}),
        ("EscorregarBarranco", clipe_escorregar_barranco, 1.2, True, 0.0, {"obs": "descida da rampa e do jogo (deslize, sem passos)"})):
    CLIPES[nome_] = (boca_acompanha(fn_), dur_, loop_, vel_); EXTRA[nome_] = ext_
# ================================================================== Poderes P1 (15/11): clipe de PROTOTIPO, nao e kit aprovado
# Cauda de Mare (referencia historica da Etapa 15.1; kit do Crocodilo PENDENTE): o catalogo nao tinha varredura de cauda.
def clipe_cauda_de_mare(t):
    """varredura de cauda na agua (1,5 s): antecipacao (corpo torce, cauda arma do lado +X) -> varredura rapida e larga
    para o lado -X com a ponta atrasada (chicote) -> recuperacao para a pose de boiar. Evento impacto_cauda no meio."""
    r = {}; nado_corpo(r, t, 3.0, 1.0, 3.0, 0.0, 0.5)
    arma = suave(t / 0.45)                                          # 0..0,45: arma
    varre = suave((t - 0.45) / 0.22)                                # 0,45..0,67: varre
    volta = suave((t - 0.80) / 0.70)                                # 0,8..1,5: recupera
    for i, nm in enumerate(CAUDA):
        k = i / 7; atraso = 0.06 * k                               # ponta chega depois (chicote)
        v_ = suave((t - 0.45 - atraso) / 0.22)
        a = (14.0 * arma - 30.0 * v_) * (0.5 + 0.5 * k) * (1 - volta)
        r[nm] = [(Z_, math.radians(a))]
    tor = (6.0 * arma - 12.0 * varre) * (1 - volta)
    r["Pelve"] = [(Z_, math.radians(-0.8 * tor))]; r["Coluna1"] = [(Z_, math.radians(0.5 * tor))]
    soma(r, "Pescoco", Z_, 0.6 * tor); soma_cab(r, Z_, 0.4 * tor)
    r["Raiz"] = [(Y_, math.radians(2.0 * math.sin(math.pi * min(1.0, max(0.0, (t - 0.45) / 0.5))) * (1 - volta)))]   # 4 graus esticava as patas boiando (IK 0,09)
    r["Mandibula"] = [(X_, FECHADA)]
    return r, V((0, 0, 0)), pes_boiando()
CLIPES["CaudaDeMare"] = (boca_acompanha(clipe_cauda_de_mare), 1.5, False, 0.0)
EXTRA["CaudaDeMare"] = {"eventos": {"arma": 0.20, "impacto_cauda": 0.56, "fim_varredura": 0.75}, "de": "NadoParado", "para": "NadoParado",
                        "obs": "PROTOTIPO de poder (Cauda de Mare = referencia historica); varre de +X para -X"}
PES_CORPO["CaudaDeMare"] = 1.0
def clipe_cauda_de_mare_terra(t):
    """P4 16/11: Cauda de Mare EM TERRA (1,5 s): mesmas fases da versao na agua (arma +X -> varre para -X com a ponta
    atrasada -> recupera), mas apoiado nas 4 patas plantadas, corpo baixo e a cauda varrendo rente ao chao (cauda_no_chao)."""
    r = mix(REP0, {}, 0.0)
    arma = suave(t / 0.45); varre = suave((t - 0.45) / 0.22); volta = suave((t - 0.80) / 0.70)
    for i, nm in enumerate(CAUDA):
        k = i / 7; v_ = suave((t - 0.45 - 0.06 * k) / 0.22)
        soma(r, nm, Z_, (14.0 * arma - 30.0 * v_) * (0.5 + 0.5 * k) * (1 - volta))
    tor = (6.0 * arma - 12.0 * varre) * (1 - volta)
    soma(r, "Pelve", Z_, -0.8 * tor); soma(r, "Coluna1", Z_, 0.5 * tor)
    soma(r, "Pescoco", Z_, 0.6 * tor); soma_cab(r, Z_, 0.4 * tor)
    r["Mandibula"] = [(X_, FECHADA)]
    baixa = 0.12 * math.sin(math.pi * min(1.0, t / 1.2))                 # firma nas patas durante o golpe
    return r, V((0, 0, -baixa)), {}
CLIPES["CaudaDeMareTerra"] = (boca_acompanha(clipe_cauda_de_mare_terra), 1.5, False, 0.0)
EXTRA["CaudaDeMareTerra"] = {"eventos": {"arma": 0.20, "impacto_cauda": 0.56, "fim_varredura": 0.75}, "de": "Repouso", "para": "Repouso",
                             "obs": "PROTOTIPO: variante em terra da Cauda de Mare (patas plantadas, cauda rente ao chao)"}
# ================================================================== Poderes P2 (16/11): segurar/soltar a presa (PROTOTIPO)
# O prototipo do agarrao usava ArrastarPresa (anda de re) para segurar. Crocodilo real segurando: mandibula travada, corpo
# firme nas 4 patas, puxoes curtos para tras e sacudidas laterais da cabeca em rajada, reajuste rapido da mordida; ao
# soltar abre e da um tranco da cabeca para tras. So animacao: duracao, dano e regra de agarrao/PvP sao do criador.
def segurar(t, T, agua=False):
    r = {} if agua else mix(REP0, {}, 0.0)
    if agua: nado_corpo(r, t, T, 1.0, 3.0, 0.0, 0.5)
    u = 2 * math.pi * t / T
    env = math.sin(u / 2) ** 2                                       # rajada de sacudidas no meio do laco (0 nas pontas)
    sac = 9.0 * env * math.sin(3 * u)                                # 3 sacudidas por laco
    pux = math.sin(2 * u) ** 2                                       # 2 puxoes por laco
    soma(r, "Pescoco", X_, 5.0 - 2.5 * pux); soma_cab(r, X_, 4.0 - 2.0 * pux)
    soma(r, "Pescoco", Z_, 0.55 * sac); soma(r, "Pescoco2", Z_, 0.20 * sac); soma_cab(r, Z_, 0.35 * sac)
    soma(r, "Coluna2", Z_, -0.12 * sac); soma(r, "Coluna2", X_, -1.0 - 1.0 * pux)
    for i, nm in enumerate(CAUDA): soma(r, nm, Z_, -2.0 * (i / 7) * sac / 9.0)          # cauda contrapesa a sacudida
    reaj = math.exp(-((t - 0.78 * T) / (0.05 * T)) ** 2)             # reajuste da mordida (abre um pouco e trava)
    r["Mandibula"] = boca_frac(0.12 + 0.25 * reaj)
    raiz = V((0, 0.12 + 0.10 * pux, (0.02 * math.sin(u)) if agua else 0.0))           # corpo puxa para tras (+Y)
    return r, raiz, (pes_boiando() if agua else {})
def clipe_segurar_presa(t): return segurar(t, 2.0)
def clipe_segurar_presa_agua(t): return segurar(t, 2.0, True)
def clipe_soltar_presa(t):
    """solta (1,0 s, do quadro 0 do SegurarPresa ao quadro 0 do Repouso): abre a boca, tranco da cabeca para tras/cima, fecha"""
    w = 1.0 - suave((t - 0.30) / 0.60)
    rh, raiz_h, _ = segurar(0.0, 2.0)
    r = mix(REP0, rh, w)                                             # w=1: pose de segurar; w=0: Repouso
    r.pop("Mandibula", None)
    tr = kf(t, [(0, 0), (0.18, -9), (0.40, -6), (1.0, 0)])
    soma(r, "Pescoco", X_, 0.6 * tr); soma_cab(r, X_, 0.4 * tr)
    r["Mandibula"] = boca_frac(kf(t, [(0, 0.12), (0.12, 0.80), (0.35, 0.80), (0.62, 0.0), (1.0, 0.0)]))
    raiz = V((0, kf(t, [(0, raiz_h.y), (0.30, raiz_h.y + 0.15), (1.0, 0.0)]), 0))
    return r, raiz, {}
CLIPES["SegurarPresa"] = (boca_acompanha(clipe_segurar_presa), 2.0, True, 0.0)
CLIPES["SoltarPresa"] = (boca_acompanha(clipe_soltar_presa), 1.0, False, 0.0)
CLIPES["SegurarPresaAgua"] = (boca_acompanha(clipe_segurar_presa_agua), 2.0, True, 0.0)
EXTRA["SegurarPresa"] = {"de": "MordidaLateralE/D", "para": "SoltarPresa/RolarDaMorte", "obs": "PROTOTIPO do agarrao em terra: segura no lugar (substitui ArrastarPresa)"}
EXTRA["SoltarPresa"] = {"eventos": {"solta": 0.12}, "de": "SegurarPresa", "para": "Repouso"}
EXTRA["SegurarPresaAgua"] = {"de": "BoteAquatico", "para": "RolarDaMorte/NadoParado", "obs": "PROTOTIPO do agarrao na agua"}
PES_CORPO["SegurarPresaAgua"] = 1.0
# 20/11 (usuario): finalizacao do crocodilo = MORDIDA ESMAGADORA. "Nao faz sentido o crocodilo girar": segura o CORPO da
# presa com a mandibula travada e MEXE A BOCA para cravar mais os dentes - 2 re-mordidas (abre um pouco e trava mais fundo,
# cabeca pressionando para baixo/frente com uma leve torcao, corpo empurrando para a frente). Corpo firme nas 4 patas, sem
# sacudir/girar o corpo. Parte e termina no quadro 0 do SegurarPresa. So animacao: dano/desfecho sao do jogo.
def clipe_mordida_esmagadora(t):
    r, raiz0, pes = segurar(0.0, 2.0)
    r.pop("Mandibula", None)
    def ciclo(t0):
        x = t - t0
        abre = kf(x, [(0, 0), (0.12, 1), (0.20, 1), (0.30, 0), (0.9, 0)])            # reabre um pouco a boca
        crava = kf(x, [(0, 0), (0.22, 0), (0.34, 1), (0.55, 0.85), (0.75, 0)])      # trava mais fundo e pressiona
        return abre, crava
    a1, c1 = ciclo(0.15); a2, c2 = ciclo(0.90)
    abre, crava = a1 + a2, c1 + c2
    torc = 3.0 * c1 - 3.0 * c2                                                       # torce para um lado e depois para o outro
    baixa = kf(t, [(0, 0), (0.15, 1), (1.62, 1), (1.8, 0)])                          # r2: abaixa a cabeca ATE O CORPO da presa caida
    soma(r, "Pescoco", X_, 7.0 * baixa); soma(r, "Pescoco2", X_, 3.0 * baixa); soma_cab(r, X_, 3.0 * baixa)   # (no Studio os dentes ficavam 1,4 acima)
    soma(r, "Pescoco", X_, 3.5 * crava - 1.5 * abre); soma_cab(r, X_, 2.5 * crava - 1.0 * abre)
    soma(r, "Pescoco", Z_, 0.6 * torc); soma(r, "Pescoco2", Z_, 0.3 * torc); soma_cab(r, Z_, 0.4 * torc)
    soma(r, "Coluna2", X_, -1.0 * crava)                                             # o tronco acompanha o empurrao
    r["Mandibula"] = boca_frac(max(0.0, 0.12 + 0.30 * abre - 0.12 * crava))
    raiz = V((0, raiz0.y - 0.15 * crava, 0))                                         # empurra o corpo para a frente (-Y)
    return r, raiz, pes
CLIPES["MordidaEsmagadora"] = (boca_acompanha(clipe_mordida_esmagadora), 1.8, False, 0.0)
EXTRA["MordidaEsmagadora"] = {"eventos": {"crava1": 0.49, "crava2": 1.24}, "de": "SegurarPresa", "para": "SegurarPresa/SoltarPresa",
                              "obs": "finalizacao (usuario 20/11): mexe a boca para cravar os dentes; corpo firme, sem girar"}
# 20/11 ENCAIXE REAL DA PRESA (usuario: "agarre o alvo na boca, simetricamente, o corpo encaixe certinho; se nao couber,
# so morde"). A boca precisa FECHAR ATE A ESPESSURA da presa, nao fechar 100% atravessando o corpo. Para isso cada pose de
# segurar sai em 2 versoes iguais no corpo e diferentes so na abertura base da mandibula: _Boca0 (alfa 0 = fechada) e _Boca1
# (alfa = ALFA_MAX, a abertura maxima do rig). O jogo toca as duas no MESMO prioridade com pesos (1-w, w): a mandibula fica
# em alfa = w * ALFA_MAX (abertura medida por scripts/medir_boca.py para a espessura da presa) e o corpo nao muda.
# A modulacao propria de cada clipe (reajuste do SegurarPresa; re-mordidas) e somada IGUAL nas duas -> continua no blend.
# Nas cravadas a boca fecha no maximo 1,5 graus alem do contato (os dentes afundam um pouco no corpo, nao atravessam).
ALFA_MAX = math.degrees(math.radians(ABRE_MAX) - FECHADA)               # 25,57 graus da fechada a abertura maxima
def _boca_base(fn, alfa, delta):
    def f(t):
        r, raiz, pes = fn(t)
        r["Mandibula"] = [(X_, FECHADA + math.radians(alfa) + delta(t))]
        return r, raiz, pes
    return f
_RANGE = math.radians(ABRE_MAX) - FECHADA
def _delta_segurar(T):
    return lambda t: 0.25 * _RANGE * math.exp(-((t - 0.78 * T) / (0.05 * T)) ** 2)   # reajuste (abre um pouco e trava)
def _delta_esmagar(t):
    a1 = kf(t - 0.15, [(0, 0), (0.12, 1), (0.20, 1), (0.30, 0), (0.9, 0)]); a2 = kf(t - 0.90, [(0, 0), (0.12, 1), (0.20, 1), (0.30, 0), (0.9, 0)])
    c1 = kf(t - 0.15, [(0, 0), (0.22, 0), (0.34, 1), (0.55, 0.85), (0.75, 0)]); c2 = kf(t - 0.90, [(0, 0), (0.22, 0), (0.34, 1), (0.55, 0.85), (0.75, 0)])
    return math.radians(6.0) * (a1 + a2) - math.radians(1.5) * (c1 + c2)       # re-mordida: abre 6 graus e crava 1,5 alem do contato
def _segurar_corpo(T, agua=False):
    return lambda t: segurar(t, T, agua)
for _sufixo, _alfa in (("_Boca0", 0.0), ("_Boca1", ALFA_MAX)):
    CLIPES["SegurarPresa" + _sufixo] = (boca_acompanha(_boca_base(_segurar_corpo(2.0), _alfa, _delta_segurar(2.0))), 2.0, True, 0.0)
    CLIPES["SegurarPresaAgua" + _sufixo] = (boca_acompanha(_boca_base(_segurar_corpo(2.0, True), _alfa, _delta_segurar(2.0))), 2.0, True, 0.0)
    CLIPES["MordidaEsmagadora" + _sufixo] = (boca_acompanha(_boca_base(clipe_mordida_esmagadora, _alfa, _delta_esmagar)), 1.8, False, 0.0)
    PES_CORPO["SegurarPresaAgua" + _sufixo] = 1.0
    EXTRA["MordidaEsmagadora" + _sufixo] = {"eventos": {"crava1": 0.49, "crava2": 1.24}, "alfa_base_graus": round(_alfa, 2),
                                            "obs": "par de encaixe (_Boca0/_Boca1): o jogo mistura pelos pesos para a abertura da presa"}
    EXTRA["SegurarPresa" + _sufixo] = {"alfa_base_graus": round(_alfa, 2), "obs": "par de encaixe"}
    EXTRA["SegurarPresaAgua" + _sufixo] = {"alfa_base_graus": round(_alfa, 2), "obs": "par de encaixe"}
# 20/11 MORDIDA DE LADO (usuario: "Mordida de lado"): presa no chao/caida. Como o crocodilo real, abaixa a cabeca e a GIRA
# ~70 graus para o lado (rolagem no pescoco e cabeca): a boca abre na HORIZONTAL rente ao chao, a arcada de baixo nao
# precisa passar por baixo da presa. lado +1 = gira para a esquerda (+X), -1 = direita. Mesmo par _Boca0/_Boca1 de encaixe.
LADO_ROLA = (25.0, 27.0, 27.0)                                           # Pescoco, Pescoco2, Cabeca (graus de rolagem)
LADO_DESCE = (14.0, 8.0, 6.0)                                            # arfagem para baixo nos mesmos ossos
LADO_K_SEGURAR, LADO_K_ESMAGAR = 0.45, 0.5                               # r2: k=1 enfiava o focinho 1,4 no chao (medido)
def _lado(r, lado, k_desce=1.0):
    soma(r, "Pescoco", X_, LADO_DESCE[0] * k_desce); soma(r, "Pescoco2", X_, LADO_DESCE[1] * k_desce); soma_cab(r, X_, LADO_DESCE[2] * k_desce)
    soma(r, "Pescoco", Y_, LADO_ROLA[0] * lado); soma(r, "Pescoco2", Y_, LADO_ROLA[1] * lado); soma_cab(r, Y_, LADO_ROLA[2] * lado)
    soma(r, "Coluna2", X_, 3.0 * k_desce); soma(r, "Coluna1", X_, 1.5 * k_desce)          # o tronco da frente acompanha
def _segurar_lado(lado):
    def f(t):
        r, raiz, pes = segurar(t, 2.0); _lado(r, lado, LADO_K_SEGURAR)
        return r, V((raiz.x, raiz.y, raiz.z - 0.25)), pes                 # agacha um pouco (patas no chao pelo IK)
    return f
def _esmagar_lado(lado):
    def f(t):
        r, raiz, pes = clipe_mordida_esmagadora(t); _lado(r, lado, LADO_K_ESMAGAR)  # a Esmagadora ja abaixa a cabeca 13 graus
        return r, V((raiz.x, raiz.y, raiz.z - 0.25)), pes
    return f
for _ld, _ln in ((1, "E"), (-1, "D")):
    for _sufixo, _alfa in (("_Boca0", 0.0), ("_Boca1", ALFA_MAX)):
        CLIPES["SegurarLado" + _ln + _sufixo] = (boca_acompanha(_boca_base(_segurar_lado(_ld), _alfa, _delta_segurar(2.0))), 2.0, True, 0.0)
        CLIPES["EsmagarLado" + _ln + _sufixo] = (boca_acompanha(_boca_base(_esmagar_lado(_ld), _alfa, _delta_esmagar)), 1.8, False, 0.0)
        EXTRA["SegurarLado" + _ln + _sufixo] = {"alfa_base_graus": round(_alfa, 2), "lado": _ln, "obs": "mordida de lado (presa no chao), par de encaixe"}
        EXTRA["EsmagarLado" + _ln + _sufixo] = {"eventos": {"crava1": 0.49, "crava2": 1.24}, "alfa_base_graus": round(_alfa, 2), "lado": _ln,
                                                "obs": "Mordida esmagadora de lado, par de encaixe"}
# 20/11 ARREMESSAR PRESA (usuario: "jogar a criatura presa mais pra longe"; "Arma e chicoteia"; corpo gira so ~6 graus no
# jogo). Parte do quadro 0 do SegurarPresa com a presa no vao: ARMA (cabeca ~15 graus para o lado oposto, focinho um pouco
# baixo), CHICOTEIA ~35 graus para o lado do arremesso erguendo o focinho, SOLTA no evento "solta" (boca abre alem do
# encaixe), volta ao Repouso. Tronco da frente e cauda acompanham (cauda contrapesa). lado +1 = arremessa para a esquerda
# (no Blender; ver a nota do sinal abaixo). Mesmo par _Boca0/_Boca1: a boca fica na abertura da presa ate soltar.
ARR_T, ARR_SOLTA = 1.0, 0.44
def _arremessar(lado):
    def f(t):
        rh, raiz_h, _ = segurar(0.0, 2.0)
        w = 1.0 - suave((t - 0.52) / 0.45)                                   # pose de segurar -> Repouso depois da soltura
        r = mix(REP0, rh, w); r.pop("Mandibula", None)
        g = kf(t, [(0, 0), (0.28, -15), (0.36, -8), (0.47, 35), (0.58, 30), (0.98, 0)]) * lado
        erg = kf(t, [(0, 0), (0.28, 3), (0.40, -4), (0.50, -9), (0.70, -4), (0.98, 0)])   # + baixa / - ergue o focinho
        soma(r, "Pescoco", Z_, 0.55 * g); soma(r, "Pescoco2", Z_, 0.25 * g); soma_cab(r, Z_, 0.40 * g)
        soma(r, "Coluna2", Z_, 0.15 * g); soma(r, "Coluna1", Z_, 0.06 * g)
        soma(r, "Pescoco", X_, 0.6 * erg); soma(r, "Pescoco2", X_, 0.2 * erg); soma_cab(r, X_, 0.4 * erg)
        for i, nm in enumerate(CAUDA): soma(r, nm, Z_, -0.12 * (i / 7) * g)   # cauda contrapesa a chicotada
        raiz = V((0, raiz_h.y * w, 0))
        return r, raiz, {}
    return f
def _delta_arremessar(t):                                                    # abre 12 graus alem do encaixe ao soltar e fecha
    return math.radians(12.0) * kf(t, [(0, 0), (ARR_SOLTA - 0.02, 0), (ARR_SOLTA + 0.08, 1), (0.70, 0.8), (0.95, 0)])
# Medido em Play (20/11): com lado +1 no Blender a chicotada levava a boca a -X LOCAL DO JOGO (convencao giro180y). O nome
# segue o JOGO (como SegurarLadoE = boca em +X): ArremessarPresaE = chicoteia e lanca para +X no jogo -> lado -1 aqui.
for _ld, _ln in ((-1, "E"), (1, "D")):
    for _sufixo, _alfa in (("_Boca0", 0.0), ("_Boca1", ALFA_MAX)):
        CLIPES["ArremessarPresa" + _ln + _sufixo] = (boca_acompanha(_boca_base(_arremessar(_ld), _alfa, _delta_arremessar)), ARR_T, False, 0.0)
        EXTRA["ArremessarPresa" + _ln + _sufixo] = {"eventos": {"solta": ARR_SOLTA}, "alfa_base_graus": round(_alfa, 2), "lado": _ln,
                                                    "de": "SegurarPresa/SegurarLado", "para": "Repouso",
                                                    "obs": "arremesso (usuario 20/11): arma e chicoteia de lado; par de encaixe; o jogo gira o corpo ~6 graus"}
# ================================================================== Poderes P4 (16/11): Giro de Emboscada (PROTOTIPO)
# Saida da agua com impulso da cauda ate a pose de giro do RolarDaMorte r2, e pouso com peso em terra. O voo, a rotacao
# no eixo longo (RolarDaMorte em laco) e a distancia sao do jogo. So animacao: dano/derrubar/janela sao do criador.
def _rolar0():
    r = {}
    for i, nm in enumerate(CAUDA): r[nm] = [(Z_, math.radians(3.5 + 1.5 * (i / 7)))]
    r["Pelve"] = [(Z_, math.radians(-6.0))]; r["Coluna1"] = [(Z_, math.radians(3.0))]
    r["Mandibula"] = boca_frac(0.0)
    return r
def _pes_mix(pa, pb, k, k_ang=None):
    k_ang = k if k_ang is None else k_ang
    out = {}
    for kk in PATAS:
        a = pa.get(kk, (V((0, 0, 0)), 0.0)); b = pb.get(kk, (V((0, 0, 0)), 0.0))
        out[kk] = (a[0].lerp(b[0], k), a[1] + (b[1] - a[1]) * k_ang)
    return out
def clipe_giro_saida(t):
    """sai da agua (0,6 s): afunda o nariz e arma a cauda -> chicotada da cauda (impulso) com o nariz subindo -> chega na
    pose de giro (patas coladas, cauda dobrada) do RolarDaMorte. Evento impulso no pico da chicotada."""
    r = {}; nado_corpo(r, t, 1.2, 4.0, 10.0, 0.0, 2.0)
    arma = suave(t / 0.22) * (1 - suave((t - 0.22) / 0.10))
    chic = math.sin(math.pi * max(0.0, min(1.0, (t - 0.18) / 0.30)))
    for i, nm in enumerate(CAUDA):
        k = i / 7
        r[nm] = r.get(nm, []) + [(Z_, math.radians(-16.0 * arma * k + 38.0 * chic * (0.35 + 0.65 * k) * math.sin(math.pi * k + 0.5)))]
    r["Raiz"] = [(X_, math.radians(8.0 * arma - 16.0 * chic))]
    soma(r, "Pescoco", X_, -6.0 * chic); r["Mandibula"] = boca_frac(0.0)
    w = suave((t - 0.38) / 0.22)                                       # ultimos 0,22 s: entra na pose de giro
    r = mix(r, _rolar0(), w)
    pes = _pes_mix(pes_boiando(), pes_recolhidos(), suave(t / 0.35))
    return r, V((0, 0, -0.25 * arma)), pes
def clipe_giro_pouso(t):
    """pouso com peso (1,0 s) a partir da pose de giro: patas abrem e plantam na hora do impacto, o corpo afunda nas patas
    (compressao) e volta, cabeca e cauda batem depois do corpo (atraso), termina no quadro 0 do Repouso."""
    k = suave(t / 0.14)                                                # patas saem da pose de giro e plantam
    comp = kf(t, [(0, 0), (0.08, 1.0), (0.22, 0.75), (0.55, 0.1), (1.0, 0)])
    r = mix(_rolar0(), REP0, suave(t / 0.30))
    soma(r, "Pescoco", X_, 9.0 * kf(t, [(0, 0), (0.12, 1.0), (0.35, -0.3), (0.7, 0.0), (1.0, 0)]))
    soma_cab(r, X_, 5.0 * kf(t, [(0, 0), (0.16, 1.0), (0.4, -0.2), (1.0, 0)]))
    for i, nm in enumerate(CAUDA):
        soma(r, nm, X_, 5.0 * (i / 7) * kf(t, [(0, 0), (0.10 + 0.04 * i / 7, 0), (0.22 + 0.06 * i / 7, 1.0), (0.6, 0.0), (1.0, 0)]))
    soma(r, "Coluna1", X_, 2.5 * comp); soma(r, "Coluna2", X_, -2.0 * comp)
    pes = _pes_mix(pes_recolhidos(), {}, k, suave(t / 0.07))       # dedos abrem antes de tocar (nao furam o chao)
    return r, V((0, 0, -0.22 * comp)), pes
# 20/11 EMBOSCADA SEM GIRO (usuario: "tire o giro, deixe somente emboscada, nao quero que o crocodilo gire"; "Bote
# saltando"): explode para fora da agua com o CORPO RETO e a boca abrindo, salto curto e baixo (o jogo move o modelo),
# patas da frente esticadas para a frente e traseiras para tras, cauda reta como leme; pouso com peso e a boca FECHA DE
# ESTALO no impacto (a mordida). Substitui GiroSaida + RolarDaMorte + GiroPouso na Emboscada.
def pes_salto():
    """no ar: dianteiras esticadas para a frente (alcancando a presa), traseiras para tras (acabaram de empurrar)"""
    return {k: ((V((0.25 * sx, -1.10, 1.05)) if par == "dian" else V((-0.10 * sx, 2.30, 0.95))), (55.0 if par == "dian" else 125.0))
            for k, (par, sx, f_) in PATAS.items()}
def _voo0(t=0.0):
    r = {}
    for i, nm in enumerate(CAUDA):                                       # cauda quase reta, leme com leve ondulacao
        r[nm] = [(Z_, math.radians(3.0 * (i / 7) * math.sin(2 * math.pi * (t / 0.5) - i * 0.5))), (X_, math.radians(1.2 * (i / 7)))]
    r["Raiz"] = [(X_, math.radians(-7.0))]                              # nariz um pouco para cima (subindo do salto)
    soma(r, "Pescoco", X_, -5.0); soma_cab(r, X_, -3.0)
    r["Mandibula"] = boca_frac(0.9)
    return r
def clipe_emboscada_saida(t):
    """sai da agua (0,6 s): afunda o nariz e arma a cauda -> chicotada da cauda (impulso) com o nariz subindo -> corpo
    reto, boca abrindo, patas indo para a pose de salto. Evento impulso no pico da chicotada (o jogo lanca o corpo)."""
    r = {}; nado_corpo(r, t, 1.2, 4.0, 10.0, 0.0, 2.0)
    arma = suave(t / 0.22) * (1 - suave((t - 0.22) / 0.10))
    chic = math.sin(math.pi * max(0.0, min(1.0, (t - 0.18) / 0.30)))
    for i, nm in enumerate(CAUDA):
        k = i / 7
        r[nm] = r.get(nm, []) + [(Z_, math.radians(-16.0 * arma * k + 30.0 * chic * (0.35 + 0.65 * k) * math.sin(math.pi * k + 0.5)))]
    r["Raiz"] = [(X_, math.radians(8.0 * arma - 14.0 * chic))]
    soma(r, "Pescoco", X_, 4.0 * arma - 6.0 * chic)
    r["Mandibula"] = boca_frac(0.9 * suave((t - 0.25) / 0.25))
    w = suave((t - 0.38) / 0.22)                                        # ultimos 0,22 s: entra na pose de voo (reta)
    r = mix(r, _voo0(0.0), w)
    pes = _pes_mix(pes_boiando(), pes_salto(), suave((t - 0.15) / 0.35))
    return r, V((0, 0, -0.25 * arma)), pes
def clipe_emboscada_voo(t):
    """no ar (laco 0,5 s): corpo reto, boca aberta, patas de salto, cauda como leme"""
    return _voo0(t), V((0, 0, 0)), pes_salto()
def clipe_emboscada_pouso(t):
    """pouso (1,0 s): boca FECHA DE ESTALO no impacto (mordida, evento morde 0,06), patas plantam, corpo comprime nas
    patas e volta; cabeca e cauda batem depois do corpo; termina no quadro 0 do Repouso."""
    k = suave(t / 0.14)
    comp = kf(t, [(0, 0), (0.08, 1.0), (0.22, 0.75), (0.55, 0.1), (1.0, 0)])
    r = mix(_voo0(0.0), REP0, suave(t / 0.30)); r.pop("Mandibula", None)
    soma(r, "Pescoco", X_, 9.0 * kf(t, [(0, 0), (0.12, 1.0), (0.35, -0.3), (0.7, 0.0), (1.0, 0)]))
    soma_cab(r, X_, 5.0 * kf(t, [(0, 0), (0.16, 1.0), (0.4, -0.2), (1.0, 0)]))
    for i, nm in enumerate(CAUDA):
        soma(r, nm, X_, 5.0 * (i / 7) * kf(t, [(0, 0), (0.10 + 0.04 * i / 7, 0), (0.22 + 0.06 * i / 7, 1.0), (0.6, 0.0), (1.0, 0)]))
    soma(r, "Coluna1", X_, 2.5 * comp); soma(r, "Coluna2", X_, -2.0 * comp)
    r["Mandibula"] = boca_frac(kf(t, [(0, 0.9), (0.06, 0.0), (0.30, 0.05), (1.0, 0.0)]))     # estalo da mordida
    pes = _pes_mix(pes_salto(), {}, k, suave(t / 0.07))
    return r, V((0, 0, -0.22 * comp)), pes
CLIPES["EmboscadaSaida"] = (boca_acompanha(clipe_emboscada_saida), 0.6, False, 0.0)
CLIPES["EmboscadaVoo"] = (boca_acompanha(clipe_emboscada_voo), 0.5, True, 0.0)
CLIPES["EmboscadaPouso"] = (boca_acompanha(clipe_emboscada_pouso), 1.0, False, 0.0)
EXTRA["EmboscadaSaida"] = {"eventos": {"impulso": 0.33}, "de": "Espreita/NadoParado", "para": "EmboscadaVoo", "obs": "Emboscada sem giro (usuario 20/11): sai reto, boca abrindo"}
EXTRA["EmboscadaVoo"] = {"de": "EmboscadaSaida", "para": "EmboscadaPouso", "obs": "no ar: corpo reto, boca aberta (o jogo move o corpo em arco baixo)"}
EXTRA["EmboscadaPouso"] = {"eventos": {"morde": 0.06}, "de": "EmboscadaVoo", "para": "Repouso", "obs": "pouso com peso; a boca fecha de estalo (mordida) no impacto"}
CLIPES["GiroSaida"] = (boca_acompanha(clipe_giro_saida), 0.6, False, 0.0)
CLIPES["GiroPouso"] = (boca_acompanha(clipe_giro_pouso), 1.0, False, 0.0)
EXTRA["GiroSaida"] = {"eventos": {"impulso": 0.33}, "de": "Espreita/NadoParado", "para": "RolarDaMorte (laco, no ar)", "obs": "PROTOTIPO Giro de Emboscada: voo e rotacao do jogo"}
EXTRA["GiroPouso"] = {"eventos": {"impacto": 0.06}, "de": "RolarDaMorte (fim da volta)", "para": "Repouso", "obs": "PROTOTIPO Giro de Emboscada: pouso em terra com peso"}
PES_CORPO["GiroSaida"] = 1.0
# ================================================================== Lote 4: montaria (so apresentacao; o cavaleiro e demonstracao separada)
BAIXA_MONT = 0.20                                                  # baixa a postura para receber o peso (patas plantadas)
def montaria(t, baixa, rola, olha, amortece, lado=1.0):
    """corpo estavel: baixa nas patas, rola de leve para o lado do apoio (lado = +1: esquerdo/+X; -1: direito/-X), cabeca
    acompanha o cavaleiro; cauda parada (contrapeso); termina no quadro 0 do Repouso"""
    r = mix(REP0, {}, 0.0)
    soma(r, "Pescoco", Z_, 4.0 * olha * lado); soma_cab(r, Z_, 6.0 * olha * lado); soma(r, "Pescoco", X_, 1.5 * olha)
    for i, nm in enumerate(CAUDA): soma(r, nm, Z_, -1.0 * olha * lado * (i / 7))
    r["Raiz"] = [(Y_, math.radians(1.5 * rola * lado))]
    soma(r, "Coluna1", X_, -0.5 * amortece)                       # dorso cede atras (frente nao afunda o cotovelo)
    return r, V((0, 0, -BAIXA_MONT * baixa - 0.03 * amortece)), {}
def clipe_montar(t, lado=1.0):
    baixa = kf(t, [(0, 0), (0.7, 1), (3.0, 1), (3.75, 0)]); rola = kf(t, [(1.0, 0), (1.5, 1), (2.4, 1), (2.8, 0)])
    olha = kf(t, [(0.1, 0), (0.7, 1), (1.9, 1), (2.9, 0)]); amort = kf(t, [(2.75, 0), (2.95, 1), (3.3, 0)])
    return montaria(t, baixa, rola, olha, amort, lado)
def clipe_desmontar(t, lado=1.0):
    baixa = kf(t, [(0, 0), (0.6, 1), (2.8, 1), (3.5, 0)]); rola = kf(t, [(0.8, 0), (1.4, 1), (2.3, 1), (2.7, 0)])
    olha = kf(t, [(0.3, 0), (1.0, 1), (2.5, 1), (3.2, 0)]); amort = kf(t, [(2.3, 0), (2.5, -0.5), (2.8, 0)])   # alivio do peso ao soltar
    return montaria(t, baixa, rola, olha, amort, lado)
# Lote 5: subida e descida pelos DOIS lados (decisao do usuario 05/11). Montar/Desmontar = lado esquerdo (+X), sem mudanca.
def clipe_montar_d(t): return clipe_montar(t, -1.0)
def clipe_desmontar_d(t): return clipe_desmontar(t, -1.0)
for nome_, fn_, dur_, ext_ in (
        ("Montar", clipe_montar, 4.0, {"eventos": {"maos_no_ombro": 1.0, "pe_no_cotovelo_E": 1.4, "pe_atras_do_cotovelo_D": 1.85, "perna_sobre_o_dorso": 2.4, "sentado": 3.1},
                                       "de": "Repouso", "para": "Repouso (montado)", "lado_do_teste": "esquerdo (+X)", "obs": "eventos = demonstracao do cavaleiro de teste; sem regra de jogo"}),
        ("Desmontar", clipe_desmontar, 3.6, {"eventos": {"maos_na_sela": 0.7, "perna_sobre_o_dorso": 1.1, "solta": 2.15, "pes_no_chao": 2.5},
                                             "de": "Repouso (montado)", "para": "Repouso", "lado_do_teste": "esquerdo (+X)", "obs": "eventos = demonstracao do cavaleiro de teste; sem regra de jogo"}),
        ("MontarDireita", clipe_montar_d, 4.0, {"eventos": {"maos_no_ombro": 1.0, "pe_no_cotovelo_D": 1.4, "pe_atras_do_cotovelo_E": 1.85, "perna_sobre_o_dorso": 2.4, "sentado": 3.1},
                                                "de": "Repouso", "para": "Repouso (montado)", "lado": "direito (-X)", "espelho_de": "Montar", "obs": "eventos = demonstracao do cavaleiro de teste"}),
        ("DesmontarDireita", clipe_desmontar_d, 3.6, {"eventos": {"maos_na_sela": 0.7, "perna_sobre_o_dorso": 1.1, "solta": 2.15, "pes_no_chao": 2.5},
                                                      "de": "Repouso (montado)", "para": "Repouso", "lado": "direito (-X)", "espelho_de": "Desmontar", "obs": "eventos = demonstracao do cavaleiro de teste"})):
    CLIPES[nome_] = (boca_acompanha(fn_), dur_, False, 0.0); EXTRA[nome_] = ext_
QUAIS = A[1].split(",") if len(A) > 1 else list(CLIPES)

# ------------------------------------------------------------------ mordida rigida (correcao 04/11)
RH, RJ = BD["Cabeca"].matrix_local.copy(), BD["Mandibula"].matrix_local.copy()
def mandibula_segue_cabeca(rots):
    """a Mandibula e filha do Pescoco2: o giro da Cabeca e aplicado tambem a ela, em torno do pivo da CABECA (mordida rigida,
    os dentes nao deslizam nem cruzam com a cabeca girando). A rotacao propria da mandibula (abrir/fechar) vale em relacao a
    cabeca e nunca fecha alem do fechado (FECHADA): antes, em VirarE/D os dentes raspavam 7,3 graus de lado e o queixo
    deslizava 0,65 stud; Arrancada/Mergulho/Mordida fechavam ate 5 graus alem (arcadas cruzando)."""
    ang = sum(a for ax, a in rots.get("Mandibula", [(X_, FECHADA)]) if abs(ax.x) > 0.99)
    if ang < FECHADA:
        PB["Mandibula"].rotation_quaternion = rot_mundo("Mandibula", rots.get("Mandibula", []) + [(X_, FECHADA - ang)])
    Lh = PB["Cabeca"].rotation_quaternion.to_matrix().to_4x4()
    Lj = PB["Mandibula"].rotation_quaternion.to_matrix().to_4x4()
    Gh = RH @ Lh @ RH.inverted(); Lj2 = RJ.inverted() @ Gh @ RJ @ Lj
    PB["Mandibula"].rotation_quaternion = Lj2.to_quaternion(); PB["Mandibula"].location = Lj2.translation
# ------------------------------------------------------------------ Lote R1: cauda arrastando no chao
# Crocodilo real na caminhada alta: a base da cauda sai do chao e a metade de tras vai ENCOSTADA, arrastando (IUCN CSG,
# San Diego Zoo, Londolozi). Antes: a cauda inteira ficava suspensa a ~0,8-1,2 do chao em todos os clipes de terra.
# Aplicado depois da pose de cada quadro: cada osso da cauda (3 a 8) gira em arfagem para levar a pele de baixo da junta
# ate a altura-alvo (Cauda3 a meio caminho, 4 a 8 no chao). k = 0 na agua; nas transicoes terra<->agua acompanha as patas.
RAIO_CAUDA = {"Cauda2": 1.43, "Cauda3": 1.32, "Cauda4": 1.11, "Cauda5": 0.92, "Cauda6": 0.77, "Cauda7": 0.56, "Cauda8": 0.22}  # junta -> pele de baixo (repouso)
if "proporcoes" in arm:   # P1 07/12: cauda mais grossa (medido na malha P1, mesmo metodo que reproduz os valores antigos)
    RAIO_CAUDA = {"Cauda2": 1.96, "Cauda3": 1.75, "Cauda4": 1.38, "Cauda5": 1.06, "Cauda6": 0.84, "Cauda7": 0.58, "Cauda8": 0.22}
PELE_ALVO = {"Cauda3": 0.40, "Cauda4": 0.04, "Cauda5": 0.04, "Cauda6": 0.04, "Cauda7": 0.04, "Cauda8": 0.04}
SEM_CHAO = ("FilhoteBrincar", "FilhoteRolar", "MorteAgua", "Nado", "NadoParado", "CurvaAquaticaEsquerda", "CurvaAquaticaDireita", "Mergulho", "Emersao", "CurvaLentaEsquerda", "CurvaLentaDireita", "Espreita", "AproximacaoSubmersa", "BoteAquatico", "RolarDaMorte", "BatidaDeCabeca", "Bramido", "CaudaDeMare", "SegurarPresaAgua", "GiroSaida")
def k_cauda(nome, t):
    if nome in SEM_CHAO: return 0.0
    if nome == "EntradaAgua": return 1.0 - suave((t - 1.0) / 0.8)
    if nome == "SaidaAgua": return suave((t - 0.3) / 0.8)
    return 1.0
def cauda_no_chao(rots, kc):
    bpy.context.view_layer.update()                               # alturas NATURAIS de todas as juntas antes de corrigir
    natural = {nm: (arm.matrix_world @ PB[nm].tail).z - RAIO_CAUDA[nm] for nm in PELE_ALVO}
    for nm, z_pele in PELE_ALVO.items():
        par = BD[nm].parent.name
        alvo = natural[nm] + (z_pele - natural[nm]) * kc          # k sobre a pose natural (nao acumula pela cadeia)
        for _ in range(4):
            bpy.context.view_layer.update()
            h = arm.matrix_world @ PB[nm].head; tl = arm.matrix_world @ PB[nm].tail
            atual = tl.z - RAIO_CAUDA[nm]
            if abs(alvo - atual) < 0.004: break
            d = tl - h; dh = math.hypot(d.x, d.y)
            if dh < 1e-4: break
            # giro no plano vertical do proprio osso: eixo horizontal perpendicular a ele (com a cauda balancando de lado,
            # o X do mundo inclinava o osso e a ponta descia demais), levado para os eixos de repouso que rot_mundo usa
            w = V((d.x, d.y, 0)).normalized().cross(V((0, 0, 1)))
            Pp = (PB[par].matrix @ BD[par].matrix_local.inverted()).to_3x3()
            eixo = (Pp.inverted() @ w).normalized()
            fi = math.atan2(d.z, dh); zt = alvo + RAIO_CAUDA[nm] - h.z
            a = math.asin(max(-1.0, min(1.0, zt / math.hypot(dh, d.z)))) - fi
            rots[nm] = list(rots.get(nm, [])) + [(eixo, a)]
            PB[nm].rotation_quaternion = rot_mundo(nm, rots[nm])
# ================================================================== Olhos (O1, 17/11): so com o rig CR_Crocodilo_Rig_Olhos
# Os clipes de corpo NAO gravam os ossos de olho (o jogo controla olhar/piscada por script e por estes clipes curtos,
# tocados por cima). Os clipes de olho gravam SO os ossos de olho. Fechar = PalpebraSup -22 e PalpebraInf +17 no X do osso.
OSSOS_OLHO = [n + s for n in ("Olho", "PalpebraSup", "PalpebraInf") for s in ("E", "D")] if "OlhoE" in BD else []
CLIPES_OLHO = set()
if OSSOS_OLHO:
    FECHA_SUP, FECHA_INF = -22.0, 17.0
    def _palp(f_sup, f_inf):
        r = {}
        for s_ in "ED":
            r["PalpebraSup" + s_] = [(BD["PalpebraSup" + s_].matrix_local.col[0].xyz.normalized(), math.radians(FECHA_SUP * f_sup))]
            r["PalpebraInf" + s_] = [(BD["PalpebraInf" + s_].matrix_local.col[0].xyz.normalized(), math.radians(FECHA_INF * f_inf))]
        return r
    def clipe_piscar(t):
        """piscada (0,30 s): fecha rapido (0,08), segura 0,03, abre mais devagar; a de baixo sobe menos e um pouco depois"""
        f = kf(t, [(0, 0), (0.08, 1.0), (0.11, 1.0), (0.30, 0)])
        g = kf(t, [(0, 0), (0.10, 1.0), (0.13, 1.0), (0.30, 0)])
        return _palp(f, g), V((0, 0, 0)), {}
    def clipe_piscar_lento(t):
        """piscada pesada (0,7 s): descanso/sonolencia, desce devagar e volta devagar"""
        f = kf(t, [(0, 0), (0.25, 1.0), (0.40, 1.0), (0.70, 0)])
        return _palp(f, f * 0.9), V((0, 0, 0)), {}
    def clipe_fechar_agua(t):
        """entrar na agua (0,8 s): fecha rapido ao tocar a agua, segura, reabre ja submerso"""
        f = kf(t, [(0, 0), (0.07, 1.0), (0.45, 1.0), (0.80, 0)])
        return _palp(f, f), V((0, 0, 0)), {}
    for _n, _fn, _d, _ev in (("Piscar", clipe_piscar, 0.30, {"fechado": 0.08, "aberto": 0.30}),
                             ("PiscarLento", clipe_piscar_lento, 0.70, {"fechado": 0.25, "aberto": 0.70}),
                             ("FecharOlhosAgua", clipe_fechar_agua, 0.80, {"fechado": 0.07, "abre": 0.45})):
        CLIPES[_n] = (_fn, _d, False, 0.0); CLIPES_OLHO.add(_n)
        EXTRA[_n] = {"eventos": _ev, "obs": "SO OLHOS (O1): tocar por cima dos clipes de corpo; prioridade Action"}
        if _n not in QUAIS and (not A[1:] or _n in A[1].split(",")): QUAIS.append(_n)
PERNAS_TRAVADAS = ("RolarDaMorte",)
PERNAS_INTERP = {"MorteTerra": (0.75, 1.2), "MorteAgua": (0.35, 1.7)}   # nome -> (t0, duracao) da troca direta das pernas
OSSOS_PERNA = [n + s for n in ("Braco", "Antebraco", "Mao", "Coxa", "Canela", "Pe") for s in ("E", "D")]
# 09/12 lote Acabamento: deitado com as patas ESPARRAMADAS (cotovelo e joelho baixos, pe plano virado para fora). O IK com polo
# mantem cotovelo/joelho altos; aqui a direcao de cada osso e dada (fora, frente-/tras+, cima) e misturada por pata no tempo.
DIR_DEIT = {"Mao": (("Braco", (1.6, 0.75, -1.42)), ("Antebraco", (0.75, -0.85, -0.25)), ("Mao", 35.0)),
            "Pe": (("Coxa", (1.3, -0.55, -0.95)), ("Canela", (0.55, 0.95, -0.60)), ("Pe", 35.0))}
ESPARRAMA = {"DescansoDeitado": None, "DeitadoBocaAberta": None,       # None = sempre; senao t0 por pata (dur) e sentido
             "Deitar": ({"MaoD": 0.75, "MaoE": 0.90, "PeE": 1.05, "PeD": 1.20}, 0.75, 1),
             "Levantar": ({"MaoE": 0.05, "MaoD": 0.20, "PeE": 0.30, "PeD": 0.45}, 0.65, -1)}
def esparramar(nome, quadros):
    cfg = ESPARRAMA[nome]; saida = []
    def w_de(pe, qi):
        if cfg is None: return 1.0
        u = suave((qi / FPS - cfg[0][pe]) / cfg[1]); return u if cfg[2] > 0 else 1.0 - u
    for pb in PB:
        for c in pb.constraints: c.mute = True
    for qi, pose in enumerate(quadros):
        for pb in PB:
            pb.rotation_quaternion = pose[pb.name].to_quaternion(); pb.location = pose[pb.name].translation
        bpy.context.view_layer.update(); nova = {k: m.copy() for k, m in pose.items()}
        mao_w = {k: PB[k].matrix.to_3x3() for k in PATAS}
        for k in PATAS:
            base, lado = k[:-1], k[-1]; sx = PATAS[k][1]; w = w_de(k, qi)
            if w <= 0: continue
            for osso, d in DIR_DEIT[base]:
                pb = PB[osso + lado]; M = pb.matrix.copy()
                if isinstance(d, tuple):
                    atual = (pb.tail - pb.head).normalized(); alvo = V((d[0] * sx, d[1], d[2])).normalized()
                    R = atual.rotation_difference(alvo).to_matrix() @ M.to_3x3()
                else:                                                 # pe plano: orientacao apoiada do quadro, virada para fora
                    R = Matrix.Rotation(math.radians(d) * sx, 3, "Z") @ ROT_PE[k]
                pb.matrix = Matrix.Translation(M.translation) @ R.to_4x4(); bpy.context.view_layer.update()
                nova[pb.name] = arm.convert_space(pose_bone=pb, matrix=pb.matrix, from_space="POSE", to_space="LOCAL").copy()
            for osso, d in DIR_DEIT[base]:
                n = osso + lado; pb = PB[n]
                if isinstance(d, tuple):
                    q = pose[n].to_quaternion().slerp(nova[n].to_quaternion(), w); pb.rotation_quaternion = q
                    nova[n] = Matrix.Translation(pose[n].translation) @ q.to_matrix().to_4x4()
                else:                                                 # pe: mistura no MUNDO (continua plano durante a troca)
                    bpy.context.view_layer.update(); om = PB[DIR_DEIT[base][0][0] + lado]; hw = pb.head.copy(); dz = 0.77 - hw.z
                    dz *= 1.0 if dz > 0 else w                        # pe na altura de apoio (nao fura o chao nem flutua)
                    h_ = V((hw.x - om.head.x, hw.y - om.head.y, 0)); ax_ = h_.cross(V((0, 0, 1))).normalized()
                    M_ = om.matrix.copy(); om.matrix = Matrix.Translation(M_.translation) @ (Matrix.Rotation(math.atan2(dz, h_.length), 3, ax_) @ M_.to_3x3()).to_4x4()
                    bpy.context.view_layer.update()
                    nova[om.name] = arm.convert_space(pose_bone=om, matrix=om.matrix, from_space="POSE", to_space="LOCAL").copy()
                    bpy.context.view_layer.update(); Rw = (Matrix.Rotation(math.radians(d) * sx, 3, "Z") @ ROT_PE[k]).to_quaternion()
                    pb.matrix = Matrix.Translation(pb.matrix.translation) @ mao_w[k].to_quaternion().slerp(Rw, w).to_matrix().to_4x4()
                    bpy.context.view_layer.update()
                    nova[n] = arm.convert_space(pose_bone=pb, matrix=pb.matrix, from_space="POSE", to_space="LOCAL").copy()
        saida.append(nova)
    for pb in PB:
        for c in pb.constraints: c.mute = False
    return saida
ROT_PE = {}
# ------------------------------------------------------------------ amostragem -> FK -> acao + JSON + QA
pes_ponta = {k: BD[k] for k in PATAS}
manifesto = {}
zerar(); bpy.context.view_layer.update()
for _k in PATAS: ROT_PE[_k] = PB[_k].matrix.to_3x3()
for nome in QUAIS:
    fn, dur, loop, vel = CLIPES[nome]
    nq = int(round(dur * FPS)) + (0 if loop else 1)
    quadros = []; erro_ik = 0.0; desliza = 0.0; chao_min = 9.0; prev = None; prev_ap = {}
    for qi in range(nq):
        t = qi / FPS
        zerar(); _res = fn(t); rots, raiz, pes = _res[0], _res[1], _res[2]; info = _res[3] if len(_res) > 3 else None
        PB["Raiz"].location = (rot_mundo("Raiz", []) .to_matrix().inverted() @ BD["Raiz"].matrix_local.to_3x3().inverted() @ raiz)
        for nm, eixos in rots.items(): PB[nm].rotation_quaternion = rot_mundo(nm, eixos)
        mandibula_segue_cabeca(rots)
        kc = k_cauda(nome, t)
        if kc > 0: cauda_no_chao(rots, kc)
        wc = PES_CORPO.get(nome, 0.0)
        if info is not None and "pes_corpo" in info: wc = info["pes_corpo"]
        if wc > 0:                                               # agua: os alvos acompanham o corpo (Raiz arfa/afunda)
            bpy.context.view_layer.update(); Mr = PB["Raiz"].matrix @ BD["Raiz"].matrix_local.inverted()
        for k, d in pes.items():
            ang_p = 0.0; guin = 0.0
            if isinstance(d, tuple): d, ang_p, guin = (d + (0.0,))[:3] if len(d) == 2 else d
            ALVO[k].location = REPOUSO[k] + d
            if wc > 0: ALVO[k].location = ALVO[k].location.lerp(Mr @ ALVO[k].location, wc)
            if ang_p or guin: ALVO[k].rotation_quaternion = Quaternion((0, 0, 1), guin) @ Quaternion((1, 0, 0), math.radians(ang_p)) @ ROT0[k]
        bpy.context.view_layer.update()
        pose = {}
        for pb in PB:
            m = arm.convert_space(pose_bone=pb, matrix=pb.matrix, from_space="POSE", to_space="LOCAL")
            pose[pb.name] = m.copy()
        if nome in PERNAS_TRAVADAS:                               # 15/11 (teste no Studio): no giro do corpo o polo do IK
            if qi == 0: trav = {k: pose[k].copy() for k in OSSOS_PERNA}   # fica no mundo e torcia a pata (BracoE ate 28 graus
            else: pose.update({k: v.copy() for k, v in trav.items()})     # por quadro); pernas presas ao corpo na pose do q0
        for k in PATAS:                                           # QA: punho no alvo; ponta do pe no chao
            e_ = (PB[k].head - ALVO[k].location).length
            if e_ > erro_ik: erro_ik = e_; pior = (k, round((t / dur + PATAS[k][2]) % 1.0, 2), tuple(round(c, 2) for c in (ALVO[k].location - REPOUSO[k])))
            chao_min = min(chao_min, PB[k].tail.z)
        if vel > 0:                                               # pe apoiado: velocidade = -v no jogo (anda para -Y)
            for k, (par, sx, fase) in PATAS.items():
                f = (t / dur + fase) % 1.0; apoio = 0.65 if nome == "Andar" else 0.45
                fp = ((t - 1 / FPS) / dur + fase) % 1.0
                if f < apoio and fp < apoio and fp < f and prev is not None:          # dois quadros seguidos em apoio
                    vy = (PB[k].head.y - prev[k]) * FPS
                    desliza = max(desliza, abs(vy - vel))
        prev = {k: PB[k].head.y for k in PATAS}
        if info is not None:                                      # pe apoiado parado no MUNDO (corpo andando/girando como no jogo)
            for k in PATAS:
                pw = info["T"] @ PB[k].head
                if k in info["apoio"] and wc == 0 and k in prev_ap and prev_ap[k] is not None:
                    desliza = max(desliza, (pw - prev_ap[k]).length * FPS)
                prev_ap[k] = pw if k in info["apoio"] else None
        quadros.append(pose)
    if "proporcoes" in arm and nome in ESPARRAMA: quadros = esparramar(nome, quadros)   # 09/12 lote Acabamento
    if nome in ("FilhoteBrincar", "FilhoteRolar", "FilhoteRabo", "FilhoteChamar"):   # 20/12: o IK com polo no mundo vira a pata num quadro; media movel so nas pernas
        J = {"FilhoteBrincar": 6, "FilhoteRolar": 6}.get(nome, 2); orig = [{b: p_[b].copy() for b in OSSOS_PERNA} for p_ in quadros]
        for qi, pose in enumerate(quadros):
            j = min(J, qi, len(quadros) - 1 - qi)
            for b in OSSOS_PERNA:
                q0 = orig[qi][b].to_quaternion(); ac = Quaternion((0, 0, 0, 0)); lo_ = V((0, 0, 0)); n_ = 0.0
                for k_ in range(-j, j + 1):
                    q = orig[qi + k_][b].to_quaternion(); w_ = j + 1 - abs(k_)
                    if q.dot(q0) < 0: q = -q
                    ac = Quaternion([x + y * w_ for x, y in zip(ac, q)]); lo_ += orig[qi + k_][b].translation * w_; n_ += w_
                pose[b] = Matrix.Translation(lo_ / n_) @ ac.normalized().to_matrix().to_4x4()
    if nome in PERNAS_INTERP:                                     # 11/12 lote Morte: o IK virava a pata num quadro (ate 110 graus);
        t0_, d_ = PERNAS_INTERP[nome]; q0_ = int(round(t0_ * FPS)); Pa, Pz = quadros[q0_], quadros[-1]   # pernas vao da pose em t0
        for qi, pose in enumerate(quadros):                        # a pose final por interpolacao direta (antes de t0 fica o IK)
            if qi < q0_: continue
            w = suave((qi / FPS - t0_) / d_)
            for b in OSSOS_PERNA:
                q = Pa[b].to_quaternion().slerp(Pz[b].to_quaternion(), w)
                pose[b] = Matrix.Translation(Pa[b].translation.lerp(Pz[b].translation, w)) @ q.to_matrix().to_4x4()
    if nome == "EmboscadaSaida":                                  # 09/12 lote Acabamento: com IK, o alvo da mao passava rente ao
        Pn0, Pn1 = quadros[0], quadros[-1]                         # ombro e o braco virava ~175 graus em 1 quadro. As pernas vao da
        for qi, pose in enumerate(quadros):                        # pose inicial a final (iguais as de antes) por interpolacao direta
            w = suave((qi / FPS - 0.12) / 0.42)
            for b in OSSOS_PERNA:
                q = Pn0[b].to_quaternion().slerp(Pn1[b].to_quaternion(), w)
                pose[b] = Matrix.Translation(Pn0[b].translation.lerp(Pn1[b].translation, w)) @ q.to_matrix().to_4x4()
    # grava acao FK (sem restricoes) para revisao no Blender
    act = bpy.data.actions.get("Croc_" + nome) or bpy.data.actions.new("Croc_" + nome)
    act["loop"] = loop; act["velocidade"] = vel
    manifesto[nome] = {"duracao": dur, "loop": loop, "quadros": nq, "velocidade_studs_s": round(vel, 2),
                       "erro_ik_max": round(erro_ik, 4), "desliza_pe_max_studs_s": round(desliza, 3), "ponta_pe_min_z": round(chao_min, 3)}
    print("CLIPE", nome, manifesto[nome], flush=True)
    if erro_ik > 0.02: print("   pior IK:", pior)
    dado = {"nome": "Crocodilo_" + nome, "fps": FPS, "loop": loop, "quadros": nq, "duracao": dur, "velocidade": round(vel, 3), "ossos": {}}
    if nome in EXTRA:
        dado["sincronizacao"] = {k_: v_ for k_, v_ in EXTRA[nome].items()}
        manifesto[nome]["sincronizacao"] = {k_: (v_ if not isinstance(v_, list) else "por quadro no JSON") for k_, v_ in EXTRA[nome].items()}
    for pb in PB:
        if (pb.name in OSSOS_OLHO) != (nome in CLIPES_OLHO): continue      # O1: corpo sem olhos; clipe de olho so olhos
        if nome in CLIPES_OLHO and pb.name.startswith("Olho"): continue   # olhar = script do jogo; piscar so palpebras
        seq = []
        for pose in quadros:
            m = pose[pb.name]; q = m.to_quaternion(); tt = m.translation
            seq += [round(q.x, 5), round(q.y, 5), round(q.z, 5), round(q.w, 5), round(tt.x, 5), round(tt.y, 5), round(tt.z, 5)]
        dado["ossos"][pb.name] = seq
    with open(os.path.join(OUT, "Crocodilo_%s.json" % nome), "w") as fh: json.dump(dado, fh, separators=(",", ":"))
    globals().setdefault("QUADROS", {})[nome] = quadros
# acoes FK assadas (as restricoes ficam desligadas para tocar a acao)
for pb in PB:
    for c in pb.constraints: c.mute = True
if not arm.animation_data: arm.animation_data_create()
for nome, quadros in QUADROS.items():
    act = bpy.data.actions["Croc_" + nome]; arm.animation_data.action = act
    for qi, pose in enumerate(quadros):
        for pb in PB:
            m = pose[pb.name]; pb.rotation_quaternion = m.to_quaternion(); pb.location = m.translation
            pb.keyframe_insert("rotation_quaternion", frame=qi + 1); pb.keyframe_insert("location", frame=qi + 1)
    act.use_fake_user = True
arm.animation_data.action = None; zerar()
for pb in PB:
    for c in pb.constraints: c.mute = False
_mp = os.path.join(OUT, "manifesto_clipes.json")             # mescla: preserva definicoes e medidas extras (ex.: sola L2b)
_ant = json.load(open(_mp, encoding="utf-8")) if os.path.exists(_mp) else {}
for nome, d_ in manifesto.items():
    _ant[nome] = {**{k_: v_ for k_, v_ in _ant.get(nome, {}).items() if k_ not in d_}, **d_}
json.dump(_ant, open(_mp, "w", encoding="utf-8"), indent=1, ensure_ascii=False)
bpy.ops.wm.save_as_mainfile(filepath=os.path.join(os.path.dirname(bpy.data.filepath), "CR_Crocodilo_Anim_P1.blend" if "proporcoes" in arm else "CR_Crocodilo_Anim.blend"))
print("ANIM_OK", list(QUADROS))
