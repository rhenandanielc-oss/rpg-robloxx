-- Bichos_Mundo/Base/Vestir (28/12): tira do pacote o corpo da idade, no tamanho e na cor certos. Cores = SurfaceAppearance em <Id>_Pacote.Cores: <cor>, <cor>_filhote ou, se cada malha tem a sua
-- pintura, <cor>@<NomeDaMalha>. So aparencia.
return function(X)
local C = X.C; local M = {}; local pacote; local CS = game:GetService("CollectionService")
function M.usar(p) pacote = p end
function M.cor(m, chave)
	local fil = m:GetAttribute("Corpo") == "Filhote" and "_filhote" or ""; local sa = pacote.Cores:FindFirstChild(chave .. fil) or pacote.Cores:FindFirstChild(chave) or pacote.Cores:FindFirstChild(C.padroes[1][2] .. fil) or pacote.Cores:FindFirstChild(C.padroes[1][2]); for _, q in ipairs(m:GetChildren()) do if q:IsA("MeshPart") and q.Name ~= C.sela and not (C.semPele and C.semPele[q.Name]) then local parte = pacote.Cores:FindFirstChild(chave .. fil .. "@" .. q.Name) or pacote.Cores:FindFirstChild(chave .. "@" .. q.Name) or sa; if parte then for _, x in ipairs(q:GetChildren()) do if x:IsA("SurfaceAppearance") then x:Destroy() end end; local n = parte:Clone(); n.Name = "Pele"; n.Parent = q end end end
	m:SetAttribute("Skin", chave == "lendario" and "lendario" or nil)
	if C.auraPelagem then local tem = chave == "lendario"; m:SetAttribute("AuraTipo", tem and C.auraPelagem or nil); if tem then CS:AddTag(m, "AuraPelagem") else CS:RemoveTag(m, "AuraPelagem") end end      -- aura ja aprovada (AuraPelagem_Cliente)
end
-- 28/12, pedido do usuario: so o filhote tem corpo proprio; do Jovem em diante e o corpo do adulto, que so cresce
local function qual(corpo) return corpo == "Filhote" and corpo or "Adulto" end
function M.novo(corpo, sela) corpo = qual(corpo); local m = pacote.Corpos[corpo]:Clone(); m:SetAttribute("Corpo", corpo); local s = m:FindFirstChild(C.sela); if s and not sela then s:Destroy() end; return m end
function M.tamanho(m, corpo, k) m:ScaleTo(k / C.corpos[qual(corpo)]) end
function M.padrao(nome) for _, p in ipairs(C.padroes) do if p[1] == nome then return p end end end
function M.sorteia(rng) local t = 0; for _, p in ipairs(C.padroes) do t += p[3] end; local r = rng:NextNumber(0, t); for _, p in ipairs(C.padroes) do r -= p[3]; if r <= 0 then return p end end; return C.padroes[1] end
return M
end
