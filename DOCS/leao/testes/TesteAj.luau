-- teste (temporario): ajudantes do Leao. ServerStorage.Teste_LeaoAj; tirar no fim
return function()
	local SS = game:GetService("ServerStorage"); local V = Vector3.new; local t = os.clock(); local L; repeat task.wait(0.3); L = SS:FindFirstChild("Leao_Teste") until (L and L:Invoke("ninhos")[1]) or os.clock() - t > 70
	if not _G.VER then require(SS.Teste_Diretor)() end; local p; repeat task.wait(0.2); p = game.Players:GetPlayers()[1] until p and p.Character and p.Character:FindFirstChild("HumanoidRootPart")
	if _G.prot == nil then _G.prot = true; p.Character:SetAttribute("Protegido", true) end
	local pr = RaycastParams.new(); pr.FilterType = Enum.RaycastFilterType.Include; pr.FilterDescendantsInstances = { workspace.Terrain }; pr.IgnoreWater = true
	local M = { L = L, p = p, F = SS.Fauna_Teste }
	function M.erros() local o = {}; for _, x in ipairs(game:GetService("LogService"):GetLogHistory()) do if x.messageType ~= Enum.MessageType.MessageOutput and not x.message:find("Failed to load sound") and not x.message:find("shapecast") and (x.message:find("Leao") or x.messageType == Enum.MessageType.MessageError) then o[#o + 1] = x.message:sub(1, 260) end end return table.concat(o, "\n") end
	function M.foto(h, alvos)
		local l = L:Invoke("lista", h); local x = {}; local md = 1e9; for a = 1, #l do for b = a + 1, #l do md = math.min(md, ((l[a].pos - l[b].pos) * V(1, 0, 1)).Magnitude) end end
		for _, s in ipairs(l) do local d; for _, q in ipairs(alvos or {}) do if q.Parent and q.PrimaryPart then local e = ((q.PrimaryPart.Position - s.pos) * V(1, 0, 1)).Magnitude; if not d or e < d then d = e end end end; local r = workspace:Raycast(s.pos + V(0, 8, 0), V(0, -60, 0), pr); local at = s.m:GetAttribute("EmAtaque")
			x[#x + 1] = string.format("%s %s/%s v%.0f %s%s%s e%.0f h%.1f", s.papel:sub(1, 3), s.est, tostring(s.sub or s.faz), s.vel, tostring(s.loco or s.post), at and "!" .. at or s.acao and "." .. s.acao or "", d and string.format(" d%.0f", d) or "", s.ene or -1, r and s.pos.Y - r.Position.Y or 99) end
		local b = L:Invoke("bandos")[h]; return string.format("[%s] min%.1f | ", b.est, md) .. table.concat(x, " | ")
	end
	function M.ninho() L:Invoke("jLimpar", p); L:Invoke("limparOvo", p); L:Invoke("repor"); local n = L:Invoke("ninhos")[1]; local c = n.c0; local bs = L:Invoke("bandos")[n.h]; local f = (c - bs.meio) * V(1, 0, 1); f = f.Magnitude > 1 and f.Unit or V(1, 0, 0); p.Character:SetAttribute("Protegido", true); _G.POR(c + f * 10, c); _G.fora = f; _G.c0 = c; _G.hn = n.h; return n end
	function M.roubo(vel, vida, seg)
		local o = {}; local c, dir = _G.c0, _G.fora; local ch = p.Character; local h = ch.HumanoidRootPart; local hum = ch.Humanoid; ch:SetAttribute("Protegido", nil); hum.MaxHealth = vida; hum.Health = vida; local ev = {}; local dano, ult = 0, hum.Health; hum.HealthChanged:Connect(function(v) if v < ult then dano += ult - v end; ult = v end)
		for _, s in ipairs(L:Invoke("lista", _G.hn)) do for _, a in ipairs({ "EmAtaque", "Acertou" }) do s.m:GetAttributeChangedSignal(a):Connect(function() local v = s.m:GetAttribute(a); if v ~= nil then ev[#ev + 1] = s.papel:sub(1, 3) .. ":" .. tostring(a == "Acertou" and "Acertou" or v) end end) end end
		for k = 1, seg do
			for _ = 1, 10 do hum:MoveTo(h.Position + dir * 40); if vel and hum.WalkSpeed > 0 and hum.WalkSpeed < vel then hum.WalkSpeed = vel end; task.wait(0.1) end
			o[#o + 1] = string.format("%ds longe %.0f vida %.0f dano %.0f vel %.0f %s %s EV %s", k, ((h.Position - c) * V(1, 0, 1)).Magnitude, hum.Health, dano, hum.WalkSpeed, hum:GetState().Name, M.foto(_G.hn, { ch }):sub(1, 150), table.concat(ev, " ")); ev = {}; if not p:GetAttribute("OvoFugaLeao") or hum.Health <= 0 then break end
		end
		return table.concat(o, "\n")
	end
	return M
end
