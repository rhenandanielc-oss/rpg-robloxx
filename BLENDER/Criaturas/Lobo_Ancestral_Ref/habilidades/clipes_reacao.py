# Reacao do ALVO ao acerto do Lobo Ancestral (28/11/2026) - decisoes do usuario em DOCS/criaturas/lobo-ancestral.md
# ("Lote de reacao do alvo ao acerto"): so VISUAL (nao interrompe ataque nem movimento), 3 clipes pela DIRECAO do golpe
# (frente, lado E, lado D; Mordida e Garra usam os mesmos), cavaleiro balanca junto (feito no cliente do jogo, nao aqui).
# Carregado por exec() em anim_lobo.py com LOBO_REACAO=1 (clipes aprovados intactos).
#
# No jogo os 3 clipes tocam como PARCIAIS (como Mordida_Andando): so os ossos de REACAO_OSSOS recebem pose; o resto do
# corpo tem peso 0 e segue o que o lobo estiver fazendo (repouso, marcha, golpe). Por isso o "tronco" da reacao fica na
# base do pescoco, na juba do peito e na cauda: o osso Peito e pai das escapulas, e gira-lo moveria as patas dianteiras
# por cima da marcha (as patas deslizariam). Aqui as pernas ficam em NEUTRO; so os ossos da lista se movem.
#
# Principios de canideo atingido (so principios): o golpe empurra a cabeca para longe de onde veio (rapido, ~0,07 s),
# as orelhas colam para tras, os olhos apertam, a boca abre um pouco (ganido) e a cauda encolhe; no rebote a cabeca volta
# e se vira um pouco PARA quem bateu (encara o atacante) antes de assentar. Numeros PROVISORIOS.
RC_DUR = float(os.environ.get("LOBO_RC_DUR", "0.45"))      # duracao total (s)
RC_PICO = float(os.environ.get("LOBO_RC_PICO", "0.07"))    # instante do maior deslocamento (s)
RC_REB = float(os.environ.get("LOBO_RC_REB", "0.22"))      # rebote (s)
RC_AMP = float(os.environ.get("LOBO_RC_AMP", "1.0"))       # escala de amplitude (provisoria)
REACAO_OSSOS = ["Pescoco1", "Pescoco2", "Cabeca", "Mandibula", "OrelhaE", "OrelhaD", "PalpebraE", "PalpebraD",
                "JubaE", "JubaD", "PeloNuca1", "PeloNuca2", "PeloJubaE1", "PeloJubaE2", "PeloJubaD1", "PeloJubaD2",
                "PeloBochechaE", "PeloBochechaD", "JubaPeito"] + list(CAUDA)
# eixos (rot_mundo, graus no mundo em repouso; o lobo olha para -Y, lado E = +X):
#   X+ = cabeca desce/avanca, X- = sobe/recua; Z+ = gira para o lado E; Y- = topo da cabeca inclina para o lado D;
#   cauda: X- = desce (encolhe), Z+ = ponta vai para o lado D
def _escala(d, k):
    return {nm: {e: g * k for e, g in a.items()} for nm, a in d.items()}
def _rc_pose(ossos, palp):
    p = P(ossos=_escala(ossos, RC_AMP))
    for l_ in ("E", "D"): p["ossos"]["Palpebra" + l_] = {"F": palp}
    return p
def _cauda(desce, lado):
    return {nm: {"X": (-desce if i == 0 else -desce * 0.45), "Z": lado * (1.0 if i < 3 else 0.6)} for i, nm in enumerate(CAUDA)}
def _rc_lado(s):
    """s = +1: golpe vindo do lado E (cabeca vai para D); s = -1: golpe do lado D"""
    pico = {"Pescoco1": {"Z": -6 * s, "X": -3}, "Pescoco2": {"Z": -6 * s, "X": -2}, "Cabeca": {"Z": -9 * s, "Y": -5 * s, "X": -3},
            "Mandibula": {"X": 8}, "OrelhaE": {"X": -32}, "OrelhaD": {"X": -32}, "JubaE": {"X": -4}, "JubaD": {"X": -4},
            "PeloNuca1": {"X": -5}, "JubaPeito": {"X": -4}, **_cauda(7, 3 * s)}
    reb = {"Pescoco1": {"Z": 1.5 * s}, "Pescoco2": {"Z": 1.5 * s}, "Cabeca": {"Z": 3.5 * s, "Y": 1.0 * s}, "Mandibula": {"X": 2},
           "OrelhaE": {"X": -16}, "OrelhaD": {"X": -16}, **_cauda(3, 1 * s)}
    return _rc_pose(pico, 0.7), _rc_pose(reb, 0.15)
def _rc_frente():
    pico = {"Pescoco1": {"X": -7}, "Pescoco2": {"X": -5}, "Cabeca": {"X": -8}, "Mandibula": {"X": 8},
            "OrelhaE": {"X": -32}, "OrelhaD": {"X": -32}, "JubaE": {"X": -5}, "JubaD": {"X": -5}, "PeloNuca1": {"X": -6},
            "JubaPeito": {"X": -5}, **_cauda(8, 0)}
    reb = {"Pescoco1": {"X": 2}, "Pescoco2": {"X": 1}, "Cabeca": {"X": 1.5}, "Mandibula": {"X": 2},
           "OrelhaE": {"X": -16}, "OrelhaD": {"X": -16}, **_cauda(3, 0)}
    return _rc_pose(pico, 0.7), _rc_pose(reb, 0.15)
def _rc_clipe(pico, reb):
    seq = chaves([(0.0, NEUTRO, None), (RC_PICO, pico, None), (RC_REB, reb, None), (RC_DUR, NEUTRO, None)])
    def f(t):
        p = seq(t)
        p["ossos"] = {nm: a for nm, a in p["ossos"].items() if nm in REACAO_OSSOS}   # garantia: nada fora da lista
        return p
    return f
_RC_MARC = {"Pico": RC_PICO, "Rebote": RC_REB, "Fim": RC_DUR}
CLIPES["ReacaoFrente"] = (_rc_clipe(*_rc_frente()), RC_DUR, False, 0.0, dict(_RC_MARC))
CLIPES["ReacaoE"] = (_rc_clipe(*_rc_lado(+1)), RC_DUR, False, 0.0, dict(_RC_MARC))
CLIPES["ReacaoD"] = (_rc_clipe(*_rc_lado(-1)), RC_DUR, False, 0.0, dict(_RC_MARC))
