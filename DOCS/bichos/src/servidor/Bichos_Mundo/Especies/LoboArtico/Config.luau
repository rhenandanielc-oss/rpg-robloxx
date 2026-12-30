-- Lobo Artico da Tundra Congelada (28/12). Um adulto solitario por toca (decisao do usuario de 20/11), agressivo: percebe de longe, ameaca pouco e persegue. Luta so com mordidas (usuario, 17/11: garra so em bicho pequeno).
-- Kit: Gelo e Ar (usuario, 16/11): Cometa Glacial, Uivo Boreal, Avalanche; passivas Instinto Boreal e Pelagem Polar. Numeros dos poderes: os aprovados no laboratorio em 19/11. O resto: PROVISORIO (regra 20).
-- k = escala do modelo aprovado (1 = 6,6 studs de ombro, dentro do porte oficial de 5,5 a 7).
return {
	ligado = true, especie = "Lobo_Artico", parentes = { Lobo_Ancestral = true }, nome = "Lobo Ártico", pacote = "LoboArtico_Pacote", pasta = "Fauna_LoboArtico", malha = "Lobo_Corpo", sela = "LoboArtico_Sela", semPele = { Casca_Gelo = true, Lobo_Casca = true }, choco = "loboartico", elemento = "Gelo", refugio = "tundra", cuidar = "Cobrir com pelo",
	txt = { nome = "Lobo Ártico", um = "um lobo ártico", do_ = "do lobo ártico", seu = "Seu lobo ártico" },
	padroes = { { "Branco Polar", "polar", 4 }, { "Cinza da Geada", "geada", 3 }, { "Prateado Boreal", "boreal", 3 } },
	corpos = { Filhote = 1, Jovem = 1, PreAdulto = 1, Adulto = 1 },
	corpo = {
		comprimento = 13.3, raio = 2, meia = 1.7, pega = 6.1, dentro = 0.04, boca = { 6.1, 5.1 }, frente = 6.6, tras = -5, calado = 3.7, circ = { { 5.1, 1.25 }, { 3, 1.65 }, { 0.8, 1.8 }, { -1.4, 1.75 }, { -3.2, 1.4 } },
		esferas = { { 2.2, 1.5, 4.4 }, { 4.3, 1.2, 5.2 }, { -2.4, 1.4, 4.2 } }, ff = 2.6, ft = -2.7, lado = 0.9, comp = 0.42, alto = 0.5, larg = 0.5,
		salto = { sai = 0.25, cai = 1.25, acaba = 2.05, clipe = "CometaPreparar", voo = "CometaVoo", pouso = "CometaPouso", alto = 3 },      -- o Cometa e feito de tres movimentos
	},
	clipes = { nado = "Nado", nadoParado = "NadoParado", carga = "AvalancheCorrida", carinho = "Farejar", primeiro = "Uivar" },
	passos = {
		{ clipe = "Andar", v = 3, entra = 0.3, sai = 0.22, min = 0.6, max = 1.7, curvas = { { 15, "AndarCurvaE", "AndarCurvaD" }, { 38, "AndarCurvaFechadaE", "AndarCurvaFechadaD" } } },
		{ clipe = "Trote", v = 6.67, entra = 4.7, sai = 4, min = 0.68, max = 1.9, curvas = { { 22, "TroteCurvaE", "TroteCurvaD" }, { 66, "TroteCurvaFechadaE", "TroteCurvaFechadaD" } } },
		{ clipe = "Corrida", v = 20.36, entra = 12.4, sai = 11, min = 0.58, max = 1.45, curvas = { { 32, "CorridaCurvaE", "CorridaCurvaD" }, { 88, "CorridaCurvaFechadaE", "CorridaCurvaFechadaD" } } },
	},
	posturas = { Deitado = { desce = "Deitar", fica = "Descanso", sobe = "LevantarDeitado", sono = { "Adormecer", "Dormindo", "Despertar" } }, Sentado = { desce = "Sentar", fica = "SentadoParado", sobe = "LevantarSentado" } },
	manias = { "Sacudir", "Farejar" }, avisos = { "Ameaca", "InvestidaAviso" }, morte = { clipe = "Morte", fica = "Morto" },
	basicos = { parado = { "Mordida1", "Mordida2" }, mov = { "Mordida1Mov", "Mordida2Mov" } },
	matilha = true, unidos = true,      -- 29/12 (usuario: como na vida real): alcateia de 4 por toca (antes um so)
	grupo = { { corpo = "Adulto", k = 1.1, papel = "mae", vida = 400, dano = 1, res = 0.05 }, { corpo = "Adulto", k = 1.05, papel = "comum", vida = 400, dano = 1, res = 0.05 }, { corpo = "Adulto", k = 1.01, papel = "comum", vida = 400, dano = 1, res = 0.05 }, { corpo = "Adulto", k = 0.97, papel = "comum", vida = 400, dano = 1, res = 0.05 } },
	luta = 0.6, esquiva = 0.05, tetoEsquiva = 0.35, dorme = 300, acorda = 255, corpo_s = 24, renasce = { 240, 420 }, renasceLonge = 170,
	-- movimento (studs, s, graus)
	andar = 4.6, trotar = 10, correr = 23, espreitar = 5, velAnda = 5, velFurtivo = 2, velNada = 5, velCarga = 20.4, velVira = 90, acel = 24, freia = 34, velRonda = 9.5,
	giroAnda = 90, giroTrota = 120, giroCorre = 110, giroParado = 95, aguaMax = 3, degrau = 4,
	-- percepcao (distancia ate ele)
	ve = 100, avisa = 56, insiste = 42, ataca = 27, calma = 78, espera = 5, veAnimal = 46, folga = 130,
	-- luta
	golpe = 10, intervalo = { 0.02, 0.16 }, perde = 10, corridaMax = 16, emenda = 4, arma = 0.24, contraAnimal = 1.3, regenEspera = 16, regen = 0.025, energia = 100, energiaSeg = 5, tetoReducao = 0.6,
	golpes = { Mordida1 = { 0.2, 9.2, 2.4 }, Mordida2 = { 0.2, 9.2, 2.4 }, Mordida1Mov = { 0.2, 9.2, 2.4 }, Mordida2Mov = { 0.2, 9.2, 2.4 } },
	poderes = {
		cometa = { recarga = 9, gasto = 22, fator = 0.8, vel = 40, de = 8, ate = 60, arMax = 1.55, alto = 10, prepara = 1, segue = 26, raio = 8, lento = 0.3, dura = 2 },
		uivo = { recarga = 22, gasto = 25, vel = 0.2, esq = 0.25, dura = 8, raio = 20, lento = 0.3, seg = 4, nota = 1.8 },
		avalanche = { recarga = 6, gasto = 15, fator = 1.2, vel = 24, alcance = 30, giro = 90, passa = 4, de = 8, ate = 32, dura = 2, cone = 10, angulo = 35, lento = 0.3, seg = 2, trilha = 2.5, fica = 3 },
	},
	instinto = { raio = 90, marca = 8, recarga = 12, vel = 0.12, esq = 0.1 }, pelagem = { gelo = 0.2, parado = 2, nota = 0.6 }, neve = { { -2600, 200 }, { 0, 0 } },
	roubo = { dura = 160, correr = 26, nadar = 9, corta = 0.8, perde = 26 },
	caca = { acha = 95, dispara = 24, corre = 9, longe = 90, come = { 24, 38 }, vel = 27, fome = { 200, 420 } },
	rotina = { longe = { 60, 200 }, olha = { 8, 18 }, espaco = 50, costas = 5, sonoForte = 0.4, sonoFraco = 0.12, noturno = true, cenas = {
		{ clipe = "Farejando", entra = "Farejar", sai = "PararFarejar", peso = 4, laco = true, dura = { 4, 9 } }, { clipe = "Uivando", entra = "Uivar", sai = "PararUivar", peso = 3, laco = true, dura = { 3.4, 4.2 }, hora = "noite" },
		{ clipe = "Uivando", entra = "Uivar", sai = "PararUivar", peso = 0.6, laco = true, dura = { 3.4, 4 }, hora = "dia" }, { clipe = "Bebendo", entra = "Beber", sai = "PararBeber", peso = 2, em = "agua", laco = true, dura = { 6, 12 } }, { clipe = "Sacudir", peso = 1 },
	} },
	sono = { 60, 130 }, mapaMin = 50,
	tema = { Grossos = Color3.fromRGB(112, 104, 98), Finos = Color3.fromRGB(150, 142, 134), palha = Color3.fromRGB(196, 202, 208), Forro = Color3.fromRGB(226, 232, 238), Monte = Color3.fromRGB(206, 214, 222), cinza = Color3.fromRGB(150, 156, 164) },      -- galhos claros forrados de pelo e neve
	ninho = { ligado = true, jogadoresPorNinho = 10, volta = { 1800, 3600 }, limpaDist = 440, guarda = 62, ataca = 38, salvo = 260, pegar = 3, alcance = 14 },
}
