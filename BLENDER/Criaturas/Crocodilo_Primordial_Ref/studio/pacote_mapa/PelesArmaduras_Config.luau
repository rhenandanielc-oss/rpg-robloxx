-- COPIA DO PACOTE (mapa do jogo): bancada so por marcador e sem o Basilisco de teste.
-- PelesArmaduras_Config (ReplicatedStorage.PelesArmaduras.Config) — 16/12/2026 lote "Peles e armaduras do Pantano"
-- Pedido do usuario: armadura do Crocodilo e do Basilisco; pegar itens; matar o animal para conseguir a pele.
-- Mesmo formato do Refugio do Lobo (ConfigKitLobo.RefugioPortal.armaduras: capuz/peitoral/botas, receita = {item = n}),
-- para o chat do Lobo poder copiar as duas entradas e chamar R.darItem(uid, "peleCrocodilo"/"peleBasilisco", n).
-- Regras ja decididas que valem aqui (Lobo, 15/12): a pele so vem de animal derrotado pelo jogador; armadura e itens nao
-- mudam nada no combate. Tudo abaixo e [PROVISORIO]. So no place do Crocodilo.
return {
	itens = {
		peleCrocodilo = {nome = "Pele de Crocodilo", cor = Color3.fromRGB(58, 66, 40), cor2 = Color3.fromRGB(150, 128, 70)},
		peleBasilisco = {nome = "Pele de Basilisco", cor = Color3.fromRGB(52, 84, 50), cor2 = Color3.fromRGB(120, 60, 120)},
	},
	armaduras = {
		crocodilo = {nome = "Crocodilo", item = "peleCrocodilo",
			pecas = {capuz = {peleCrocodilo = 1}, botas = {peleCrocodilo = 2}, peitoral = {peleCrocodilo = 3}}},
		basilisco = {nome = "Basilisco", item = "peleBasilisco",
			pecas = {capuz = {peleBasilisco = 1}, botas = {peleBasilisco = 2}, peitoral = {peleBasilisco = 3}}},
	},
	-- 22/12 lote "Mergulho fundo e capacete aquatico": pecas avulsas (nao entram no expositor; feitas depois das armaduras).
	-- Capacete Aquatico: deixa o cavaleiro afundar com o crocodilo; aparece na cabeca so no fundo. Receita [PROVISORIO].
	extras = {
		{arm = "aquatico", peca = "capacete", nome = "Capacete Aquático", receita = {{"peleCrocodilo", 2}, {"peleBasilisco", 1}},
			pronto = "Capacete Aquático pronto: ele aparece quando você mergulhar fundo montado no crocodilo"},
	},
	ordem = {"capuz", "botas", "peitoral"},             -- a bancada faz a primeira peca que falta e que da para pagar
	nomePeca = {capuz = "Capuz", botas = "Botas", peitoral = "Peitoral"},
	pele = {
		porAnimal = {crocodilo = 2, basilisco = 2},        -- peles por animal derrotado (3 animais = 1 armadura completa)
		creditoSeg = 10,                                   -- quem bateu nos ultimos 10 s antes da queda leva a pele
		donoSeg = 60,                                      -- so o dono pega nos primeiros 60 s; depois qualquer um
		someSeg = 180,                                     -- a pele no chao some depois de 3 min
		pegarDist = 10,                                    -- distancia maxima conferida no servidor
		segurar = 0.5,                                     -- segurar E para pegar
	},
	-- 20/12: lugar da bancada = peca `marcador` no workspace (posicao e frente dela); sem ela, pos/olhar; sem os dois, nao ha bancada
	-- (a COPIA DO PACOTE nao tem pos/olhar nem o Basilisco de teste)
	bancada = {marcador = "BancadaPelesPantano", segurar = 0.9, dist = 10},
	basilisco = {ligado = false, pos = Vector3.new(-232, 0, -330), olhar = Vector3.new(-260, 0, -320), vida = 600, voltaSeg = 60,
		mordida = 8, mordidaIntervalo = 2.4, alcanceMordida = 11, raivaSeg = 10},
}
