-- PreCargaAnimCrocodilo_Cliente (LocalScript em StarterPlayer.StarterPlayerScripts) - 29/11 piloto de replicacao.
-- Pre-carrega SO os clipes publicados (Repouso 29/11; Andar e Corrida 30/11), para o 1o uso no cliente nao ficar com
-- Length 0 (licao do Lobo Ancestral). Nao toca nada; quem toca e o servidor (TestePlayCrocodilo). RETORNO: apagar este script.
local CP = game:GetService("ContentProvider")
local IDS = {Repouso = 121827514537231, Andar = 117626922825821, Corrida = 92752595464599,   -- 30/11 + Andar e Corrida
	VirarEsquerda = 82471416307303, VirarDireita = 97123195839330,   -- 30/11 + giro parado
	Nado = 98374193582785, NadoParado = 139656538196694, EntradaAgua = 82314102290960, SaidaAgua = 72402530505858,   -- 30/11 + agua
	Montar = 122767854317027, MontarDireita = 132319615303119, Desmontar = 121253110497637, DesmontarDireita = 131118931085284,   -- 02/12 + montaria
	CaudaDeMare = 124530233980549, CaudaDeMareTerra = 78907488657414,   -- 02/12 + poder Cauda
	Espreita = 80474146755728,   -- 02/12 + repouso aquatico sem cavaleiro
	Mergulho = 114150215051527, AproximacaoSubmersa = 132964828171959, Emersao = 91238124795990,   -- 07/12 + lote Emboscada
	-- 02/12 + lote Mordida/agarrao (17 de corpo inteiro + 17 copias _cabeca do montado)
	Mordida = 72004981078940,
	MordidaLateralEsquerda = 114892657992087,
	MordidaLateralDireita = 70992993502170,
	BoteAquatico = 79430438889860,
	SegurarPresa_Boca0 = 108392140876823,
	SegurarPresa_Boca1 = 134564666180807,
	SegurarPresaAgua_Boca0 = 75360754363165,
	SegurarPresaAgua_Boca1 = 134425263178864,
	SegurarLadoE_Boca0 = 95139224181077,
	SegurarLadoE_Boca1 = 115847774517709,
	SegurarLadoD_Boca0 = 113223739495027,
	SegurarLadoD_Boca1 = 90834414689234,
	SoltarPresa = 138815185476805,
	ArremessarPresaE_Boca0 = 115620562008654,
	ArremessarPresaE_Boca1 = 93397545092509,
	ArremessarPresaD_Boca0 = 115950471469008,
	ArremessarPresaD_Boca1 = 90070290532869,
	Mordida_cabeca = 116030693334621,
	MordidaLateralEsquerda_cabeca = 76882314346355,
	MordidaLateralDireita_cabeca = 113398396469759,
	BoteAquatico_cabeca = 70467657980395,
	SegurarPresa_Boca0_cabeca = 138370445147582,
	SegurarPresa_Boca1_cabeca = 133528330506658,
	SegurarPresaAgua_Boca0_cabeca = 102542561359601,
	SegurarPresaAgua_Boca1_cabeca = 73769824506940,
	SegurarLadoE_Boca0_cabeca = 71827929707151,
	SegurarLadoE_Boca1_cabeca = 98795067380729,
	SegurarLadoD_Boca0_cabeca = 75078469642539,
	SegurarLadoD_Boca1_cabeca = 111656997198515,
	SoltarPresa_cabeca = 120242391879928,
	ArremessarPresaE_Boca0_cabeca = 110241271733650,
	ArremessarPresaE_Boca1_cabeca = 107660554076019,
	ArremessarPresaD_Boca0_cabeca = 87181533729143,
	ArremessarPresaD_Boca1_cabeca = 131863247659924,}
local lista = {}
for _, id in pairs(IDS) do local a = Instance.new("Animation"); a.AnimationId = "rbxassetid://" .. id; table.insert(lista, a) end
local ok, err = pcall(function() CP:PreloadAsync(lista) end)
print("[PreCarga Crocodilo] " .. #lista .. " clipes " .. (ok and "pre-carregados" or ("FALHOU: " .. tostring(err))))
