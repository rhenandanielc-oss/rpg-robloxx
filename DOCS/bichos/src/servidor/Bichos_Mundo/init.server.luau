-- Bichos_Mundo (28/12): uma base so para os animais novos (Urso, Lobo Artico, Cerbero, Lagarto, Serpente, Leviata). Cada um e uma pasta em Especies com Config (medidas e numeros),
-- CfgJogador (idades), Poderes (o que cada poder faz) e Lugares (onde mora). A Base tem o corpo, a cabeca, o territorio, o animal do jogador e o Refugio. RETORNO: Config.ligado = false.
local SS = game:GetService("ServerStorage"); local Est = require(script.Base.Estados); local ESPECIES = {}      -- [id] = X
for _, pasta in ipairs(script.Especies:GetChildren()) do
	local id = pasta.Name; local ok, C = pcall(require, pasta.Config); if not ok then warn("[Bichos] " .. id .. ": " .. tostring(C)) continue end; if not C.ligado then continue end
	local X = { id = id, C = C, K = require(pasta.CfgJogador), pasta = pasta, Est = Est }; local feitos = {}
	function X.pega(nome) local m = feitos[nome]; if m == nil then local f = pasta:FindFirstChild(nome) or script.Base:FindFirstChild(nome); m = require(f)(X); feitos[nome] = m end; return m end
	ESPECIES[id] = X
	task.spawn(function()
		local pacote = SS:WaitForChild(C.pacote, 20); if not (pacote and pacote:FindFirstChild("Corpos") and pacote.Corpos:FindFirstChild("Adulto") and pacote:FindFirstChild("Cores")) then warn("[Bichos] " .. id .. " sem modelo") return end
		local certo, e = pcall(function() X.Poderes = {}; for k, v in pairs(require(pasta.Poderes)(X)) do X.Poderes[k] = v end; X.pega("Mundo").iniciar(pacote) end); if not certo then warn("[Bichos] " .. id .. ": " .. tostring(e)) end
	end)
end
