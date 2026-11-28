-- 27/11 ROBUSTEZ (cliente, StarterPlayerScripts do place de TESTE Crocodilo-testes): quando o crocodilo e REMOVIDO,
-- desliga os scripts do cliente presos a ele (montaria/HUD, pernas no chao, efeitos) e devolve o personagem ao normal
-- (pulo de volta, camera no proprio personagem se estava no crocodilo). Quando aparece um crocodilo NOVO, cria de novo
-- as copias desses scripts, que se ligam a ele. Os olhos ja procuram o crocodilo a cada quadro (nao precisam).
local Players = game:GetService("Players")
local SPS = game:GetService("StarterPlayer"):WaitForChild("StarterPlayerScripts")
local lp = Players.LocalPlayer
local ps = lp:WaitForChild("PlayerScripts")
local pasta = workspace:WaitForChild("Teste_Crocodilo")
local DEP = {"MontariaCrocodilo_Cliente", "PatasNoChao_Cliente", "CrocodiloFX_Cliente"}
local GUIS = {"HUD_MontariaCrocodilo"}
local atual = pasta:WaitForChild("Crocodilo_Primordial")

local function desligar(motivo, antigo)
	for _, n in ipairs(DEP) do local s = ps:FindFirstChild(n); if s then s:Destroy() end end
	local pg = lp:FindFirstChildOfClass("PlayerGui")
	for _, n in ipairs(GUIS) do local g = pg and pg:FindFirstChild(n); if g then g:Destroy() end end
	for _, f in ipairs(workspace:GetChildren()) do if f.Name == "FX_Cliente_Crocodilo" then f:Destroy() end end   -- pasta de efeitos do script antigo
	local hum = lp.Character and lp.Character:FindFirstChildOfClass("Humanoid")
	if hum then hum:SetStateEnabled(Enum.HumanoidStateType.Jumping, true) end
	local cam = workspace.CurrentCamera
	if cam and hum and antigo and cam.CameraSubject and cam.CameraSubject:IsDescendantOf(antigo) then cam.CameraSubject = hum end
	print("[ReligarCrocodilo] scripts do crocodilo desligados (" .. motivo .. ")")
end
local function religar()
	for _, n in ipairs(DEP) do
		local src = SPS:FindFirstChild(n)
		if src and not ps:FindFirstChild(n) then src:Clone().Parent = ps end
	end
	print("[ReligarCrocodilo] religado ao crocodilo novo")
end
local function vigiar(m)
	m.AncestryChanged:Connect(function()
		if m == atual and not m:IsDescendantOf(workspace) then atual = nil; desligar("crocodilo removido", m) end
	end)
end
vigiar(atual)
pasta.ChildAdded:Connect(function(c)
	if c.Name ~= "Crocodilo_Primordial" or c == atual then return end
	if atual then local antigo = atual; atual = nil; desligar("crocodilo substituido", antigo) end
	atual = c; vigiar(c)
	c:WaitForChild("Assento_Sela", 5)
	religar()
end)
