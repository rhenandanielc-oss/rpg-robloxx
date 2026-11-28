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
	estado.ids[chave] = estado.ids[chave] or ACP:RegisterAnimationClip(kfs)
	local a = Instance.new("Animation"); a.AnimationId = estado.ids[chave]
	estado.faixas[chave] = animator():LoadAnimation(a)
	return estado.faixas[chave]
end

function M.parar()
	for _, f in pairs(estado.faixas) do if f.IsPlaying then f:Stop(0) end end
	estado.atual = nil
end

estado.loco = {}
function M.vincular(novo)                                     -- 27/11 robustez: crocodilo novo (as faixas antigas morrem com o Animator antigo)
	modelo = novo; estado.faixas = {}; estado.loco = {}; estado.atual = nil
end
function M.loco(nome)                                       -- camada de locomocao (montado): clipe inteiro, prioridade Movement
	if estado.loco[nome] then return estado.loco[nome] end
	local kfs = PASTA.Animacoes:FindFirstChild(nome); assert(kfs, "clipe nao montado: " .. nome)
	estado.ids[nome] = estado.ids[nome] or ACP:RegisterAnimationClip(kfs)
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

function M.tocar(nome, misturar, vel)
	M.parar()
	if M.parcial and REPOUSO[nome] then return nil end      -- montado: o repouso vem da locomocao
	local f = M.faixa(nome)
	f:Play(misturar or 0, 1, vel or 1)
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
