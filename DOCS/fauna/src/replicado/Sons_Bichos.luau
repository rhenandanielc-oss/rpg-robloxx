-- Sons_Bichos (27/12): biblioteca dos sons da fauna e do Basilisco. Quem toca: Sons_Bichos_Cliente (so na tela; nenhuma regra muda).
-- Guia do usuario: baixo, calmo, simples, nada escandaloso; um som por acao; passos conforme o chao; pouca voz fora do perigo. Audio: so Pro Sound Effects, da
-- biblioteca gratuita do Roblox. Volumes e tons PROVISORIOS (precisam do ouvido do usuario). Desligar tudo: S.ligado = false.
-- ids = {asset, segundo onde comeca, altura medida}: o volume e igualado pela altura; dur = quando comeca a sumir; entra/sai = subida e descida; abafa/medio = dB
local S = { ligado = true, volume = 1, ganhoMax = 5, maximo = 14 }
S.som = {
	-- passos (um som por pata, o do chao)
	grama = { ids = { { 9120062559, 0, 17 }, { 9120063194, 0, 15 }, { 9120062817, 0, 13 } }, vol = 0.34, min = 5, max = 45, dur = 0.16, entra = 0.03, sai = 0.35, abafa = -10, medio = -2, ganho = 11 },
	terra = { ids = { { 9118616114, 0.06, 176 }, { 9118597103, 0, 240 }, { 9114109300, 0.03, 300 } }, vol = 0.5, min = 5, max = 45, dur = 0.14, entra = 0.03, sai = 0.4, abafa = -30, medio = -6 },
	areia = { ids = { { 9118771547, 0.3, 100 }, { 9118771547, 1.1, 100 } }, vol = 0.8, min = 5, max = 45, dur = 0.16, entra = 0.05, sai = 0.35, abafa = -25, medio = -2 },
	pedra = { ids = { { 9114523345, 0, 44 }, { 9114523161, 0, 81 }, { 9114523629, 0, 60 } }, vol = 0.32, min = 5, max = 45, dur = 0.12, entra = 0.02, sai = 0.3, abafa = -18, medio = -4 },
	madeira = { ids = { { 9120880575, 0, 64 }, { 9120880810, 0, 52 }, { 9120880067, 0, 38 } }, vol = 0.22, min = 5, max = 45, dur = 0.14, entra = 0.03, sai = 0.35, abafa = -20, medio = -4 },
	neve = { ids = { { 9119310905, 0, 37 }, { 9119310649, 0, 31 }, { 9119310368, 0, 35 } }, vol = 0.34, min = 5, max = 45, dur = 0.14, entra = 0.03, sai = 0.35, abafa = -12, medio = -2 },
	lama = { ids = { { 9117943083, 0, 9 }, { 9117943465, 0, 7 } }, vol = 0.5, min = 5, max = 45, dur = 0.18, entra = 0.04, sai = 0.4, abafa = -30, medio = -10, ganho = 18 },
	agua = { ids = { { 9117943083, 0, 9 }, { 9117943121, 0, 8 }, { 9117943465, 0, 7 } }, vol = 0.55, tom = 1.15, min = 5, max = 50, dur = 0.2, entra = 0.03, sai = 0.4, abafa = -16, medio = -4, ganho = 18 },
	-- corpo
	baque = { ids = { { 9113470178, 0.15, 343 } }, vol = 1.0, min = 8, max = 70, dur = 0.15, entra = 0.03, sai = 0.9, abafa = -40, medio = -14, cada = 0.3 },
	golpeado = { ids = { { 9113470178, 0.15, 343 } }, vol = 0.75, tom = 1.15, min = 8, max = 60, dur = 0.1, entra = 0.02, sai = 0.6, abafa = -40, medio = -10, cada = 0.3 },
	casca = { ids = { { 9114523161, 0, 81 }, { 9114523345, 0, 44 } }, vol = 0.34, tom = 1.25, min = 6, max = 55, dur = 0.1, entra = 0.01, sai = 0.3, abafa = -10, medio = -2, cada = 0.2 },
	terra_voa = { ids = { { 9114083746, 0.28, 80 }, { 9114084427, 0.14, 77 } }, vol = 0.4, ganho = 25, tom = 0.9, min = 6, max = 50, dur = 0.2, entra = 0.03, sai = 0.4, abafa = -14, medio = -3, cada = 0.15 },
	asas = { ids = { { 9113444618, 0.2, 21 } }, vol = 0.34, min = 7, max = 65, dur = 0.8, entra = 0.08, sai = 0.5, abafa = -6, medio = 0, cada = 0.6 },
	asa_grande = { ids = { { 9114369930, 0, 320 }, { 9114369862, 0, 227 } }, vol = 0.4, tom = 0.85, min = 8, max = 75, dur = 0.55, entra = 0.03, sai = 0.4, abafa = -16, medio = -3, cada = 0.5 },
	asa_inseto = { ids = { { 9114876107, 0.3, 24 } }, vol = 0.12, tom = 1.1, min = 4, max = 26, dur = 0.7, entra = 0.15, sai = 0.4, abafa = -8, cada = 2.5 },
	vento = { ids = { { 9113077334, 0.35, 115 } }, vol = 0.6, tom = 0.95, min = 8, max = 70, dur = 0.4, entra = 0.25, sai = 0.7, abafa = -18, medio = -2, cada = 0.4 },
	-- vozes da fauna
	corvo = { ids = { { 9118066003, 0, 100 }, { 9118066001, 0, 90 }, { 9118066302, 0.08, 118 }, { 9118067220, 0, 97 } }, vol = 0.2, tom = 0.95, varia = 0.06, min = 12, max = 110, entra = 0.02, sai = 0.3, abafa = -5, voz = true },
	garca = { ids = { { 9118066001, 0, 90 }, { 9118066003, 0, 100 } }, vol = 0.18, tom = 0.66, varia = 0.05, min = 10, max = 90, entra = 0.03, sai = 0.4, abafa = -9, voz = true },
	porco = { ids = { { 9117351896, 0.05, 124 }, { 9117352636, 0.08, 58 } }, vol = 0.24, tom = 0.8, varia = 0.07, min = 8, max = 65, dur = 0.5, entra = 0.03, sai = 0.4, abafa = -10, medio = -1, voz = true },
	porco_dor = { ids = { { 9117370218, 0, 40 }, { 9117370251, 0, 31 } }, vol = 0.17, tom = 0.8, varia = 0.05, min = 8, max = 70, dur = 0.45, entra = 0.03, sai = 0.4, abafa = -12, medio = -2, voz = true },
	bode = { ids = { { 9113443288, 0, 66 }, { 9113442509, 0, 48 }, { 9113442867, 0.1, 51 } }, vol = 0.2, tom = 0.95, varia = 0.07, min = 10, max = 85, entra = 0.03, sai = 0.35, abafa = -7, voz = true },
	sopro = { ids = { { 9113630351, 0.04, 42 }, { 9113630137, 0.04, 71 }, { 9113629973, 0.03, 43 } }, vol = 0.2, tom = 1.25, varia = 0.08, min = 7, max = 55, dur = 0.4, entra = 0.03, sai = 0.4, abafa = -8, voz = true },
	sopro_grave = { ids = { { 9113630137, 0.04, 71 }, { 9113629973, 0.03, 43 } }, vol = 0.26, tom = 0.7, varia = 0.05, min = 9, max = 70, dur = 0.5, entra = 0.04, sai = 0.5, abafa = -12, voz = true },
	aguia = { ids = { { 9125598512, 0.2, 93 } }, vol = 0.16, tom = 1, varia = 0.05, min = 16, max = 170, dur = 0.95, entra = 0.12, sai = 0.5, abafa = -6, voz = true },
	coruja = { ids = { { 9117181540, 0.45, 98 } }, vol = 0.16, tom = 0.97, varia = 0.04, min = 14, max = 130, dur = 1.5, entra = 0.08, sai = 0.7, abafa = -5, voz = true },
	raposa = { ids = { { 9113956187, 0, 23 }, { 9113955372, 0, 14 } }, vol = 0.18, tom = 1.45, varia = 0.07, min = 9, max = 75, entra = 0.02, sai = 0.3, abafa = -8, ganho = 7, voz = true },
	chiado = { ids = { { 9120049675, 0.38, 65 }, { 9120049821, 0.4, 34 } }, vol = 0.13, tom = 0.95, varia = 0.05, min = 7, max = 55, dur = 0.6, entra = 0.1, sai = 0.5, abafa = -8, voz = true },
	gaivota = { ids = { { 9118858279, 0.4, 30 }, { 9118858259, 0, 33 } }, vol = 0.14, tom = 1, varia = 0.06, min = 13, max = 120, dur = 1.3, entra = 0.05, sai = 0.5, abafa = -6, voz = true },
	pinca = { ids = { { 9113957586, 0, 65 }, { 9113957415, 0, 80 }, { 9113957437, 0.06, 72 } }, vol = 0.2, tom = 1, varia = 0.1, min = 6, max = 50, entra = 0.005, sai = 0.2, abafa = -6 },
	inseto = { ids = { { 9113957586, 0, 65 }, { 9113957415, 0, 80 } }, vol = 0.1, tom = 1.7, varia = 0.15, min = 5, max = 34, entra = 0.005, sai = 0.12, abafa = -10 },
	rato = { ids = { { 9118055004, 0.15, 30 }, { 9118058012, 0.62, 28 } }, vol = 0.15, tom = 0.72, varia = 0.08, min = 8, max = 60, dur = 0.35, entra = 0.02, sai = 0.25, abafa = -10, voz = true },
	-- Basilisco: grave, seco e antigo; nunca grita
	bas_rosna = { forte = true, ids = { { 9113973119, 0.2, 28 }, { 9113971433, 0, 15 } }, vol = 1.6, ganho = 25, tom = 0.62, varia = 0.04, min = 14, max = 120, dur = 0.8, entra = 0.16, sai = 0.9, abafa = -12, medio = 10, grave = -10, voz = true },
	bas_chia = { forte = true, ids = { { 9114809008, 1.9, 48 }, { 9114808824, 0.3, 93 } }, vol = 0.7, ganho = 25, tom = 0.78, varia = 0.03, min = 12, max = 95, dur = 1.6, entra = 0.7, sai = 1.3, abafa = -8, voz = true },
	bas_respira = { ids = { { 9113586144, 1.1, 22 } }, vol = 0.28, tom = 0.6, varia = 0.05, min = 6, max = 46, dur = 0.9, entra = 0.5, sai = 1.1, abafa = -20, medio = -4, ganho = 13, voz = true },
	bas_dor = { ids = { { 9113973119, 0.23, 34 } }, vol = 0.4, ganho = 25, tom = 0.8, varia = 0.05, min = 12, max = 90, dur = 0.3, entra = 0.05, sai = 0.6, abafa = -16, medio = -2, voz = true, cada = 0.9 },
	bas_morre = { ids = { { 9113971433, 0, 15 } }, vol = 0.4, ganho = 25, tom = 0.5, min = 14, max = 120, dur = 1.6, entra = 0.25, sai = 1.8, abafa = -20, medio = -4, voz = true },
	bas_olhar = { ids = { { 9116430990, 0.35, 164 } }, vol = 0.4, ganho = 25, tom = 0.6, min = 12, max = 90, dur = 1.9, entra = 0.7, sai = 1.2, abafa = -12, voz = true },
	bas_boca = { ids = { { 9119055413, 0.2, 97 } }, vol = 0.4, ganho = 25, tom = 0.8, varia = 0.06, min = 9, max = 75, entra = 0.03, sai = 0.4, abafa = -14, medio = -4, cada = 0.25 },
	bas_escamas = { ids = { { 9118771547, 0.3, 35 } }, vol = 0.4, ganho = 25, tom = 0.7, varia = 0.05, min = 8, max = 60, dur = 0.5, entra = 0.15, sai = 0.6, abafa = -18, medio = -3, cada = 0.4 },
	bas_some = { ids = { { 9113077334, 0.35, 108 } }, vol = 0.4, ganho = 25, tom = 0.6, min = 7, max = 50, dur = 0.6, entra = 0.4, sai = 0.9, abafa = -26, medio = -6 },
	bas_tomba = { ids = { { 9113470178, 0.15, 343 } }, vol = 1.3, tom = 0.6, min = 12, max = 110, dur = 0.3, entra = 0.04, sai = 1.6, abafa = -40, medio = -14 },
	bas_sela = { ids = { { 9125408271, 0.12, 27 } }, vol = 0.4, ganho = 25, tom = 0.9, varia = 0.05, min = 6, max = 40, dur = 0.5, entra = 0.22, sai = 0.9, abafa = -24, medio = -6 },
	-- Bufalo: mugido grave e curto, bufadas pesadas; o baque da carga e do Pisoteio fecha no grave (alturas do mugido medidas no Play)
	-- leao (tomadas de felino que nenhum outro bicho usa; volumes PROVISORIOS)
	leo_ruge = { forte = true, ids = { { 9116292585, 0.33, 94 }, { 9116303533, 0.53, 157 } }, vol = 0.9, ganho = 25, tom = 0.82, varia = 0.04, min = 20, max = 190, dur = 2.1, entra = 0.08, sai = 1.3, abafa = -12, medio = -2, voz = true },
	-- rugido do urso (28/12, pedido: "mais alto e mais extenso"): longo e grave; boca = graus que a mandibula abre enquanto o som dura
	urso_ruge = { forte = true, ids = { { 9116300504, 0.5, 100 } }, vol = 0.48, ganho = 25, tom = 0.68, varia = 0.03, min = 20, max = 190, dur = 2.9, entra = 0.1, sai = 0.7, abafa = -12, medio = -2, voz = true, boca = 40 },
	leo_rosna = { ids = { { 9120050440, 0.57, 23 }, { 9120038611, 0.42, 98 }, { 9120040654, 0.28, 121 } }, vol = 0.4, ganho = 25, tom = 0.72, varia = 0.05, min = 10, max = 75, dur = 1.7, entra = 0.12, sai = 0.9, abafa = -16, medio = -3, voz = true, cada = 1.4 },
	leo_ataca = { ids = { { 9120038999, 0.29, 114 }, { 9120039885, 0.22, 46 }, { 9120038797, 0.1, 112 } }, vol = 0.4, ganho = 25, tom = 0.76, varia = 0.05, min = 12, max = 95, dur = 0.6, entra = 0.02, sai = 0.5, abafa = -12, medio = -2, voz = true, cada = 0.5 },
	leo_geme = { ids = { { 9120039909, 0.14, 40 }, { 9120041017, 0.35, 27 } }, vol = 0.4, ganho = 25, tom = 0.8, varia = 0.06, min = 10, max = 80, dur = 0.45, entra = 0.02, sai = 0.5, abafa = -14, medio = -3, voz = true, cada = 0.8 },
	leo_respira = { ids = { { 9120037705, 0.55, 60 }, { 9120038433, 0.8, 60 }, { 9120038268, 0.7, 60 } }, vol = 0.182, tom = 0.72, varia = 0.05, min = 6, max = 46, dur = 1.1, entra = 0.25, sai = 0.8, abafa = -20, medio = -4, voz = true },
	leo_arfa = { ids = { { 9120045471, 0.18, 80 } }, vol = 0.224, tom = 0.8, min = 7, max = 46, dur = 2.6, entra = 0.2, sai = 0.9, abafa = -16, medio = -3, voz = true },
	leo_filhote = { ids = { { 9116288510, 0.89, 151 } }, vol = 0.8, ganho = 25, tom = 1.05, varia = 0.05, min = 20, max = 70, dur = 1.3, entra = 0.04, sai = 0.7, abafa = -10, medio = -2, voz = true, cada = 1.2 },
	leo_luz = { ids = { { 9118617342, 0.05, 466 } }, vol = 0.4, ganho = 25, tom = 1.3, min = 10, max = 70, dur = 0.35, entra = 0.02, sai = 0.9, abafa = -8, medio = -5 },
	-- escorpiao: nao tem voz; so o casco seco, as pincas e a areia (tomadas ja usadas aqui, em outro tom; volumes PROVISORIOS)
	esc_chia = { forte = true, ids = { { 9114809008, 2.63, 70 }, { 9114808824, 0.84, 72 } }, vol = 1.4, ganho = 25, tom = 1.2, varia = 0.05, min = 10, max = 80, dur = 0.9, entra = 0.25, sai = 0.6, abafa = -4, medio = -3 },
	esc_pinca = { ids = { { 9113957586, 0, 105 }, { 9113957415, 0, 82 }, { 9113957437, 0.06, 74 } }, vol = 0.64, ganho = 25, tom = 0.58, varia = 0.08, min = 9, max = 75, entra = 0.005, sai = 0.3, abafa = -8 },
	esc_aperta = { ids = { { 9114523161, 0, 38 }, { 9114523345, 0, 31 } }, vol = 0.64, ganho = 25, tom = 0.7, varia = 0.05, min = 9, max = 70, dur = 0.12, entra = 0.01, sai = 0.4, abafa = -14, medio = -2 },
	esc_ferrao = { ids = { { 9113957437, 0.06, 54 } }, vol = 0.64, ganho = 25, tom = 0.95, varia = 0.05, min = 9, max = 80, entra = 0.004, sai = 0.25, abafa = -5 },
	esc_areia = { ids = { { 9118771547, 0.3, 34 }, { 9118771547, 1.1, 20 } }, vol = 0.4, ganho = 25, tom = 0.72, varia = 0.05, min = 9, max = 80, dur = 0.9, entra = 0.2, sai = 0.8, abafa = -14, medio = -2, cada = 0.4 },
	buf_muge = { forte = true, ids = { { 9113625767, 1.32, 68 }, { 9113626093, 1.68, 105 }, { 9113625914, 0.8, 118 } }, vol = 0.5, ganho = 25, tom = 0.72, varia = 0.05, min = 16, max = 140, dur = 1.7, entra = 0.2, sai = 1.1, abafa = -16, medio = -2, voz = true },
	buf_geme = { ids = { { 9113625914, 0.8, 250 }, { 9113626093, 1.72, 230 } }, vol = 0.4, ganho = 25, tom = 0.8, varia = 0.05, min = 12, max = 95, dur = 0.45, entra = 0.04, sai = 0.6, abafa = -16, medio = -3, voz = true, cada = 0.9 },
	buf_bufa = { ids = { { 9113630137, 0.04, 86 }, { 9113629973, 0.03, 50 } }, vol = 0.4, ganho = 25, tom = 0.58, varia = 0.05, min = 10, max = 85, dur = 0.45, entra = 0.03, sai = 0.6, abafa = -10, voz = true, cada = 0.35 },
	buf_respira = { ids = { { 9113586144, 1.1, 22 } }, vol = 0.252, tom = 0.55, varia = 0.05, min = 6, max = 46, dur = 0.9, entra = 0.5, sai = 1.1, abafa = -20, medio = -4, ganho = 13, voz = true },
	buf_pasta = { ids = { { 9120062559, 0, 17 }, { 9120063194, 0, 15 } }, vol = 0.28, tom = 0.85, varia = 0.1, min = 5, max = 46, dur = 0.25, entra = 0.05, sai = 0.4, abafa = -10, ganho = 11 },
	-- Lobo Artico (28/12): voz de lobo e gelo, Pro Sound Effects. Alturas medidas no Studio em 28/12; volumes PROVISORIOS (falta o ouvido do usuario)
	lobo_rosna = { ids = { { 9120788662, 0.68, 79 }, { 9120789017, 0.1, 152 }, { 9120788992, 0.1, 168 } }, vol = 0.24, ganho = 25, varia = 0.05, min = 10, max = 80, dur = 1.9, entra = 0.1, sai = 0.8, abafa = -14, medio = -3, voz = true, cada = 1.4 },
	lobo_ataca = { ids = { { 9120788137, 0.26, 86 }, { 9120788992, 0.6, 191 } }, vol = 0.4, ganho = 25, tom = 1.08, varia = 0.07, min = 10, max = 80, dur = 0.4, entra = 0.02, sai = 0.35, abafa = -12, medio = -2, voz = true, cada = 0.7 },
	lobo_uivo = { forte = true, ids = { { 9120790529, 0.28, 455 } }, vol = 1.7, ganho = 25, tom = 1.04, varia = 0.03, min = 20, max = 260, dur = 2.6, entra = 0.05, sai = 0.9, abafa = -6, medio = 0, voz = true, cada = 4 },
	gelo_voo = { ids = { { 9125648149, 0.08, 444 } }, vol = 0.4, ganho = 25, tom = 1.15, min = 12, max = 110, dur = 1, entra = 0.05, sai = 0.5, abafa = -8 },
	gelo_quebra = { ids = { { 9114591164, 0.02, 48 } }, vol = 0.4, ganho = 25, tom = 0.92, min = 14, max = 130, dur = 0.8, entra = 0.01, sai = 0.9, abafa = -10 },
	gelo_tinido = { ids = { { 9114590297, 0.72, 158 } }, vol = 0.4, ganho = 25, tom = 0.9, min = 10, max = 80, dur = 0.8, entra = 0.02, sai = 0.8, abafa = -8 },
	neve_corre = { ids = { { 9125443744, 0, 49 } }, vol = 0.4, ganho = 25, tom = 1.25, min = 12, max = 110, dur = 1.2, entra = 0.1, sai = 0.6, abafa = -14 },
	neve_onda = { ids = { { 9119316414, 0.08, 29 } }, vol = 0.4, ganho = 25, min = 12, max = 110, dur = 0.7, entra = 0.02, sai = 0.7, abafa = -8 },
	mordida = { ids = { { 9125467298, 0, 203 }, { 9125466463, 0.02, 187 } }, vol = 0.4, ganho = 25, tom = 1.35, varia = 0.06, min = 8, max = 70, dur = 0.25, entra = 0.01, sai = 0.25, abafa = -10 },
	-- Cerbero, Lagarto, Serpente e Leviata (28/12): fogo, cristal, raio e agua, Pro Sound Effects. Alturas medidas no Studio em 28/12; volumes PROVISORIOS (falta o ouvido do usuario)
	cer_ruge = { forte = true, ids = { { 9113985604, 0.05, 266 } }, vol = 0.9, ganho = 25, tom = 0.74, varia = 0.05, min = 20, max = 200, dur = 2.2, entra = 0.05, sai = 1, abafa = -16, voz = true },
	fogo_junta = { ids = { { 9112780561, 2, 36 } }, vol = 0.4, ganho = 25, tom = 0.8, min = 14, max = 120, dur = 3, entra = 0.8, sai = 0.4, abafa = -10 },
	fogo_voo = { ids = { { 9114428748, 0.46, 282 }, { 9114428742, 0.1, 315 } }, vol = 0.4, ganho = 25, tom = 0.85, min = 14, max = 130, dur = 1.6, entra = 0.05, sai = 0.8, abafa = -10 },
	fogo_estoura = { ids = { { 9114430091, 1.02, 316 }, { 9114429180, 1.8, 412 } }, vol = 0.4, ganho = 25, tom = 0.8, min = 18, max = 170, dur = 1.2, entra = 0.01, sai = 1.4, abafa = -14 },
	fogo_sopro = { ids = { { 9114444052, 0.23, 95 }, { 9114444008, 0.62, 236 }, { 9114442751, 0.22, 302 } }, vol = 0.4, ganho = 25, tom = 0.9, varia = 0.05, min = 12, max = 100, dur = 0.7, entra = 0.03, sai = 0.6, abafa = -12 },
	cristal_bate = { ids = { { 9114591164, 0, 38 } }, vol = 0.4, ganho = 25, tom = 1.25, varia = 0.05, min = 10, max = 90, dur = 0.4, entra = 0.01, sai = 0.6, abafa = -8 },
	luz_junta = { ids = { { 9125635650, 0.2, 752 } }, vol = 0.4, ganho = 25, tom = 0.9, min = 10, max = 80, dur = 0.8, entra = 0.15, sai = 0.6, abafa = -14 },
	luz_dispara = { ids = { { 9126229255, 0.05, 450 } }, vol = 0.4, ganho = 25, tom = 1.5, varia = 0.05, min = 12, max = 110, dur = 0.35, entra = 0.01, sai = 0.4, abafa = -8 },
	raio_estala = { ids = { { 9114277402, 0.13, 85 }, { 9114277338, 0.13, 73 }, { 9114277623, 0.13, 75 }, { 9114277528, 0.13, 107 } }, vol = 0.4, ganho = 25, tom = 0.95, varia = 0.08, min = 10, max = 100, dur = 0.5, entra = 0.01, sai = 0.4, abafa = -16 },
	raio_forte = { ids = { { 9116276946, 0, 461 }, { 9116277729, 0, 313 } }, vol = 0.4, ganho = 25, tom = 0.85, min = 14, max = 130, dur = 0.8, entra = 0.01, sai = 0.7, abafa = -14 },
	agua_salta = { ids = { { 9119479417, 0.36, 64 }, { 9119480080, 0.24, 58 }, { 9119479847, 0.4, 92 } }, vol = 0.4, ganho = 25, tom = 0.8, varia = 0.06, min = 14, max = 130, dur = 1.4, entra = 0.02, sai = 1, abafa = -8 },
	agua_onda = { ids = { { 9120618803, 0.7, 82 }, { 9120618797, 0.6, 197 } }, vol = 0.4, ganho = 25, tom = 0.7, min = 18, max = 180, dur = 2.4, entra = 0.3, sai = 1.6, abafa = -10 },
	agua_bolha = { ids = { { 9125409836, 0.92, 113 }, { 9125409853, 0.57, 277 } }, vol = 0.4, ganho = 25, tom = 0.7, min = 10, max = 70, dur = 1.2, entra = 0.1, sai = 0.8, abafa = -14 },
	mar_rosna = { forte = true, ids = { { 9114628818, 0.08, 92 }, { 9114628598, 0.08, 102 }, { 9114628620, 0, 66 } }, vol = 0.75, ganho = 25, tom = 0.7, varia = 0.05, min = 16, max = 140, dur = 1.5, entra = 0.1, sai = 0.9, abafa = -22, voz = true, cada = 1.6 },
	buf_tremor = { ids = { { 9113470178, 0.15, 343 } }, vol = 1.4, tom = 0.52, min = 14, max = 130, dur = 0.35, entra = 0.01, sai = 1.8, abafa = -40, medio = -12 },
	buf_racha = { ids = { { 9118617342, 0.05, 228 } }, vol = 0.4, ganho = 25, tom = 0.62, min = 10, max = 85, dur = 0.5, entra = 0.01, sai = 0.9, abafa = -18, medio = -4 },
	vira_pedra = { ids = { { 9118617342, 0.05, 804 } }, vol = 0.36, tom = 0.8, min = 9, max = 80, dur = 0.35, entra = 0.03, sai = 0.7, abafa = -16, medio = -3 },
	quebra_pedra = { ids = { { 9118617342, 0.05, 804 }, { 9114523161, 0, 81 } }, vol = 0.45, tom = 1.05, min = 9, max = 90, dur = 0.4, entra = 0.01, sai = 0.6, abafa = -10, medio = -2 },
}
-- cada especie: passo = studs entre um pe e outro; peso = volume dos passos; pt = tom dos passos; calma = voz de vez em quando (cada = de quanto em quanto); susto, aviso, golpe, dor
S.fauna = {
	garca = { passo = 1.5, peso = 0.45, pt = 1.3, calma = "garca", cada = { 35, 80 }, susto = "garca", dor = "garca", asas = "asa_grande" }, javali_brejo = { passo = 1.9, peso = 1.1, pt = 0.85, calma = "porco", cada = { 14, 34 }, susto = "porco", aviso = "porco", golpe = "porco", dor = "porco_dor" },
	besouro_luminoso = { passo = 0.7, peso = 0.25, pt = 1.7, calma = "inseto", cada = { 7, 18 }, susto = "asa_inseto" }, ibex = { passo = 1.8, peso = 0.8, pt = 1.05, calma = "bode", cada = { 30, 70 }, susto = "sopro", golpe = "sopro", dor = "bode" },
	aguia = { passo = 1.2, peso = 0.35, pt = 1.4, calma = "aguia", cada = { 25, 60 }, golpe = "aguia", dor = "aguia", asas = "asa_grande" }, besouro_rochoso = { passo = 1.1, peso = 0.6, pt = 1.2, calma = "inseto", cada = { 12, 30 }, aviso = "pinca", golpe = "pinca" },
	cervo = { passo = 1.9, peso = 0.8, pt = 1, calma = "sopro", cada = { 30, 70 }, susto = "sopro", dor = "sopro_grave" }, javali = { passo = 1.7, peso = 0.95, pt = 0.92, calma = "porco", cada = { 14, 36 }, susto = "porco", dor = "porco_dor" }, coruja = { passo = 0.8, peso = 0.2, pt = 1.5, calma = "coruja", cada = { 24, 60 }, asas = "asas", mudaAsa = 0.4 },
	antilope = { passo = 2, peso = 0.7, pt = 1.1, calma = "sopro", cada = { 40, 90 }, susto = "sopro", dor = "sopro_grave" }, avestruz = { passo = 2.6, peso = 1.05, pt = 0.85, calma = "sopro_grave", cada = { 30, 70 }, susto = "chiado", golpe = "chiado", dor = "sopro_grave" }, tatu = { passo = 0.8, peso = 0.4, pt = 1.3, calma = "sopro", cada = { 25, 60 }, dor = "sopro" },
	lebre = { passo = 1.5, peso = 0.35, pt = 1.4, dor = "rato" }, cabra_neves = { passo = 1.6, peso = 0.8, pt = 1, calma = "bode", cada = { 20, 50 }, susto = "bode", aviso = "sopro", golpe = "sopro", dor = "bode" }, mariposa = { peso = 0, calma = "asa_inseto", cada = { 3, 8 } },
	raposa = { passo = 1.2, peso = 0.35, pt = 1.35, calma = "raposa", cada = { 40, 90 }, susto = "raposa", dor = "raposa" }, abutre = { passo = 1.2, peso = 0.4, pt = 1.2, calma = "chiado", cada = { 35, 80 }, susto = "chiado", golpe = "chiado", dor = "chiado", asas = "asa_grande" }, escaravelho = { passo = 0.9, peso = 0.35, pt = 1.6, calma = "inseto", cada = { 9, 24 } },
	gaivota = { passo = 0.9, peso = 0.2, pt = 1.6, calma = "gaivota", cada = { 14, 40 }, susto = "gaivota", dor = "gaivota", asas = "asas" }, caranguejo = { passo = 0.9, peso = 0.45, pt = 1.4, calma = "pinca", cada = { 9, 24 }, aviso = "pinca", golpe = "pinca" }, lagarto = { passo = 1.1, peso = 0.4, pt = 1.2, calma = "chiado", cada = { 40, 90 }, dor = "chiado" },
	corvo = { passo = 0.9, peso = 0.2, pt = 1.6, calma = "corvo", cada = { 16, 45 }, susto = "corvo", dor = "corvo", asas = "asas" }, rato_espinhoso = { passo = 1.4, peso = 0.55, pt = 1.15, calma = "rato", cada = { 14, 40 }, susto = "rato", dor = "rato" }, besouro_cinzas = { passo = 0.9, peso = 0.35, pt = 1.5, calma = "inseto", cada = { 9, 24 } },
}
S.efeito = { enterra = "terra_voa", raspa = "terra_voa", casco = "casca", espinho = "casca", tomba = "baque" }      -- efeito do servidor -> som
-- Basilisco: movimento -> {segundo, som}
local BOCA = { { 0.16, "vento" }, { 0.4, "bas_boca" } }
S.basilisco = {
	Ameaca = { { 0.15, "bas_rosna" }, { 0.9, "bas_chia" } }, MordidaE = BOCA, MordidaD = BOCA, MordidaMovE = BOCA, MordidaMovD = BOCA, CaudadaE = { { 0.3, "vento" }, { 0.55, "baque" } }, CaudadaD = { { 0.3, "vento" }, { 0.55, "baque" } }, Emergir = { { 0.05, "bas_rosna" }, { 0.5, "bas_boca" } },
	Encarar = { { 0.2, "bas_olhar" } }, EncararMov = { { 0.2, "bas_olhar" } }, Enrolar = { { 0.05, "bas_escamas" } }, Desenrolar = { { 0.05, "bas_escamas" } }, ReacaoE = { { 0, "golpeado" }, { 0.05, "bas_dor" } }, ReacaoD = { { 0, "golpeado" }, { 0.05, "bas_dor" } },
	Morte = { { 0.1, "bas_morre" }, { 1.35, "bas_tomba" } }, Deitar = { { 0.9, "bas_escamas" }, { 1.3, "bas_respira" } }, Levantar = { { 0.3, "bas_escamas" } }, Carinho = { { 0.8, "bas_respira" } }, Deitado = { { 1, "bas_respira" } },
}
-- Bufalo: movimento -> {segundo do movimento, som}. O Pisoteio e o impacto da carga vem dos atributos (Pisou, Impacto, FimCarga)
S.bufalo = {
	Ameaca = { { 0.3, "buf_bufa" }, { 0.95, "terra_voa" }, { 1.15, "buf_bufa" }, { 1.35, "terra_voa" }, { 2.05, "buf_bufa" } }, RasparCasco = { { 0.7, "terra_voa" }, { 1.4, "terra_voa" }, { 1.9, "buf_bufa" }, { 2.1, "terra_voa" } }, Bramido = { { 0.8, "buf_muge" } }, BramidoMov = { { 0.8, "buf_muge" } }, Susto = { { 0.1, "buf_bufa" } },
	Chifrada = { { 0.42, "vento" }, { 0.1, "buf_bufa" } }, ChifradaMov = { { 0.42, "vento" }, { 0.1, "buf_bufa" } }, Pisoteio = { { 0.25, "buf_bufa" } }, PisoteioMov = { { 0.1, "buf_bufa" } }, ReacaoGolpe = { { 0, "golpeado" }, { 0.05, "buf_geme" } }, ReacaoGolpeMov = { { 0, "golpeado" }, { 0.05, "buf_geme" } },
	Morte = { { 0.15, "buf_muge" }, { 2.1, "bas_tomba" } }, Deitar = { { 2.6, "buf_respira" } }, Levantar = { { 0.4, "buf_bufa" } }, Espojar = { { 4, "terra_voa" }, { 5.4, "baque" }, { 7, "terra_voa" }, { 8.5, "terra_voa" }, { 10, "terra_voa" }, { 14.4, "buf_bufa" } }, Sacudir = { { 0.3, "buf_bufa" } }, CocarChifres = { { 0.9, "terra_voa" }, { 2.2, "terra_voa" } },
	Pastar = { { 0.8, "buf_pasta" }, { 2.4, "buf_pasta" } }, Beber = { { 2.2, "agua" }, { 3.4, "agua" } },
}
S.bufPasso, S.bufPeso, S.bufTom = 3.4, 2.5, 0.8                            -- studs entre pisadas (no Adulto), volume e tom
S.basPasso, S.basPeso = 3.1, 2.1                                          -- studs entre pisadas (no Adulto) e volume
S.idade = { tom = -0.32, vol = 0.45, alcance = 0.45 }                     -- pelo tamanho: menor = mais agudo, mais baixo e ouvido mais de perto
S.material = {
	Grass = "grama", LeafyGrass = "grama", Fabric = "grama", Ground = "terra", Mud = "lama", Sand = "areia", Sandstone = "pedra", Rock = "pedra", Slate = "pedra", Basalt = "pedra", Limestone = "pedra", Granite = "pedra", Marble = "pedra", Cobblestone = "pedra", Brick = "pedra", Concrete = "pedra", Pavement = "pedra", Asphalt = "pedra", CrackedLava = "pedra",
	Metal = "pedra", DiamondPlate = "pedra", CorrodedMetal = "pedra", Wood = "madeira", WoodPlanks = "madeira", RoofShingles = "madeira", Snow = "neve", Glacier = "neve", Ice = "neve", Salt = "neve", Water = "agua",
}
S.materialTerreno = { Pavement = "areia", CrackedLava = "grama", Limestone = "areia" }      -- so no terreno: nas Costas sao areia e grama
S.leao = {
	Rugido = { { 1.5, "leo_ruge" } }, RugidoMov = { { 0.4, "leo_ruge" } }, Ameaca = { { 0.5, "leo_rosna" }, { 2.4, "leo_ataca" } }, Rosnado = { { 0.3, "leo_rosna" } }, Alerta = { { 0.2, "leo_rosna" } },
	Mordida = { { 0.45, "leo_ataca", 0.8 }, { 0.8, "mordida", 0.8 } }, MordidaMov = { { 0.2, "leo_ataca", 0.8 }, { 0.4, "mordida", 0.8 } }, PatadaD = { { 0.3, "leo_ataca" }, { 0.8, "vento" } }, PatadaE = { { 0.3, "leo_ataca" }, { 0.8, "vento" } }, PatadaDMov = { { 0.1, "leo_ataca" }, { 0.46, "vento" } }, PatadaEMov = { { 0.1, "leo_ataca" }, { 0.46, "vento" } },
	GarraSolar = { { 0.2, "leo_ataca" }, { 0.75, "vento" } }, GarraSolarMov = { { 0.05, "leo_ataca" }, { 0.52, "vento" } }, Salto = { { 0.15, "leo_rosna" }, { 0.66, "vento" } }, Pulo = { { 0.6, "vento" } }, EsquivaD = { { 0.25, "vento" } }, EsquivaE = { { 0.25, "vento" } },
	ReacaoGolpe = { { 0, "golpeado" }, { 0.05, "leo_geme" } }, ReacaoGolpeD = { { 0, "golpeado" }, { 0.05, "leo_geme" } }, ReacaoGolpeE = { { 0, "golpeado" }, { 0.05, "leo_geme" } }, ReacaoGolpeMov = { { 0, "golpeado" }, { 0.05, "leo_geme" } }, Morte = { { 0.15, "leo_geme" }, { 1.62, "bas_tomba" } },
	Bocejar = { { 1, "leo_respira" } }, Deitar = { { 2.6, "leo_respira" } }, Espreguicar = { { 1.8, "leo_respira" } }, Farejar = { { 0.7, "leo_respira" }, { 2.6, "leo_respira" } }, Cansado = { { 0.2, "leo_arfa" } }, Sacudir = { { 0.3, "terra_voa" } }, Beber = { { 1.7, "agua" }, { 2.7, "agua" }, { 3.7, "agua" } }, Comer = { { 1.7, "buf_pasta" }, { 3.1, "buf_pasta" }, { 4.4, "buf_pasta" } },
}
S.escorpiao = {
	Ameaca = { { 0.35, "esc_chia" }, { 0.95, "esc_pinca" } }, PincaE = { { 0.12, "vento" }, { 0.36, "esc_pinca" } }, PincaD = { { 0.12, "vento" }, { 0.36, "esc_pinca" } }, PincaMovE = { { 0.3, "esc_pinca" } }, PincaMov = { { 0.3, "esc_pinca" } },
	Ferrao = { { 0.1, "esc_chia" }, { 0.44, "vento" }, { 0.56, "esc_ferrao" } }, FerraoMov = { { 0.38, "vento" }, { 0.5, "esc_ferrao" } }, PincasAgarra = { { 0.38, "esc_pinca" } }, PincasSolta = { { 0.22, "esc_pinca" } }, LimparPinca = { { 0.9, "inseto" }, { 1.8, "inseto" }, { 2.6, "inseto" } },
	Enterrar = { { 0.1, "esc_areia" }, { 0.8, "esc_areia" } }, Emergir = { { 0.24, "terra_voa" }, { 0.3, "esc_areia" } }, ReacaoGolpe = { { 0, "casca" }, { 0.1, "esc_chia" } }, ReacaoGolpeMov = { { 0, "casca" } }, Morte = { { 0.1, "esc_chia" }, { 0.86, "baque" }, { 1.45, "golpeado" } }, Comer = { { 0.4, "inseto" }, { 1.5, "inseto" } },
	Agachar = { { 0.45, "casca" } }, Montar_E = { { 0.7, "casca" } }, Montar_D = { { 0.7, "casca" } }, Desmontar_E = { { 0.5, "casca" } }, Desmontar_D = { { 0.5, "casca" } },
}
S.escPasso, S.escPeso, S.escTom = 1.4, 0.42, 1.35                            -- oito patas finas: muitos toques leves
S.leoPasso, S.leoPeso, S.leoTom = 3.6, 0.9, 0.9                             -- pata macia: bem mais leve que o casco do bufalo
return S
