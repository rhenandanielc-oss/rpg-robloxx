-- Onde os ursos moram (28/12): as quatro cavernas da Floresta (marcadores em Habitats) e a da beira das montanhas. O ninho fica perto da boca, a vista da ursa.
local V = Vector3.new; local XZ = V(1, 0, 1)
return function(C)
	local L = {}; local F = workspace:WaitForChild("Floresta_Blender", 60); local hab = F and F:WaitForChild("Habitats", 20)
	for _, f in ipairs(hab and hab:GetChildren() or {}) do local a, p = f:FindFirstChild("Arena"), f:FindFirstChild("PontoCovil"); if f:GetAttribute("Tipo") == "Caverna_Urso" and a and p then
		local c, d = a.Position, p.Position; local v = (c - d) * XZ; v = v.Magnitude > 1 and v.Unit or V(0, 0, 1); local o = {}; for _, x in ipairs(f:GetChildren()) do if x.Name == "SpawnUrsoGigante" then table.insert(o, x.Position) end end
		table.insert(o, d + v * 34); table.insert(L, { nome = f.Name, centro = c, raio = 170, toca = d, olha = c + v * 60, descanso = o, casa = { d + v * 38, d + v * 52, c, c + V(-v.Z, 0, v.X) * 30, c - V(-v.Z, 0, v.X) * 30 } })
	end end
	local E = F and F:FindFirstChild("Exp_Ursos"); local g = E and E:FindFirstChild("Caverna_Montanha_Urso"); local t = g and g:FindFirstChild("Toca_Urso"); if t then
		local e = t:FindFirstChild("PontoEntrada", true) or g:FindFirstChild("PontoEntrada", true); local d = t:IsA("Model") and t:GetPivot().Position or t.Position; local b = e and e.Position or d + V(0, 0, 40); local v = (b - d) * XZ; v = v.Magnitude > 1 and v.Unit or V(0, 0, 1)
		table.insert(L, { nome = "Caverna_Montanha", centro = b + v * 50, raio = 190, toca = d, olha = b + v * 90, descanso = { b + v * 14, b + v * 26, b + V(-v.Z, 0, v.X) * 22 }, casa = { b + v * 24, b + v * 40, b + v * 60 } }) end
	return L
end
