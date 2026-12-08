-- TestePlayCrocodilo (ModuleScript em ServerStorage.Crocodilo_Piloto) - toca os clipes do crocodilo no PLAY, SEM publicar:
-- AnimationClipProvider:RegisterAnimationClip(kfs) gera um id temporario valido so no Studio.
-- verificar(nome): toca o clipe no Animator do crocodilo de teste e, em instantes amostrados, compara o Bone.Transform
-- tocado com o quadro esperado do AdaptadorCrocodilo (erro angular e de posicao) - prova de que o clipe foi reproduzido.
local ACP = game:GetService("AnimationClipProvider")
local M = {}
local PASTA = game.ServerStorage.Crocodilo_Piloto
local AD = require(PASTA.AdaptadorCrocodilo)
local modelo = workspace:WaitForChild("Teste_Crocodilo"):WaitForChild("Crocodilo_Primordial")
local estado = {ids = {}, faixas = {}, atual = nil}

-- 29/11 PILOTO DE REPLICACAO: clipes PUBLICADOS (asset de animacao fixo, toca em clientes reais). So o Repouso foi
-- autorizado/publicado (studio/publicacao_piloto_repouso_2911/LEIA-ME.md); 30/11 + Andar e Corrida (lote_andar_corrida_3011).
-- RETORNO: apagar a entrada abaixo.
-- Copias #cabeca (parciais) continuam no id temporario. Demais clipes: id TEMPORARIO = so Studio (nao toca em cliente real).
local PUBLICADOS = {Crocodilo_Repouso = "rbxassetid://121827514537231",
	Crocodilo_Andar = "rbxassetid://117626922825821", Crocodilo_Corrida = "rbxassetid://92752595464599",   -- 30/11 lote locomocao em terra
	Crocodilo_VirarEsquerda = "rbxassetid://82471416307303", Crocodilo_VirarDireita = "rbxassetid://97123195839330",   -- 30/11 lote giro parado
	Crocodilo_Nado = "rbxassetid://98374193582785", Crocodilo_NadoParado = "rbxassetid://139656538196694",   -- 30/11 lote agua
	Crocodilo_EntradaAgua = "rbxassetid://82314102290960", Crocodilo_SaidaAgua = "rbxassetid://72402530505858",
	Crocodilo_Montar = "rbxassetid://122767854317027", Crocodilo_MontarDireita = "rbxassetid://132319615303119",   -- 02/12 lote montaria
	Crocodilo_Desmontar = "rbxassetid://121253110497637", Crocodilo_DesmontarDireita = "rbxassetid://131118931085284",
	Crocodilo_CaudaDeMare = "rbxassetid://124530233980549", Crocodilo_CaudaDeMareTerra = "rbxassetid://78907488657414",   -- 02/12 poder Cauda (com marcadores)
	Crocodilo_Espreita = "rbxassetid://80474146755728",   -- 02/12 repouso aquatico sem cavaleiro
	Crocodilo_Mergulho = "rbxassetid://114150215051527", Crocodilo_AproximacaoSubmersa = "rbxassetid://132964828171959",   -- 07/12 lote Emboscada
	Crocodilo_Emersao = "rbxassetid://91238124795990",   -- 07/12 lote Emboscada (aquatica). RETORNO: apagar estas 2 linhas
	-- 02/12 lote Mordida/agarrao (34 publicados com autorizacao do usuario; conferidos 34/34 contra o instalado). As copias
	-- "#cabeca" (montado) usam assets proprios _cabeca (poses fora da cabeca com Weight 0). RETORNO: apagar este bloco.
	Crocodilo_Mordida = "rbxassetid://72004981078940",
	Crocodilo_MordidaLateralEsquerda = "rbxassetid://114892657992087",
	Crocodilo_MordidaLateralDireita = "rbxassetid://70992993502170",
	Crocodilo_BoteAquatico = "rbxassetid://79430438889860",
	Crocodilo_SegurarPresa_Boca0 = "rbxassetid://108392140876823",
	Crocodilo_SegurarPresa_Boca1 = "rbxassetid://134564666180807",
	Crocodilo_SegurarPresaAgua_Boca0 = "rbxassetid://75360754363165",
	Crocodilo_SegurarPresaAgua_Boca1 = "rbxassetid://134425263178864",
	Crocodilo_SegurarLadoE_Boca0 = "rbxassetid://95139224181077",
	Crocodilo_SegurarLadoE_Boca1 = "rbxassetid://115847774517709",
	Crocodilo_SegurarLadoD_Boca0 = "rbxassetid://113223739495027",
	Crocodilo_SegurarLadoD_Boca1 = "rbxassetid://90834414689234",
	Crocodilo_SoltarPresa = "rbxassetid://138815185476805",
	Crocodilo_ArremessarPresaE_Boca0 = "rbxassetid://115620562008654",
	Crocodilo_ArremessarPresaE_Boca1 = "rbxassetid://93397545092509",
	Crocodilo_ArremessarPresaD_Boca0 = "rbxassetid://115950471469008",
	Crocodilo_ArremessarPresaD_Boca1 = "rbxassetid://90070290532869",
	["Crocodilo_Mordida#cabeca"] = "rbxassetid://116030693334621",
	["Crocodilo_MordidaLateralEsquerda#cabeca"] = "rbxassetid://76882314346355",
	["Crocodilo_MordidaLateralDireita#cabeca"] = "rbxassetid://113398396469759",
	["Crocodilo_BoteAquatico#cabeca"] = "rbxassetid://70467657980395",
	["Crocodilo_SegurarPresa_Boca0#cabeca"] = "rbxassetid://138370445147582",
	["Crocodilo_SegurarPresa_Boca1#cabeca"] = "rbxassetid://133528330506658",
	["Crocodilo_SegurarPresaAgua_Boca0#cabeca"] = "rbxassetid://102542561359601",
	["Crocodilo_SegurarPresaAgua_Boca1#cabeca"] = "rbxassetid://73769824506940",
	["Crocodilo_SegurarLadoE_Boca0#cabeca"] = "rbxassetid://71827929707151",
	["Crocodilo_SegurarLadoE_Boca1#cabeca"] = "rbxassetid://98795067380729",
	["Crocodilo_SegurarLadoD_Boca0#cabeca"] = "rbxassetid://75078469642539",
	["Crocodilo_SegurarLadoD_Boca1#cabeca"] = "rbxassetid://111656997198515",
	["Crocodilo_SoltarPresa#cabeca"] = "rbxassetid://120242391879928",
	["Crocodilo_ArremessarPresaE_Boca0#cabeca"] = "rbxassetid://110241271733650",
	["Crocodilo_ArremessarPresaE_Boca1#cabeca"] = "rbxassetid://107660554076019",
	["Crocodilo_ArremessarPresaD_Boca0#cabeca"] = "rbxassetid://87181533729143",
	["Crocodilo_ArremessarPresaD_Boca1#cabeca"] = "rbxassetid://131863247659924",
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
	modelo = novo; estado.faixas = {}; estado.loco = {}; estado.atual = nil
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
