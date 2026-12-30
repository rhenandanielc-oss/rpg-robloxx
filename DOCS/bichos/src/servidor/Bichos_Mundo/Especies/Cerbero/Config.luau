-- Cerbero Sombrio das Terras Corrompidas (28/12). Um adulto sozinho por territorio ("poucos ativos"): percebe de longe, avisa pouco, escolhe UM alvo e persegue. So mordidas, com as tres cabecas (decisoes do usuario de 26 a 28/11).
-- Kit aprovado pelo usuario em novembro: Sol Infernal (19 e 26/11), Investida Sombria (20 e 26/11), Furia das Tres Cabecas (18 a 26/11); passivas Vigilia e Pelagem Infernal. Elemento FOGO. O resto dos numeros: PROVISORIO (regra 20).
-- k = escala do modelo aprovado (1 = 13,7 studs de ombro, dentro do porte oficial de 12 a 16).
return {
	ligado = true, especie = "Cerbero_Sombrio", nome = "Cérbero Sombrio", pacote = "Cerbero_Pacote", pasta = "Fauna_Cerbero", malha = "Cerbero_Corpo", sela = "Cerbero_Sela", semPele = { Cerbero_Bocas = true }, choco = "cerbero", elemento = "Fogo", refugio = "corrompidas", cuidar = "Aquecer com brasas",
	txt = { nome = "Cérbero", um = "um cérbero", do_ = "do cérbero", seu = "Seu cérbero" },
	padroes = { { "Negro Carbonizado", "carbonizado", 4 }, { "Cinza Sepulcral", "sepulcral", 3 }, { "Vermelho Sombrio", "vermelho", 2 } },
	corpos = { Filhote = 1, Jovem = 1, PreAdulto = 1, Adulto = 1 },
	corpo = {
		comprimento = 24.1, raio = 4.6, meia = 4.2, pega = 10.8, dentro = 0.03, boca = { 11.6, 4.1 }, sobe = 15, frente = 12.4, tras = -10.5, calado = 8.4, circ = { { 7.6, 3.3 }, { 4, 4.3 }, { 0, 4.2 }, { -4, 4 }, { -7.4, 3 } },
		esferas = { { 4.5, 4, 9.6 }, { 8.6, 3.6, 13.4 }, { -5, 3.9, 9.2 } }, ff = 5.6, ft = -5.4, lado = 2.6, comp = 0.88, alto = 1, larg = 1,
	},
	clipes = { nado = "Nado", nadoParado = "NadoParado", carga = "Corrida", impacto = "InvestidaImpacto", carinho = "Observar", primeiro = "FuriaRugido" },
	passos = { { clipe = "Andar", v = 4.84, entra = 0.3, sai = 0.22, min = 0.6, max = 1.7 }, { clipe = "Trote", v = 11.85, entra = 7.6, sai = 6.5, min = 0.64, max = 1.5 }, { clipe = "Corrida", v = 22.3, entra = 16, sai = 14.2, min = 0.7, max = 1.45 } },
	posturas = { Deitado = { desce = "Deitar", fica = "Descanso", sobe = "Levantar" } }, manias = { "Observar" }, avisos = { "Alerta" }, morte = { clipe = "Morte", fica = "Morto" },
	basicos = { parado = { "BoteC", "BoteE", "BoteD" }, mov = { "MordidaMovC", "MordidaMovE", "MordidaMovD" } },
	recuo = 0.25, grupo = { { corpo = "Adulto", k = 1, papel = "mae", vida = 950, dano = 1, res = 0.1 } },
	luta = 0.6, esquiva = 0.05, dorme = 320, acorda = 270, corpo_s = 24, renasce = { 300, 480 }, renasceLonge = 190,
	-- movimento (studs, s, graus)
	andar = 6, trotar = 12, correr = 25, espreitar = 6, velAnda = 7, velFurtivo = 4, velNada = 6, velCarga = 22.3, velVira = 30, velRonda = 11, acel = 20, freia = 30,
	giroAnda = 70, giroTrota = 110, giroCorre = 80, giroParado = 70, aguaMax = 6.4, degrau = 6.5,
	-- percepcao (distancia ate ele)
	ve = 120, avisa = 66, insiste = 52, ataca = 38, calma = 96, espera = 3.5, veAnimal = 58, folga = 150,
	-- luta
	golpe = 17, intervalo = { 0.02, 0.18 }, perde = 11, corridaMax = 18, emenda = 6, arma = 0.147, contraAnimal = 1.3, regenEspera = 16, regen = 0.02, energia = 100, energiaSeg = 4, tetoReducao = 0.6, couraca = 0.1,
	golpes = {
		BoteC = { 0.45, 14.4, 5, vel = 1.15 }, BoteE = { 0.45, 14.6, 7, vel = 1.15 }, BoteD = { 0.45, 14.4, 7, vel = 1.15 }, MordidaMovC = { 0.3, 14.6, 5, vel = 1.1 }, MordidaMovE = { 0.3, 14.4, 7.4, vel = 1.1 }, MordidaMovD = { 0.3, 14, 7.4, vel = 1.1 },
		MordidaC = { 0.42, 15, 5, vel = 1.15 }, MordidaE = { 0.42, 14.6, 7.4, vel = 1.15 }, MordidaD = { 0.42, 14, 7.4, vel = 1.15 },
	},
	poderes = {
		sol = { recarga = 14, gasto = 35, fator = 1.8, explode = 1, raio = 12, queima = 0.1, seg = 3, vel = 30, giro = 130, alc = 64, acerto = 8, carga = 3.35, lento = 0.4, de = 16, ate = 52, sai = { 15.5, 31.5 } },
		investida = { recarga = 12, gasto = 25, fator = 1, grande = 0.6, morde = 0.7, vel = 31, alcance = 46, giro = 120, passa = 20, de = 12, ate = 52, dura = 2.4, impulso = 0.4, seg = 4, trilha = 3, fica = 3, lento = 0.15 },
		furia = { recarga = 30, gasto = 40, raio = 25, lento = 0.15, fraco = 0.15, seg = 4, dura = 8, forca = 0.2, ataque = 0.15, cabeca = 0.7, cada = 0.6 },
	},
	vigilia = { raio = 15, marca = 3, recarga = 8, tonto = 0.5 },
	roubo = { dura = 170, correr = 27, nadar = 11, corta = 0.8, perde = 28 },
	caca = { acha = 110, dispara = 26, corre = 9, longe = 100, come = { 24, 38 }, vel = 28, fome = { 200, 420 } },
	rotina = { longe = { 70, 240 }, olha = { 8, 18 }, espaco = 60, costas = 8, sonoForte = 0.4, sonoFraco = 0.14, noturno = true, cenas = {
		{ clipe = "Farejando", peso = 3, laco = true, dura = { 4, 9 } }, { clipe = "Uivar", peso = 1.5, hora = "noite" }, { clipe = "Beber", peso = 1.5, em = "agua", laco = true, dura = { 6, 12 } }, { clipe = "Observar", peso = 2 }, { clipe = "Alerta", peso = 1 },
	} },
	sono = { 50, 110 }, mapaMin = 40,
	tema = { Grossos = Color3.fromRGB(52, 44, 46), Finos = Color3.fromRGB(74, 62, 62), palha = Color3.fromRGB(88, 70, 66), Forro = Color3.fromRGB(64, 52, 54), Monte = Color3.fromRGB(58, 48, 48), cinza = Color3.fromRGB(70, 64, 64) },      -- galhos queimados e cinza
	ninho = { ligado = true, jogadoresPorNinho = 10, volta = { 1800, 3600 }, limpaDist = 460, guarda = 74, ataca = 48, salvo = 290, pegar = 3, alcance = 15 },
}
