-- teste (Edit): mostra os efeitos sem dar Play. local P = require(modulo:Clone())(); P.G, P.K, P.X.Leviata.mostra.lev_onda({...}). Limpa com P.fim().
return function()
	local RS, Run = game:GetService("ReplicatedStorage"), game:GetService("RunService"); if _G.PREVIA then pcall(_G.PREVIA.fim) end; local f = Instance.new("Folder"); f.Name = "Previa_TEMP"; f.Archivable = false; f.Parent = RS
	local function copia(m, pai) local c = m:Clone(); c.Archivable = false; c.Parent = pai or f; return c end
	local kc = copia(RS.Bichos_Kit); local gc = copia(RS.Efeitos_Grandes); gc.Source = gc.Source:gsub('require%(RS:WaitForChild%("Bichos_Kit"%)%)', "require(script.Parent.Bichos_Kit)"); local K = require(kc); local G = require(gc); K.G = G; function K.poeira(s) local h = K.chao(s.r.Position); return h, h and (K.cores(h)) end; function K.acende() end; local P = { K = K, G = G, X = {} }; local D = require(copia(RS.Bichos_Dados)); local vf = Instance.new("Folder"); vf.Name = "V"; vf.Parent = f
	for _, m in ipairs(RS.Bichos_Visual:GetChildren()) do copia(m, vf) end; for _, id in ipairs({ "Serpente", "Leviata", "Lagarto", "Cerbero", "LoboArtico", "Urso" }) do local ok, x = pcall(function() return require(vf[id])(K, D[id] or {}) end); if ok then P.X[id] = x else warn("previa", id, x) end end
	local con = Run.PreRender:Connect(function(dt) K.passo(math.min(dt, 0.1)); for _, x in pairs(P.X) do if x.quadro then x.quadro(dt) end end end)
	function P.fim() con:Disconnect(); pcall(function() Run:UnbindFromRenderStep("Bichos_Tremor") end); if K.pasta then K.pasta:Destroy() end; f:Destroy(); _G.PREVIA = nil end
	-- animal de mentira para os desenhos que pedem o bicho
	function P.bicho(skin) local m = Instance.new("Model"); m.Name = "BichoPrevia"; m.Archivable = false; m:SetAttribute("Skin", skin or "nenhuma"); local r = Instance.new("Part"); r.Anchored = true; r.Transparency = 1; r.CanCollide = false; r.Parent = m; m.PrimaryPart = r; m.Parent = K.pasta; return m end
	function P.s(m, k) return { m = m, k = k or 1, r = m.PrimaryPart, p = m.PrimaryPart, os = {}, vel = 0, aA = Instance.new("Attachment", m.PrimaryPart) } end; G.aquece(20)
	_G.PREVIA = P; return P
end
