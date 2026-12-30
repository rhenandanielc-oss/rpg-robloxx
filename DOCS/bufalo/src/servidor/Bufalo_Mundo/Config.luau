-- Bufalo_Mundo/Config (27/12/2026). Bufalo Colossal das Planicies Douradas: manada que pasta, bebe, descansa e muda de lugar. Decisoes do usuario (27/12):
-- elemento Terra; "avisa e depois ataca" (encara, bufa, raspa o casco; quem insiste leva a carga); quando ferem um bufalo ou levam o ovo, os 2 ou 3 maiores atacam juntos e
-- os outros correm com o filhote. Kit e tabela de idades: 16/11 (REFERENCIAS_PODERES_E_EFEITOS 4f). Os demais numeros sao PROVISORIOS (regra 20: so com todos os animais juntos).
-- k = altura do ombro / 16 (Adulto = 1). Todas as medidas do corpo acompanham k; "fator" = altura daquele corpo / 16.
return {
	ligado = true, especie = "Bufalo_Colossal", nome = "Búfalo Colossal", pacote = "Bufalo_Pacote", pasta = "Fauna_Bufalo",
	habitat = { "Planicies_Douradas", "Habitats", "Ecologia_Fauna", "Bufalo_Colossal" },
	padroes = { { "Marrom Selvagem", "marrom", 5 }, { "Cinza Rochoso", "cinza", 2 }, { "Dourado das Planícies", "dourado", 2 } },     -- oficiais, so cosmeticos; o numero e a chance na manada
	corpos = { Filhote = 0.818, Jovem = 0.8975, PreAdulto = 0.959, Adulto = 1 },
	-- a manada: do maior para o menor. Defendem os 3 maiores vivos com k >= defende
	manada = {
		{ corpo = "Adulto", k = 1.004, papel = "lider", vida = 1265, dano = 1.1, res = 0.12 }, { corpo = "Adulto", k = 0.93, papel = "guarda", vida = 1100, dano = 1, res = 0.1 }, { corpo = "Adulto", k = 0.884, papel = "guarda", vida = 1100, dano = 1, res = 0.1 },
		{ corpo = "PreAdulto", k = 0.82, papel = "comum", vida = 825, dano = 0.8, res = 0.08 }, { corpo = "Jovem", k = 0.62, papel = "jovem", vida = 550, dano = 0.55, res = 0.06 }, { corpo = "Filhote", k = 0.4, papel = "filhote", vida = 330, dano = 0, res = 0.04 },
	},
	defende = 0.87, defensores = 3,
	dorme = 290, acorda = 245, corpo = 24, renasce = { 240, 420 }, renasceLonge = 170,
	-- movimento (studs, s, graus). Bisao de verdade: 55 a 60 km/h = 21 a 23 studs/s; vira mal quando corre
	andar = 4.4, trotar = 10, correr = 22, velAnda = 2.93, velTrota = 7.56, velGalopa = 22.06, velPasta = 0.77, velNada = 3, acel = 9, freia = 17,
	giroAnda = 38, giroTrota = 44, giroCorre = 40, giroParado = 34, aguaMax = 6.6, degrau = 4.4,
	-- percepcao (distancia ate o bufalo mais perto)
	soNinho = true, ve = 88, avisa = 48, insiste = 33, ataca = 19, calma = 62, espera = 9, veAnimal = 40, folga = 130,
	-- luta
	vida = 1100, golpe = 20, alcBoca = 4.8, intervalo = { 0.35, 0.8 }, perde = 9,
	arma = 0.1705, armaFilhote = 0.22,                                                  -- as armas ja vem multiplicadas pela vida do animal: uns 36 golpes de espada num adulto
	contraAnimal = 1.3, regenEspera = 16, regen = 0.025,
	energia = 100, energiaSeg = 4, couro = 0.1, tetoReducao = 0.65,      -- Couro de Bufalo: +10% de resistencia fisica (nunca cai)
	impeto = { cada = 0.03, max = 0.15, dur = 8 },                -- Impeto Selvagem: cada golpe levado aumenta o dano dele
	-- poderes (16/11): recarga em s, gasto de energia
	carga = { recarga = 10, gasto = 25, fator = 1.9, vel = 30, velFuga = 34, alcance = 66, alcanceMontado = 35, prepara = 0.95, giro = 45, tonto = 1, passa = 17, de = 15, ate = 58 },
	pisoteio = { recarga = 12, gasto = 25, fator = 1.1, raio = 12, alto = 6, lento = 0.3, dur = 3, bate = 0.92, bateMov = 0.56 },
	guarda = { recarga = 28, gasto = 30, raio = 20, reducao = 0.2, dura = 8, escudo = 0.15, vida = 0.6 },
	-- levaram o ovo: os maiores correm atras, atravessam rio a nado e so param se a pessoa escapar
	roubo = { dura = 150, correr = 27.5, nadar = 16, corta = 0.8, perde = 25 },
	ninho = { ligado = true, jogadoresPorNinho = 10, volta = { 1800, 3600 }, limpaDist = 440, guarda = 60, ataca = 34, salvo = 270, pegar = 3, alcance = 14 },
}
