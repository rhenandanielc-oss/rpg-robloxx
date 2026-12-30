-- teste (temporario): ajudantes do Escorpiao. Tirar no fim
return function()
	local SS = game:GetService("ServerStorage"); local V = Vector3.new; local XZ = V(1, 0, 1); local t = os.clock(); local L; repeat task.wait(0.3); L = SS:FindFirstChild("Escorpiao_Teste") until (L and L:Invoke("ninhos")[1]) or os.clock() - t > 60
	if not _G.VER then require(SS.Teste_Diretor)() end; local p; repeat task.wait(0.2); p = game.Players:GetPlayers()[1] until p and p.Character and p.Character:FindFirstChild("HumanoidRootPart")
	if _G.prot == nil then _G.prot = true; p.Character:SetAttribute("Protegido", true) end
	local pr = RaycastParams.new(); pr.FilterType = Enum.RaycastFilterType.Include; pr.FilterDescendantsInstances = { workspace.Terrain }; pr.IgnoreWater = true
	local M = { L = L, p = p, F = SS.Fauna_Teste }
	function M.erros() local o = {}; for _, x in ipairs(game:GetService("LogService"):GetLogHistory()) do if x.messageType ~= Enum.MessageType.MessageOutput and not x.message:find("Failed to load sound") and not x.message:find("shapecast") and (x.message:find("Escorp") or x.messageType == Enum.MessageType.MessageError) then o[#o + 1] = x.message:sub(1, 260) end end return table.concat(o, "\n"):sub(1, 3000) end
	function M.foto(h, alvos)
		local x = {}; for _, s in ipairs(L:Invoke("lista", h)) do local d; for _, q in ipairs(alvos or {}) do if q.Parent and q.PrimaryPart then local e = ((q.PrimaryPart.Position - s.pos) * XZ).Magnitude; if not d or e < d then d = e end end end; local r = workspace:Raycast(s.pos + V(0, 8, 0), V(0, -60, 0), pr); local at = s.m:GetAttribute("EmAtaque")
			x[#x + 1] = string.format("%s %s/%s%s v%.0f %s%s%s e%.0f h%.1f%s", s.papel:sub(1, 3), s.est, tostring(s.sub or s.plano), s.dorme and "(dorme)" or "", s.vel, tostring(s.loco or s.post), at and "!" .. at or s.acao and "." .. s.acao or "", d and string.format(" d%.0f", d) or "", s.ene or -1, r and s.pos.Y - r.Position.Y or 99, s.enterrado and " ENT" or "") end
		return table.concat(x, " | ")
	end
	function M.olhar(h, seg, passo, alvos) local o = {}; local t0 = os.clock(); while os.clock() - t0 < seg do o[#o + 1] = string.format("%.1f ", os.clock() - t0) .. M.foto(h, alvos); task.wait(passo or 1) end return table.concat(o, "\n") end
	function M.ev(m, nomes) local E = {}; local t0 = os.clock(); for _, a in ipairs(nomes or { "EmAtaque", "Acertou", "Ferroou", "FerraoDardo", "Apertou", "Segurando", "Cavou", "Enterrado", "Emergiu", "Estourou", "Avisou", "Estado" }) do m:GetAttributeChangedSignal(a):Connect(function() local v = m:GetAttribute(a); if v ~= nil then E[#E + 1] = string.format("%.1f %s=%s", os.clock() - t0, a, type(v) == "number" and "." or tostring(v)) end end) end return E end
	function M.andar(m, seg)      -- quanto anda de verdade, quanto tempo de costas ou preso
		local d, re, n, ruim, inc = 0, 0, 0, 0, 0; local a = m.PrimaryPart.Position; local t0 = os.clock(); while os.clock() - t0 < seg do task.wait(0.25); local s; for _, h in ipairs({ 1, 2, 3 }) do for _, x in ipairs(L:Invoke("lista", h)) do if x.m == m then s = x end end end; if not s then break end; local p = m.PrimaryPart.Position; local v = ((p - a) * XZ).Magnitude; a = p; d += v; n += 1; if s.vel < -0.5 then re += 1 end; if s.plano == "anda" and v < 0.4 then ruim += 1 end; inc = math.max(inc, math.deg(math.acos(math.clamp(m.PrimaryPart.CFrame.UpVector.Y, -1, 1)))); M.ultimo = s end
		return string.format("%s andou %.0f em %.0f s, de costas %d/%d, parado no caminho %d, inclinou %.0f, plano %s", M.ultimo.papel, d, seg, re, n, ruim, inc, tostring(M.ultimo.plano))
	end
	function M.ninho() L:Invoke("jLimpar", p); L:Invoke("limparOvo", p); L:Invoke("repor"); local n = L:Invoke("ninhos")[1]; local c = n.c0; local f = (c - n.posto) * XZ; f = f.Magnitude > 1 and f.Unit or V(1, 0, 0); p.Character:SetAttribute("Protegido", true); _G.POR(c + f * 10, c); _G.fora = f; _G.c0 = c; _G.hn = n.h; return n end
	return M
end
