-- Escorpiao_Mundo/Config (27/12/2026). Escorpiao Colossal do Deserto de Cristal: vive sozinho, enterrado na areia esperando alguem passar; a noite anda pelo territorio.
-- Kit e tabela de idades: decisao do usuario de 16/11 (REFERENCIAS_PODERES_E_EFEITOS 4c). Elemento VENENO e os demais numeros: PROVISORIOS (regra 20: so com todos os animais juntos).
-- k = tamanho (Adulto = 1, 23 studs da ponta das pincas ao fim do corpo). Os quatro corpos vieram do mesmo tamanho, entao k e a propria escala.
return {
	ligado = true, especie = "Escorpiao_Colossal", nome = "Escorpião Colossal", pacote = "Escorpiao_Pacote", pasta = "Fauna_Escorpiao", malha = "Escorpiao_Colossal", sela = "Escorpiao_Colossal_Sela",
	habitat = { "Deserto_de_Cristal", "Habitats", "Ecologia_Fauna", "Escorpiao_Colossal" }, regiao = "deserto",
	padroes = { { "Bronze Desértico", "bronze", 4 }, { "Areia Rochosa", "areia", 3 }, { "Negro Obsidiana", "obsidiana", 2 } },     -- oficiais, so cosmeticos; o numero e a chance
	corpos = { Filhote = 1, Jovem = 1, PreAdulto = 1, Adulto = 1 },
	-- quem mora em cada territorio (cada um no canto dele). Com ninho: a mae fica ao lado e o macho espera enterrado por perto
	grupo = {
		{ corpo = "Adulto", k = 1.04, papel = "mae", vida = 805, dano = 1.07, res = 0.12 }, { corpo = "Adulto", k = 0.94, papel = "macho", vida = 700, dano = 1, res = 0.1 },
		{ corpo = "PreAdulto", k = 0.82, papel = "comum", vida = 525, dano = 0.8, res = 0.08 }, { corpo = "Jovem", k = 0.6, papel = "jovem", vida = 350, dano = 0.53, res = 0.06 },
	},
	luta = 0.78, dorme = 290, acorda = 245, corpo = 24, renasce = { 240, 420 }, renasceLonge = 170,
	-- movimento (studs, s, graus)
	andar = 6.5, correr = 19.5, velAnda = 8.5, velCorre = 19, velTras = 6, velLado = 7.5, velVadeia = 5.6, acel = 20, freia = 28,
	giroAnda = 66, giroTrota = 66, giroCorre = 60, giroParado = 62, aguaMax = 2.6, degrau = 4.6,
	-- percepcao
	ve = 74, avisa = 46, insiste = 31, ataca = 21, calma = 64, espera = 7, veAnimal = 38, folga = 110, bote = 15, botePresa = 10, miudas = { raposa = true }, miudaDano = 2,      -- bote: a que distancia o enterrado sai da areia
	-- luta
	golpe = 15, intervalo = { 0.12, 0.45 }, perde = 8, corridaMax = 13,
	arma = 0.204,                                                  -- as armas ja vem multiplicadas pela vida do animal
	contraAnimal = 1.3, regenEspera = 16, regen = 0.025, energia = 100, energiaSeg = 4, tetoReducao = 0.65,
	carapaca = 0.1,                                               -- Carapaca do Deserto: +10% de resistencia a dano fisico
	-- golpes basicos: quando bate (s do movimento), ate onde alcanca a frente do centro, meia largura
	golpes = { PincaE = { 0.36, 19.8, 5 }, PincaD = { 0.36, 19.8, 5 }, PincaMovE = { 0.3, 18.8, 4.8 }, PincaMov = { 0.3, 18.8, 4.8 } },
	-- poderes (16/11): recarga em s, gasto de energia
	ferrao = { recarga = 8, gasto = 22, fator = 1.7, alcance = 14, fura = 0.3, pilhas = 2, bate = 0.56, bateMov = 0.5, giro = 180, vel = 95 },
	pincas = { recarga = 14, gasto = 28, passos = { 0.4, 0.7, 1, 1.3 }, alcance = 21.5, cone = 50, fecha = 0.38, pvp = 2, lento = { medio = 0.6, grande = 0.6, colossal = 0.3 }, larga = 45 },
	cava = { recarga = 18, gasto = 30, fator = 1.3, raio = 8, max = 3, tonto = 1, vel = 1.7, nuvem = { raio = 20, alto = 50, dura = 6, erra = 0.2, lento = 0.15 } },
	-- passivas: Peconha Leve e o calor da Carapaca do Deserto (so em lugar quente e de dia)
	peconha = { dano = 1.5, lento = 0.02, max = 4, dur = 4 }, quente = { chance = 0.1, seg = 3, dano = 0.12, de = 7, ate = 18 },
	-- levaram o ovo: correm atras e so param se a pessoa escapar
	-- 28/12, pedido do usuario ("para roubar o ovo esta muito facil, deve ser mais dificil"): correm mais, a cauda atira durante a caca (a cada 4,5 s) e as pincas agarram quem foge. PROVISORIO
	roubo = { dura = 170, correr = 28, corta = 0.8, perde = 30, ferrao = 4.5 },
	-- rotina: de dia quase sempre enterrado; a noite anda mais
	rotina = { tocaia = { 70, 160 }, olha = { 14, 34 }, longe = { 60, 190 }, come = { 22, 34 }, presa = 15, corre = 7 },
	ninho = { ligado = true, jogadoresPorNinho = 10, volta = { 1800, 3600 }, limpaDist = 440, guarda = 66, ataca = 40, salvo = 300, pegar = 6, alcance = 11, junta = 2.5 },
}
