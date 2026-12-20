-- COPIA DO PACOTE (mapa do jogo): compra "Em breve" e banca so por marcador.
-- ReplicatedStorage.SkinsCrocodilo.Config — 17/12/2026 lote "Skins do Crocodilo" [PROVISORIO]
-- Decisoes do usuario (17/12): loja com compra SIMULADA (sem produto Robux real), 3 skins + base, cores naturais,
-- so no crocodilo do jogador (selvagens sem skin). Oficial (MASTER-PROMPT, Loja): "aparencia criatura 459", sem vantagem PvP.
-- 18/12: nomes oficiais da ficha (Verde Pantanal, Marrom Aluvial, Negro de Rio; Albino e extra) e a LENDARIA com aura de agua (aura = true).
-- So visual: a skin troca apenas a textura de cor do corpo (mesmo corpo, rig, animacoes, vida, dano e velocidade).
-- 20/12 (decisao do usuario): as aparencias saem por MISSAO (a compra por 459 foi trocada); metas em ServerStorage.CrocodiloJogador.
return {
	compraTeste = false,                             -- so no place de teste: botao "Liberar (teste)" no lugar da missao (o servidor tambem confere o PlaceId)
	placeTeste = 132737040932713,
	-- lugar da banca: 1o a peca "marcador" no workspace (posicao e frente dela); sem ela, pos/olhar; sem os dois, nao ha banca
	banca = {marcador = "BancaSkinsCrocodilo", dist = 10, segurar = 0.6},
	skins = {                                        -- id = nome do SurfaceAppearance em ServerStorage.SkinsCrocodilo_Aparencias
		{id = "base", nome = "Verde Pantanal", desc = "A aparência original do pântano.", gratis = true,
			cores = {Color3.fromRGB(58, 52, 28), Color3.fromRGB(150, 120, 60)}},
		{id = "albino", nome = "Albino", desc = "Escamas creme, quase brancas, raras nos rios.",
			cores = {Color3.fromRGB(236, 222, 200), Color3.fromRGB(190, 160, 140)}},
		{id = "pantano_escuro", nome = "Negro de Rio", desc = "Quase preto, com manchas verde-oliva.",
			cores = {Color3.fromRGB(26, 31, 20), Color3.fromRGB(70, 84, 40)}},
		{id = "bronze_rio", nome = "Marrom Aluvial", desc = "Dourado de areia com faixas escuras.",
			cores = {Color3.fromRGB(190, 148, 74), Color3.fromRGB(70, 46, 18)}},
		{id = "lendario", nome = "Senhor das Águas", desc = "Linhas de água que brilham e correntes em volta do corpo.", lendaria = true, aura = true,
			cores = {Color3.fromRGB(12, 28, 48), Color3.fromRGB(60, 175, 255)}},
	},
}
