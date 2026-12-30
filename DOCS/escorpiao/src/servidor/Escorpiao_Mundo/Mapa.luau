-- Escorpiao_Mundo/Mapa (27/12; copia do Leao e do Basilisco): onde ele consegue andar no territorio (chao firme e agua rasa) e onde ha areia plana para se enterrar. Grade de 14 studs feita
-- uma vez; fica so o pedaco ligado com mais areia, entao ele nunca escolhe um lugar no alto das rochas. Tambem da o caminho ate la.
local C = require(script.Parent.Config); local V = Vector3.new; local M = {}; M.__index = M; local P = 14
local rc = RaycastParams.new(); rc.FilterType = Enum.RaycastFilterType.Include; rc.FilterDescendantsInstances = { workspace.Terrain }; rc.IgnoreWater = true
local ra = RaycastParams.new(); ra.FilterType = Enum.RaycastFilterType.Include; ra.FilterDescendantsInstances = { workspace.Terrain }
local function ponto(x, z, y) local g = workspace:Raycast(V(x, y + 70, z), V(0, -150, 0), rc); if not g then return nil end; local w = workspace:Raycast(V(x, y + 70, z), V(0, -150, 0), ra); local f = w and w.Material == Enum.Material.Water and w.Position.Y - g.Position.Y or 0; return g.Position.Y, f, g.Normal.Y, g.Material == Enum.Material.Mud, g.Material == Enum.Material.Sand or g.Material == Enum.Material.Ground end
function M.novo(centro, raio)
	local n = math.ceil(raio / P); local s = setmetatable({ o = centro, n = n, raio = raio, y = {}, lama = {}, seco = {}, mole = {}, areia = {}, cel = {}, larg = 2 * n + 1 }, M); local W = s.larg; local cont = 0
	for i = -n, n do for j = -n, n do if (i * i + j * j) * P * P <= raio * raio then
		local y, f, ny, mud, mole = ponto(centro.X + i * P, centro.Z + j * P, centro.Y); if y and f <= C.aguaMax - 0.3 and ny > 0.72 then local k = (i + n) * W + j + n; s.y[k] = y; if f > 0.5 or mud and f > -0.5 then s.lama[k] = true elseif f <= 0 then s.seco[k] = true; if mole and ny > 0.85 then s.mole[k] = true end end end; cont += 1; if cont % 260 == 0 then task.wait() end
	end end end
	local de, melhor, tam = {}, nil, 0                                         -- maior pedaco ligado
	for k in pairs(s.y) do if not de[k] then
		local fila, a = { k }, 1; de[k] = k; while a <= #fila do local x = fila[a]; a += 1; s:viz(x, function(v) if not de[v] then de[v] = k; table.insert(fila, v) end end) end
		local peso = #fila * 0.2; for _, x in ipairs(fila) do if s.mole[x] then peso += 1 end end; if peso > tam then melhor, tam = fila, peso end      -- o pedaco com mais areia, nao o topo das rochas
	end end
	s.lista = melhor or {}; for _, k in ipairs(s.lista) do s.cel[k] = true; if s.mole[k] then table.insert(s.areia, k) end end; return s
end
function M:viz(k, fn) local W = self.larg; local y = self.y[k]; local j = k % W; for _, d in ipairs({ { W, 0 }, { -W, 0 }, { 1, 1 }, { -1, -1 }, { W + 1, 1 }, { W - 1, -1 }, { -W + 1, 1 }, { -W - 1, -1 } }) do local v = k + d[1]; local jj = j + d[2]; if jj >= 0 and jj < W and self.y[v] and math.abs(self.y[v] - y) < P * 0.6 then fn(v, d[2] ~= 0 and math.abs(d[1]) > 1) end end end
function M:pos(k) local W = self.larg; return V(self.o.X + (k // W - self.n) * P, self.y[k], self.o.Z + (k % W - self.n) * P) end
function M:completar(L, tipo, quantos, raio, rng)                             -- poucos marcadores: escolhe mais lugares do mesmo tipo (lama e agua rasa, ou chao seco), longe uns dos outros
	local T = {}; for _, k in ipairs(self.lista) do if self[tipo][k] and ((self:pos(k) - self.o) * V(1, 0, 1)).Magnitude < raio then table.insert(T, k) end end
	for _ = 1, 60 do if #L >= quantos or #T == 0 then break end; local p = self:pos(T[rng:NextInteger(1, #T)]); local ok = true; for _, q in ipairs(L) do if ((q - p) * V(1, 0, 1)).Magnitude < 70 then ok = false; break end end; if ok then table.insert(L, p) end end; return L
end
function M:perto(p, max)                                                    -- celula boa mais perto de p
	local i0, j0 = math.round((p.X - self.o.X) / P), math.round((p.Z - self.o.Z) / P); local mel, md
	for i = i0 - 3, i0 + 3 do for j = j0 - 3, j0 + 3 do if math.abs(i) <= self.n and math.abs(j) <= self.n then local k = (i + self.n) * self.larg + j + self.n; if self.cel[k] then local d = ((self:pos(k) - p) * V(1, 0, 1)).Magnitude; if not md or d < md then mel, md = k, d end end end end end
	return md and md <= (max or 40) and mel or nil
end
function M:sorteio(rng, longeDe, min) local o; for _ = 1, 30 do o = self:pos(self.lista[rng:NextInteger(1, #self.lista)]); if not longeDe or ((o - longeDe) * V(1, 0, 1)).Magnitude > min then return o end end; return o end
function M:rota(a, b)                                                       -- lista de pontos de a ate b, ja alisada
	local ka, kb = self:perto(a, 60), self:perto(b, 60); if not (ka and kb) then return nil end; if ka == kb then return { b } end
	local veio, fila, i = { [kb] = kb }, { kb }, 1; while i <= #fila and not veio[ka] do local x = fila[i]; i += 1; self:viz(x, function(v) if self.cel[v] and not veio[v] then veio[v] = x; table.insert(fila, v) end end) end
	if not veio[ka] then return nil end; local L, k = {}, ka; while k ~= kb do k = veio[k]; table.insert(L, k) end
	local function reta(k1, k2) local p, q = self:pos(k1), self:pos(k2); local d = (q - p).Magnitude; for t = P * 0.6, d, P * 0.6 do local w = p:Lerp(q, t / d); local ii, jj = math.round((w.X - self.o.X) / P), math.round((w.Z - self.o.Z) / P); if not self.cel[(ii + self.n) * self.larg + jj + self.n] then return false end end; return true end
	local R, at, n = {}, ka, 1; while n <= #L do local m = n; while m < #L and m - n < 14 and reta(at, L[m + 1]) do m += 1 end; table.insert(R, self:pos(L[m])); at = L[m]; n = m + 1 end
	R[#R] = b; return R
end
return M
