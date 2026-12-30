-- Onde os leviatas moram (28/12): Habitats.Ecologia_Fauna.Leviata_Jovem (Costas Selvagens), dois abismos no mar aberto. Os ninhos ficam no fundo, nos pedacos planos medidos perto dos marcadores (240 a 260 studs de profundidade).
local V = Vector3.new
return function()
	local L = {}; local D = workspace:WaitForChild("Costas_Selvagens", 60); local h = D and D:WaitForChild("Habitats", 20); h = h and h:WaitForChild("Ecologia_Fauna", 20); h = h and h:WaitForChild("Leviata_Jovem", 20); if not h then return L end
	table.insert(L, { nome = "Abismo_Norte", centro = V(14760, 8, -420), raio = 560, descanso = {}, casa = { V(14610, -262, -280), V(14730, -262, -400), V(15030, -238, -220) } })
	table.insert(L, { nome = "Abismo_Sul", centro = V(14420, 8, 4720), raio = 620, descanso = {}, casa = { V(14200, -250, 4930), V(14230, -226, 4210), V(14500, -242, 5230) } })
	return L
end
