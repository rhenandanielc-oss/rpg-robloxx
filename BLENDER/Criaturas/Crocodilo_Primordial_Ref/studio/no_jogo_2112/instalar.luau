-- Instala o pacote no rpg_roblox (Edit). Antes: colar PACOTE_CrocodiloPrimordial (Workspace ou ServerStorage). Tudo ou nada: confere antes de mover.
-- Nao leva: ReplicatedStorage.Comum e MissoesJogador_Cliente (iguais aos do jogo), nem os marcadores de exemplo do Workspace.
local SS = game:GetService("ServerStorage"); local P = workspace:FindFirstChild("PACOTE_CrocodiloPrimordial") or SS:FindFirstChild("PACOTE_CrocodiloPrimordial")
assert(game.PlaceId == 114230639394991, "place errado"); assert(not game:GetService("RunService"):IsRunning(), "em Play"); assert(P, "sem pacote")
local destino = {ServerStorage = SS, ServerScriptService = game:GetService("ServerScriptService"), ReplicatedStorage = game:GetService("ReplicatedStorage"), StarterPlayerScripts = game:GetService("StarterPlayer").StarterPlayerScripts}
local fora = {Comum = true, MissoesJogador_Cliente = true}
local mover = {}
for nome, d in pairs(destino) do for _, x in ipairs(P[nome]:GetChildren()) do if not fora[x.Name] then assert(not d:FindFirstChild(x.Name), "ja existe: " .. nome .. "/" .. x.Name); table.insert(mover, {x, d}) end end end
assert(#mover == 31, "quantidade inesperada: " .. #mover)
for _, m in ipairs(mover) do m[1].Parent = m[2] end
P.Name = "Crocodilo_Pacote_resto_2112"; P.Parent = SS
return "instalados " .. #mover
