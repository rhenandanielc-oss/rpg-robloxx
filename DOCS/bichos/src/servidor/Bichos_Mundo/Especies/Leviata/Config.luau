-- Leviata Jovem das Costas Selvagens (28/12). O maior animal do jogo: 60 studs, lento para virar, quase nao se mexe em terra. Mora so onde o mar e fundo; sobe para respirar.
-- Kit definido pelo usuario em 16/11: Onda Titanica, Mergulho Abissal (com Rugido Oceanico), Ruptura das Mares; passivas Porte Colossal e Pele Abissal. Elemento AGUA na lendaria: PROVISORIO. Numeros PROVISORIOS (regra 20).
-- k = tamanho em relacao ao adulto (1 = 60 studs; oficial: 55 a 80 de comprimento).
return {
	ligado = true, especie = "Leviata_Jovem", nome = "Leviatã Jovem", pacote = "Leviata_Pacote", pasta = "Fauna_Leviata", malha = "Leviata_Jovem", sela = "Leviata_Sela", semPele = {}, choco = "leviata", elemento = "Água", refugio = "costas", cuidar = "Molhar o ovo",
	txt = { nome = "Leviatã", um = "um leviatã", do_ = "do leviatã", seu = "Seu leviatã", semLugar = "Ele precisa de mar fundo por perto" },
	padroes = { { "Azul Abissal", "azul", 4 }, { "Negro Oceânico", "negro", 3 }, { "Prateado Profundo", "prata", 2 } },
	corpos = { Filhote = 1, Jovem = 1, PreAdulto = 1, Adulto = 1 },
	corpo = {
		comprimento = 60.3, raio = 10, meia = 6.4, pega = 27, dentro = 0.05, boca = { 27.8, 6.15 }, sobe = 12, frente = 29.5, tras = -29.9, calado = 5.2,
		circ = { { 26, 2.4 }, { 22, 2.7 }, { 17.6, 3.2 }, { 12.6, 4.8 }, { 7, 6.2 }, { 1, 6.4 }, { -5, 5.8 }, { -10.6, 4.4 }, { -15.6, 3.2 }, { -20.4, 2.6 }, { -25, 2.4 } },
		esferas = { { 21, 2.6, 6 }, { 10, 4.6, 6 }, { -2, 5.4, 6.4 }, { -16, 3, 5 } }, ff = 16, ft = -18, lado = 5, comp = 2.1, alto = 0.75, larg = 1.4,
	},
	-- o mar: y da superficie, ate quantos studs da parte funda ele se arrasta, altura minima sobre o fundo, a partir de quanto some da vista, quadrado do mapa, fundo minimo; nunca vai para a praia sozinho
	mar = {
		y = 8, terra = 20, folga = 1.4, some = 9.5, malha = 28, raso = 18, inclina = 26, naTerra = 0.17, morto = 5, curva = true, alto = 7, alcance = 800,
		sobe = { calma = 8, luta = 17, montado = 14 }, mergulho = { 24, 110 }, vaiFundo = 0.6, vira = { "VirarE", "VirarD", 34 },
		salto = { clipe = "SaltoMar", outro = "SaltoGiro", vel = 25, max = 2, dist = 130, funda = 40 }, mostra = { { "Espiar", 30 }, { "CaudaMar", 27 }, { "Rolar", 20 } },      -- 28/12: movimentos do mar. dist = agua livre a frente; funda = quanto de agua; mostra = { movimento, fundura }
		cima = { "NadoParado", { "Nado", 15, 1.5 }, { "NadoRapido", 34, 1.35 }, entra = 23, sai = 19 }, baixo = { "FundoParado", { "Fundo", 14, 1.5 }, { "FundoRapido", 38, 1.35 }, entra = 23, sai = 19 },
	},
	clipes = { nado = "Nado", nadoParado = "NadoParado", carinho = "NadoParado", primeiro = "Ameaca", carga = "FundoRapido" }, velCarga = 38, repouso = "TerraParada",
	passos = { { clipe = "Terra", v = 5.8, entra = 0.3, sai = 0.2, min = 0.45, max = 1.5 } },
	posturas = { Deitado = { desce = "TerraParada", fica = "TerraParada", sobe = "TerraParada" }, Boiando = { desce = "NadoParado", fica = "Descanso", sobe = "Respirar" }, Caido = { desce = "Morte", fica = "Morto", sobe = "Respirar" } },
	manias = {}, avisos = { "Ameaca", "Rugido" }, morte = { clipe = "Morte", fica = "Morto" },
	basicos = { parado = { "Mordida" }, mov = { "MordidaMov" } },
	grupo = { { corpo = "Adulto", k = 1.04, papel = "mae", vida = 2800, dano = 1.04, res = 0.1 }, { corpo = "Adulto", k = 0.96, papel = "macho", vida = 2600, dano = 1, res = 0.1 }, { corpo = "Jovem", k = 0.46, papel = "filhote", vida = 1100, dano = 0.5, res = 0.06 } },
	luta = 0.7, esquiva = 0, dorme = 520, acorda = 440, corpo_s = 30, renasce = { 420, 720 }, renasceLonge = 260,
	-- movimento (studs, s, graus): 34 graus por segundo; a mar aberto ganha 10%, em canal estreito perde 40% (Porte Colossal, em Poderes)
	andar = 14, trotar = 18, correr = 34, espreitar = 13, velAnda = 5.8, velFurtivo = 5, velNada = 15, velVira = 34, velRonda = 22, acel = 13, freia = 15,
	giroAnda = 34, giroTrota = 34, giroCorre = 34, giroParado = 34, aguaMax = 1e6, degrau = 5,
	-- percepcao (distancia ate ele)
	soNinho = true, ve = 130, avisa = 74, insiste = 54, ataca = 36, calma = 120, espera = 5, veAnimal = 60, folga = 160,
	-- luta
	golpe = 38, intervalo = { 0.15, 0.5 }, perde = 14, corridaMax = 16, emenda = 3, arma = 0.076, armaFilhote = 0.24, contraAnimal = 1.3, regenEspera = 18, regen = 0.02, energia = 100, energiaSeg = 3, tetoReducao = 0.6,
	golpes = { Mordida = { 0.62, 31, 6, vel = 1.2 }, MordidaMov = { 0.5, 31.5, 6, vel = 1.15 } },
	poderes = {
		onda = { recarga = 18, gasto = 35, fator = 1.4, ate = 60, angulo = 27, vel = 46, lento = 0.25, lentoSeg = 3, empurra = { pequeno = 25, medio = 15, grande = 8, colossal = 0 } },
		abissal = { recarga = 26, gasto = 40, dura = 4, fundo = 26, min = 13, vel = 38, raio = 14, fator = 1.7, frente = 10.9, longe = 24, rugido = 40, lento = 0.2, fraco = 0.15, seg = 5, aliado = 0.1 },
		ruptura = { recarga = 40, gasto = 50, dura = 5, raio = 20, fator = 0.3, puxa = 13, quanto = { pequeno = 1, medio = 0.6, grande = 0.3, colossal = 0 }, alto = 10 },
		cauda = { recarga = 5, gasto = 0, fator = 1, raio = 8, bate = 0.98 },
	},
	porteColossal = { aberto = 0.1, estreito = 0.4 },
	roubo = { dura = 170, correr = 36, nadar = 36, corta = 0.8, perde = 16 },
	rotina = { longe = { 90, 420 }, olha = { 8, 18 }, espaco = 90, sonoForte = 0.35, sonoFraco = 0.12, cenas = { { clipe = "SaltoMar", faz = "saltos", peso = 3.4, novo = true }, { clipe = "Espiar", faz = "mostra", peso = 3 }, { clipe = "Fundo", faz = "ronda", peso = 4 }, { clipe = "Respirar", faz = "respira", peso = 2.4 }, { clipe = "Comer", faz = "pasta", peso = 2 } } },
	sono = { 50, 110 }, mapaMin = 20,
	tema = { Grossos = Color3.fromRGB(84, 82, 74), Finos = Color3.fromRGB(62, 84, 78), palha = Color3.fromRGB(70, 96, 82), Forro = Color3.fromRGB(88, 112, 96), Monte = Color3.fromRGB(150, 146, 128), cinza = Color3.fromRGB(150, 150, 138) },      -- madeira afundada e algas
	ninho = { ligado = true, jogadoresPorNinho = 10, volta = { 1800, 3600 }, limpaDist = 560, guarda = 90, ataca = 62, salvo = 300, pegar = 3, alcance = 14, raio = 7, ovos = { { 0, 0, 0.744 } } }, ninhoEsc = 1.5, ovoCostas = 0.3,
}
