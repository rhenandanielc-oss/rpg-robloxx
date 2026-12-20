-- LoboAnimacao (ModuleScript em ReplicatedStorage.LoboAncestral) - controlador de animacoes do Lobo Ancestral (15/11/2026).
-- Fonte: BLENDER/Criaturas/Lobo_Ancestral_Ref/studio/LoboAnimacao.luau. So em Play: monta o KeyframeSequence pelo
-- AdaptadorLobo e registra com AnimationClipProvider (id temporario; nada e publicado). O KFS e montado uma vez por clipe
-- (todos os lobos usam o mesmo esqueleto) e as faixas sao carregadas por modelo.
local ACP = game:GetService("AnimationClipProvider")
local Ad = require(script.Parent:WaitForChild("AdaptadorLobo"))
Ad.forcarConvencao = true          -- medido 15/11 no Testes-loboancestral: convencao nova erro 0,002 stud (antiga 2,0)
local M = {}
local ids, kfsCache = {}, {}
local LOCOMOCAO = {Repouso = true, Andar = true, Trote = true, Corrida = true, Espreita = true, FarejarAndando = true,
	Sentado = true, Deitado = true, Descanso = true, DormirEnrolado = true, Farejar = true}

-- 27/11 (piloto multiplayer): id temporario do RegisterAnimationClip so vale no processo que o criou (com 2 clientes reais as
-- faixas tinham Length 0 em TODOS os clientes). Clipe publicado (ClipesPublicadosLobo) usa o asset; os demais seguem temporarios.
local okPub, PUB = pcall(require, script.Parent:WaitForChild("ClipesPublicadosLobo", 5))
if not okPub or type(PUB) ~= "table" then PUB = {} end
function M.publicado(nome) return PUB[nome] ~= nil end
function M.id(modelo, nome)
	if not ids[nome] then
		if PUB[nome] then
			ids[nome] = "rbxassetid://" .. tostring(PUB[nome])
		else
			local kfs = Ad.montar(modelo, nome)
			kfsCache[nome] = kfs
			ids[nome] = ACP:RegisterAnimationClip(kfs)
		end
		-- 26/11 (montaria r3): o cliente ve as faixas do lobo so pelo id; publica id -> nome do clipe para ele calcular a pose
		-- do dorso pelos dados dos clipes (no servidor os ossos ficam em repouso; o calculo bate com o osso do cliente, erro <= 0,02)
		if game:GetService("RunService"):IsServer() then
			local mapa = script.Parent:FindFirstChild("MapaAnimacoes") or Instance.new("Folder"); mapa.Name = "MapaAnimacoes"; mapa.Parent = script.Parent
			local v = Instance.new("StringValue"); v.Name = tostring(ids[nome]); v.Value = nome; v.Parent = mapa
		end
	end
	return ids[nome]
end
-- 20/12: clipes so publicados (sem os dados no jogo): basta a duracao
local SOPUB = {ConviteBrincar = 91, PulinhoBrincar = 58, PerseguirRabo = 108, RolarBarriga = 194}
function M.clipe(nome) if SOPUB[nome] then return {nome = nome, quadros = SOPUB[nome], fps = 30, loop = false, marcadores = {}, ossos = {}} end return Ad.clipe(nome) end
function M.nomes() return Ad.nomes() end

-- pre-carrega (um clipe por quadro, para nao travar)
function M.preCarregar(modelo, lista)
	for _, n in ipairs(lista or Ad.nomes()) do M.id(modelo, n); task.wait() end
end

function M.preparar(modelo)
	local ac = modelo:FindFirstChildOfClass("AnimationController")
	local an = ac:FindFirstChildOfClass("Animator") or Instance.new("Animator", ac)
	local C = {modelo = modelo, animator = an, faixas = {}, base = nil, acao = nil}
	function C.faixa(nome)
		local f = C.faixas[nome]
		if not f then
			local a = Instance.new("Animation"); a.AnimationId = M.id(modelo, nome)
			f = an:LoadAnimation(a); C.faixas[nome] = f
		end
		return f
	end
	-- base = laco de locomocao/repouso (troca com fade); acao = clipe unico por cima (prioridade Action)
	function C.base(nome, fade, vel)
		local f = C.faixa(nome)
		if C.baseNome ~= nome then
			if C.baseNome and C.faixas[C.baseNome] then C.faixas[C.baseNome]:Stop(fade or 0.25) end
			f:Play(fade or 0.25); C.baseNome = nome
		end
		f:AdjustSpeed(vel or 1)
		return f
	end
	function C.acao(nome, fade, vel)
		if C.acaoNome and C.faixas[C.acaoNome] and C.faixas[C.acaoNome].IsPlaying then C.faixas[C.acaoNome]:Stop(fade or 0.15) end
		local f = C.faixa(nome); f:Play(fade or 0.15); f:AdjustSpeed(vel or 1); C.acaoNome = nome
		return f
	end
	function C.pararTudo(fade)
		for _, f in pairs(C.faixas) do f:Stop(fade or 0.2) end
		C.baseNome, C.acaoNome = nil, nil
	end
	return C
end
M.LOCOMOCAO = LOCOMOCAO
return M
