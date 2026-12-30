-- Escorpiao_Mundo/Vestir (27/12): tira do pacote o corpo certo (Filhote, Jovem, Pre-adulto, Adulto) no tamanho certo e com a cor certa. Os quatro corpos usam os mesmos ossos e
-- clipes. As cores sao SurfaceAppearance prontas em Escorpiao_Pacote.Cores (bronze, areia, obsidiana, lendario; o filhote tem a dele, clara, a mesma nas tres cores: filhote): so aparencia.
local C = require(script.Parent.Config); local M = {}; local pacote
function M.usar(p) pacote = p end
function M.cor(m, chave)
	local C0 = pacote.Cores; local fil = m:GetAttribute("Corpo") == "Filhote"; local sa = fil and (C0:FindFirstChild(chave .. "_filhote") or C0:FindFirstChild("filhote")) or C0:FindFirstChild(chave) or C0.bronze; for _, q in ipairs(m:GetChildren()) do if q:IsA("MeshPart") and q.Name ~= C.sela then for _, x in ipairs(q:GetChildren()) do if x:IsA("SurfaceAppearance") then x:Destroy() end end; local n = sa:Clone(); n.Name = "Pele"; n.Parent = q end end
	m:SetAttribute("Skin", chave == "lendario" and "lendario" or nil)
end
-- 28/12, pedido do usuario: so o filhote tem corpo proprio; do Jovem em diante e o corpo do adulto, que so cresce
local function qual(corpo) return corpo == "Filhote" and corpo or "Adulto" end
function M.novo(corpo, sela) corpo = qual(corpo); local m = pacote.Corpos[corpo]:Clone(); m:SetAttribute("Corpo", corpo); local s = m:FindFirstChild(C.sela); if s and not sela then s:Destroy() end; return m end
function M.tamanho(m, corpo, k) m:ScaleTo(k / C.corpos[qual(corpo)]) end
function M.padrao(nome) for _, p in ipairs(C.padroes) do if p[1] == nome then return p end end end
function M.sorteia(rng) local t = 0; for _, p in ipairs(C.padroes) do t += p[3] end; local r = rng:NextNumber(0, t); for _, p in ipairs(C.padroes) do r -= p[3]; if r <= 0 then return p end end; return C.padroes[1] end
return M
