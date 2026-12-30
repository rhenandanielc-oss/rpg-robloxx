-- montar_fauna (27/12): liga os corpos de verdade da fauna no rpg_roblox. Roda no Studio parado (Edit), pelo execute_luau, depois de enviar export/envio/*.
-- 1) _G.FAUNA_MONTA({ garca = <id do modelo>, ... })        monta ServerStorage.Fauna_Pacote/<nome> e confere medida, ossos, textura e chao
-- 2) _G.FAUNA_PUBLICA({ <id clipes_lancamento>, <id clipes_depois> })   cada movimento vira uma animacao propria; anda sozinho; ver _G.FAUNA_FEITOS / _G.FAUNA_ERROS
-- 3) _G.FAUNA_LIGA()                                        poe os numeros em Fauna_Clipes, guarda o piloto antigo e desliga os blocos de teste
local IS, SS, RS, AS = game:GetService("InsertService"), game:GetService("ServerStorage"), game:GetService("ReplicatedStorage"), game:GetService("AssetService")
function _G.FAUNA_MONTA(ids, op)
	op = op or {}; local F = require(game.ServerScriptService.Fauna_Mundo.Fichas:Clone()); local P = op.pasta or SS:FindFirstChild("Fauna_Pacote"); if not P then P = Instance.new("Folder"); P.Name = "Fauna_Pacote"; P.Parent = SS end
	local out, falta = {}, 0; for _ in pairs(ids) do falta += 1 end
	for nome, id in pairs(ids) do task.spawn(function()
		local ok, e = pcall(function()
			-- o Roblox troca o nome da malha: pega a maior
			local a = IS:LoadAsset(id); local c; for _, x in ipairs(a:GetDescendants()) do if x:IsA("MeshPart") and (not c or x.Size.Magnitude > c.Size.Magnitude) then c = x end end; assert(c, "sem malha"); c.Name = "Corpo"; local m = c:FindFirstAncestorWhichIsA("Model"); local rp = m:FindFirstChild("RootPart", true)
			if not rp then                                                     -- com uma malha so o Roblox nao cria a raiz: ela fica no chao, no meio do corpo (origem do arquivo), presa como no Basilisco
				rp = Instance.new("Part"); rp.Name = "RootPart"; rp.Size = Vector3.new(0.2, 0.2, 0.2); rp.CFrame = CFrame.new(); rp.Parent = m
				local j = Instance.new("Motor6D"); j.Name = "CorpoMotor6D"; j.Part0 = rp; j.Part1 = c; j.C0 = c.CFrame; j.Parent = rp
			end
			local q = m:FindFirstChild("InitialPoses", true); if q then q:Destroy() end; m.PrimaryPart = rp; rp.Transparency = 1
			local ac = m:FindFirstChildWhichIsA("AnimationController", true) or Instance.new("AnimationController", m); if not ac:FindFirstChildWhichIsA("Animator") then Instance.new("Animator", ac) end
			c.CollisionFidelity = Enum.CollisionFidelity.Box; local av = {}; local f = F[nome]; local s = c.Size
			local n = 0; for _, b in ipairs(m:GetDescendants()) do if b:IsA("Bone") then n += 1 elseif b:IsA("BasePart") then b.Anchored = false; b.CanCollide = false; b.CanTouch = false; b.CanQuery = false; b.Massless = true end end
			if not m:FindFirstChild("Raiz", true) then table.insert(av, "SEM OSSO Raiz") end
			local sa = c:FindFirstChildWhichIsA("SurfaceAppearance"); if not sa or sa.ColorMap == "" or sa.NormalMap == "" or sa.RoughnessMap == "" then table.insert(av, "TEXTURA INCOMPLETA") end
			local baixo = rp.CFrame:PointToObjectSpace(c.Position).Y - s.Y / 2; if math.abs(baixo) > 0.12 then table.insert(av, ("CHAO %.2f"):format(baixo)) end
			if f then for _, z in ipairs({ { "la", s.X }, { "al", s.Y }, { "co", s.Z } }) do if math.abs(z[2] - f[z[1]]) > math.max(0.08, f[z[1]] * 0.03) then table.insert(av, ("%s %.2f (ficha %.2f)"):format(z[1], z[2], f[z[1]])) end end end
			local v = P:FindFirstChild(nome); if v then v:Destroy() end; m.Name = nome; m.Parent = P; a:Destroy(); out[#out + 1] = ("%s ok ossos %d %s"):format(nome, n, #av > 0 and ("AVISO " .. table.concat(av, ", ")) or "")
		end); if not ok then out[#out + 1] = nome .. " FALHOU " .. tostring(e) end; falta -= 1
	end) end
	local t = os.clock(); while falta > 0 and os.clock() - t < 100 do task.wait(0.2) end; table.sort(out); return table.concat(out, "\n") .. "\nfaltam " .. falta
end
function _G.FAUNA_TEXTURA(nome, cor, normal, rug)                       -- so se o envio nao trouxer a textura de dentro do modelo: usa export/tex/T_<nome>_*.png enviados como imagem
	local c = SS.Fauna_Pacote[nome].Corpo; local v = c:FindFirstChildWhichIsA("SurfaceAppearance"); if v then v:Destroy() end; local s = Instance.new("SurfaceAppearance"); s.ColorMap = "rbxassetid://" .. cor; s.NormalMap = "rbxassetid://" .. normal; s.RoughnessMap = "rbxassetid://" .. rug; s.Parent = c
end
function _G.FAUNA_PUBLICA(ids, op)
	op = op or {}; _G.FAUNA_FEITOS = _G.FAUNA_FEITOS or {}; _G.FAUNA_ERROS = {}; local fila = {}
	for _, id in ipairs(ids) do local a = type(id) == "number" and IS:LoadAsset(id) or id; for _, k in ipairs(a:GetDescendants()) do if k:IsA("KeyframeSequence") and not _G.FAUNA_FEITOS[k.Name] then table.insert(fila, k) end end end
	local total, i = #fila, 0; _G.FAUNA_RESTAM = total
	for _ = 1, op.juntos or 4 do task.spawn(function()
		while true do
			i += 1; local k = fila[i]; if not k then return end; local espera = 2; local meu = i
			for vez = 1, 6 do
				local ok, r = pcall(function() if op.seco then return { Uri = "rbxassetid://" .. (1000 + meu) .. "&version=1" } end; return AS:CreatePlatformContentAsync(k, Enum.AssetType.Animation, { Name = "Fauna " .. k.Name }) end)
				if ok then _G.FAUNA_FEITOS[k.Name] = string.match(r.Uri, "^rbxassetid://(%d+)"); _G.FAUNA_ERROS[k.Name] = nil; break end
				_G.FAUNA_ERROS[k.Name] = type(r) == "table" and (tostring(r.Code) .. ": " .. tostring(r.Message)) or tostring(r); if type(r) == "table" and r.Code ~= "RateLimited" and not r.Retryable then break end      -- sem isto um erro sem conserto repetiria
				task.wait(type(r) == "table" and r.RetryAfter or espera); espera *= 2
			end; _G.FAUNA_RESTAM -= 1
		end
	end) end; return total .. " na fila"
end
function _G.FAUNA_CLIPES_NOVO(src, feitos)                               -- devolve a fonte com os numeros e quantos ficaram sem
	local L, sem = {}, {}; for l in (src .. "\n"):gmatch("(.-)\n") do local nome = l:match("^\t([%w_]+) = {"); if nome then l = l:gsub("([%w_]+) = { id = \"[^\"]*\"", function(k) local id = feitos[nome .. "_" .. k]; if not id then table.insert(sem, nome .. "_" .. k) end; return ('%s = { id = "%s"'):format(k, id and "rbxassetid://" .. id or "") end) end; L[#L + 1] = l end
	if L[#L] == "" then L[#L] = nil end; return table.concat(L, "\n") .. "\n", sem
end
function _G.FAUNA_LIGA()
	local s = RS.Fauna_Clipes; local n, sem = _G.FAUNA_CLIPES_NOVO(s.Source, _G.FAUNA_FEITOS); if #sem > 0 then return "NAO LIGOU, sem numero: " .. table.concat(sem, " ") end
	game:GetService("ScriptEditorService"):UpdateSourceAsync(s, function() return n end); workspace:SetAttribute("Fauna_Blocos", nil); local p, v = workspace:FindFirstChild("Fauna_Floresta_Piloto"), SS:FindFirstChild("Fauna_ANTES_2712"); if p and v then p.Parent = v end
	return "ligado: " .. #s.Source .. " letras; piloto " .. (p and "guardado" or "nao estava")
end
return "pronto"
-- 27/12: cervo, javali, javali_brejo e coruja_voo mexem o osso "Raiz". O Roblox so anima esse osso se o clipe disser RootPart > Raiz e a MALHA (onde o osso mora) se chamar RootPart.
-- Depois de montar, nesses quatro: peca RootPart -> "Base" (continua PrimaryPart) e malha Corpo -> "RootPart". Sem isso eles morrem em pe e a coruja voa torta.
