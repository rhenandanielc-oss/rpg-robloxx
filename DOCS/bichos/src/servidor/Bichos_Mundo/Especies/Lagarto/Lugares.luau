-- Onde os lagartos moram (28/12): tres grupos marcados em Habitats.Ecologia_Fauna.Lagarto_Cristalino. As tocas ficam em grutas: o ninho vai para o primeiro lugar a ceu aberto na saida da toca.
local V = Vector3.new; local XZ = V(1, 0, 1)
return function(C)
	local L = {}; local D = workspace:WaitForChild("Deserto_de_Cristal", 60); local h = D and D:WaitForChild("Habitats", 20); h = h and h:WaitForChild("Ecologia_Fauna", 20); h = h and h:WaitForChild("Lagarto_Cristalino", 20); if not h then return L end
	local rp = RaycastParams.new(); rp.FilterType = Enum.RaycastFilterType.Include; rp.FilterDescendantsInstances = { workspace.Terrain }
	local function chao(p) local r = workspace:Raycast(p + V(0, 70, 0), V(0, -150, 0), rp); return r and r.Position, r and r.Normal.Y end
	for _, g in ipairs(h:GetChildren()) do
		local function p(n) local x = g:FindFirstChild(n); return x and x.Position end; local a, n, t = p("Arena_Combate"), p("LocalNinhoElegivel"), p("Toca")
		if a and n and t then
			local v = (a - n) * XZ; local d = v.Magnitude; v = v.Unit; local l = V(-v.Z, 0, v.X); local b
			for x = 0, d, 6 do local q = V(n.X, a.Y, n.Z) + v * x; q = V(q.X, n.Y + (a.Y - n.Y) * x / d, q.Z); local c, ny = chao(q); if c and ny > 0.9 and not workspace:Raycast(q + V(0, 6, 0), V(0, 160, 0), rp) and math.abs(c.Y - q.Y) < 30 then b = c; break end end; b = b or a
			local desc = { b, b + l * 22, b - l * 22, b + v * 34 }; for _, x in ipairs(g:GetChildren()) do if x.Name == "Poleiro_Rochoso" then table.insert(desc, x.Position) end end
			table.insert(L, { nome = g.Name, centro = a, raio = 230, toca = b, olha = b + v * 60, descanso = desc, casa = { b + v * 10, b + v * 26 + l * 14, b + v * 26 - l * 14, b + v * 44, b + v * 60 + l * 20, b + v * 60 - l * 20, a } })
		end
	end
	return L
end
