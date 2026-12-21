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
	-- VERSAO CALMA (usuario, 11/12: os de 10/12 pareciam falsos e exagerados): um som por acao, baixo, sem agudos, perto do tom gravado.
	-- corpo: cada pata toca UM som, o do solo; o peso vem do grave dele
	solo_grama = {ids = {{9120062559, 0, 17}, {9120063194, 0, 15}, {9120062817, 0, 13}}, vol = 0.44, tom = 0.85, varia = 0.08, min = 7, max = 60, dur = 0.18, entra = 0.05, sai = 0.5, abafa = -10, medio = -2, ganho = 12},
	solo_terra = {ids = {{9118616114, 0.06, 176}, {9118597103, 0, 240}, {9114109300, 0.03, 300}}, vol = 0.7, tom = 0.8, varia = 0.08, min = 7, max = 60, dur = 0.16, entra = 0.05, sai = 0.6, abafa = -30, medio = -6},
	solo_areia = {ids = {{9118771547, 0.3, 100}, {9118771547, 1.1, 100}}, vol = 1.3, tom = 0.85, varia = 0.1, min = 7, max = 60, dur = 0.18, entra = 0.08, sai = 0.5, abafa = -25, medio = -2},
	solo_pedra = {ids = {{9114523345, 0, 44}, {9114523161, 0, 81}, {9114523629, 0, 60}}, vol = 0.46, tom = 0.9, varia = 0.08, min = 7, max = 60, dur = 0.14, entra = 0.03, sai = 0.4, abafa = -18, medio = -4},
	solo_madeira = {ids = {{9120880575, 0, 64}, {9120880810, 0, 52}, {9120880067, 0, 38}}, vol = 0.3, tom = 0.9, varia = 0.08, min = 7, max = 60, dur = 0.16, entra = 0.04, sai = 0.5, abafa = -20, medio = -4},
	solo_neve = {ids = {{9119310905, 0, 37}, {9119310649, 0, 31}, {9119310368, 0, 35}}, vol = 0.44, tom = 0.8, varia = 0.08, min = 7, max = 60, dur = 0.16, entra = 0.05, sai = 0.45, abafa = -12, medio = -2},
	solo_lama = {ids = {{9117943083, 0, 9}, {9117943465, 0, 7}}, vol = 0.66, tom = 0.7, varia = 0.08, min = 7, max = 60, dur = 0.2, entra = 0.06, sai = 0.5, abafa = -30, medio = -10, ganho = 20},
	arrasta = {ids = {{9118771547, 0.3, 16}}, vol = 0.15, tom = 0.8, varia = 0.06, min = 6, max = 45, dur = 1, entra = 0.3, sai = 1.2, abafa = -20, medio = -4, cada = 1, ganho = 9.4},   -- 14/12 usuario "Aumentar o arrasto", depois "Achei alto" (r1: vol 0.3, abafa -15, medio -3) (antes vol 0.12, entra 0.5, abafa -30, medio -6, ganho 5)
	pouso = {ids = {{9113470178, 0.15, 343}}, vol = 0.6, tom = 0.75, varia = 0.05, min = 10, max = 90, dur = 0.2, entra = 0.04, sai = 1.3, abafa = -40, medio = -14, cada = 0.8},
	-- voz: o chiado e de jacare gravado; o bramido e um ronco de garganta grave e calmo
	respira = {ids = {{9113586144, 1.1, 22}}, vol = 0.18, tom = 0.7, varia = 0.05, min = 5, max = 28, dur = 0.8, entra = 0.45, sai = 1, abafa = -20, medio = -4, ganho = 14},
	sibilo = {ids = {{9114809008, 1.9, 50}, {9114808824, 0.3, 42}}, vol = 0.2, tom = 0.95, varia = 0.03, min = 10, max = 80, dur = 1.9, entra = 0.8, sai = 1.6, abafa = -5, medio = 0, canal = "voz", preso = true},
	bramido = {ids = {{9125469893, 0.3, 100}}, vol = 0.2, tom = 0.85, min = 25, max = 170, dur = 1.35, entra = 1.3, sai = 1.3, abafa = -16, medio = -2, canal = "voz", preso = true},
	dor = {ids = {{9114808824, 0.6, 42}}, vol = 0.29, tom = 1, varia = 0.05, min = 10, max = 80, dur = 0.45, entra = 0.18, sai = 0.9, abafa = -6, medio = 0, canal = "voz", cada = 1},
	morre = {ids = {{9113586144, 1.1, 22}}, vol = 0.2, tom = 0.6, min = 8, max = 70, dur = 1, entra = 0.4, sai = 1.6, abafa = -20, medio = -4, canal = "voz", ganho = 14},
	-- ataques: o fechar da boca e, se acertou, um impacto abafado
	estalo = {ids = {{9119055413, 0.1, 60}}, vol = 0.24, tom = 0.85, varia = 0.06, min = 10, max = 80, entra = 0.04, abafa = -14, medio = -4, cada = 0.25},
	carne = {ids = {{9113470178, 0.15, 343}}, vol = 0.54, tom = 0.9, varia = 0.06, min = 10, max = 80, dur = 0.15, entra = 0.03, sai = 1.1, abafa = -40, medio = -10, cada = 0.35},
	golpeado = {ids = {{9113470178, 0.15, 343}}, vol = 0.48, tom = 0.95, varia = 0.06, min = 10, max = 80, dur = 0.12, entra = 0.03, sai = 0.9, abafa = -40, medio = -10, cada = 0.4},
	vento = {ids = {{9113077334, 0.35, 115}}, vol = 0.26, tom = 0.9, varia = 0.05, min = 10, max = 80, dur = 0.45, entra = 0.3, sai = 0.9, abafa = -18, medio = -2, cada = 0.5},
	impulso = {ids = {{9113077334, 0.4, 115}}, vol = 0.13, tom = 0.85, varia = 0.05, min = 10, max = 60, dur = 0.25, entra = 0.2, sai = 0.5, abafa = -24, medio = -4, cada = 0.4},   -- o ar da investida: o comeco do golpe
	baque = {ids = {{9113470178, 0.15, 343}}, vol = 0.77, tom = 0.7, varia = 0.05, min = 12, max = 100, dur = 0.2, entra = 0.03, sai = 1.3, abafa = -40, medio = -14, cada = 0.35},
	tombo = {ids = {{9113470178, 0.15, 343}}, vol = 0.8, tom = 0.6, min = 12, max = 100, dur = 0.3, entra = 0.04, sai = 1.7, abafa = -40, medio = -14},   -- 11/12 lote Morte: o corpo deitando de lado (mais grave e longo que o baque)
	-- montaria
	sela = {ids = {{9125408271, 0.12, 174}}, vol = 0.18, tom = 0.9, varia = 0.05, min = 6, max = 40, dur = 0.5, entra = 0.22, sai = 0.9, abafa = -24, medio = -6},
}
-- AGUA (a do Lobo, aprovada): UMA agua continua que so sobe e desce de volume. fundo = nadando/espreitando; onda = o quanto cada
-- movimento soma; sobe/cai = segundos; ids = {asset, inicio, altura, fim do laco}
S.agua = {ids = {{9112865271, 10.2, 200, 21.4}}, vol = 1.6, tom = 0.9, min = 8, max = 70, abafa = -10, medio = -1,
	fundoNado = 0.2, fundoBoia = 0, sobe = 0.45, cai = 1.2,
	onda = {passo = 0.3, bracada = 0.22, entra = 0.6, sai = 0.5, mergulha = 0.55, cauda = 0.7, salto = 0.8}}
-- clipe -> {{segundo do clipe, som, true = so uma vez (nao repete no laco)}, ...}; "agua:x" so com agua embaixo, "seco:x" so fora dela;
-- "agua:onda_x" nao toca som novo: sobe a agua continua
local BOTE = {{0.1, "impulso"}, {0.27, "estalo"}}
local ESMAGA = {{0.12, "impulso"}, {0.29, "estalo"}, {1.02, "estalo"}}
local MONTA = {{1, "sela"}, {3.1, "sela"}}
local DESCE = {{0.7, "sela"}}
local CAUDA = {{0.2, "seco:vento"}, {0.55, "agua:onda_cauda"}}
S.clipe = {
	Mordida = BOTE, MordidaLateralEsquerda = BOTE, MordidaLateralDireita = BOTE,
	BoteAquatico = {{0.3, "agua:onda_cauda"}, {0.44, "estalo"}},
	MordidaEsmagadora_Boca0 = ESMAGA, EsmagarLadoE_Boca0 = ESMAGA, EsmagarLadoD_Boca0 = ESMAGA,
	ArrastarPresa = {{0.3, "seco:arrasta"}},
	EmboscadaSaida = {{0.33, "agua:onda_salto"}},
	EmboscadaPouso = {{0.02, "agua:onda_salto"}, {0.02, "seco:pouso"}, {0.02, "estalo"}},
	CaudaDeMare = CAUDA, CaudaDeMareTerra = CAUDA,
	Mergulho = {{0.25, "agua:onda_mergulha"}}, Emersao = {{0.6, "agua:onda_sai"}},
	ReacaoGolpe = {{0, "golpeado"}, {0.06, "dor"}},
	Morte = {{0.1, "morre"}, {0.72, "seco:pouso"}, {0.72, "agua:onda_mergulha"}},
	MorteTerra = {{0.2, "morre", true}, {0.75, "seco:pouso", true}, {1.35, "seco:tombo", true}},   -- 11/12 lote Morte: gemido fraco, patas cedem, barriga bate no chao (r2: 1,35 s)
	MorteAgua = {{0.2, "morre", true}, {0.5, "agua:onda_mergulha", true}, {1.9, "agua:onda_mergulha", true}},   -- para de nadar; vira e afunda
	Comer = {{0.42, "estalo"}}, Engolir = {{0.54, "estalo"}},
	AmeacaInflada = {{0.3, "sibilo"}}, Ameaca = {{0.3, "sibilo"}},
	Bramido = {{1.5, "bramido"}},
	DescansoDeitado = {{1, "respira"}},
	Montar = MONTA, MontarDireita = MONTA, Desmontar = DESCE, DesmontarDireita = DESCE,
}
-- comeco-meio-fim (usuario, 11/12): todo som entra subindo (entra) e some devagar, como um eco curto (sai + cauda)
S.cauda = {tempo = 1, nivel = -13}                        -- eco leve no grupo: o fim de cada som nao corta
S.respiraEm, S.respiraCada = {Repouso = true}, 9          -- respiracao leve parado em terra (na agua = espreita = silencio)
-- 21/12 lote "Acabamento e sons": voz e corpo pelo TAMANHO (atributo Escala): menor = mais agudo, mais baixo e ouvido mais de perto. O Adulto
-- (tamanho 1) fica identico ao aprovado; tamanho^expoente. [PROVISORIO]. RETORNO: S.idade = {tom = 0, vol = 0, alcance = 0}
S.idade = {tom = -0.35, vol = 0.45, alcance = 0.45}
S.funda = 4.7                                             -- profundidade em que o corpo nada (Corpo.olhos)
S.bracadaCada = 1                                         -- s entre bracadas na velocidade do clipe de nado
S.pataSobe, S.pataBate, S.passoMin = 0.35, 0.18, 0.22
S.alcancePassos = 100
S.soloPadrao = "terra"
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
	["136289552741167"] = "Bramido",
	["102696534916450"] = "DeitadoBocaAberta",
	["127787471593542"] = "AmeacaInflada",
	["74450280297196"] = "ArrastarPresa",
	["139565485764271"] = "Morte",
	["107729587858404"] = "MorteTerra",
	["103891971412629"] = "MorteAgua",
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
