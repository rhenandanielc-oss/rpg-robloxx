-- Dragoes_Mundo/Config - 26/12: ninhos dos tres dragoes no mapa. Regra oficial (RPG_01 secao 8): poucos ninhos, conforme o
-- numero de jogadores; o guardiao sempre percebe a coleta; quem pega primeiro fica com o ovo; volta em 30 a 60 min em outro lugar.
-- Numeros de luta em IA_Dragao/Config e Dragoes_Combate/ConfigCombate (PROVISORIOS ate acertar todos os animais juntos).
local M = "Montanhas_Altas.Habitats_Dragoes."; local G = "Tundra_Congelada.Habitats.Ecologia_Fauna.Dragao_Glacial."; local S = "Terras_Corrompidas.Habitats.Dragao_Sombrio."
return {
	ligado = true,
	pacote = "Dragoes_Pacote",                       -- ServerStorage
	jogadoresPorNinho = 10,                          -- 1 ninho por forma ate 10 pessoas, 2 acima disso
	voltaMin = 1800, voltaMax = 3600,                -- s
	limpaDist = 500,                                 -- o ninho antigo so some sem ninguem perto
	danoGuardiao = 1.45,                              -- adulto selvagem bate mais forte que o dragao do jogador
	longeDe = 620,                                    -- 28/12: ninhos das Montanhas nunca nascem mais perto que isto um do outro (Wyvern e dragao brigam)
	formas = {
		Montanhas = { modelo = "Silverwing_Guardiao", porte = 1.25, nome = "Dragão das Montanhas", passivo = "SangueDeMagma",
			ovo = { cor = Color3.fromRGB(92, 44, 32), luz = Color3.fromRGB(255, 120, 45), mat = Enum.Material.Basalt },
			sitios = {
				{ id = "Cume_do_Vento", pasta = M .. "Covil_Cume_do_Vento", ninho = "Marcadores_V8.LocalNinhoElegivel", visual = "Ninho_Gigante_Dragao", pouso = "Marcadores_V8.Pouso" },
				{ id = "Caverna_DS", pasta = M .. "Caverna_Dragao_DS_A", ninho = "Marcadores_V8.LocalNinhoElegivel", visual = "Ninho_Caverna", entrada = "Marcadores_V8.EntradaCaverna", pouso = "Marcadores_V8.Pouso" },
				{ id = "Caverna_SN", pasta = M .. "Caverna_Dragao_SN_A", ninho = "Marcadores_V8.LocalNinhoElegivel", visual = "Ninho_Caverna", entrada = "Marcadores_V8.EntradaCaverna", pouso = "Marcadores_V8.Pouso" },
				{ id = "Caverna_MG", pasta = M .. "Caverna_Dragao_MG_A", ninho = "Marcadores_V8.LocalNinhoElegivel", visual = "Ninho_Caverna", entrada = "Marcadores_V8.EntradaCaverna", pouso = "Marcadores_V8.Pouso" },
			} },
		Glacial = { modelo = "Glacial_Guardiao", porte = 1.25, nome = "Dragão Glacial",
			ovo = { cor = Color3.fromRGB(150, 190, 214), luz = Color3.fromRGB(120, 205, 255), mat = Enum.Material.Ice },
			sitios = {
				{ id = "Coracao_Glacial", pasta = G .. "Territorio_Coracao_Glacial.Covil", ninho = "LocalNinhoElegivel", entrada = "Entrada_Covil", pouso = "Plataforma_Pouso" },
				{ id = "Agulha_Azul", pasta = G .. "Territorio_Agulha_Azul.Covil", ninho = "LocalNinhoElegivel", entrada = "Entrada_Covil", pouso = "Plataforma_Pouso" },
				{ id = "Vigia_Branco", pasta = G .. "Territorio_Vigia_Branco.Covil", ninho = "LocalNinhoElegivel", entrada = "Entrada_Covil", pouso = "Plataforma_Pouso" },
			} },
		Sombrio = { modelo = "Sombrio_Guardiao", porte = 1.25, nome = "Dragão Sombrio",
			ovo = { cor = Color3.fromRGB(38, 28, 48), luz = Color3.fromRGB(150, 80, 230), mat = Enum.Material.Slate },
			sitios = {
				{ id = "Pico_Oeste", pasta = "Terras_Corrompidas.Habitats.Dragao_Sombrio", ninho = "Ninho_Elegivel_Pico_Oeste" },
				{ id = "Crista_Norte", pasta = "Terras_Corrompidas.Habitats.Dragao_Sombrio", ninho = "Ninho_Elegivel_Crista_Norte" },
			} },
		-- 28/12: a Wyvern (especie propria, oficial: Montanhas Altas) usa os ninhos de galhos que ja existiam nos ressaltos dos penhascos
		Wyvern = { modelo = "Wyvern", porte = 1.1, nome = "Wyvern",
			ovo = { cor = Color3.fromRGB(134, 150, 104), luz = Color3.fromRGB(196, 244, 214), mat = Enum.Material.Slate, escala = 0.88 },
			sitios = {
				{ id = "Ressalto_Dente_Sul", pasta = M .. "Ressalto_Dente_Sul", ninho = "Marcadores_V8.LocalNinhoElegivel", visual = "Ninho_Wyvern", pouso = "Marcadores_V8.Pouso" },
				{ id = "Ressalto_Galerias", pasta = M .. "Ressalto_Galerias", ninho = "Marcadores_V8.LocalNinhoElegivel", visual = "Ninho_Wyvern", pouso = "Marcadores_V8.Pouso" },
				{ id = "Ressalto_Sentinela", pasta = M .. "Ressalto_Sentinela", ninho = "Marcadores_V8.LocalNinhoElegivel", visual = "Ninho_Wyvern", pouso = "Marcadores_V8.Pouso" },
				{ id = "Ressalto_Poente", pasta = M .. "Ressalto_Poente", ninho = "Marcadores_V8.LocalNinhoElegivel", visual = "Ninho_Wyvern", pouso = "Marcadores_V8.Pouso" },
				{ id = "Saliencia_Pico_da_Costa", pasta = M .. "Saliencia_Pico_da_Costa", ninho = "Marcadores_V8.LocalNinhoElegivel", visual = "Ninho_Wyvern", pouso = "Marcadores_V8.Pouso" },
			} },
	},
}
