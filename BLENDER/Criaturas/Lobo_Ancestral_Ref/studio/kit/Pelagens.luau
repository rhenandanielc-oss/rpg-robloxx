-- Pelagens (ModuleScript filho de LoboKit_Servidor) — 17/12/2026 lote "Skins do lobo e do urso" [PROVISORIO]
-- Decisao do usuario (17/12): aparencia dos animais (pelagens), 3 por animal (cores naturais + lendario brilhante),
-- so textura; como o jogador consegue fica para depois (por enquanto so o comando de teste "pelagem").
-- As SurfaceAppearance prontas ficam em ServerStorage.Pelagens.<animal>.<pelagem>.<NomeDaMeshPart> (montadas no Edit).
-- O servidor troca a SurfaceAppearance da peca (clone); "padrao" volta a original (guardada na primeira troca).
-- 18/12 (decisao do usuario): a 3a skin (lendario) tem aura do elemento, so visual: Lobo = ar, Urso = terra (AuraPelagem_Cliente desenha).
local SS = game:GetService("ServerStorage")
local CS = game:GetService("CollectionService")
local M = {}

M.LISTA = {
	lobo = {"padrao", "cinza", "neve", "lendario"},
	urso = {"padrao", "negro", "ruivo", "lendario"},
}

M.AURA = {lobo = {lendario = "ar"}, urso = {lendario = "terra"}}

local function pasta(animal, nome)
	local P = SS:FindFirstChild("Pelagens"); P = P and P:FindFirstChild(animal)
	return P and P:FindFirstChild(nome)
end

-- modelo: o Model do animal; animal: "lobo" | "urso"; nome: uma de M.LISTA[animal]
function M.aplicar(modelo, animal, nome)
	if typeof(modelo) ~= "Instance" or not M.LISTA[animal] or not table.find(M.LISTA[animal], nome) then return false, "pelagem invalida" end
	local src = nome ~= "padrao" and pasta(animal, nome)
	if nome ~= "padrao" and not src then return false, "pelagem sem textura no ServerStorage" end
	local n = 0
	for _, mp in ipairs(modelo:GetDescendants()) do
		if mp:IsA("MeshPart") then
			local nova = src and src:FindFirstChild(mp.Name)
			local atual = mp:FindFirstChildOfClass("SurfaceAppearance")
			local orig = mp:FindFirstChild("PelagemOriginal")                -- Folder com a SA original (dentro da pasta ela nao vale)
			if nome == "padrao" then
				if orig and orig:FindFirstChildOfClass("SurfaceAppearance") then
					if atual then atual:Destroy() end
					orig:FindFirstChildOfClass("SurfaceAppearance").Parent = mp; orig:Destroy(); n += 1
				end
			elseif nova and nova:IsA("SurfaceAppearance") then
				if atual and not orig then local f = Instance.new("Folder"); f.Name = "PelagemOriginal"; f.Parent = mp; atual.Parent = f   -- guarda a original
				elseif atual then atual:Destroy() end
				local sa = nova:Clone(); sa.Name = "SurfaceAppearance"; sa.Parent = mp; n += 1
			end
		end
	end
	modelo:SetAttribute("Pelagem", nome)
	local aura = M.AURA[animal] and M.AURA[animal][nome]
	modelo:SetAttribute("AuraTipo", aura)
	if aura then CS:AddTag(modelo, "AuraPelagem") else CS:RemoveTag(modelo, "AuraPelagem") end
	return n > 0, n
end

return M
