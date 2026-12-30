-- Onde os lobos articos moram (28/12): as tres tocas da Tundra (marcadores em Ecologia_Fauna.Lobo_Artico). O ninho fica perto da boca da toca, a vista do lobo.
local V = Vector3.new; local XZ = V(1, 0, 1)
return function(C)
	local L = {}; local T = workspace:WaitForChild("Tundra_Congelada", 60); local h = T and T:WaitForChild("Habitats", 20); h = h and h:WaitForChild("Ecologia_Fauna", 20); h = h and h:WaitForChild("Lobo_Artico", 20)
	for _, f in ipairs(h and h:GetChildren() or {}) do
		local e, d = f:FindFirstChild("Entrada_Toca", true), f:FindFirstChild("Descanso_Toca", true); if e and d then
			local b = e.Position; local ar = f:FindFirstChild("Arena_Toca"); ar = ar and ar:FindFirstChildWhichIsA("BasePart"); local a = ar and ar.Position; local v = ((a or b) - (a and b or d.Position)) * XZ; v = v.Magnitude > 1 and v.Unit or V(0, 0, 1); local l = V(-v.Z, 0, v.X); a = a or b + v * 80
			table.insert(L, { nome = f.Name, centro = b:Lerp(a, 0.7) + v * 40, raio = 230, toca = b, olha = b + v * 90, descanso = { b + v * 18, b + v * 30 + l * 14, b + v * 30 - l * 14, a }, casa = { b + v * 34, b + v * 52, b + v * 44 + l * 26, b + v * 44 - l * 26, a, a + l * 30, a - l * 30 } })
		end
	end
	return L
end
