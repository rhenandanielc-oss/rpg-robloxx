-- pacote (28/12): monta <Id>_Pacote no Studio parado (Edit) com o que foi enviado. Vale para todos os animais da base Bichos_Mundo.
-- _G.PC.corpos("Urso", { Adulto = id ou Model, ... }, { { largura, altura, fundo, x, y, z }, ... })  _G.PC.cores("Urso", { { nome, malha ou nil, base, cor=, normal=, rug=, metal=, brilho=, tom=, forca= } })
-- _G.PC.publica("Urso", id do rbxm)  _G.PC.numeros(...)
local IS, SS, AS = game:GetService("InsertService"), game:GetService("ServerStorage"), game:GetService("AssetService"); local A = _G.PC or {}; _G.PC = A
local function pasta(an) local P = SS:FindFirstChild(an .. "_Pacote"); if not P then P = Instance.new("Folder"); P.Name = an .. "_Pacote"; for _, n in ipairs({ "Corpos", "Cores" }) do local f = Instance.new("Folder"); f.Name = n; f.Parent = P end; P.Parent = SS end return P end
function A.corpos(an, ids, caixas)
	local P = pasta(an); local out = {}
	for nome, id in pairs(ids) do local ok, e = pcall(function()
		local a = type(id) == "number" and IS:LoadAsset(id) or id; local rp = a:FindFirstChild("RootPart", true); assert(rp, "sem RootPart"); local m = rp:FindFirstAncestorWhichIsA("Model"); local av = {}
		local q = m:FindFirstChild("InitialPoses", true); if q then q:Destroy() end; m.PrimaryPart = rp; if m:GetScale() ~= 1 then m:ScaleTo(1) end; m:PivotTo(CFrame.new()); rp.Transparency = 1; local ac = m:FindFirstChildWhichIsA("AnimationController", true) or Instance.new("AnimationController", m); if not ac:FindFirstChildWhichIsA("Animator") then Instance.new("Animator", ac) end; local n, mal = 0, {}
		for _, b in ipairs(m:GetDescendants()) do if b:IsA("Bone") then n += 1 elseif b:IsA("BasePart") then b.CanCollide = false; b.CanTouch = false; b.CanQuery = false; b.Massless = true; b.Anchored = b == rp; if b:IsA("MeshPart") then b.CollisionFidelity = Enum.CollisionFidelity.Box; local s, r = b.Size, rp.CFrame:PointToObjectSpace(b.Position); mal[#mal + 1] = ("%s %.1fx%.1fx%.1f @%.1f,%.1f,%.1f base %.2f"):format(b.Name, s.X, s.Y, s.Z, r.X, r.Y, r.Z, r.Y - s.Y / 2); if not b:FindFirstChildWhichIsA("SurfaceAppearance") then av[#av + 1] = b.Name .. " sem textura" end end end end
		for i, c in ipairs(caixas) do local k = Instance.new("Part"); k.Name = "Corpo" .. i; k.Size = Vector3.new(c[1], c[2], c[3]); k.Transparency = 1; k.CanCollide = true; k.CanQuery = true; k.CanTouch = false; k.Massless = true; k.CastShadow = false; local rel = CFrame.new(c[4], c[5], c[6]); k.CFrame = rp.CFrame * rel; local w = Instance.new("Weld"); w.Part0 = rp; w.Part1 = k; w.C0 = rel; w.Parent = k; k.Parent = m end
		out[#out + 1] = ("%s ossos %d | %s | %s"):format(nome, n, table.concat(mal, " ; "), #av > 0 and "AVISO " .. table.concat(av, ", ") or "ok"); local v = P.Corpos:FindFirstChild(nome); if v then v:Destroy() end; m.Name = nome; m.Parent = P.Corpos; if a ~= m then a:Destroy() end
	end); if not ok then out[#out + 1] = nome .. " FALHOU " .. tostring(e) end end; return table.concat(out, "\n")
end
function A.cores(an, lista, junta)
	local P = pasta(an); local out = {}; if not junta then P.Cores:ClearAllChildren() end; local function u(i) return "rbxassetid://" .. i end
	for _, q in ipairs(lista) do local b = P.Corpos[q[3] or "Adulto"]; local base; for _, x in ipairs(b:GetDescendants()) do if x:IsA("SurfaceAppearance") and (q[2] and x.Parent.Name == q[2] or not q[2] and not x.Parent.Name:find("Sela")) then base = x; break end end; local s; if base then s = base:Clone() else s = Instance.new("SurfaceAppearance"); s.AlphaMode = q.alfa and Enum.AlphaMode.Transparency or Enum.AlphaMode.Overlay; out[#out + 1] = "(nova)" end; s.Name = q[1] .. (q[2] and "@" .. q[2] or "")
		if q.cor then s.ColorMap = u(q.cor) end; if q.normal then s.NormalMap = u(q.normal) end; if q.rug then s.RoughnessMap = u(q.rug) end; if q.metal then s.MetalnessMap = u(q.metal) end
		if q.brilho then local ok, e = pcall(function() s.EmissiveMaskContent = Content.fromAssetId(q.brilho); s.EmissiveStrength = q.forca or 1; s.EmissiveTint = q.tom or Color3.new(1, 1, 1) end); if not ok then out[#out + 1] = "brilho " .. tostring(e) end end; s.Parent = P.Cores; out[#out + 1] = s.Name end; return table.concat(out, ", ")
end
A.feitos = A.feitos or {}; A.erros = A.erros or {}; A.restam = A.restam or {}
function A.publica(an, id)
	A.feitos[an] = A.feitos[an] or {}; local F = A.feitos[an]; local fila = {}; local a = type(id) == "number" and IS:LoadAsset(id) or id; for _, k in ipairs(a:GetDescendants()) do if k:IsA("KeyframeSequence") and not F[k.Name] then fila[#fila + 1] = k end end; local i = 0; A.restam[an] = #fila
	for _ = 1, 4 do task.spawn(function() while true do i += 1; local k = fila[i]; if not k then return end; local espera = 2
		for _ = 1, 6 do local ok, r = pcall(function() return AS:CreatePlatformContentAsync(k, Enum.AssetType.Animation, { Name = k.Name }) end); if ok then F[k.Name] = string.match(r.Uri, "^rbxassetid://(%d+)"); A.erros[k.Name] = nil; break end
			A.erros[k.Name] = type(r) == "table" and (tostring(r.Code) .. ": " .. tostring(r.Message)) or tostring(r); if type(r) == "table" and r.Code ~= "RateLimited" and not r.Retryable then break end; task.wait(type(r) == "table" and r.RetryAfter or espera); espera *= 2 end; A.restam[an] -= 1 end end) end; return #fila .. " na fila"
end
return "pronto"
