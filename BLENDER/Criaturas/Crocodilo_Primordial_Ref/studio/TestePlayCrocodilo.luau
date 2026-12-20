-- TestePlayCrocodilo (ModuleScript em ServerStorage.Crocodilo_Piloto) - toca os clipes do crocodilo no PLAY, SEM publicar:
-- AnimationClipProvider:RegisterAnimationClip(kfs) gera um id temporario valido so no Studio.
-- verificar(nome): toca o clipe no Animator do crocodilo de teste e, em instantes amostrados, compara o Bone.Transform
-- tocado com o quadro esperado do AdaptadorCrocodilo (erro angular e de posicao) - prova de que o clipe foi reproduzido.
local ACP = game:GetService("AnimationClipProvider")
local M = {}
local PASTA = game.ServerStorage.Crocodilo_Piloto
local AD = require(PASTA.AdaptadorCrocodilo)
-- 14/12 lote mapa: copia por crocodilo (ObjectValue "Raiz" na pasta da copia); sem ela = crocodilo de teste. RETORNO: versao_antes_mapa_1412/
local RAIZ = script.Parent:FindFirstChild("Raiz") and script.Parent.Raiz.Value or workspace:WaitForChild("Teste_Crocodilo")
local modelo = RAIZ:WaitForChild("Crocodilo_Primordial")
local estado = {ids = {}, faixas = {}, atual = nil}

-- 29/11 PILOTO DE REPLICACAO: clipes PUBLICADOS (asset de animacao fixo, toca em clientes reais). So o Repouso foi
-- autorizado/publicado (studio/publicacao_piloto_repouso_2911/LEIA-ME.md); 30/11 + Andar e Corrida (lote_andar_corrida_3011).
-- RETORNO: apagar a entrada abaixo.
-- Copias #cabeca (parciais) continuam no id temporario. Demais clipes: id TEMPORARIO = so Studio (nao toca em cliente real).
-- 07/12 lote P1 (proporcoes/cauda): os 53 ids abaixo trocados pelos P1 (convencao bruta; publicacao_piloto_repouso_2911/lote_P1_0712/ids.txt).
-- RETORNO: ServerStorage.Crocodilo_ANTES_P1_0712.TestePlayCrocodilo.
local PUBLICADOS = {
	-- 20/12 lote "Idades no jogo": vida do filhote (4; publicacao_piloto_repouso_2911/lote_filhote_2012). RETORNO: apagar as duas linhas abaixo
	Crocodilo_FilhoteBrincar = "rbxassetid://101940456338696", Crocodilo_FilhoteRabo = "rbxassetid://138594856783499",
	Crocodilo_FilhoteRolar = "rbxassetid://111850997393119", Crocodilo_FilhoteChamar = "rbxassetid://112424306366456",
	-- 10/12 lote "Mordida justa e crocodilo vivo" (2). RETORNO: apagar a linha abaixo
	Crocodilo_Comer = "rbxassetid://80976557082228", Crocodilo_Engolir = "rbxassetid://115037872654294",
	-- 10/12 lote "Movimento vivo e reacoes" (13). RETORNO: ServerStorage.Crocodilo_ANTES_Movimento_1012
	Crocodilo_RepousoParaAndar = "rbxassetid://91889137025932",
	Crocodilo_AndarParaRepouso = "rbxassetid://92746541160523",
	Crocodilo_AndarParaCorrida = "rbxassetid://113918301553836",
	Crocodilo_CorridaParaAndar = "rbxassetid://75568606971344",
	Crocodilo_Arrancada = "rbxassetid://95520915372625",
	Crocodilo_Frenagem = "rbxassetid://101955262875924",
	Crocodilo_CurvaLentaEsquerda = "rbxassetid://106596244217333",
	Crocodilo_CurvaLentaDireita = "rbxassetid://110075426635118",
	Crocodilo_ReacaoGolpe = "rbxassetid://83409656863464",
	Crocodilo_Observar = "rbxassetid://89530916245252",
	Crocodilo_Alerta = "rbxassetid://110146116423130",
	Crocodilo_Bramido = "rbxassetid://136289552741167",
	Crocodilo_DeitadoBocaAberta = "rbxassetid://102696534916450",
	-- 09/12 lote "Acabamento e finalizacao": 9 da finalizacao + 4 refeitos (EmboscadaSaida, Deitar, DescansoDeitado, Levantar). RETORNO: ServerStorage.Crocodilo_ANTES_Acabamento_0912
	Crocodilo_AmeacaInflada = "rbxassetid://127787471593542",
	Crocodilo_ArrastarPresa = "rbxassetid://74450280297196",
	Crocodilo_Morte = "rbxassetid://139565485764271",
	Crocodilo_MorteTerra = "rbxassetid://107729587858404", Crocodilo_MorteAgua = "rbxassetid://103891971412629",   -- 11/12 lote "Morte do crocodilo"
	Crocodilo_MordidaEsmagadora_Boca0 = "rbxassetid://73013923349964",
	Crocodilo_MordidaEsmagadora_Boca1 = "rbxassetid://124786019964847",
	Crocodilo_EsmagarLadoE_Boca0 = "rbxassetid://87696381289893",
	Crocodilo_EsmagarLadoE_Boca1 = "rbxassetid://114495331814756",
	Crocodilo_EsmagarLadoD_Boca0 = "rbxassetid://82891459094953",
	Crocodilo_EsmagarLadoD_Boca1 = "rbxassetid://73426028096827",
	-- 09/12 lote "Crocodilo visivel para todos" (8 publicados, autorizados). RETORNO: apagar estas linhas
	Crocodilo_EmboscadaSaida = "rbxassetid://99159798365878",
	Crocodilo_EmboscadaVoo = "rbxassetid://92083858974007",
	Crocodilo_EmboscadaPouso = "rbxassetid://72657538004085",
	Crocodilo_Deitar = "rbxassetid://106115040669782",
	Crocodilo_DescansoDeitado = "rbxassetid://129695140356113",
	Crocodilo_Levantar = "rbxassetid://129589827531009",
	Crocodilo_CurvaAquaticaEsquerda = "rbxassetid://115877872313710",
	Crocodilo_CurvaAquaticaDireita = "rbxassetid://92986723025108",
	Crocodilo_Repouso = "rbxassetid://126830490613702",
	Crocodilo_Andar = "rbxassetid://98646112164706", Crocodilo_Corrida = "rbxassetid://115272333784340",   -- 30/11 lote locomocao em terra
	Crocodilo_VirarEsquerda = "rbxassetid://88739288667951", Crocodilo_VirarDireita = "rbxassetid://137228868819230",   -- 30/11 lote giro parado
	Crocodilo_Nado = "rbxassetid://94945692347692", Crocodilo_NadoParado = "rbxassetid://129814641798657",   -- 30/11 lote agua
	Crocodilo_EntradaAgua = "rbxassetid://89955095625568", Crocodilo_SaidaAgua = "rbxassetid://119745400492715",
	Crocodilo_Montar = "rbxassetid://132275347125439", Crocodilo_MontarDireita = "rbxassetid://139319022754014",   -- 02/12 lote montaria
	Crocodilo_Desmontar = "rbxassetid://125324391705049", Crocodilo_DesmontarDireita = "rbxassetid://137046524857997",
	Crocodilo_CaudaDeMare = "rbxassetid://92621230916323", Crocodilo_CaudaDeMareTerra = "rbxassetid://112720252914077",   -- 02/12 poder Cauda (com marcadores)
	Crocodilo_Espreita = "rbxassetid://125302587991250",   -- 02/12 repouso aquatico sem cavaleiro
	Crocodilo_Mergulho = "rbxassetid://110162509330815", Crocodilo_AproximacaoSubmersa = "rbxassetid://76981883245802",   -- 07/12 lote Emboscada
	Crocodilo_Emersao = "rbxassetid://91876222332320",   -- 07/12 lote Emboscada (aquatica). RETORNO: apagar estas 2 linhas
	-- 02/12 lote Mordida/agarrao (34 publicados com autorizacao do usuario; conferidos 34/34 contra o instalado). As copias
	-- "#cabeca" (montado) usam assets proprios _cabeca (poses fora da cabeca com Weight 0). RETORNO: apagar este bloco.
	Crocodilo_Mordida = "rbxassetid://90621448243182",
	Crocodilo_MordidaLateralEsquerda = "rbxassetid://106502510215370",
	Crocodilo_MordidaLateralDireita = "rbxassetid://103334618069970",
	Crocodilo_BoteAquatico = "rbxassetid://73553278181355",
	Crocodilo_SegurarPresa_Boca0 = "rbxassetid://120811409452725",
	Crocodilo_SegurarPresa_Boca1 = "rbxassetid://108578390051527",
	Crocodilo_SegurarPresaAgua_Boca0 = "rbxassetid://128311079752208",
	Crocodilo_SegurarPresaAgua_Boca1 = "rbxassetid://133458191258582",
	Crocodilo_SegurarLadoE_Boca0 = "rbxassetid://97762140732752",
	Crocodilo_SegurarLadoE_Boca1 = "rbxassetid://84707231494271",
	Crocodilo_SegurarLadoD_Boca0 = "rbxassetid://131997669267733",
	Crocodilo_SegurarLadoD_Boca1 = "rbxassetid://101032428866846",
	Crocodilo_SoltarPresa = "rbxassetid://123977079930290",
	Crocodilo_ArremessarPresaE_Boca0 = "rbxassetid://105005227251513",
	Crocodilo_ArremessarPresaE_Boca1 = "rbxassetid://136174779480142",
	Crocodilo_ArremessarPresaD_Boca0 = "rbxassetid://100376120838899",
	Crocodilo_ArremessarPresaD_Boca1 = "rbxassetid://80643918046782",
	["Crocodilo_Mordida#cabeca"] = "rbxassetid://122170836035991",
	["Crocodilo_MordidaLateralEsquerda#cabeca"] = "rbxassetid://135504884570544",
	["Crocodilo_MordidaLateralDireita#cabeca"] = "rbxassetid://99810052057949",
	["Crocodilo_BoteAquatico#cabeca"] = "rbxassetid://124830008149908",
	["Crocodilo_SegurarPresa_Boca0#cabeca"] = "rbxassetid://89010901928331",
	["Crocodilo_SegurarPresa_Boca1#cabeca"] = "rbxassetid://133521586260449",
	["Crocodilo_SegurarPresaAgua_Boca0#cabeca"] = "rbxassetid://132771344800139",
	["Crocodilo_SegurarPresaAgua_Boca1#cabeca"] = "rbxassetid://111621021029739",
	["Crocodilo_SegurarLadoE_Boca0#cabeca"] = "rbxassetid://137203686760588",
	["Crocodilo_SegurarLadoE_Boca1#cabeca"] = "rbxassetid://118989810212933",
	["Crocodilo_SegurarLadoD_Boca0#cabeca"] = "rbxassetid://72459606692411",
	["Crocodilo_SegurarLadoD_Boca1#cabeca"] = "rbxassetid://127948103897166",
	["Crocodilo_SoltarPresa#cabeca"] = "rbxassetid://130901764287883",
	["Crocodilo_ArremessarPresaE_Boca0#cabeca"] = "rbxassetid://76901089561505",
	["Crocodilo_ArremessarPresaE_Boca1#cabeca"] = "rbxassetid://138740132666076",
	["Crocodilo_ArremessarPresaD_Boca0#cabeca"] = "rbxassetid://96755398899370",
	["Crocodilo_ArremessarPresaD_Boca1#cabeca"] = "rbxassetid://85691130710637",
	-- 14/12 arrasto da presa (publicados com autorizacao do usuario; o par do arrasto + copias #cabeca do montado)
	["Crocodilo_ArrastarSegurarPresa_Boca0"] = "rbxassetid://114757698521681",
	["Crocodilo_ArrastarSegurarPresa_Boca1"] = "rbxassetid://118260626120801",
	["Crocodilo_ArrastarSegurarLadoE_Boca0"] = "rbxassetid://103025081111622",
	["Crocodilo_ArrastarSegurarLadoE_Boca1"] = "rbxassetid://126631260867871",
	["Crocodilo_ArrastarSegurarLadoD_Boca0"] = "rbxassetid://128559424365395",
	["Crocodilo_ArrastarSegurarLadoD_Boca1"] = "rbxassetid://106211210349397",
	["Crocodilo_ArrastarSegurarPresa_Boca0#cabeca"] = "rbxassetid://124921827857081",
	["Crocodilo_ArrastarSegurarPresa_Boca1#cabeca"] = "rbxassetid://93363314626375",
	["Crocodilo_ArrastarSegurarLadoE_Boca0#cabeca"] = "rbxassetid://79545729215783",
	["Crocodilo_ArrastarSegurarLadoE_Boca1#cabeca"] = "rbxassetid://111354623867222",
	["Crocodilo_ArrastarSegurarLadoD_Boca0#cabeca"] = "rbxassetid://75000734261562",
	["Crocodilo_ArrastarSegurarLadoD_Boca1#cabeca"] = "rbxassetid://136106535992050",
}
M.PUBLICADOS = PUBLICADOS
local avisados = {}
local function idDe(chave, kfs)
	if PUBLICADOS[chave] then return PUBLICADOS[chave] end
	if not avisados[chave] then                                -- uma vez por clipe (a faixa fica em cache), nunca por quadro
		avisados[chave] = true
		print("[Anim Crocodilo] " .. chave .. ": id TEMPORARIO (so Studio; nao toca em cliente real)")
	end
	return ACP:RegisterAnimationClip(kfs)
end

local function animator()
	local ac = modelo:FindFirstChildOfClass("AnimationController")
	if not ac then                                            -- 20/12: crocodilo apagado no meio de uma acao: o clipe toca no vazio, sem erro
		ac = PASTA:FindFirstChild("SemCorpo") or Instance.new("AnimationController"); ac.Name = "SemCorpo"; ac.Parent = PASTA
	end
	local an = ac:FindFirstChildOfClass("Animator") or Instance.new("Animator")
	an.Parent = ac
	return an
end
M.animator = animator

-- 23/11 PODERES MONTADO: com M.parcial = true (cavaleiro montado, poder de cabeca), os clipes tocam numa copia que so
-- mexe cabeca/pescoco/boca/olhos (as outras poses com Weight 0), por cima da LOCOMOCAO, que toca em camada propria
-- (M.loco, prioridade Movement, nao e parada por M.parar). Os clipes de repouso nao tocam no modo parcial (a locomocao manda).
M.parcial = false
local CABECA = {Pescoco = true, Pescoco2 = true, Cabeca = true, Mandibula = true, OlhoD = true, OlhoE = true,
	PalpebraInfD = true, PalpebraInfE = true, PalpebraSupD = true, PalpebraSupE = true}
local REPOUSO = {Crocodilo_Repouso = true, Crocodilo_Espreita = true, Crocodilo_NadoParado = true}
local function parcialDe(nome)
	local pasta = PASTA:FindFirstChild("AnimacoesParciais")
	if not pasta then pasta = Instance.new("Folder"); pasta.Name = "AnimacoesParciais"; pasta.Parent = PASTA end
	local k = pasta:FindFirstChild(nome); if k then return k end
	local src = PASTA.Animacoes:FindFirstChild(nome); if not src then return nil end
	k = src:Clone()
	for _, p in ipairs(k:GetDescendants()) do if p:IsA("Pose") and not CABECA[p.Name] then p.Weight = 0 end end
	k.Priority = Enum.AnimationPriority.Action; k.Parent = pasta
	return k
end
function M.faixa(nome)
	local chave = M.parcial and (nome .. "#cabeca") or nome
	if estado.faixas[chave] then return estado.faixas[chave] end
	local kfs = M.parcial and parcialDe(nome) or PASTA.Animacoes:FindFirstChild(nome)
	assert(kfs, "clipe nao montado: " .. nome)
	estado.ids[chave] = estado.ids[chave] or idDe(chave, kfs)
	local a = Instance.new("Animation"); a.AnimationId = estado.ids[chave]
	estado.faixas[chave] = animator():LoadAnimation(a)
	return estado.faixas[chave]
end

function M.parar(fade, exceto)                             -- 02/12: fade opcional (padrao 0 = como antes); exceto = faixa que continua
	for _, f in pairs(estado.faixas) do if f.IsPlaying and f ~= exceto then f:Stop(fade or 0) end end
	estado.atual = nil
end

-- 02/12 lote Mordida/agarrao: PRE-CARGA NO SERVIDOR. O 1o uso de um clipe PUBLICADO no servidor ficava 0,4-0,9 s sem peso
-- (asset carregando): a pose da boca no servidor ficava neutra e a medicao da pegada (feita no servidor) saia errada.
-- Carrega as faixas de todos os publicados no Animator do crocodilo (mesmo cache de M.faixa; nao toca nada).
-- Copias "#cabeca" ficam com a mesma chave usada por M.faixa no modo parcial. RETORNO: nao chamar M.preCarregar.
function M.preCarregar()
	local an = animator(); local n = 0
	for chave, id in pairs(PUBLICADOS) do
		if not estado.faixas[chave] then
			estado.ids[chave] = id
			local a = Instance.new("Animation"); a.AnimationId = id
			estado.faixas[chave] = an:LoadAnimation(a); n += 1
		end
	end
	return n
end
estado.loco = {}
function M.vincular(novo)                                     -- 27/11 robustez: crocodilo novo (as faixas antigas morrem com o Animator antigo)
	modelo = novo; estado.faixas = {}; estado.loco = {}; estado.vida = {}; estado.atual = nil
	task.defer(M.preCarregar)                                  -- 02/12: pre-carga tambem no crocodilo novo
end
task.defer(M.preCarregar)                                      -- 02/12: pre-carga ao iniciar o servidor
function M.loco(nome)                                       -- camada de locomocao (montado): clipe inteiro, prioridade Movement
	if estado.loco[nome] then return estado.loco[nome] end
	local kfs = PASTA.Animacoes:FindFirstChild(nome); assert(kfs, "clipe nao montado: " .. nome)
	estado.ids[nome] = estado.ids[nome] or idDe(nome, kfs)
	local a = Instance.new("Animation"); a.AnimationId = estado.ids[nome]
	local f = animator():LoadAnimation(a); f.Priority = Enum.AnimationPriority.Movement
	estado.loco[nome] = f
	return f
end
function M.tocarLoco(nome, fade, vel)
	local f = M.loco(nome)
	for _, o in pairs(estado.loco) do if o ~= f and o.IsPlaying then o:Stop(fade or 0.25) end end
	if not f.IsPlaying then f:Play(fade or 0.25, 1, vel or 1) elseif vel then f:AdjustSpeed(vel) end
	return f
end
-- 10/12 CAMADA DE VIDA (so visual): clipe inteiro por cima de tudo (Action3), sem mexer nas faixas dos poderes/locomocao;
-- ao parar, aparece de novo o que estava por baixo. Usada por PoderesTeste (reacao a golpe e vida parado).
estado.vida = {}
function M.tocarVida(nome, fade)
	local f = estado.vida[nome]
	if not f then
		local kfs = PASTA.Animacoes:FindFirstChild(nome); assert(kfs, "clipe nao montado: " .. nome)
		estado.ids[nome] = estado.ids[nome] or idDe(nome, kfs)
		local a = Instance.new("Animation"); a.AnimationId = estado.ids[nome]
		f = animator():LoadAnimation(a); f.Priority = Enum.AnimationPriority.Action3; estado.vida[nome] = f
	end
	f:Play(fade or 0.25, 1, 1)
	for _, o in pairs(estado.vida) do if o ~= f and o.IsPlaying then o:Stop(fade or 0.25) end end
	return f
end
function M.pararVida(fade)
	for _, o in pairs(estado.vida) do if o.IsPlaying then o:Stop(fade or 0.2) end end
end
function M.pararLoco(fade)
	for _, o in pairs(estado.loco) do if o.IsPlaying then o:Stop(fade or 0.2) end end
end

function M.tocar(nome, misturar, vel, pararFade)            -- 02/12: pararFade opcional = troca cruzada (sem ele: para na hora, como antes)
	-- 07/12 lote Emboscada (medido): na troca cruzada a nova faixa ENTRA antes de parar as outras; antes o observador B via a
	-- parada 1 quadro antes da entrada (peso 0,17-0,33 na troca AproximacaoSubmersa -> BoteAquatico). RETORNO: M.parar(pararFade) no topo
	if not pararFade or (M.parcial and REPOUSO[nome]) then M.parar(pararFade) end
	if M.parcial and REPOUSO[nome] then return nil end      -- montado: o repouso vem da locomocao
	local f = M.faixa(nome)
	f:Play(misturar or 0, 1, vel or 1)
	if pararFade then M.parar(pararFade, f) end
	estado.atual = f
	return f
end

-- compara o osso tocado com o esperado nos instantes amostrados (pausando a faixa no tempo exato)
local OSSOS = {"Pelve", "Coluna2", "Cabeca", "Mandibula", "Cauda5", "Cauda8", "BracoE", "AntebracoD", "CoxaE", "PeD"}
function M.verificar(nome, amostras)
	local c = AD.clipe(nome); local nova = AD.convencaoNova(modelo)
	local f = M.tocar(nome); f:AdjustSpeed(0)
	local dur = (c.loop and c.quadros or c.quadros - 1) / c.fps
	amostras = amostras or 5
	local piorAng, piorPos = 0, 0
	for k = 0, amostras - 1 do
		local q = math.floor((c.quadros - 1) * k / math.max(1, amostras - 1) + 0.5)
		local tp = q / c.fps
		if not c.loop and k == amostras - 1 then tp -= 0.004 end    -- no fim exato a faixa termina e solta a pose
		f.TimePosition = tp
		task.wait(0.2)                                          -- 0,05 s nao bastava: o Animator ainda mostrava o instante anterior
		for _, nb in ipairs(OSSOS) do
			local b = modelo:FindFirstChild(nb, true)
			local esp = AD.cframe(c, nb, q, nova)
			if b and esp then
				local d = esp:Inverse() * b.Transform
				local _, ang = d:ToAxisAngle()
				piorAng = math.max(piorAng, math.deg(math.abs(ang))); piorPos = math.max(piorPos, d.Position.Magnitude)
			end
		end
	end
	M.parar()
	return {nome = nome, tocou = true, comprimento = f.Length, esperado = dur, piorAng = piorAng, piorPos = piorPos}
end
return M
