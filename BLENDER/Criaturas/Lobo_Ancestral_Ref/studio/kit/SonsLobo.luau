-- SonsLobo (ModuleScript em ReplicatedStorage.LoboAncestral) - biblioteca dos sons do Lobo Ancestral (10/12/2026).
-- Fonte: BLENDER/Criaturas/Lobo_Ancestral_Ref/studio/kit/SonsLobo.luau. Quem toca: LoboSons_Cliente (so cliente; nada no servidor).
-- Decisoes do usuario (10/12): natural e grave; vento e folhas so nos poderes; pouca voz fora do combate, rosnado so em combate;
-- uivo ouvido ate ~300 studs (max 450 porque o som some aos poucos); todos os lobos ancestrais. Audio: so Pro Sound Effects, da biblioteca gratuita do Roblox.
-- Sons, volumes, tons e demais distancias [PROVISORIO]: precisam do ouvido do usuario.
-- id = {asset, segundo onde o som comeca de verdade, altura medida}: o volume e igualado pela altura (todos a ~200).
-- VERSAO CALMA (aprovada pelo usuario em 10/12): sons baixos, simples e abafados; pouca voz; o uivo e o mais alto.
-- som = {ids, vol, tom, varia (+-tom), min/max (studs), fim (s: ultimo trecho usado), dur (s: comeca a sumir), entra/sai (fades),
--   agudo/medio = dB a menos nos agudos/medios, canal = "voz" (uma por lobo)}
local S = {}
S.ligado = true
S.altura, S.ganhoMax = 200, 25
S.volume = 1.5                                            -- volume geral do lobo
S.som = {
	pouso = {ids = {{9113470178, 0.15, 343}}, vol = 0.22, tom = 0.75, varia = 0.06, min = 10, max = 110, fim = 0.75, dur = 0.36, sai = 0.4, agudo = -40, medio = -14},
	-- voz fora do combate
	respira = {ids = {{9113586144, 0.05, 11}}, vol = 0.12, tom = 0.75, varia = 0.06, min = 5, max = 35, fim = 0.8, dur = 0.45, entra = 0.15, sai = 0.5, agudo = -20, medio = -4},
	ofego = {ids = {{9113970887, 0.4, 20}}, vol = 0.12, tom = 0.85, min = 8, max = 70, fim = 2.4, agudo = -20, medio = -4},
	fareja = {ids = {{9113629517, 0.1, 39}}, vol = 0.16, tom = 1.1, varia = 0.06, min = 6, max = 45, fim = 0.65, dur = 0.22, entra = 0.08, sai = 0.25, agudo = -20, medio = -4, canal = "voz"},
	boceja = {ids = {{9116308659, 0.1, 30}}, vol = 0.16, tom = 0.8, varia = 0.04, min = 6, max = 50, fim = 0.9, dur = 0.45, entra = 0.2, sai = 0.5, agudo = -20, medio = -2, canal = "voz"},
	sacode = {ids = {{9113818119, 0.2, 26}}, vol = 0.2, tom = 0.85, varia = 0.06, min = 6, max = 50, fim = 0.5, dur = 0.16, entra = 0.05, sai = 0.18, agudo = -24, medio = -4},
	suspira = {ids = {{9113585946, 0.1, 9}}, vol = 0.16, tom = 0.75, varia = 0.06, min = 6, max = 40, fim = 1, dur = 0.54, entra = 0.2, sai = 0.6, agudo = -20, medio = -4, canal = "voz"},
	-- 21/12 lote "Sons do lobo r2" [PROVISORIO]: ids com o 4o numero = fim do trecho; preso = some junto com o clipe
	ganido = {ids = {{9113951479, 0.7, 108, 1.7}, {9113951565, 1.05, 102, 1.95}}, vol = 0.34, tom = 0.85, varia = 0.05, min = 8, max = 70, dur = 0.75, entra = 0.12, sai = 0.35, agudo = -14, medio = -3, canal = "voz", preso = true},
	latido = {ids = {{9113955372, 0, 27, 0.4}, {9113955728, 0, 28, 0.25}, {9113956187, 0, 25, 0.25}}, vol = 0.3, tom = 0.62, varia = 0.05, min = 14, max = 140, agudo = -14, medio = -3, canal = "voz"},
	mastiga = {ids = {{9119560554, 0.3, 75, 0.65}, {9119560554, 1.28, 65, 1.6}, {9119560554, 2.02, 63, 2.3}, {9119560554, 2.38, 65, 2.68}}, vol = 0.26, tom = 0.85, varia = 0.08, min = 6, max = 40, dur = 0.28, sai = 0.14, agudo = -22, medio = -5, preso = true},
	rasga = {ids = {{9119560554, 0.4, 75, 1.2}, {9119560554, 4.8, 68, 5.4}}, vol = 0.3, tom = 0.75, varia = 0.05, min = 6, max = 45, dur = 0.4, entra = 0.05, sai = 0.25, agudo = -22, medio = -4, preso = true},
	lambe = {ids = {{9117943741, 0, 28, 0.26}, {9117943741, 0.24, 24, 0.55}, {9117943826, 0, 32, 0.4}}, vol = 0.55, tom = 1.05, varia = 0.08, min = 5, max = 35, dur = 0.2, sai = 0.12, agudo = -16, medio = -5, preso = true},
	dorme = {ids = {{9113586144, 0.05, 11}}, vol = 0.2, tom = 0.55, varia = 0.03, min = 5, max = 32, fim = 0.8, dur = 0.7, entra = 0.4, sai = 0.7, agudo = -26, medio = -5, preso = true},
	dormeSolta = {ids = {{9113585946, 0.1, 9}}, vol = 0.22, tom = 0.6, varia = 0.03, min = 5, max = 32, fim = 1, dur = 0.8, entra = 0.4, sai = 0.8, agudo = -26, medio = -5, preso = true},
	carinho = {ids = {{9113585946, 0.1, 9}}, vol = 0.28, tom = 0.68, varia = 0.04, min = 6, max = 35, fim = 1, dur = 0.7, entra = 0.25, sai = 0.7, agudo = -22, medio = -4, canal = "voz"},
	animado = {ids = {{9113586144, 0.05, 11}}, vol = 0.22, tom = 1.05, varia = 0.08, min = 5, max = 40, fim = 0.8, dur = 0.24, entra = 0.06, sai = 0.22, agudo = -18, medio = -4, preso = true},
	rocar = {ids = {{9114518077, 0.1, 43}}, vol = 0.12, tom = 0.8, varia = 0.08, min = 5, max = 30, fim = 1.35, dur = 0.45, entra = 0.25, sai = 0.5, agudo = -14, medio = -4, preso = true},
	-- combate
	rosna = {ids = {{9120788137, 0.25, 219}}, vol = 0.5, tom = 0.75, varia = 0.06, min = 12, max = 140, fim = 2.3, dur = 1.23, entra = 0.4, sai = 1.37, agudo = -30, medio = -10, canal = "voz"},
	rosnaCurto = {ids = {{9120788137, 0.25, 219}}, vol = 0.35, tom = 0.75, varia = 0.06, min = 12, max = 130, fim = 1.1, dur = 0.5, entra = 0.2, sai = 0.57, agudo = -30, medio = -10, canal = "voz"},
	mordida = {ids = {{9120791804, 0.1, 278}}, vol = 0.28, tom = 0.8, varia = 0.06, min = 10, max = 110, fim = 0.8, dur = 0.39, sai = 0.44, agudo = -24, medio = -4}, -- "D" escolhida pelo usuario
	garra = {ids = {{9119690056, 0.18, 51}}, vol = 0.2, tom = 0.8, varia = 0.06, min = 10, max = 90, fim = 0.5, dur = 0.18, entra = 0.05, sai = 0.2, agudo = -24, medio = -4},
	golpeado = {ids = {{9113520892, 0.08, 211}}, vol = 0.2, tom = 0.8, varia = 0.06, min = 10, max = 110, fim = 0.55, dur = 0.26, sai = 0.29, agudo = -40, medio = -10},
	dor = {ids = {{9113586280, 0.1, 15}}, vol = 0.18, tom = 0.85, varia = 0.06, min = 12, max = 130, fim = 0.9, dur = 0.42, entra = 0.05, sai = 0.47, agudo = -20, medio = -4, canal = "voz"},
	tombo = {ids = {{9113470178, 0.15, 343}}, vol = 0.5, tom = 0.75, varia = 0.05, min = 12, max = 130, fim = 0.9, dur = 0.45, sai = 0.5, agudo = -40, medio = -14},
	morre = {ids = {{9113585946, 0.1, 9}}, vol = 0.18, tom = 0.6, min = 12, max = 140, fim = 1, dur = 0.67, entra = 0.2, sai = 0.75, agudo = -20, medio = -4, canal = "voz"},
	-- poderes
	uivo = {ids = {{9120789309, 1.1, 363}}, vol = 0.38, tom = 0.85, varia = 0.02, min = 60, max = 450, dur = 4, entra = 0.5, sai = 3, agudo = -18, medio = -4, canal = "voz"}, -- "B" escolhido pelo usuario
	ventoUivo = {ids = {{9114057128, 0.2, 8}}, vol = 0.12, tom = 0.9, min = 10, max = 110, fim = 3.9, dur = 1.85, entra = 0.6, sai = 2, agudo = -18, medio = -2},
	vento = {ids = {{9114057128, 0.6, 8}}, vol = 0.25, tom = 1, varia = 0.05, min = 10, max = 110, fim = 2.2, dur = 0.72, entra = 0.2, sai = 0.8, agudo = -18, medio = -2},
	folhas = {ids = {{9114518077, 0.1, 43}}, vol = 0.14, tom = 0.9, varia = 0.06, min = 8, max = 80, fim = 1.35, dur = 0.62, entra = 0.2, sai = 0.69, agudo = -10, medio = -2},
	esquiva = {ids = {{9119228132, 0.03, 15}}, vol = 0.2, tom = 1, varia = 0.06, min = 8, max = 80, fim = 0.7, dur = 0.3, entra = 0.08, sai = 0.33, agudo = -18, medio = -2},
	baque = {ids = {{9113470178, 0.15, 343}}, vol = 0.28, tom = 0.65, varia = 0.04, min = 12, max = 140, fim = 0.9, dur = 0.52, sai = 0.57, agudo = -40, medio = -14},
	-- montaria
	pegaSela = {ids = {{9125408271, 0.12, 174}}, vol = 0.25, tom = 0.85, varia = 0.05, min = 6, max = 55, fim = 1.1, dur = 0.52, entra = 0.08, sai = 0.57, agudo = -24, medio = -6},
	roupa = {ids = {{9113534108, 0.02, 24}}, vol = 0.25, tom = 0.9, varia = 0.05, min = 6, max = 55, fim = 0.4, dur = 0.19, entra = 0.04, sai = 0.21, agudo = -24, medio = -4},
}
-- PASSOS POR SOLO (pedido do usuario, 10/12): cada pata toca o som do chao em que pisou.
-- solo = {ids = {asset, comeco, altura, fim}, vol, tom, agudo, medio}
S.passo = {min = 6, max = 70, varia = 0.08}
S.solo = {
	grama = {ids = {{9120062559, 0, 17, 0.35}, {9120063194, 0, 15, 0.4}, {9120062817, 0, 13, 0.4}, {9120062559, 0, 17, 0.35}}, vol = 0.13, tom = 0.9, agudo = -10, medio = -2},
	terra = {ids = {{9118616114, 0.06, 176, 0.3}, {9118597103, 0, 240, 0.3}, {9114109300, 0.03, 300, 0.35}, {9118616114, 0.06, 176, 0.3}}, vol = 0.1, tom = 0.85, agudo = -30, medio = -6},
	areia = {ids = {{9114166137, 0.22, 8, 0.5}}, vol = 0.5, tom = 0.95, agudo = -40, medio = -6},
	pedra = {ids = {{9114523345, 0, 44, 0.25}, {9114523161, 0, 81, 0.25}, {9114523629, 0, 60, 0.25}, {9114523345, 0, 44, 0.25}}, vol = 0.12, tom = 1, agudo = -18, medio = -4},
	madeira = {ids = {{9120880575, 0, 64, 0.35}, {9120880810, 0, 52, 0.4}, {9120880067, 0, 38, 0.3}, {9120880575, 0, 64, 0.35}}, vol = 0.09, tom = 1.05, agudo = -20, medio = -4},
	neve = {ids = {{9119310905, 0, 37, 0.3}, {9119310649, 0, 31, 0.3}, {9119310368, 0, 35, 0.25}, {9119310905, 0, 37, 0.3}}, vol = 0.14, tom = 0.85, agudo = -12, medio = -2},
	agua = {ids = {{9117943083, 0, 9, 0.4}, {9117943121, 0, 11, 0.3}, {9117943465, 0, 7, 0.35}, {9117943083, 0, 9, 0.4}}, vol = 0.2, tom = 0.9, agudo = -14, medio = -4},
	lama = {ids = {{9117943083, 0, 9, 0.4}, {9117943465, 0, 7, 0.35}, {9117943083, 0, 9, 0.4}, {9117943465, 0, 7, 0.35}}, vol = 0.23, tom = 0.65, agudo = -30, medio = -10},
}
-- NADO (10/12) [PROVISORIO]: aneis leves na superficie a cada remada
S.nado = {cada = 0.9, cadaParado = 2.2, gotasSacudir = 30}
-- AGUA (10/12, r2): o usuario achou o som de respingo "forcado, estourando bolhas". Agora e UMA agua continua (corpo cortando a
-- agua, 9112865271) que so sobe e desce de volume: leve a cada remada ou passo no raso. [PROVISORIO]
-- fundo/onda = volume constante / o quanto cada movimento soma; sobe/cai = segundos; volta = laco {de, ate} s do audio
S.agua = {ids = {{9112865271, 10.2, 200, 21.4}}, vol = 0.42, tom = 0.95, min = 6, max = 60, agudo = -8, medio = -1,
	fundoNado = 0.22, ondaNado = 0.2, fundoBoia = 0.09, ondaBoia = 0.07, ondaPasso = 0.38, sobe = 0.16, cai = 0.45}
S.soloPadrao = "terra"
S.material = {                                            -- material do chao -> solo (o que faltar usa soloPadrao)
	Grass = "grama", LeafyGrass = "grama", Fabric = "grama",
	Ground = "terra", Mud = "lama", Water = "agua",
	Sand = "areia", Sandstone = "pedra",
	Rock = "pedra", Slate = "pedra", Basalt = "pedra", Limestone = "pedra", Granite = "pedra", Marble = "pedra", Cobblestone = "pedra",
	Brick = "pedra", Concrete = "pedra", Pavement = "pedra", Asphalt = "pedra", CrackedLava = "pedra", CeramicTiles = "pedra", Plaster = "pedra",
	Metal = "pedra", DiamondPlate = "pedra", CorrodedMetal = "pedra",
	Wood = "madeira", WoodPlanks = "madeira", RoofShingles = "madeira", Cardboard = "madeira",
	Snow = "neve", Glacier = "neve", Ice = "neve", Salt = "neve",   -- Salt = neve compactada da Tundra
}
S.materialTerreno = {Pavement = "areia", CrackedLava = "grama"}   -- so no terreno: nas Costas estes materiais sao areia e grama
-- RASTRO (10/12): efeito leve onde a pata pisa, so no cliente. [PROVISORIO]
-- tam = {comeco, fim} (studs), vida (s), vel = {min, max} para cima, peso (queda), transp (0 = opaco), n = {andando, correndo}; sem cor = cor do proprio chao
S.rastro = {ligado = true, alcance = 80, textura = "rbxasset://textures/particles/smoke_main.dds", toque = 0.7}
-- clareia = quanto a poeira fica mais clara que o chao (para aparecer; negativo = mais escura)
S.rastro.solo = {
	terra = {tam = {0.8, 2.6}, vida = 0.9, vel = {1, 3}, abre = 70, peso = 2, transp = 0.2, n = {4, 12}, clareia = 0.35},
	areia = {tam = {0.8, 2.3}, vida = 0.8, vel = {0.8, 2.6}, abre = 70, peso = 3, transp = 0.2, n = {4, 11}, clareia = 0.5},
	neve = {tam = {0.8, 2.6}, vida = 0.9, vel = {3, 6.5}, abre = 55, peso = 6, transp = 0.1, n = {5, 14}, cor = Color3.fromRGB(205, 218, 238)},
	grama = {tam = {0.45, 0.35}, vida = 0.8, vel = {10, 16}, abre = 40, peso = 26, transp = 0, n = {3, 8}, clareia = 0.2},
	pedra = {tam = {0.7, 2.6}, vida = 0.8, vel = {1.5, 3.5}, abre = 65, peso = 0, transp = 0.4, n = {1, 7}, clareia = 0.4},
	madeira = {tam = {0.6, 2}, vida = 0.7, vel = {1, 2.5}, abre = 65, peso = 0, transp = 0.5, n = {1, 5}, clareia = 0.45},
	agua = {tam = {0.6, 1.1}, vida = 0.8, vel = {9, 16}, abre = 40, peso = 34, transp = 0, n = {8, 18}, cor = Color3.fromRGB(235, 245, 252)},
	lama = {tam = {0.5, 0.35}, vida = 0.6, vel = {8, 13}, abre = 45, peso = 30, transp = 0, n = {3, 9}, clareia = -0.45},
}
-- clipe -> {{segundo do clipe, som}, ...} (o segundo e o do clipe: acompanha a velocidade dele)
local MORDE = {{0.46, "mordida"}}
local ARRANHA = {{0.3, "garra"}}
local FLANCO = {{0.05, "rosnaCurto"}, {1.1, "mordida"}}
local LEVANTA = {{0.5, "suspira"}}
local GOLPE = {{0, "golpeado"}, {0.15, "dor"}}
local CAI = {{0.74, "tombo"}, {1.2, "suspira"}}
S.clipe = {
	Farejar = {{0.4, "fareja"}, {1.9, "fareja"}},
	FarejarAndando = {{0.3, "fareja"}, {1.6, "fareja"}},
	Bocejar = {{0.3, "boceja"}},
	Sacudir = {{0.3, "sacode"}, {0.75, "sacode"}, {1.2, "sacode"}},
	SacudirAgua = {{0.3, "sacode"}, {0.75, "sacode"}, {1.2, "sacode"}, {1.55, "sacode"}},
	Espreguicar = {{1.2, "suspira"}},
	Rosnar = {{0.1, "rosna"}},
	RosnadoAmeaca = {{0.4, "rosna"}}, UivoEmPe = {{1.5, "uivo"}}, UivoSentado = {{1.5, "uivo"}}, Uivo = {{0.8, "uivo"}},
	Cavar = {{0.6, "folhas"}, {1.6, "folhas"}, {2.6, "folhas"}}, Saudacao = {{0.5, "fareja"}, {2, "fareja"}}, Ganido = {{0.6, "ganido"}, {1.9, "ganido"}}, LatidoAviso = {{0.75, "latido"}, {1.3, "latido"}},
	-- 21/12: tempos lidos na propria animacao (mordida, puxao, mandibula que fecha, lingua)
	Comer = {{1.2, "mastiga"}, {1.45, "rasga"}, {2.5, "mastiga"}, {2.75, "rasga"}, {3.98, "mastiga"}, {4.43, "mastiga"}, {4.85, "mastiga"}, {5.34, "mastiga"}, {5.8, "mastiga"}, {6.25, "mastiga"}},
	Beber = {{1.1, "lambe"}, {1.43, "lambe"}, {1.77, "lambe"}, {2.1, "lambe"}, {2.43, "lambe"}, {2.77, "lambe"}, {3.1, "lambe"}, {4.6, "lambe"}, {4.93, "lambe"}, {5.27, "lambe"}, {5.6, "lambe"}, {5.9, "lambe"}},
	DormirEnrolado = {{0.3, "dorme"}, {3.1, "dormeSolta"}},
	PerseguirRabo = {{0.3, "animado"}, {0.75, "animado"}, {1.2, "animado"}, {1.65, "animado"}, {2.1, "animado"}, {2.55, "animado"}, {3, "animado"}},
	Espreita = {{0.1, "rocar"}},
	Bote = {{1.2, "vento"}}, PulinhoBrincar = {{0.4, "respira"}, {1.05, "respira"}}, ConviteBrincar = {{0.5, "respira"}}, RolarBarriga = {{1.6, "folhas"}, {3.2, "suspira"}}, Deitar = {{2, "suspira"}},
	Mordida = MORDE, Mordida_Andando = MORDE, Garra = ARRANHA, Garra_Andando = ARRANHA,
	Hab_MordidaFlanco = FLANCO, Hab_MordidaFlancoLado = FLANCO,
	ReacaoFrente = GOLPE, ReacaoE = GOLPE, ReacaoD = GOLPE,
	QuedaLadoE = CAI, QuedaLadoD = CAI,
	LevantarLadoE = LEVANTA, LevantarLadoD = LEVANTA,
	Impacto = {{0.05, "golpeado"}, {0.4, "morre"}},
	Hab_UivoAncestral = {{0.1, "ventoUivo"}, {0.5, "uivo"}},
	Hab_SaltoPredatorio = {{0.3, "vento"}},
	Hab_Investida = {{0.15, "vento"}, {0.3, "folhas"}},
	Montar_E = {{0.3, "roupa"}, {1.3, "pegaSela"}, {2.35, "roupa"}}, Montar_D = {{0.3, "roupa"}, {1.3, "pegaSela"}, {2.35, "roupa"}},
	Desmontar_E = {{0.2, "pegaSela"}, {0.9, "roupa"}}, Desmontar_D = {{0.2, "pegaSela"}, {0.9, "roupa"}},
}
S.repouso = {Repouso = true, RepousoVivo = true, Deitado = true, Descanso = true}          -- respiracao leve parado
S.respiraCada = 4
S.laco = {DormirEnrolado = 0.5, Espreita = 0.5}           -- 21/12: clipes em laco so soam quando mandam no corpo (peso minimo)
S.mudo = {Espreita = 0.35}                                -- espreitando: passo quase mudo (vezes o volume)
S.carinho = {primeiro = 0.7, cada = 2.4}                  -- s: suspiro calmo enquanto a mao esta no pelo
S.ofegaApos, S.ofegaResto = 2, 2.5                        -- s correndo para ofegar; s de ofego depois de parar
-- passos: a pata "bate" quando desce ate perto da altura de apoio depois de ter subido (altura no espaco do lobo, studs)
S.patas = {"DedosE", "DedosD", "PeE", "PeD"}
S.pataSobe, S.pataBate, S.pataAr = 0.2, 0.06, 1.1           -- medido: no chao 0; andar 0,35; trote 0,52; corrida 0,95; mais alto = pulo
S.passoMin = 0.1                                          -- s entre dois passos da MESMA pata
S.alcancePassos = 90
return S
