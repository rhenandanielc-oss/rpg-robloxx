-- Basilisco_Mundo/Casa (26/12): o lugar onde o Basilisco vive. Troca o gramado por lama em volta do ninho (e das camas de descanso) e poe raizes, troncos, juncos,
-- samambaias e ossos do proprio Pantano na beira, assentados no chao. A lama so troca o material do terreno (a altura nao muda) e volta ao que era quando o ninho some.
local V = Vector3.new; local XZ = V(1, 0, 1); local T = workspace.Terrain; local Casa = {}
local rT = RaycastParams.new(); rT.FilterType = Enum.RaycastFilterType.Include; rT.FilterDescendantsInstances = { T }; rT.IgnoreWater = true
local function chao(x, z, y) local r = workspace:Raycast(V(x, y + 14, z), V(0, -34, 0), rT); return r and r.Position.Y, r and r.Normal end; Casa.chao = chao
local TROCA = {}; for _, n in ipairs({ "Grass", "LeafyGrass", "Ground", "Mud", "Sand" }) do TROCA[Enum.Material[n]] = true end
-- circulos: { {Vector3, raio}, ... }. Devolve a funcao que desfaz.
function Casa.lama(circulos, semente)
	local a, b = V(1e9, 1e9, 1e9), V(-1e9, -1e9, -1e9); for _, c in ipairs(circulos) do a = a:Min(c[1] - V(c[2] + 4, 9, c[2] + 4)); b = b:Max(c[1] + V(c[2] + 4, 9, c[2] + 4)) end
	local reg = Region3.new(a, b):ExpandToGrid(4); local canais = { "SolidMaterial" }; local d = T:ReadVoxelChannels(reg, 4, canais); local M = d.SolidMaterial; local canto = reg.CFrame.Position - reg.Size / 2; local mudou = {}
	for x = 1, #M do for y = 1, #M[x] do for z = 1, #M[x][y] do local m = M[x][y][z]
		if TROCA[m] and m ~= Enum.Material.Mud then local p = canto + V(x - 0.5, y - 0.5, z - 0.5) * 4; for _, c in ipairs(circulos) do local v = (p - c[1]) * XZ; if v.Magnitude < c[2] * (0.94 + 0.3 * math.noise(p.X / 9, p.Z / 9, semente or 0)) then table.insert(mudou, { x, y, z, m }); M[x][y][z] = Enum.Material.Mud; break end end end
	end end end
	if #mudou == 0 then return function() end end; T:WriteVoxelChannels(reg, 4, { SolidMaterial = M })
	return function() local q = T:ReadVoxelChannels(reg, 4, canais); for _, k in ipairs(mudou) do if q.SolidMaterial[k[1]][k[2]][k[3]] == Enum.Material.Mud then q.SolidMaterial[k[1]][k[2]][k[3]] = k[4] end end; T:WriteVoxelChannels(reg, 4, { SolidMaterial = q.SolidMaterial }) end, #mudou
end
-- assenta um molde: gira, inclina com o chao e afunda ate o ponto mais alto da base ficar enterrado (nada flutua)
local function assentar(pai, molde, p, giro, k, fundo, deita)
	local m = molde:Clone(); if k ~= 1 then m:ScaleTo(k) end; local _, n = chao(p.X, p.Z, p.Y); n = deita and n or V(0, 1, 0); local r = V(math.cos(giro), 0, math.sin(giro)); local f = r:Cross(n).Unit; r = n:Cross(f).Unit
	m:PivotTo(CFrame.fromMatrix(p, r, n, r:Cross(n).Unit)); local e = m:GetExtentsSize(); local lo = 1e9; local hx, hz = e.X * 0.34, e.Z * 0.34
	for _, q in ipairs({ { 0, 0 }, { hx, hz }, { -hx, hz }, { hx, -hz }, { -hx, -hz } }) do local w = m:GetPivot() * V(q[1], 0, q[2]); local y = chao(w.X, w.Z, p.Y); if y then lo = math.min(lo, y - (w.Y - p.Y)) end end
	m:PivotTo(m:GetPivot() + V(0, (lo < 1e8 and lo or p.Y) - p.Y - (fundo or 0) * k, 0)); m.Parent = pai; return m
end
-- plano: { {molde, quantos, raioMin, raioMax, escalaMin, escalaMax, fundo, folga, deita} }. evita: { {Vector3, raio} } (posto da mae, caminho)
function Casa.enfeitar(pai, c0, plano, evita, rng, moldes)
	local lv = OverlapParams.new(); lv.RespectCanCollide = true; lv.FilterType = Enum.RaycastFilterType.Exclude; lv.FilterDescendantsInstances = { T }; local postos = {}; local n = 0
	for _, L in ipairs(plano) do local mo = moldes:FindFirstChild(L[1]); if mo then
		for _ = 1, L[2] do for _ = 1, 24 do
			local a = rng:NextNumber(0, 6.2832); local d = rng:NextNumber(L[3], L[4]); local x, z = c0.X + math.cos(a) * d, c0.Z + math.sin(a) * d; local y, nm = chao(x, z, c0.Y); local ok = y ~= nil and math.abs(y - c0.Y) < 5 and nm.Y > 0.86; local p = ok and V(x, y, z)
			if ok then local w = workspace:Raycast(p + V(0, 20, 0), V(0, -21, 0)); if w and w.Material == Enum.Material.Water then ok = L[10] == true end end
			if ok then for _, e in ipairs(evita) do if ((p - e[1]) * XZ).Magnitude < e[2] + L[8] then ok = false; break end end end
			if ok then for _, e in ipairs(postos) do if ((p - e[1]) * XZ).Magnitude < (e[2] + L[8]) * 0.85 then ok = false; break end end end
			if ok and #workspace:GetPartBoundsInRadius(p + V(0, 3, 0), L[8], lv) > 0 then ok = false end
			if ok then assentar(pai, mo, p, L[11] and a + 1.5708 + rng:NextNumber(-0.3, 0.3) or rng:NextNumber(0, 6.2832), rng:NextNumber(L[5], L[6]), L[7], L[9]); table.insert(postos, { p, L[8] }); n += 1; break end
		end end
	end end; return n
end
-- {molde, quantos, de, ate, escala de, escala ate, enterra, folga, acompanha o chao, aceita agua rasa, de lado para o centro}
Casa.NINHO = { { "Raizes", 3, 15, 19, 1.1, 1.5, 0.5, 5, false, false, true }, { "Tronco", 2, 17, 23, 1.2, 1.6, 0.5, 4.5, true, false, true }, { "Ossos", 2, 13, 17, 0.8, 1.0, 0.1, 3.5, true }, { "Junco", 7, 17, 25, 0.8, 1.15, 0.2, 2.5, false, true }, { "Samambaia", 4, 18, 26, 0.6, 0.85, 0.2, 3.5, false }, { "Cogumelos", 3, 14, 22, 0.9, 1.3, 0.15, 1.5, true } }
Casa.CAMA = { { "Tronco", 1, 20, 23, 1.2, 1.6, 0.5, 4.5, true, false, true }, { "Raizes", 1, 20, 23, 1.0, 1.4, 0.5, 5, false, false, true }, { "Ossos", 1, 13, 17, 0.7, 0.9, 0.1, 3.5, true }, { "Junco", 6, 16, 24, 0.8, 1.15, 0.2, 2.5, false, true }, { "Samambaia", 2, 17, 24, 0.6, 0.85, 0.2, 3.5, false } }
return Casa
