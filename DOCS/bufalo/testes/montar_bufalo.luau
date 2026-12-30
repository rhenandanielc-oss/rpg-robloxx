-- montar_bufalo (27/12): troca o bufalo de blocos pelo de verdade. Roda no Studio parado (Edit), pelo execute_luau, depois de enviar BLENDER/Criaturas/Bufalo_Colossal_Ref/export.
-- 1) _G.BUF_MONTA({ Adulto = id, PreAdulto = id, Jovem = id, Filhote = id })   corpos em ServerStorage.Bufalo_Pacote.Corpos (as caixas de colisao vem do provisorio) e confere medida, ossos, textura, chao
-- 2) _G.BUF_CORES({ cinza = id, dourado = id, lend = id, brilho = id })        pinturas em Bufalo_Pacote.Cores (marrom = a que veio no modelo)
-- 3) _G.BUF_PUBLICA(id do Bufalo_Movimentos)                                 cada movimento vira uma animacao; ver _G.BUF_FEITOS / _G.BUF_ERROS / _G.BUF_RESTAM
-- 4) _G.BUF_LIGA({ poderes = id, racha = id, rachaOuro = id, casco = id, sulco = id })   poe os numeros em Bufalo_Clipes e Bufalo_Imagens e tira a marca de provisorio
local IS, SS, RS, AS, SE = game:GetService("InsertService"), game:GetService("ServerStorage"), game:GetService("ReplicatedStorage"), game:GetService("AssetService"), game:GetService("ScriptEditorService")
local ESPERADO = { Adulto = 1, PreAdulto = 0.959, Jovem = 0.8975, Filhote = 0.818 }
local function maior(a, nome) local c; for _, x in ipairs(a:GetDescendants()) do if x:IsA("MeshPart") and (nome and x.Name == nome or not nome and (not c or x.Size.Magnitude > c.Size.Magnitude)) then c = x end end return c end
function _G.BUF_MONTA(ids)
	local P = SS.Bufalo_Pacote; local antigos = SS:FindFirstChild("Bufalo_Provisorio"); if not antigos then antigos = P.Corpos:Clone(); antigos.Name = "Bufalo_Provisorio"; antigos.Parent = SS end; local out = {}
	for nome, id in pairs(ids) do local ok, e = pcall(function()
		local a = type(id) == "number" and IS:LoadAsset(id) or id; local c = maior(a, "Bufalo_Colossal") or maior(a); assert(c, "sem malha"); c.Name = "Bufalo_Colossal"; local m = c:FindFirstAncestorWhichIsA("Model"); local rp = m:FindFirstChild("RootPart", true); assert(rp, "sem RootPart"); local av = {}
		local q = m:FindFirstChild("InitialPoses", true); if q then q:Destroy() end; m.PrimaryPart = rp; m:PivotTo(CFrame.new(0, 0, 0)); rp.Transparency = 1; rp.Name = "RootPart"
		local ac = m:FindFirstChildWhichIsA("AnimationController", true) or Instance.new("AnimationController", m); if not ac:FindFirstChildWhichIsA("Animator") then Instance.new("Animator", ac) end; local n = 0
		for _, b in ipairs(m:GetDescendants()) do if b:IsA("Bone") then n += 1 elseif b:IsA("BasePart") then b.CanCollide = false; b.CanTouch = false; b.CanQuery = false; b.Massless = true; b.Anchored = b == rp; if b:IsA("MeshPart") then b.CollisionFidelity = Enum.CollisionFidelity.Box; if not b:FindFirstChildWhichIsA("SurfaceAppearance") then table.insert(av, b.Name .. " sem textura") end end end end
		if n ~= 33 then table.insert(av, "OSSOS " .. n) end; for _, x in ipairs(antigos[nome]:GetChildren()) do if x.Name:match("^Corpo%d") then local k = x:Clone(); for _, w in ipairs(k:GetChildren()) do if w:IsA("Weld") or w:IsA("WeldConstraint") then w:Destroy() end end; local rel = antigos[nome].PrimaryPart.CFrame:ToObjectSpace(x.CFrame); k.CFrame = rp.CFrame * rel; local w = Instance.new("Weld"); w.Part0 = rp; w.Part1 = k; w.C0 = rel; w.Parent = k; k.Parent = m end end
		local s = c.Size; local baixo = rp.CFrame:PointToObjectSpace(c.Position).Y - s.Y / 2; out[#out + 1] = ("%s ossos %d corpo %.2f x %.2f x %.2f (altura esperada ~%.2f) base %.2f raiz %s %s"):format(nome, n, s.X, s.Y, s.Z, 16 * ESPERADO[nome], baixo, tostring(rp.Size), #av > 0 and "AVISO " .. table.concat(av, ", ") or "")
		local v = P.Corpos:FindFirstChild(nome); if v then v:Destroy() end; m.Name = nome; m.Parent = P.Corpos; if a ~= m then a:Destroy() end
	end); if not ok then out[#out + 1] = nome .. " FALHOU " .. tostring(e) end end; return table.concat(out, "\n")
end
function _G.BUF_CORES(t)
	local P = SS.Bufalo_Pacote; local base = P.Corpos.Adulto:FindFirstChild("Bufalo_Colossal", true):FindFirstChildWhichIsA("SurfaceAppearance"); assert(base, "sem textura no modelo"); local out = {}; P.Cores:ClearAllChildren()
	for _, q in ipairs({ { "marrom" }, { "cinza", t.cinza }, { "dourado", t.dourado }, { "lendario", t.lend, t.brilho } }) do local s = base:Clone(); s.Name = q[1]; if q[2] then s.ColorMap = "rbxassetid://" .. q[2] end
		if q[3] then local ok, e = pcall(function() s.EmissiveMaskContent = Content.fromAssetId(q[3]); s.EmissiveStrength = 1; s.EmissiveTint = Color3.fromRGB(255, 200, 110) end); if not ok then out[#out + 1] = "brilho: " .. tostring(e) end end; s.Parent = P.Cores; out[#out + 1] = q[1] .. " " .. tostring(s.ColorMap) .. " n " .. tostring(s.NormalMap ~= "") .. " r " .. tostring(s.RoughnessMap ~= "") end; return table.concat(out, "\n")
end
function _G.BUF_PUBLICA(id, op)
	op = op or {}; _G.BUF_FEITOS = _G.BUF_FEITOS or {}; _G.BUF_ERROS = {}; local fila = {}; local a = type(id) == "number" and IS:LoadAsset(id) or id
	for _, k in ipairs(a:GetDescendants()) do if k:IsA("KeyframeSequence") and not _G.BUF_FEITOS[k.Name] then table.insert(fila, k) end end; local i = 0; _G.BUF_RESTAM = #fila
	for _ = 1, op.juntos or 4 do task.spawn(function() while true do i += 1; local k = fila[i]; if not k then return end; local espera = 2
		for _ = 1, 6 do local ok, r = pcall(function() return AS:CreatePlatformContentAsync(k, Enum.AssetType.Animation, { Name = k.Name }) end); if ok then _G.BUF_FEITOS[k.Name] = string.match(r.Uri, "^rbxassetid://(%d+)"); _G.BUF_ERROS[k.Name] = nil; break end
			_G.BUF_ERROS[k.Name] = type(r) == "table" and (tostring(r.Code) .. ": " .. tostring(r.Message)) or tostring(r); if type(r) == "table" and r.Code ~= "RateLimited" and not r.Retryable then break end; task.wait(type(r) == "table" and r.RetryAfter or espera); espera *= 2 end; _G.BUF_RESTAM -= 1 end end) end; return #fila .. " na fila"
end
function _G.BUF_NUMEROS(src, feitos)                                       -- devolve a fonte com os numeros e os nomes que ficaram sem
	local sem = {}; src = src:gsub("([%w_]+) = { id = \"[^\"]*\"", function(k) local id = feitos["Bufalo_" .. k] or feitos[k]; if not id then table.insert(sem, k) end; return ('%s = { id = "%s"'):format(k, id and "rbxassetid://" .. id or "") end); return src, sem
end
return "pronto"
