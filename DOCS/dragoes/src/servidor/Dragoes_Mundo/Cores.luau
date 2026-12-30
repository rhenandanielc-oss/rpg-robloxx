-- Cores (28/12): os 3 padroes naturais oficiais e a pele lendaria de cada dragao e da Wyvern, e o corpo proprio do Filhote e do Jovem. So aparencia: nada muda na luta.
-- Pinturas em ServerStorage.Dragoes_Cores.<Forma>: SurfaceAppearance "<cor>@<Malha>" (e "<cor>_jovens@<Malha>" no corpo de Filhote e Jovem). Sem a pintura, o animal fica com a do modelo.
-- Corpo da idade: Dragoes_Pacote.<Modelo>_<Idade>; sem ele, usa o do adulto.
local SS, CS = game:GetService("ServerStorage"), game:GetService("CollectionService")
local M = {}
M.padroes = {                                                          -- { nome oficial, chave da pintura }; o primeiro e a cor que ja estava no jogo
	Montanhas = { { "Cobre das Alturas", "cobre" }, { "Basalto Cinzento", "basalto" }, { "Verde da Montanha", "verde" } },
	Glacial = { { "Azul da Geada", "azul" }, { "Branco Glacial", "branco" }, { "Cinza da Nevasca", "cinza" } },
	Sombrio = { { "Roxo Crepuscular", "roxo" }, { "Carmesim Corrompido", "carmesim" }, { "Negro Obsidiana", "negro" } },
	Wyvern = { { "Verde Musgo", "musgo" }, { "Marrom Rochoso", "rocha" }, { "Cinza Acinzentado", "cinza" } },
}
local function pasta(forma) local p = SS:FindFirstChild("Dragoes_Cores"); return p and p:FindFirstChild(forma) end
function M.padrao(forma, nome) for _, p in ipairs(M.padroes[forma]) do if p[1] == nome then return p end end; return M.padroes[forma][1] end
function M.tem(forma, chave) local p = pasta(forma); if not p then return false end; for _, x in ipairs(p:GetChildren()) do if x.Name:sub(1, #chave + 1) == chave .. "@" then return true end end; return false end
function M.sorteia(forma, rng)                                         -- so entre as cores que ja tem pintura no jogo
	local l = {}; for i, p in ipairs(M.padroes[forma]) do if i == 1 or M.tem(forma, p[2]) then table.insert(l, p) end end
	return l[(rng or Random.new()):NextInteger(1, #l)][1]
end
-- Wyvern: corpo e asas sao uma malha so, e a colisao de malha com ossos fica parada na pose de asas abertas (parede invisivel de 40 studs; o clique no corpo nao pegava). Caixas do tamanho do corpo de pe, presas na raiz.
local CAIXAS = { { 6.4, 5.4, 9.4, 0, 7.4, -1 }, { 5, 4.6, 4.6, 0, 2.6, 0.4 }, { 2.8, 6, 3.8, 0, 11, -5 }, { 2.6, 2.8, 5.4, 0, 13, -9 }, { 2.4, 2.6, 10, 0, 6.6, 8.6 }, { 1.6, 1.8, 11, 0, 6.2, 19 } }
function M.caixas(pacote)
	for _, m in ipairs(pacote:GetChildren()) do if m.Name:sub(1, 6) == "Wyvern" and m.PrimaryPart and not m:FindFirstChild("Corpo1") then
		for _, x in ipairs(m:GetChildren()) do if x:IsA("MeshPart") then x.CanCollide = false; x.CanQuery = false; x.CanTouch = false end end
		for i, c in ipairs(CAIXAS) do
			local q = Instance.new("Part"); q.Name = "Corpo" .. i; q.Size = Vector3.new(c[1], c[2], c[3]); q.Transparency = 1; q.CastShadow = false; q.Massless = true; q.CanTouch = false; q.CFrame = m.PrimaryPart.CFrame * CFrame.new(c[4], c[5], c[6]); q.Anchored = false
			local w = Instance.new("Weld"); w.Part0 = m.PrimaryPart; w.Part1 = q; w.C0 = CFrame.new(c[4], c[5], c[6]); w.Parent = q; q.Parent = m
		end
	end end
end
function M.corpo(pacote, modelo, idade) local m = idade == "Filhote" and pacote:FindFirstChild(modelo .. "_" .. idade); local c = (m or pacote[modelo]):Clone(); c:SetAttribute("Corpo", m and idade or "Adulto"); return c end
function M.pintar(m, forma, nome, lendaria)
	local p = M.padrao(forma, nome); lendaria = lendaria == true and M.tem(forma, "lendario"); local chave = lendaria and "lendario" or p[2]; local f = pasta(forma); local c = m:GetAttribute("Corpo"); local suf = (c == "Filhote" or c == "Jovem") and "_jovens" or ""
	if f then for _, q in ipairs(m:GetDescendants()) do if q:IsA("MeshPart") and not q.Name:find("Sela") then
		local sa = f:FindFirstChild(chave .. suf .. "@" .. q.Name) or f:FindFirstChild(chave .. "@" .. q.Name)
		if sa then for _, v in ipairs(q:GetChildren()) do if v:IsA("SurfaceAppearance") then v:Destroy() end end; sa = sa:Clone(); sa.Name = "SurfaceAppearance"; sa.Parent = q end
	end end end
	m:SetAttribute("Padrao", p[1]); m:SetAttribute("Skin", lendaria and "lendario" or nil); CS:AddTag(m, forma .. "Selvagem")      -- a tela le a etiqueta e o Skin para a aura
end
-- retratos para a mochila e para a tela de aparencia
function M.retratos(pacote, modelo, forma, pai)
	local f = Instance.new("Folder"); f.Name = forma .. "_Retrato"; local l = { "lendario" }; for i, p in ipairs(M.padroes[forma]) do table.insert(l, i, p[2]); f:SetAttribute((p[1]:gsub("[^%w]", "")), (i == 1 or M.tem(forma, p[2])) and p[2] or M.padroes[forma][1][2]) end
	for i, chave in ipairs(l) do if i == 1 or M.tem(forma, chave) then
		local m = pacote[modelo]:Clone(); m.Name = chave; for _, x in ipairs(m:GetDescendants()) do if x:IsA("LuaSourceContainer") or x:IsA("ProximityPrompt") or x:IsA("ParticleEmitter") or x:IsA("Light") or x:IsA("Sound") or (x:IsA("BasePart") and x.Name:find("Sela")) then x:Destroy() elseif x:IsA("BasePart") then x.Anchored = true end end
		M.pintar(m, forma, i <= #M.padroes[forma] and M.padroes[forma][i][1] or nil, chave == "lendario"); CS:RemoveTag(m, forma .. "Selvagem"); m.Parent = f
	end end
	f.Parent = pai; return f
end
return M
