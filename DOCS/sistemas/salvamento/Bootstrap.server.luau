-- Inicializacao. 31/12: no Studio grava de verdade numa gaveta separada (nome + _TESTE), nunca nos dados dos jogadores; workspace.PerfilEmMemoria = true (antes do
-- Play) comeca do zero, so na memoria. No jogo publicado so grava com GameConfig.UseRealDataStore = true.
local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local HttpService = game:GetService("HttpService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local ServerStorage = game:GetService("ServerStorage")
local ServerScriptService = game:GetService("ServerScriptService")

local config = require(ServerStorage.Config.GameConfig)
local DataService = require(ServerScriptService.Data.DataService)
local GrantService = require(ServerScriptService.Services.GrantService)
local Inventory = require(ServerScriptService.Services.InventoryService)
local Perfis = require(ServerScriptService.Services.Perfis) -- 24/12: ponte para os sistemas do jogo
local remote = ReplicatedStorage.Remotes.ProfileState

local store, ledgerStore
local ESTUDIO = RunService:IsStudio()
local function comFalhas(s)                                -- so no Studio: os testes pedem falhas pelos atributos deste script
	local function antes()
		local espera = script:GetAttribute("T_Atraso")
		if espera then task.wait(espera) end
		if script:GetAttribute("T_Fora") then error("teste: sem conexao") end
		local n = script:GetAttribute("T_Falhar") or 0
		if n > 0 then script:SetAttribute("T_Falhar", n - 1) error("teste: falhou antes de gravar") end
	end
	return {
		GetAsync = function(_, k) antes() return s:GetAsync(k) end,
		UpdateAsync = function(_, k, fn)
			antes()
			local r = s:UpdateAsync(k, fn)
			local n = script:GetAttribute("T_Perder") or 0
			if n > 0 then script:SetAttribute("T_Perder", n - 1) error("teste: gravou, mas a resposta se perdeu") end
			return r
		end,
	}
end
local onde = "memoria"
if ESTUDIO and workspace:GetAttribute("PerfilEmMemoria") ~= true then
	local ok, err = pcall(function()
		local s = DataService.newRobloxStore(config.StoreName .. "_TESTE")
		s:GetAsync("conferir")
		store, ledgerStore = comFalhas(s), comFalhas(DataService.newRobloxStore(config.LedgerStoreName .. "_TESTE"))
	end)
	if ok then onde = config.StoreName .. "_TESTE" else store = nil warn("[Bootstrap] Studio sem acesso a gravacao: so memoria nesta sessao (" .. tostring(err):sub(1, 120) .. ")") end
elseif not ESTUDIO and config.UseRealDataStore then
	store = DataService.newRobloxStore(config.StoreName)
	ledgerStore = DataService.newRobloxStore(config.LedgerStoreName)
	onde = config.StoreName
end
if not store then
	local Fake = require(ServerStorage.Tests.FakeDataStore)
	store, ledgerStore = Fake.new(), Fake.new()
end
script:SetAttribute("OndeGrava", onde)
print("[Bootstrap] perfis em: " .. onde)

local jobId = game.JobId ~= "" and game.JobId or ("studio-" .. HttpService:GenerateGUID(false))
local dataService = DataService.new({
	store = store,
	ledgerStore = ledgerStore,
	config = config,
	jobId = jobId,
})
local grantService = GrantService.new(dataService, config)
Perfis.ligar(dataService, config)

local function snapshot(handle)
	return {
		gold = handle.data.currency[config.CurrencyKey],
		capacity = handle.data.inventory.capacity,
		used = Inventory.usedSlots(handle.data),
		slots = handle.data.inventory.slots,
	}
end

-- Espelho somente leitura para o cliente. Nao ha handler de OnServerEvent.
dataService.onCommitted = function(handle)
	local player = Players:GetPlayerByUserId(handle.userId)
	if player then
		remote:FireClient(player, snapshot(handle))
	end
end

-- Sessao perdida/insegura: nao e recuperada em silencio. O jogador e removido e precisa
-- entrar de novo (novo carregamento a partir do ultimo estado confirmado).
dataService.onSessionLost = function(handle, reason)
	warn("[Bootstrap] sessao de dados perdida:", handle.userId, reason)
	local player = Players:GetPlayerByUserId(handle.userId)
	if player then
		player:Kick("Perdemos a conexão com o lugar onde o seu progresso fica guardado. O que você fez no último minuto pode não ter sido salvo. Entre de novo para continuar.")
	end
end

local function onPlayerAdded(player)
	local handle
	local t0, motivo = os.clock(), nil
	player:SetAttribute("PerfilEspera", "carregando")          -- a tela de espera (Perfil_Aviso_Cliente) le este atributo
	repeat
		local ok, h, det = dataService:LoadProfile(player.UserId)
		if ok then
			handle = h
			break
		end
		if not player.Parent then
			return
		end
		motivo = h
		if h == "Corrupt" or h == "MigrationFailed" or h == "InvalidUserId" then          -- esperar nao resolve; nada e apagado
			warn("[Bootstrap] perfil nao carregou:", player.UserId, h, det)
			break
		end
		player:SetAttribute("PerfilEspera", h == "Locked" and "outro" or "conexao")
		task.wait(3)
	until os.clock() - t0 > config.EsperaCarregar or not player.Parent
	if not handle then
		player:Kick((motivo == "Corrupt" or motivo == "MigrationFailed") and "Encontramos um problema no seu progresso guardado e paramos para não estragar nada. Nada foi apagado. Avise a equipe do jogo."
			or "Não conseguimos carregar o seu progresso agora. Nada foi perdido. Tente entrar de novo daqui a alguns minutos.")
		return
	end
	if not player.Parent then
		dataService:ReleaseProfile(handle)
		return
	end
	player:SetAttribute("PerfilEspera", nil)
	player:SetAttribute("ProfileLoaded", true)
	remote:FireClient(player, snapshot(handle))
end

local function onPlayerRemoving(player)
	local handle = dataService.active[player.UserId]
	if handle then
		Perfis.antesDeLiberar(player.UserId)
		dataService:ReleaseProfile(handle)
		Perfis.saindo[player.UserId] = nil
	end
end

Players.PlayerAdded:Connect(onPlayerAdded)
Players.PlayerRemoving:Connect(onPlayerRemoving)
for _, p in ipairs(Players:GetPlayers()) do
	task.spawn(onPlayerAdded, p)
end

task.spawn(function()
	while true do
		task.wait(config.AutosaveSeconds)
		for i, handle in ipairs(dataService:ActiveHandles()) do
			task.delay((i - 1) * 0.15, function()                         -- espalha as gravacoes: servidor cheio nao grava tudo no mesmo instante
				if handle.released then return end
				local recente = os.time() - handle.confirmedAt < config.AutosaveSeconds - 5   -- acabou de gravar: a trava ja foi renovada
				if not recente and not dataService:SaveProfile(handle) then
					warn("[Bootstrap] autosave falhou:", handle.userId)
				end
				dataService:IsSafe(handle) -- marca sessao perdida se a validade expirou
				grantService:RetryPending(handle)
			end)
		end
	end
end)

game:BindToClose(function()
	Perfis.fechando = true                                     -- o Roblox da 30 s: as filas esperam menos
	local pending = 0
	for _, handle in ipairs(dataService:ActiveHandles()) do
		pending += 1
		task.spawn(function()
			Perfis.antesDeLiberar(handle.userId)
			dataService:ReleaseProfile(handle)
			pending -= 1
		end)
	end
	local t0 = os.clock()
	while pending > 0 and os.clock() - t0 < 25 do
		task.wait(0.1)
	end
end)
