# Comportamentos de vida - LOTE 6 (20/12/2026, lote "Finalizar o Lobo Ancestral"): FILHOTE brincalhao (oficial: "filhotes possuem
# animacoes proprias brincalhonas"). Carregado por anim_lobo.py com LOBO_VIDA=6. Clipes aprovados intactos.
# Principios de filhotes de lobo reais: reverencia de brincar (peito no chao, garupa alta, cauda abanando, olha para o amigo e
# solta para tras), pulinhos com as quatro patas, patada no ar. PerseguirRabo e RolarBarriga sao compostos por compor_filhote.py.
def _jb(t, a, b, r=0.15): return suave((t - a) / r) * (1.0 - suave((t - (b - r)) / r))
def _abana(p, t, w, amp=26, hz=3.4):
    s = math.sin(2 * math.pi * hz * t)
    for i, nm in enumerate(CAUDA):
        k = (i + 1) / NC; somar_ossos(p["ossos"], {nm: {"Z": amp * k * math.sin(2 * math.pi * hz * t - 1.1 * k) * w}})
    somar_ossos(p["ossos"], {"Pelve": {"Z": -5 * s * w}, "Coluna1": {"Z": -2 * s * w}})
_CA = {nm: {"X": (14 if i == 0 else 2.0)} for i, nm in enumerate(CAUDA)}
POSE_CONVITE = P(raiz=(0, 0.30, -1.05, 17.0),
                 ossos={"Pescoco1": {"X": -16}, "Pescoco2": {"X": -10}, "Cabeca": {"X": -14}, "Peito": {"X": -2}, "Mandibula": {"X": 9},
                        "OrelhaE": {"X": 8}, "OrelhaD": {"X": 8}, **_CA},
                 pes={"MaoE": ((0.25, -1.35, 0), -34, 0), "MaoD": ((-0.25, -1.35, 0), -34, 0), "MetatarsoE": ((0, 0.1, 0), 4, 0), "MetatarsoD": ((0, 0.1, 0), 4, 0)})
def clipe_convite(t):
    """3,0 s: baixa o peito com as maos para a frente (0-0,4), garupa alta abanando, inclina a cabeca para os dois lados,
    dois pulinhos curtos da frente (1,3 e 1,9) e levanta (2,5-3,0)"""
    p = chaves([(0.0, NEUTRO, None), (0.4, POSE_CONVITE, {"MaoE": 0.35, "MaoD": 0.35}), (2.5, POSE_CONVITE, None), (3.0, NEUTRO, {"MaoE": 0.3, "MaoD": 0.3})])(t)
    w = _jb(t, 0.3, 2.7, 0.25); _abana(p, t, w)
    inc = _jb(t, 0.5, 1.2, 0.2) - _jb(t, 1.5, 2.3, 0.2)
    somar_ossos(p["ossos"], {"Cabeca": {"Y": 13 * inc, "Z": 8 * inc}, "Mandibula": {"X": 2.5 * math.sin(2 * math.pi * 5 * t) * w}})
    for t0 in (1.3, 1.9):
        u = (t - t0) / 0.28
        if 0 < u < 1:
            h = math.sin(math.pi * u); p["raiz"][2] += 0.28 * h; p["raiz"][3] -= 5 * h
            for k in ("MaoE", "MaoD"):
                b, i_, d_ = p["pes"][k]; p["pes"][k] = (b + V((0, 0, 0.42 * h)), i_ + 14 * h, d_ + 14 * h)
    return p
POSE_AGACHA = P(raiz=(0, 0.05, -0.62, 2.0), ossos={"Pescoco1": {"X": -4}, "Cabeca": {"X": -4}, "OrelhaE": {"X": 8}, "OrelhaD": {"X": 8}, "Mandibula": {"X": 7}, **_CA},
                pes={"MaoE": ((0, 0, 0), -10, 0), "MaoD": ((0, 0, 0), -10, 0), "MetatarsoE": ((0, 0, 0), -12, 0), "MetatarsoD": ((0, 0, 0), -12, 0)})
def clipe_pulinho(t):
    """1,9 s: dois pulos com as quatro patas (filhote animado), cauda abanando; aterrissa macio"""
    ch = chaves([(0.0, NEUTRO, None), (0.25, POSE_AGACHA, None), (0.42, NEUTRO, None), (0.72, NEUTRO, None), (0.90, POSE_AGACHA, None), (1.07, NEUTRO, None),
                 (1.37, NEUTRO, None), (1.55, POSE_AGACHA, None), (1.9, NEUTRO, None)])
    p = ch(t); _abana(p, t, _jb(t, 0.1, 1.85, 0.2), 20, 3.2)
    for n, t0 in enumerate((0.40, 1.05)):
        u = (t - t0) / 0.36
        if 0 < u < 1:
            h = 4 * u * (1 - u); s = 1 if n == 0 else -1
            p["raiz"][2] += 1.15 * h; p["raiz"][3] += -7 * math.cos(math.pi * u); p["raiz"][5] += 7 * s * h
            somar_ossos(p["ossos"], {"Cabeca": {"X": -5 * h, "Y": 8 * s * h}, "Mandibula": {"X": 7 * h}})
            for k in PES:
                b, i_, d_ = p["pes"][k]; fr = k.startswith("Mao")
                p["pes"][k] = (b + V((0, -0.15 * h if fr else 0.2 * h, 1.45 * h)), i_ + (38 if fr else 30) * h, d_ + 22 * h)
    return p
CLIPES.update({"ConviteBrincar": (clipe_convite, 3.0, False, 0.0, {"Baixou": 0.4, "Levanta": 2.5}),
               "PulinhoBrincar": (clipe_pulinho, 1.9, False, 0.0, {"Pulo1": 0.40, "Pulo2": 1.05})})
