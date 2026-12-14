-- PreCargaAnimCrocodilo_Cliente (LocalScript em StarterPlayer.StarterPlayerScripts) - 29/11 piloto de replicacao.
-- Pre-carrega SO os clipes publicados (Repouso 29/11; Andar e Corrida 30/11), para o 1o uso no cliente nao ficar com
-- Length 0 (licao do Lobo Ancestral). Nao toca nada; quem toca e o servidor (TestePlayCrocodilo). RETORNO: apagar este script.
-- 07/12 lote P1: os 53 ids trocados pelos P1 (RETORNO: ServerStorage.Crocodilo_ANTES_P1_0712.PreCargaAnimCrocodilo_Cliente).
local CP = game:GetService("ContentProvider")
local IDS = {
	Comer = 80976557082228, Engolir = 115037872654294,   -- 10/12 lote "Mordida justa e crocodilo vivo"
	MorteTerra = 107729587858404, MorteAgua = 103891971412629,   -- 11/12 lote "Morte do crocodilo"
	RepousoParaAndar = 91889137025932, AndarParaRepouso = 92746541160523, AndarParaCorrida = 113918301553836, CorridaParaAndar = 75568606971344, Arrancada = 95520915372625, Frenagem = 101955262875924, CurvaLentaEsquerda = 106596244217333, CurvaLentaDireita = 110075426635118, ReacaoGolpe = 83409656863464, Observar = 89530916245252, Alerta = 110146116423130, Bramido = 136289552741167, DeitadoBocaAberta = 102696534916450,   -- 10/12 lote Movimento vivo
	AmeacaInflada = 127787471593542, ArrastarPresa = 74450280297196, Morte = 139565485764271, MordidaEsmagadora_Boca0 = 73013923349964, MordidaEsmagadora_Boca1 = 124786019964847, EsmagarLadoE_Boca0 = 87696381289893, EsmagarLadoE_Boca1 = 114495331814756, EsmagarLadoD_Boca0 = 82891459094953, EsmagarLadoD_Boca1 = 73426028096827,   -- 09/12 lote Acabamento: finalizacao
	EmboscadaSaida = 99159798365878, EmboscadaVoo = 92083858974007, EmboscadaPouso = 72657538004085, Deitar = 106115040669782, DescansoDeitado = 129695140356113, Levantar = 129589827531009, CurvaAquaticaEsquerda = 115877872313710, CurvaAquaticaDireita = 92986723025108,   -- 09/12 lote visivel para todos
	Repouso = 126830490613702, Andar = 98646112164706, Corrida = 115272333784340,   -- 30/11 + Andar e Corrida
	VirarEsquerda = 88739288667951, VirarDireita = 137228868819230,   -- 30/11 + giro parado
	Nado = 94945692347692, NadoParado = 129814641798657, EntradaAgua = 89955095625568, SaidaAgua = 119745400492715,   -- 30/11 + agua
	Montar = 132275347125439, MontarDireita = 139319022754014, Desmontar = 125324391705049, DesmontarDireita = 137046524857997,   -- 02/12 + montaria
	CaudaDeMare = 92621230916323, CaudaDeMareTerra = 112720252914077,   -- 02/12 + poder Cauda
	Espreita = 125302587991250,   -- 02/12 + repouso aquatico sem cavaleiro
	Mergulho = 110162509330815, AproximacaoSubmersa = 76981883245802, Emersao = 91876222332320,   -- 07/12 + lote Emboscada
	-- 02/12 + lote Mordida/agarrao (17 de corpo inteiro + 17 copias _cabeca do montado)
	Mordida = 90621448243182,
	MordidaLateralEsquerda = 106502510215370,
	MordidaLateralDireita = 103334618069970,
	BoteAquatico = 73553278181355,
	SegurarPresa_Boca0 = 120811409452725,
	SegurarPresa_Boca1 = 108578390051527,
	SegurarPresaAgua_Boca0 = 128311079752208,
	SegurarPresaAgua_Boca1 = 133458191258582,
	SegurarLadoE_Boca0 = 97762140732752,
	SegurarLadoE_Boca1 = 84707231494271,
	SegurarLadoD_Boca0 = 131997669267733,
	SegurarLadoD_Boca1 = 101032428866846,
	SoltarPresa = 123977079930290,
	ArremessarPresaE_Boca0 = 105005227251513,
	ArremessarPresaE_Boca1 = 136174779480142,
	ArremessarPresaD_Boca0 = 100376120838899,
	ArremessarPresaD_Boca1 = 80643918046782,
	Mordida_cabeca = 122170836035991,
	MordidaLateralEsquerda_cabeca = 135504884570544,
	MordidaLateralDireita_cabeca = 99810052057949,
	BoteAquatico_cabeca = 124830008149908,
	SegurarPresa_Boca0_cabeca = 89010901928331,
	SegurarPresa_Boca1_cabeca = 133521586260449,
	SegurarPresaAgua_Boca0_cabeca = 132771344800139,
	SegurarPresaAgua_Boca1_cabeca = 111621021029739,
	SegurarLadoE_Boca0_cabeca = 137203686760588,
	SegurarLadoE_Boca1_cabeca = 118989810212933,
	SegurarLadoD_Boca0_cabeca = 72459606692411,
	SegurarLadoD_Boca1_cabeca = 127948103897166,
	SoltarPresa_cabeca = 130901764287883,
	ArremessarPresaE_Boca0_cabeca = 76901089561505,
	ArremessarPresaE_Boca1_cabeca = 138740132666076,
	ArremessarPresaD_Boca0_cabeca = 96755398899370,
	ArremessarPresaD_Boca1_cabeca = 85691130710637,
	-- 14/12 arrasto da presa
	ArrastarSegurarPresa_Boca0 = 114757698521681,
	ArrastarSegurarPresa_Boca1 = 118260626120801,
	ArrastarSegurarLadoE_Boca0 = 103025081111622,
	ArrastarSegurarLadoE_Boca1 = 126631260867871,
	ArrastarSegurarLadoD_Boca0 = 128559424365395,
	ArrastarSegurarLadoD_Boca1 = 106211210349397,
	ArrastarSegurarPresa_Boca0_cabeca = 124921827857081,
	ArrastarSegurarPresa_Boca1_cabeca = 93363314626375,
	ArrastarSegurarLadoE_Boca0_cabeca = 79545729215783,
	ArrastarSegurarLadoE_Boca1_cabeca = 111354623867222,
	ArrastarSegurarLadoD_Boca0_cabeca = 75000734261562,
	ArrastarSegurarLadoD_Boca1_cabeca = 136106535992050,
}
local lista = {}
for _, id in pairs(IDS) do local a = Instance.new("Animation"); a.AnimationId = "rbxassetid://" .. id; table.insert(lista, a) end
local ok, err = pcall(function() CP:PreloadAsync(lista) end)
print("[PreCarga Crocodilo] " .. #lista .. " clipes " .. (ok and "pre-carregados" or ("FALHOU: " .. tostring(err))))
