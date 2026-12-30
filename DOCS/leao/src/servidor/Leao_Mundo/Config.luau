-- Leao_Mundo/Config (27/12/2026). Leao Solar das Planicies Douradas: um bando pequeno que dorme na sombra, vigia do alto, bebe, espreita e caca.
-- Kit, tabela de idades e porte: decisao do usuario de 16/11 (REFERENCIAS_PODERES_E_EFEITOS 4e). Elemento LUZ e os demais numeros: PROVISORIOS (regra 20: so com todos os animais juntos).
-- k = altura do ombro / 11,5 studs (Adulto = 1). Os quatro corpos vieram com o mesmo ombro, entao k e a propria escala.
return {
	ligado = true, especie = "Leao_Solar", nome = "Leão Solar", pacote = "Leao_Pacote", pasta = "Fauna_Leao", malha = "Leao_Solar", sela = "Leao_Solar_Sela",
	habitat = { "Planicies_Douradas", "Habitats", "Ecologia_Fauna", "Leao_Solar" }, aguas = "Bufalo_Colossal",      -- os pontos de beber sao os mesmos das manadas
	padroes = { { "Dourado Solar", "dourado", 5 }, { "Bronze Selvagem", "bronze", 2 }, { "Areia Clara", "areia", 2 } },     -- oficiais, so cosmeticos; o numero e a chance no bando
	corpos = { Filhote = 1, Jovem = 1, PreAdulto = 1, Adulto = 1 },
	-- o bando: do maior para o menor. Cacam e defendem os que tem k >= luta
	bando = {
		{ corpo = "Adulto", k = 0.945, papel = "lider", vida = 862, dano = 1.1, res = 0.12 }, { corpo = "Adulto", k = 0.873, papel = "guarda", vida = 750, dano = 1, res = 0.1 },
		{ corpo = "PreAdulto", k = 0.79, papel = "comum", vida = 562, dano = 0.8, res = 0.08 }, { corpo = "Jovem", k = 0.61, papel = "jovem", vida = 375, dano = 0.55, res = 0.06 }, { corpo = "Filhote", k = 0.42, papel = "filhote", vida = 225, dano = 0, res = 0.04 },
	},
	luta = 0.72, esquiva = 0.15,
	dorme = 290, acorda = 245, corpo = 24, renasce = { 240, 420 }, renasceLonge = 170,
	-- movimento (studs, s, graus). Leao de verdade: uns 58 km/h de corrida normal e 80 na arrancada curta = 22 e 30,8 studs/s (+40%, kit)
	andar = 6.2, trotar = 14, correr = 22, espreitar = 6.4, velAnda = 7.8, velTrota = 17, velGalopa = 34.7, velFurtivo = 3.75, velNada = 4.5, acel = 15, freia = 24,
	giroAnda = 62, giroTrota = 72, giroCorre = 66, giroParado = 58, aguaMax = 4.6, degrau = 4.6,
	arranca = { vezes = 1.4, gasto = 6, foco = 0.7, raio = 15, min = 22 },      -- Arrancada de Campo Aberto: +40% gastando 6 de energia por s; contra o marcado gasta 30% menos
	-- percepcao (distancia ate o leao mais perto)
	ve = 95, avisa = 50, insiste = 34, ataca = 21, calma = 66, espera = 7, veAnimal = 40, folga = 120,
	-- luta
	vida = 750, golpe = 16, intervalo = { 0.15, 0.5 }, perde = 8, corridaMax = 13,
	arma = 0.2027, armaFilhote = 0.24,                                                  -- as armas ja vem multiplicadas pela vida do animal
	contraAnimal = 1.3, regenEspera = 16, regen = 0.025, energia = 100, energiaSeg = 4, tetoReducao = 0.65, foco = 0.15,
	-- golpes basicos: quando bate (s do movimento), ate onde alcanca a frente do centro, meia largura
	golpes = { Mordida = { 0.8, 21.5, 3.6 }, MordidaMov = { 0.4, 18.2, 3.6 }, PatadaE = { 0.9, 17.6, 5.4 }, PatadaD = { 0.9, 17.6, 5.4 }, PatadaEMov = { 0.56, 17.8, 5.4 }, PatadaDMov = { 0.56, 17.8, 5.4 } },
	-- poderes (16/11): recarga em s, gasto de energia
	salto = { recarga = 9, gasto = 25, fator = 1.4, de = 8, ate = 45, vel = 50, prepara = 1.45, raio = 8, ofusca = 1, clarao = 15 },
	rugido = { recarga = 24, gasto = 30, raio = 25, vel = 0.15, dano = 0.1, res = 0.1, dura = 8, sai = 1.6, saiMov = 0.5 },
	garra = { recarga = 8, gasto = 20, fator = 1, alcance = 15, meia = 5.2, vel = 44, solta = 0.8, soltaMov = 0.6, queima = 3, brasa = 0.12 },
	-- levaram o ovo: arrancam atras, atravessam rio a nado e so param se a pessoa escapar
	roubo = { dura = 150, correr = 25.6, nadar = 12, corta = 0.8, perde = 25 },
	-- caca: fome sobe com o tempo (mais rapido no fim da tarde e a noite); so caca quando ha presa por perto. Pessoa sozinha tambem pode ser espreitada
	caca = { acha = 250, tempo = { 95, 170 }, espreita = 78, dispara = 27, corre = 10, longe = 110, come = { 30, 48 }, pessoa = 0.3, pessoaEspera = 200 },
	ninho = { ligado = true, jogadoresPorNinho = 10, volta = { 1800, 3600 }, limpaDist = 440, guarda = 60, ataca = 36, salvo = 270, pegar = 3, alcance = 14 },
}
