-- Onde as serpentes moram (28/12): Habitats.Ecologia_Fauna.Serpente_Marinha (Costas Selvagens). A gruta e um lago fechado de 6 studs de fundo: ali fica uma mae, com o ninho num banco de areia (feito aqui, so enquanto o jogo roda).
local V = Vector3.new
return function(C)
	local L = {}; local D = workspace:WaitForChild("Costas_Selvagens", 60); local h = D and D:WaitForChild("Habitats", 20); h = h and h:WaitForChild("Ecologia_Fauna", 20); h = h and h:WaitForChild("Serpente_Marinha", 20); if not h then return L end
	local T = workspace.Terrain; local rp = RaycastParams.new(); rp.FilterType = Enum.RaycastFilterType.Include; rp.FilterDescendantsInstances = { T }; rp.IgnoreWater = true
	local function chao(x, z, y) local r = workspace:Raycast(V(x, y, z), V(0, -120, 0), rp); return r and r.Position end
	local g = C.grupo
	table.insert(L, { nome = "Enseada_dos_Recifes", centro = V(11330, 8, 2870), raio = 430, descanso = {}, casa = { V(11416, 11, 3068), V(11428, 11, 3116), V(10960, 13, 2720), V(10912, 14, 2756) } })
	table.insert(L, { nome = "Canal_e_Estuario", centro = V(9850, 8, 2200), raio = 380, descanso = {}, casa = { V(9938, 11.8, 2110), V(9784, 12.8, 2138), V(9770, 15, 2376) } })
	table.insert(L, { nome = "Costa_das_Grutas", centro = V(11840, 8, -1350), raio = 400, descanso = {}, casa = {}, grupo = { g[2], g[3] } })
	table.insert(L, { nome = "Paredao", centro = V(12600, 8, 4560), raio = 360, descanso = {}, casa = {}, grupo = { g[2] } })
	-- banco de areia no meio da gruta: a coroa fica 1,2 acima da agua
	local c = V(11250, 0, -1488); local b = chao(c.X, c.Z, 30)
	if b and b.Y < 4 then local alto, larg = 9.3 - b.Y, 23; local R = (larg * larg + alto * alto) / (2 * alto); T:FillBall(V(c.X, b.Y + alto - R, c.Z), R, Enum.Material.Pavement); task.wait(0.2) end
	table.insert(L, { nome = "Gruta_Marinha", centro = V(11230, 8, -1490), raio = 96, descanso = {}, casa = { V(c.X, 9.3, c.Z) }, grupo = { g[1], g[3] }, gruta = true })
	return L
end
