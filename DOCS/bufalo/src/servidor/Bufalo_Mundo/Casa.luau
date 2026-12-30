-- Bufalo_Mundo/Casa (27/12): o lugar do ninho da manada. Um pedaco de terra batida no meio do capim, como os bisoes fazem ao rolar no mesmo lugar. So troca o material do
-- terreno (a altura nao muda) e volta ao que era quando o ninho some.
local V = Vector3.new; local XZ = V(1, 0, 1); local T = workspace.Terrain; local Casa = {}
local TROCA = {}; for _, n in ipairs({ "Grass", "LeafyGrass", "Mud", "Sand" }) do TROCA[Enum.Material[n]] = true end
function Casa.terra(circulos, semente)                                       -- circulos: { {Vector3, raio}, ... }. Devolve a funcao que desfaz
	local a, b = V(1e9, 1e9, 1e9), V(-1e9, -1e9, -1e9); for _, c in ipairs(circulos) do a = a:Min(c[1] - V(c[2] + 4, 9, c[2] + 4)); b = b:Max(c[1] + V(c[2] + 4, 9, c[2] + 4)) end
	local reg = Region3.new(a, b):ExpandToGrid(4); local canais = { "SolidMaterial" }; local d = T:ReadVoxelChannels(reg, 4, canais); local M = d.SolidMaterial; local canto = reg.CFrame.Position - reg.Size / 2; local mudou = {}
	for x = 1, #M do for y = 1, #M[x] do for z = 1, #M[x][y] do local m = M[x][y][z]
		if TROCA[m] then local p = canto + V(x - 0.5, y - 0.5, z - 0.5) * 4; for _, c in ipairs(circulos) do local v = (p - c[1]) * XZ; if v.Magnitude < c[2] * (0.94 + 0.3 * math.noise(p.X / 9, p.Z / 9, semente or 0)) then table.insert(mudou, { x, y, z, m }); M[x][y][z] = Enum.Material.Ground; break end end end
	end end end
	if #mudou == 0 then return function() end end; T:WriteVoxelChannels(reg, 4, { SolidMaterial = M })
	return function() local q = T:ReadVoxelChannels(reg, 4, canais); for _, k in ipairs(mudou) do if q.SolidMaterial[k[1]][k[2]][k[3]] == Enum.Material.Ground then q.SolidMaterial[k[1]][k[2]][k[3]] = k[4] end end; T:WriteVoxelChannels(reg, 4, { SolidMaterial = q.SolidMaterial }) end, #mudou
end
return Casa
