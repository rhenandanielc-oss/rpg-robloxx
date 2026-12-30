-- Junta as missoes do Crocodilo na aba do menu da pata (MissoesMenu do Lobo). Ancoras unicas; copia do original em ServerStorage.
local SES = game:GetService("ScriptEditorService"); local M = game.ServerScriptService.LoboAncestral_Kit.LoboKit_Servidor.MissoesMenu
assert(not game:GetService("RunService"):IsRunning(), "em Play"); local s = M.Source
local function r(a, b) local i, j = s:find(a, 1, true); assert(i, "nao achou: " .. a); assert(not s:find(a, j + 1, true), "ancora dupla: " .. a); s = s:sub(1, i - 1) .. b .. s:sub(j + 1) end
r("local TEXTOS = {", [[-- 21/12 missoes do Crocodilo (ids "croc_*") na mesma lista; sem o Crocodilo no place, nada muda. RETORNO: ServerStorage.MissoesMenu_antes_croc_2112
local croc, crocNomes, crocMudou = nil, {}, {}
task.spawn(function()
	local m = game:GetService("ServerStorage"):WaitForChild("CrocodiloJogador", 20); if not m then return end
	local ok, J = pcall(require, m); if not ok then warn("[MISSOES] Crocodilo: " .. tostring(J)); return end
	local c = game:GetService("ReplicatedStorage"):FindFirstChild("SkinsCrocodilo"); c = c and c:FindFirstChild("Config")
	if c then for _, k in ipairs(require(c).skins) do crocNomes[k.id] = k.nome end end
	J.Mudou.Event:Connect(function(uid) crocMudou[uid] = true end)
	croc = J; for _, p in ipairs(Players:GetPlayers()) do crocMudou[p.UserId] = true end
end)

local TEXTOS = {]])
r([[		for _, b in ipairs(breves) do table.insert(r, b) end
	end
	return r]], [[		for _, b in ipairs(breves) do table.insert(r, b) end
	end
	if croc then local ok, l = pcall(croc.missoes, uid, crocNomes); if ok then for _, m in ipairs(l) do table.insert(r, m) end end end
	return r]])
r("if not forcar and e and e.reg == reg", "if not forcar and not crocMudou[uid] and e and e.reg == reg")
r("	local json = Http:JSONEncode(p);", "	crocMudou[uid] = nil\n	local json = Http:JSONEncode(p);")
r('if not m or m.feita or m.breve then fix = ""', 'if (not m and fix:sub(1, 5) ~= "croc_") or (m and (m.feita or m.breve)) then fix = ""')   -- fixada do Crocodilo espera os dados carregarem
local b = M:Clone(); b.Name = "MissoesMenu_antes_croc_2112"; b.Parent = game.ServerStorage
SES:UpdateSourceAsync(M, function() return s end)
return "ok " .. #s
