-- Urso Silvestre da Floresta Ancestral (28/12). A ursa cria os filhotes perto da caverna; o macho anda sozinho pelo resto do territorio. Avisa de verdade antes de atacar: levanta, ruge, falsa investida.
-- Kit: decisao do usuario (ficha urso-silvestre.md: Golpe Colossal, Rugido Protetor, Carga Selvagem, Fortaleza Viva; passivas Furia e Faro do Protetor). Elemento TERRA. Demais numeros: PROVISORIOS (regra 20).
-- k = escala do modelo aprovado (1 = 12,4 studs de comprimento). O adulto fica em 1,15: ombro de quase 9 studs, dentro do porte oficial (8 a 10).
return {
	ligado = true, especie = "Urso_Silvestre", nome = "Urso Silvestre", pacote = "Urso_Pacote", pasta = "Fauna_Urso", malha = "Urso_Silvestre", sela = "Urso_Sela", semPele = { Urso_Boca = true }, choco = "urso", elemento = "Terra", auraPelagem = "terra", refugio = "floresta", cuidar = "Cobrir com folhas",
	txt = { nome = "Urso", um = "um urso", do_ = "do urso", seu = "Seu urso" },
	padroes = { { "Castanho do Bosque", "castanho", 5 }, { "Negro da Floresta", "negro", 2 }, { "Mel Dourado", "mel", 2 } },
	corpos = { Filhote = 1, Jovem = 1, PreAdulto = 1, Adulto = 1 },
	corpo = {
		comprimento = 12.4, raio = 3, meia = 2.9, pega = 6.4, dentro = 0.05, boca = { 6, 5.2 }, frente = 6.4, tras = -6, calado = 5.4, circ = { { 4.6, 2.2 }, { 2.3, 2.9 }, { -0.2, 3.1 }, { -2.6, 3.1 }, { -4.4, 2.6 } },
		esferas = { { 2.8, 2.3, 4.9 }, { 5, 1.8, 5.6 }, { -3.4, 2.5, 4.9 } }, ff = 3.6, ft = -3.6, lado = 1.6, comp = 0.46, alto = 0.62, larg = 0.78,
	},
	clipes = { nado = "Nado", nadoParado = "NadoParado", carga = "CargaCorrida", impacto = "CargaImpacto", carinho = "Observar", primeiro = "Rugir", alerta = nil, fortaleza = { "FortalezaLaco", "FortalezaAndar" } },
	passos = { { clipe = "Andar", v = 3.23, entra = 0.3, sai = 0.22, min = 0.6, max = 1.5 }, { clipe = "AndarViagem", v = 5.75, entra = 4.7, sai = 4.1, min = 0.7, max = 1.5 }, { clipe = "AndarCorrido", v = 12.95, entra = 8.4, sai = 7.4, min = 0.62, max = 1.25 }, { clipe = "Corrida", v = 16.8, entra = 15, sai = 13.6, min = 0.8, max = 1.5 } },
	posturas = { Deitado = { desce = "Deitar", fica = "Deitado", sobe = "Levantar", sono = { "DeitadoParaDormir", "Dormir", "DormirParaDeitado" } }, Sentado = { desce = "Sentar", segura = true, sobe = "LevantarSentado" } },
	manias = { "Observar", "SacudirCorpo", "BocejarAlongar" }, avisos = { "AmeacaReal", "Ameaca", "InvestidaFalsa" }, morte = { clipe = "Morte", fica = "Morto" },
	basicos = { parado = { "GolpePata", "Mordida" }, mov = { "GarraMov_D", "MordidaMov", "GarraMov_E" } },
	-- quem mora em cada caverna: a ursa com dois filhotes e um macho que anda longe dela
	grupo = {
		{ corpo = "Adulto", k = 1.276, papel = "mae", vida = 1150, dano = 1.04, res = 0.16 }, { corpo = "Adulto", k = 1.397, papel = "comum", vida = 1265, dano = 1.1, res = 0.18 },
		{ corpo = "Filhote", k = 0.46, papel = "filhote", vida = 330, dano = 0.3, res = 0.06 }, { corpo = "Filhote", k = 0.5, papel = "filhote", vida = 350, dano = 0.3, res = 0.06 },
	},
	recuo = 0.25, luta = 0.9, esquiva = 0, dorme = 290, acorda = 245, corpo_s = 24, renasce = { 240, 420 }, renasceLonge = 170,
	-- movimento (studs, s, graus)
	andar = 5.4, trotar = 11, correr = 20, espreitar = 5, velAnda = 5.75, velFurtivo = 3, velNada = 4.6, velCarga = 29.4, velFortaleza = 1.6, velVira = 60, acel = 14, freia = 24,
	giroAnda = 62, giroTrota = 70, giroCorre = 62, giroParado = 60, aguaMax = 4.2, degrau = 4.4,
	-- percepcao (distancia ate ele)
	soNinho = true, ve = 80, avisa = 44, insiste = 31, ataca = 19, calma = 62, espera = 8, veAnimal = 38, folga = 100,
	-- luta
	golpe = 23, intervalo = { 0.2, 0.55 }, perde = 8, corridaMax = 13, emenda = 3, arma = 0.151, armaFilhote = 0.24, contraAnimal = 1.3, regenEspera = 16, regen = 0.025, energia = 100, energiaSeg = 4, tetoReducao = 0.65,
	golpes = { GolpePata = { 0.55, 9, 3.4, f = 1.1, vel = 1.15 }, Mordida = { 0.42, 8.6, 2.6, vel = 1.05 }, MordidaMov = { 0.36, 8.6, 2.6, vel = 1.1 }, GarraMov_D = { 0.42, 8.8, 3.4, vel = 1.1 }, GarraMov_E = { 0.42, 8.8, 3.4, vel = 1.1 } },
	-- poderes (numeros aprovados no laboratorio; o dano do Golpe cai com a distancia e o da Carga: PROVISORIOS)
	poderes = {
		golpe = { recarga = 8, gasto = 20, fator = 1.74, raio = 76, cheio = 26, minimo = 0.4, alto = 4, bate = 1.93 },
		rugido = { recarga = 20, gasto = 30, raio = 40, vel = 0.2, res = 0.25, dura = 10, agua = true },
		carga = { recarga = 12, gasto = 25, fator = 1.3, vel = 30, alcance = 45, giro = 45, passa = 12, de = 8, ate = 45, dura = 2.6 },
		fortaleza = { recarga = 25, gasto = 35, raio = 18, reserva = 600, dura = 8 },
	},
	furia = { limiar = 0.3, alcance = 20, dura = 6, recarga = 30, vel = 0.3, forca = 0.15 }, faro = { raio = 25, marca = 3, recarga = 15 },
	roubo = { dura = 150, correr = 25, nadar = 10, corta = 0.8, perde = 25 },
	caca = { acha = 80, dispara = 20, corre = 7, longe = 70, come = { 26, 40 }, vel = 23, fome = { 260, 520 } },
	rotina = { longe = { 45, 150 }, olha = { 10, 24 }, espaco = 44, costas = 6, sonoForte = 0.55, sonoFraco = 0.14, cenas = {
		{ clipe = "EmPeFarejar", peso = 2 }, { clipe = "CocarArvore", peso = 2, em = "arvore", perto = 1.3 }, { clipe = "PastarFrutos", peso = 3, em = "arbusto", laco = true, dura = { 12, 26 } }, { clipe = "VirarPedra", peso = 2 },
		{ clipe = "BeberBaixo", peso = 2, em = "agua", laco = true, dura = { 8, 14 } }, { clipe = "Pescar", peso = 2, em = "agua", laco = true, dura = { 14, 28 } }, { clipe = "BocejarAlongar", peso = 1 }, { clipe = "SacudirCorpo", peso = 1 },
	} },
	sono = { 50, 120 }, mapaMin = 50,
	tema = { Grossos = Color3.fromRGB(92, 70, 48), Finos = Color3.fromRGB(122, 96, 62), palha = Color3.fromRGB(104, 112, 62), Forro = Color3.fromRGB(120, 124, 70), Monte = Color3.fromRGB(98, 84, 56), cinza = Color3.fromRGB(86, 74, 58) },      -- cama de folhas e musgo
	ninho = { ligado = true, jogadoresPorNinho = 10, volta = { 1800, 3600 }, limpaDist = 440, guarda = 50, ataca = 30, salvo = 250, pegar = 3, alcance = 14 },
}
