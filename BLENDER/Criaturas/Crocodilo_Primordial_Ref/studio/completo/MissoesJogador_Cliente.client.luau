-- MissoesJogador_Cliente (LocalScript em StarterPlayerScripts) — 18/12/2026 lote "Menu com abas e missoes"
-- Liga as abas Missoes/Inventario no menu da pata (modulo comum PainelMeusAnimais). O servidor (MissoesMenu) manda a lista e confere a fixada.
local Rep = game:GetService("ReplicatedStorage")
local RE = Rep:WaitForChild("MissoesJogador", 120)
if not RE then return end
local Painel = require(Rep:WaitForChild("Comum"):WaitForChild("PainelMeusAnimais"))
Painel.missoes(function(id) RE:FireServer("fixar", id) end)
RE.OnClientEvent:Connect(function(acao, d) if acao == "lista" then Painel.receber(d) end end)
RE:FireServer("pedir")
