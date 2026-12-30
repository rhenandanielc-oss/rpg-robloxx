-- Serpente Marinha das Costas Selvagens (28/12). Agil na agua e na praia (ate 20 studs da parte funda): espreita por baixo, investe, enrola e aperta com descargas eletricas.
-- Kit definido pelo usuario em 16/11: Espiral Aquatica, Investida Submersa, Correnteza; passivas Mordida Profunda e Anfibia Eletrica. Sem veneno. Elemento RAIO na lendaria: PROVISORIO. Numeros PROVISORIOS (regra 20).
-- k = tamanho em relacao ao adulto (1 = 38 studs; oficial: 30 a 45 de comprimento).
return {
	ligado = true, especie = "Serpente_Marinha", nome = "Serpente Marinha", pacote = "Serpente_Pacote", pasta = "Fauna_Serpente", malha = "Serpente_Marinha", sela = "Serpente_Sela", semPele = {}, choco = "serpente", elemento = "Raio", refugio = "costas", cuidar = "Molhar o ovo",
	txt = { nome = "Serpente", um = "uma serpente", do_ = "da serpente", seu = "Sua serpente", semLugar = "Ela precisa de água por perto" },
	padroes = { { "Azul Oceânico", "azul", 4 }, { "Verde Profundo", "verde", 3 }, { "Prateado Marinho", "prata", 2 } },
	corpos = { Filhote = 1, Jovem = 1, PreAdulto = 1, Adulto = 1 },
	corpo = {
		comprimento = 38.35, raio = 4, meia = 2, pega = 12, dentro = 0.05, boca = { 12, 3.4 }, sobe = 7, frente = 12.6, tras = -25.8, calado = 2.4,
		circ = { { 10.8, 1.5 }, { 7.6, 1.7 }, { 4.4, 1.8 }, { 1.2, 1.8 }, { -2, 1.8 }, { -5.2, 1.8 }, { -8.6, 1.7 }, { -12, 1.6 }, { -15.4, 1.4 }, { -18.8, 1.2 }, { -22.2, 1 } },
		esferas = { { 8, 1.7, 2.6 }, { 1, 1.8, 2 }, { -7, 1.7, 2 }, { -15, 1.5, 1.8 } }, ff = 7, ft = -9, lado = 1.4, comp = 1, alto = 0.5, larg = 0.45,
	},
	-- o mar: y da superficie, ate quantos studs da parte funda ela sai, altura minima sobre o fundo, a partir de quanto some da vista, quadrado do mapa, fundo minimo, chance de ir para a praia
	mar = {
		y = 8, terra = 20, folga = 1.2, some = 3, malha = 14, raso = 4.4, praia = 0.14, inclina = 35, naTerra = 0.92, morto = 2, curva = true, anel = 6.06, grosso = 1.8,
		sobe = { calma = 5, luta = 15, montado = 12 }, mergulho = { 8, 30 }, vaiFundo = 0.5,
		salto = { clipe = "SaltoMar", gira = "Rodopio", vel = 26, max = 3, dist = 72, funda = 11.5 }, mostra = { { "Erguer", 4 } }, arcos = { "Arcos", 20, 1.35, 7, 9 },      -- 28/12: movimentos do mar. dist = agua livre a frente; funda = quanto de agua; mostra = { movimento, fundura }
		cima = { "NadoParado", { "Nado", 18, 1.5 }, { "NadoRapido", 36, 1.4 }, entra = 24, sai = 20 }, baixo = { "FundoParado", { "Fundo", 16, 1.5 }, { "FundoRapido", 42, 1.4 }, entra = 22, sai = 18 },
	},
	clipes = { nado = "Nado", nadoParado = "NadoParado", carinho = "TerraParada", primeiro = "Ameaca", carga = "Investida" }, velCarga = 40, repouso = "TerraParada",
	passos = { { clipe = "Deslizar", v = 8.5, entra = 0.3, sai = 0.22, min = 0.45, max = 1.6 }, { clipe = "DeslizarRapido", v = 18, entra = 12.8, sai = 11, min = 0.6, max = 1.6 } },
	posturas = { Deitado = { desce = "Enrolar", fica = "Enrolada", sobe = "Desenrolar" }, Vigia = { desce = "Enrolar", fica = "Enrolada", sobe = "Desenrolar" }, Boiando = { desce = "NadoParado", fica = "NadoParado", sobe = "Mergulhar" }, Caido = { desce = "Morte", fica = "Morto", sobe = "Desenrolar" } },
	manias = {}, avisos = { "Ameaca" }, morte = { clipe = "Morte", fica = "Morto" },
	basicos = { parado = { "Mordida" }, mov = { "MordidaMov" } },
	grupo = { { corpo = "Adulto", k = 1.05, papel = "mae", vida = 700, dano = 1.04, res = 0.05 }, { corpo = "Adulto", k = 0.95, papel = "macho", vida = 650, dano = 1, res = 0.05 }, { corpo = "Jovem", k = 0.5, papel = "filhote", vida = 325, dano = 0.55, res = 0.03 } },
	luta = 0.7, esquiva = 0.15, tetoEsquiva = 0.15, dorme = 330, acorda = 285, corpo_s = 24, renasce = { 240, 420 }, renasceLonge = 170,
	-- movimento (studs, s, graus). Anfibia Eletrica: 15% mais rapida na agua e na praia
	andar = 12, trotar = 17, correr = 31, espreitar = 12, velAnda = 8.5, velFurtivo = 6, velNada = 18, velVira = 45, velRonda = 20, acel = 30, freia = 30,
	giroAnda = 75, giroTrota = 85, giroCorre = 85, giroParado = 80, aguaMax = 1e6, degrau = 5,
	-- percepcao (distancia ate ela)
	ve = 95, avisa = 54, insiste = 40, ataca = 26, calma = 80, espera = 5, veAnimal = 46, folga = 110,
	-- luta
	golpe = 11, intervalo = { 0.04, 0.24 }, perde = 9, corridaMax = 15, emenda = 3, arma = 0.187, armaFilhote = 0.24, contraAnimal = 1.3, regenEspera = 16, regen = 0.025, energia = 100, energiaSeg = 4, tetoReducao = 0.6,
	golpes = { Mordida = { 0.43, 13.4, 2.8, vel = 1.1 }, MordidaMov = { 0.43, 13.6, 2.8, vel = 1.1 } },
	poderes = {
		espiral = { recarga = 13, gasto = 26, passos = { 0.4, 0.6, 0.8, 1 }, raio = 0.2, alcance = 14, meia = 5, de = 5, ate = 15.5, larga = 60 },
		investida = { recarga = 9, gasto = 22, fator = 1.4, vel = 50, velTerra = 40, alcance = 35, alcTerra = 25, giro = 120, dura = 2.4, de = 16, ate = 38, passa = 6, fundo = 3.4, explode = 6, choque = 0.5 },
		correnteza = { recarga = 20, gasto = 28, comp = 20, compTerra = 10, larg = 11, dura = 6, vel = 10, arrasta = 15, lento = 0.15, aliado = 0.25, choque = 0.15 },
	},
	choque = { molhado = 1.25, cada = 4, tonto = { pequeno = 0.8, medio = 0.8, grande = 0.5, colossal = 0.2 } },
	sangra = { dano = 1.5, seg = 4, max = 4 }, vibra = { raio = 30, marca = 2.4, recarga = 7 },
	roubo = { dura = 150, correr = 32, nadar = 36, corta = 0.8, perde = 25 },
	miudas = { caranguejo = true, gaivota = true, lagarto = true },                -- fauna pequena do bioma que ele come (nao e "Presa" para os outros)
	caca = { acha = 80, dispara = 22, corre = 6, longe = 66, come = { 16, 26 }, vel = 33, fome = { 200, 420 } },
	rotina = { longe = { 40, 190 }, olha = { 6, 14 }, espaco = 46, sonoForte = 0.4, sonoFraco = 0.14, cenas = { { clipe = "SaltoMar", faz = "saltos", peso = 3.6, novo = true }, { clipe = "Erguer", faz = "mostra", peso = 2.4 }, { clipe = "Fundo", faz = "ronda", peso = 4 }, { clipe = "NadoParado", peso = 1.4, laco = true, dura = { 8, 18 } } } },
	sono = { 50, 110 }, mapaMin = 20,
	tema = { Grossos = Color3.fromRGB(96, 84, 62), Finos = Color3.fromRGB(74, 92, 66), palha = Color3.fromRGB(86, 112, 74), Forro = Color3.fromRGB(106, 126, 84), Monte = Color3.fromRGB(190, 172, 132), cinza = Color3.fromRGB(176, 164, 132) },      -- madeira trazida pelo mar e algas
	ninho = { ligado = true, jogadoresPorNinho = 10, volta = { 1800, 3600 }, limpaDist = 440, guarda = 56, ataca = 38, salvo = 250, pegar = 3, alcance = 14, raio = 4.2, ovos = { { 0, 0, 0.8 } } },
}
