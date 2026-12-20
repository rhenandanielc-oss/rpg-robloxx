-- MissoesCrocodilo_Servidor (ServerScriptService) - 20/12/2026 lote "Crocodilo completo para o jogo".
-- As missoes das aparencias do crocodilo na aba "Missoes" do menu da pata (regra do usuario 18/12: so UMA fixada na tela; concluida nao avisa).
-- Mesmo protocolo do MissoesMenu do Lobo (RemoteEvent MissoesJogador: "pedir", "fixar", "lista") e mesmo cliente (MissoesJogador_Cliente).
-- NO JOGO quem manda a lista e o script do Lobo: este aqui percebe e nao faz nada. La, para juntar as listas, basta acrescentar
--   require(ServerStorage.CrocodiloJogador).missoes(uid, nomes)   em MissoesMenu.lista (ids "croc_<aparencia>").
-- RETORNO: desligar este Script.
local Rep = game:GetService("ReplicatedStorage"); local Players = game:GetService("Players")
if game:GetService("ServerScriptService"):FindFirstChild("LoboKit_Servidor", true) or Rep:FindFirstChild("MissoesJogador") then return end
local J = require(game:GetService("ServerStorage"):WaitForChild("CrocodiloJogador"))
local nomes = {}; for _, s in ipairs(require(Rep:WaitForChild("SkinsCrocodilo"):WaitForChild("Config")).skins) do nomes[s.id] = s.nome end
local RE = Instance.new("RemoteEvent"); RE.Name = "MissoesJogador"; RE.Parent = Rep
local function achar(l, id) for _, m in ipairs(l) do if m.id == id then return m end end end
local function enviar(plr)
	local d = J.dados(plr.UserId); if not d then return end
	local l = J.missoes(plr.UserId, nomes); local m = achar(l, d.fixada); if d.fixada ~= "" and (not m or m.feita) then d.fixada = "" end
	RE:FireClient(plr, "lista", {missoes = l, fixada = d.fixada, itens = {}})
end
local ult = {}
RE.OnServerEvent:Connect(function(plr, acao, id)
	local t = os.clock(); if t - (ult[plr] or 0) < 0.15 then return end; ult[plr] = t
	local d = J.dados(plr.UserId); if not d then return end
	if acao == "fixar" and type(id) == "string" then
		local m = achar(J.missoes(plr.UserId, nomes), id)
		if (id == "" or (m and not m.feita and not m.breve)) and d.fixada ~= id then d.fixada = id; J.mudou(plr.UserId) end
	end
	enviar(plr)
end)
J.Mudou.Event:Connect(function(uid) local p = Players:GetPlayerByUserId(uid); if p then enviar(p) end end)
Players.PlayerRemoving:Connect(function(p) ult[p] = nil end)
