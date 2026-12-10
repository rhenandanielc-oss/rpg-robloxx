-- SonsCrocodilo (ModuleScript em ReplicatedStorage.CrocodiloSons) - biblioteca dos sons do Crocodilo Primordial (10/12/2026, lote "Sons e
-- acertos"). Quem toca: SonsCrocodilo_Cliente (so cliente; nada no servidor, nenhuma regra muda).
-- Decisoes do usuario (10/12): natural, grave e TRANQUILO, sem forcar nem exagerar; pouca voz fora do combate; silencio na espreita;
-- bramido ouvido a cerca de 150 studs. Audio: so Pro Sound Effects, da biblioteca gratuita do Roblox (uso livre dentro do Roblox).
-- Sons, volumes, tons e demais distancias [PROVISORIO]: precisam do ouvido do usuario. RETORNO: S.ligado = false.
-- id = {asset, segundo onde o som comeca, altura medida (pico RMS x1000)}: o volume e igualado pela altura (todos a ~150).
-- som = {ids, vol, tom, varia (+-tom), min/max (studs), dur (s: comeca a sumir), entra/sai (fades), abafa (dB nos agudos),
--        canal = "voz" (uma por vez), cada (s: intervalo minimo entre dois iguais), preso = some se o clipe que o chamou parar}
local S = {}
S.ligado = true
S.volume = 1                                              -- volume geral do crocodilo
S.altura, S.ganhoMax = 150, 5
S.som = {
	-- corpo
	passo = {ids = {{9114080407, 0, 73}, {9114080709, 0, 80}}, vol = 0.6, tom = 1.2, varia = 0.08, min = 8, max = 80, dur = 0.5, sai = 0.4},
	-- passo por tipo de solo (pedido do usuario 10/12, guia DOCS/PASSOS-POR-SOLO.md): o solo entra baixinho por cima do peso ("passo")
	solo_grama = {ids = {{9120062559, 0, 17}, {9120063194, 0, 15}, {9120062817, 0, 13}}, vol = 0.8, tom = 0.75, varia = 0.08, min = 8, max = 60, dur = 0.5, sai = 0.1, abafa = 0, medio = 2, ganho = 12},
	solo_terra = {ids = {{9118616114, 0.06, 176}, {9118597103, 0, 240}, {9114109300, 0.03, 300}}, vol = 0.5, tom = 0.7, varia = 0.08, min = 8, max = 60, dur = 0.4, sai = 0.1, abafa = -12, medio = -2},
	solo_areia = {ids = {{9114166137, 0.22, 8}}, vol = 0.5, tom = 0.8, varia = 0.12, min = 8, max = 60, dur = 0.35, sai = 0.1, abafa = 0, medio = 5, ganho = 20},
	solo_pedra = {ids = {{9114523345, 0, 44}, {9114523161, 0, 81}, {9114523629, 0, 60}}, vol = 0.5, tom = 0.8, varia = 0.08, min = 8, max = 60, dur = 0.3, sai = 0.1, abafa = -10, medio = -2},
	solo_madeira = {ids = {{9120880575, 0, 64}, {9120880810, 0, 52}, {9120880067, 0, 38}}, vol = 0.4, tom = 0.8, varia = 0.08, min = 8, max = 60, dur = 0.4, sai = 0.1, abafa = -10, medio = -1},
	solo_neve = {ids = {{9119310905, 0, 37}, {9119310649, 0, 31}, {9119310368, 0, 35}}, vol = 0.5, tom = 0.72, varia = 0.08, min = 8, max = 60, dur = 0.4, sai = 0.1, abafa = -8, medio = -1},
	solo_lama = {ids = {{9117943083, 0, 9}, {9117943465, 0, 7}}, vol = 0.6, tom = 0.58, varia = 0.08, min = 8, max = 60, dur = 0.6, sai = 0.1, abafa = -16, medio = -3, ganho = 20},
	passoAgua = {ids = {{9114081779, 0, 32}, {9114081514, 0, 48}, {9114081952, 0, 30}, {9114081426, 0, 31}}, vol = 0.75, tom = 0.95, varia = 0.08, min = 8, max = 80, dur = 0.7, sai = 0.5},
	arrasta = {ids = {{9117933779, 1.1, 105}, {9117932765, 0.4, 148}}, vol = 0.7, tom = 0.8, varia = 0.06, min = 6, max = 55, dur = 0.8, entra = 0.15, sai = 0.4, abafa = -10, cada = 1},
	pouso = {ids = {{9113469691, 0.47, 695}, {9114126591, 0.42, 644}}, vol = 0.65, tom = 0.8, varia = 0.05, min = 12, max = 120, dur = 0.9, sai = 0.4, cada = 0.8},
	pousoLeve = {ids = {{9113469775, 0, 39}}, vol = 0.9, tom = 0.7, varia = 0.05, min = 8, max = 60, dur = 0.5, sai = 0.4},
	-- agua
	bracada = {ids = {{9120348411, 0, 67}, {9120344706, 0.3, 58}, {9120342033, 0.3, 37}}, vol = 1.2, tom = 1, varia = 0.1, min = 8, max = 70, dur = 1, sai = 0.5},
	entraAgua = {ids = {{9120609628, 0.9, 74}, {9120609652, 0.2, 69}}, vol = 0.7, tom = 0.75, varia = 0.05, min = 10, max = 90, dur = 1.3, entra = 0.1, sai = 0.6, cada = 1.6},
	saiAgua = {ids = {{9120548809, 0, 180}, {9120548576, 0, 191}}, vol = 0.25, tom = 0.8, varia = 0.05, min = 10, max = 90, dur = 1.6, sai = 0.8, abafa = -6, cada = 1.6},
	mergulha = {ids = {{9119481909, 0, 158}}, vol = 0.6, tom = 0.8, varia = 0.05, min = 10, max = 90, dur = 1.4, entra = 0.08, sai = 0.6, cada = 1.5},
	bolhas = {ids = {{9126194739, 0.3, 64}}, vol = 0.28, tom = 0.85, varia = 0.05, min = 8, max = 60, dur = 1.4, entra = 0.2, sai = 0.6, cada = 2},
	esguicho = {ids = {{9120585252, 0, 182}, {9119476512, 0, 181}}, vol = 0.65, tom = 0.85, varia = 0.05, min = 14, max = 130, dur = 1.8, sai = 0.8, abafa = -5, cada = 0.8},
	-- voz
	respira = {ids = {{9113629973, 0, 43}, {9113630346, 0, 81}}, vol = 0.3, tom = 0.68, varia = 0.05, min = 5, max = 35, dur = 1, entra = 0.1, sai = 0.5, abafa = -6},
	suspira = {ids = {{9113630346, 0.2, 81}}, vol = 0.4, tom = 0.62, varia = 0.04, min = 6, max = 45, dur = 1.5, entra = 0.15, sai = 0.6, abafa = -6, canal = "voz"},
	sibilo = {ids = {{9114809008, 2.1, 82}, {9114808927, 2.6, 130}}, vol = 0.8, tom = 0.75, varia = 0.03, min = 12, max = 110, dur = 1.5, entra = 0.25, sai = 0.6, abafa = -8, canal = "voz", preso = true},
	bramido = {ids = {{9116294371, 0.65, 151}}, vol = 0.45, tom = 0.8, min = 35, max = 190, entra = 0.1, canal = "voz", preso = true},
	treme = {ids = {{9126194796, 0.6, 80}}, vol = 0.6, tom = 0.7, min = 12, max = 70, dur = 1.2, entra = 0.4, sai = 0.5, preso = true},
	dor = {ids = {{9116291909, 0, 405}}, vol = 0.5, tom = 0.72, varia = 0.05, min = 12, max = 110, sai = 0.3, canal = "voz", cada = 0.6},
	rosna = {ids = {{9116300504, 2.3, 259}}, vol = 0.35, tom = 0.72, varia = 0.04, min = 10, max = 80, dur = 1.2, entra = 0.1, sai = 0.4, canal = "voz", cada = 2},
	morre = {ids = {{9116300504, 3, 259}}, vol = 0.45, tom = 0.6, min = 12, max = 110, dur = 1.3, entra = 0.05, sai = 0.6, canal = "voz"},
	-- ataques
	estalo = {ids = {{9119055413, 0, 60}}, vol = 0.26, tom = 0.72, varia = 0.06, min = 12, max = 100, cada = 0.25},                 -- as mandibulas fecham (com ou sem presa)
	carne = {ids = {{9116484863, 0, 194}}, vol = 1, tom = 0.72, varia = 0.06, min = 12, max = 100, abafa = -5, cada = 0.3},          -- so quando ACERTOU
	osso = {ids = {{9113540587, 0, 89}}, vol = 0.3, tom = 0.65, varia = 0.05, min = 10, max = 80, abafa = -8, cada = 0.3},
	golpeado = {ids = {{9113487470, 0, 137}, {9113484620, 0, 197}}, vol = 0.5, tom = 0.8, varia = 0.06, min = 10, max = 100, cada = 0.4},
	vento = {ids = {{9113077334, 0.55, 115}}, vol = 0.4, tom = 0.85, varia = 0.05, min = 12, max = 100, dur = 0.5, entra = 0.05, sai = 0.4, cada = 0.5},
	caudaTerra = {ids = {{9114109300, 0, 385}}, vol = 0.55, tom = 0.75, varia = 0.05, min = 14, max = 120, abafa = -4, cada = 0.5},
	baque = {ids = {{9113487470, 0, 137}}, vol = 0.7, tom = 0.65, varia = 0.05, min = 14, max = 120, cada = 0.3},                    -- a cauda acertou alguem
	gole = {ids = {{9114171960, 0.25, 71}}, vol = 0.6, tom = 0.6, varia = 0.05, min = 8, max = 60},
	mastiga = {ids = {{9116484863, 0, 194}}, vol = 0.45, tom = 0.65, varia = 0.08, min = 8, max = 60, abafa = -10},
	-- montaria
	sela = {ids = {{9113822732, 0, 106}, {9113819837, 0, 128}}, vol = 0.3, tom = 0.9, varia = 0.05, min = 6, max = 50},
}
-- clipe -> {{segundo do clipe, som, true = so uma vez (nao repete no laco)}, ...}; "agua:x" so com agua embaixo, "seco:x" so fora dela
local BOTE = {{0.43, "estalo"}}
local SEGURA = {{0.6, "rosna", true}}                    -- so com uma presa na boca
local SOLTA = {{0.3, "vento"}}
local ESMAGA = {{0.45, "estalo"}, {0.5, "osso"}, {1.18, "estalo"}, {1.23, "osso"}}
local MONTA = {{1, "sela"}, {2.4, "sela"}, {3.1, "sela"}}
local DESCE = {{0.7, "sela"}, {1.1, "sela"}, {2.2, "sela"}}
local CAUDA = {{0.35, "vento"}, {0.55, "agua:esguicho"}, {0.55, "seco:caudaTerra"}}
S.clipe = {
	Mordida = BOTE, MordidaLateralEsquerda = BOTE, MordidaLateralDireita = BOTE,
	BoteAquatico = {{0.3, "agua:esguicho"}, {0.6, "estalo"}},
	ArremessarPresaE_Boca0 = SOLTA, ArremessarPresaD_Boca0 = SOLTA,
	SegurarPresa_Boca0 = SEGURA, SegurarPresaAgua_Boca0 = SEGURA, SegurarLadoE_Boca0 = SEGURA, SegurarLadoD_Boca0 = SEGURA,
	MordidaEsmagadora_Boca0 = ESMAGA, EsmagarLadoE_Boca0 = ESMAGA, EsmagarLadoD_Boca0 = ESMAGA,
	ArrastarPresa = {{0.3, "seco:arrasta"}, {1.2, "seco:arrasta"}},
	EmboscadaSaida = {{0.33, "agua:esguicho"}}, EmboscadaVoo = {{0.1, "vento", true}},
	EmboscadaPouso = {{0.02, "agua:esguicho"}, {0.02, "seco:pouso"}, {0.05, "estalo"}},
	CaudaDeMare = CAUDA, CaudaDeMareTerra = CAUDA,
	Mergulho = {{0.25, "mergulha"}, {1, "bolhas"}}, Emersao = {{0.6, "saiAgua"}},
	ReacaoGolpe = {{0, "golpeado"}, {0.03, "dor"}},
	Morte = {{0.1, "morre"}, {0.72, "seco:pouso"}, {0.72, "agua:mergulha"}},
	Comer = {{0.58, "estalo"}, {0.63, "carne"}, {1.27, "mastiga"}, {1.97, "mastiga"}},
	Engolir = {{0.7, "mastiga"}, {1.15, "gole"}, {1.37, "mastiga"}},
	AmeacaInflada = {{0.3, "sibilo"}, {1.68, "estalo"}}, Ameaca = {{0.3, "sibilo"}},
	Alerta = {{0.2, "respira"}},
	Bramido = {{0.8, "treme"}, {2.1, "bramido"}},
	Deitar = {{0.9, "seco:arrasta"}, {1.65, "seco:pousoLeve"}}, Levantar = {{0.4, "seco:arrasta"}},
	DeitadoBocaAberta = {{2, "respira"}}, DescansoDeitado = {{1, "suspira"}},
	Montar = MONTA, MontarDireita = MONTA, Desmontar = DESCE, DesmontarDireita = DESCE,
}
S.respiraEm, S.respiraCada = {Repouso = true}, 6          -- respiracao leve parado em terra (na agua = espreita = silencio)
S.funda = 4.7                                             -- profundidade em que o corpo nada (Corpo.olhos)
S.bracadaCada = 1                                         -- s entre bracadas na velocidade do clipe de nado
S.pataSobe, S.pataBate, S.passoMin = 0.35, 0.18, 0.22
S.alcancePassos = 100
S.soloPadrao = "terra"
S.pesoSolo = {grama = 0.8, areia = 0.8, neve = 0.7, lama = 0.7}   -- o peso grave do passo, mais macio no chao fofo (o resto = 1)
S.material = {                                            -- material do chao -> solo (o que faltar usa soloPadrao)
	Grass = "grama", LeafyGrass = "grama", Fabric = "grama", Ground = "terra", Mud = "lama", Sand = "areia", Sandstone = "pedra",
	Rock = "pedra", Slate = "pedra", Basalt = "pedra", Limestone = "pedra", Granite = "pedra", Marble = "pedra", Cobblestone = "pedra",
	Brick = "pedra", Concrete = "pedra", Pavement = "pedra", Asphalt = "pedra", CrackedLava = "pedra", CeramicTiles = "pedra", Plaster = "pedra",
	Metal = "pedra", DiamondPlate = "pedra", CorrodedMetal = "pedra",
	Wood = "madeira", WoodPlanks = "madeira", RoofShingles = "madeira", Cardboard = "madeira",
	Snow = "neve", Glacier = "neve", Ice = "neve", Salt = "neve",
}
S.materialTerreno = {Pavement = "areia", CrackedLava = "grama", Limestone = "areia"}   -- so no terreno: nas Costas sao areia e grama; Limestone = areia compactada (Costas e Deserto)
S.abafado = {agudo = -40, medio = -14, grave = 0, volume = 0.6}   -- crocodilo submerso ou camera debaixo d'agua
-- id do clipe -> nome (gerado de TestePlayCrocodilo.PUBLICADOS por review/sons_1012/gerar_sons.py)
S.nomes = {
	["80976557082228"] = "Comer",
	["115037872654294"] = "Engolir",
	["91889137025932"] = "RepousoParaAndar",
	["92746541160523"] = "AndarParaRepouso",
	["113918301553836"] = "AndarParaCorrida",
	["75568606971344"] = "CorridaParaAndar",
	["95520915372625"] = "Arrancada",
	["101955262875924"] = "Frenagem",
	["106596244217333"] = "CurvaLentaEsquerda",
	["110075426635118"] = "CurvaLentaDireita",
	["83409656863464"] = "ReacaoGolpe",
	["89530916245252"] = "Observar",
	["110146116423130"] = "Alerta",
	["82322955482487"] = "Bramido",
	["102696534916450"] = "DeitadoBocaAberta",
	["127787471593542"] = "AmeacaInflada",
	["74450280297196"] = "ArrastarPresa",
	["139565485764271"] = "Morte",
	["73013923349964"] = "MordidaEsmagadora_Boca0",
	["124786019964847"] = "MordidaEsmagadora_Boca1",
	["87696381289893"] = "EsmagarLadoE_Boca0",
	["114495331814756"] = "EsmagarLadoE_Boca1",
	["82891459094953"] = "EsmagarLadoD_Boca0",
	["73426028096827"] = "EsmagarLadoD_Boca1",
	["99159798365878"] = "EmboscadaSaida",
	["92083858974007"] = "EmboscadaVoo",
	["72657538004085"] = "EmboscadaPouso",
	["106115040669782"] = "Deitar",
	["129695140356113"] = "DescansoDeitado",
	["129589827531009"] = "Levantar",
	["115877872313710"] = "CurvaAquaticaEsquerda",
	["92986723025108"] = "CurvaAquaticaDireita",
	["126830490613702"] = "Repouso",
	["98646112164706"] = "Andar",
	["115272333784340"] = "Corrida",
	["88739288667951"] = "VirarEsquerda",
	["137228868819230"] = "VirarDireita",
	["94945692347692"] = "Nado",
	["129814641798657"] = "NadoParado",
	["89955095625568"] = "EntradaAgua",
	["119745400492715"] = "SaidaAgua",
	["132275347125439"] = "Montar",
	["139319022754014"] = "MontarDireita",
	["125324391705049"] = "Desmontar",
	["137046524857997"] = "DesmontarDireita",
	["92621230916323"] = "CaudaDeMare",
	["112720252914077"] = "CaudaDeMareTerra",
	["125302587991250"] = "Espreita",
	["110162509330815"] = "Mergulho",
	["76981883245802"] = "AproximacaoSubmersa",
	["91876222332320"] = "Emersao",
	["90621448243182"] = "Mordida",
	["106502510215370"] = "MordidaLateralEsquerda",
	["103334618069970"] = "MordidaLateralDireita",
	["73553278181355"] = "BoteAquatico",
	["120811409452725"] = "SegurarPresa_Boca0",
	["108578390051527"] = "SegurarPresa_Boca1",
	["128311079752208"] = "SegurarPresaAgua_Boca0",
	["133458191258582"] = "SegurarPresaAgua_Boca1",
	["97762140732752"] = "SegurarLadoE_Boca0",
	["84707231494271"] = "SegurarLadoE_Boca1",
	["131997669267733"] = "SegurarLadoD_Boca0",
	["101032428866846"] = "SegurarLadoD_Boca1",
	["123977079930290"] = "SoltarPresa",
	["105005227251513"] = "ArremessarPresaE_Boca0",
	["136174779480142"] = "ArremessarPresaE_Boca1",
	["100376120838899"] = "ArremessarPresaD_Boca0",
	["80643918046782"] = "ArremessarPresaD_Boca1",
	["122170836035991"] = "Mordida",
	["135504884570544"] = "MordidaLateralEsquerda",
	["99810052057949"] = "MordidaLateralDireita",
	["124830008149908"] = "BoteAquatico",
	["89010901928331"] = "SegurarPresa_Boca0",
	["133521586260449"] = "SegurarPresa_Boca1",
	["132771344800139"] = "SegurarPresaAgua_Boca0",
	["111621021029739"] = "SegurarPresaAgua_Boca1",
	["137203686760588"] = "SegurarLadoE_Boca0",
	["118989810212933"] = "SegurarLadoE_Boca1",
	["72459606692411"] = "SegurarLadoD_Boca0",
	["127948103897166"] = "SegurarLadoD_Boca1",
	["130901764287883"] = "SoltarPresa",
	["76901089561505"] = "ArremessarPresaE_Boca0",
	["138740132666076"] = "ArremessarPresaE_Boca1",
	["96755398899370"] = "ArremessarPresaD_Boca0",
	["85691130710637"] = "ArremessarPresaD_Boca1",
}
return S
