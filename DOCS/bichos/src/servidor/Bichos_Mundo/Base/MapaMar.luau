-- Bichos_Mundo/Base/MapaMar (28/12): por onde os animais do mar andam no territorio: agua funda (y = altura do corpo na superficie) e, para quem sai da agua, a faixa de praia ou pedra ate
-- C.mar.terra studs dela. Mesmas funcoes do Mapa de terra. C.mar.malha = tamanho do quadrado; C.mar.raso = profundidade minima. mapa.agua e mapa.praia = listas separadas.
return function(X)
local C = X.C; local S = C.mar; local Corpo = X.pega("Corpo"); local CAL = Corpo.CALADO; local V = Vector3.new; local XZ = V(1, 0, 1); local M = {}; M.__index = M; local P = S.malha
function M.novo(centro, raio)
	local n = math.ceil(raio / P); local s = setmetatable({ o = centro, n = n, raio = raio, y = {}, terra = {}, seco = {}, lama = {}, mole = {}, areia = {}, cel = {}, larg = 2 * n + 1, agua = {}, praia = {} }, M); local W = s.larg; local cont = 0
	for i = -n, n do for j = -n, n do if (i * i + j * j) * P * P <= raio * raio then
		local p = V(centro.X + i * P, S.y + 4, centro.Z + j * P); local y = Corpo.piso(p, S.teto or 14); if y then local f = Corpo.fundo(p, y); local k = (i + n) * W + j + n; if f >= S.raso then s.y[k] = y + f - CAL elseif S.praia and f < 1 and y < S.y + 16 and Corpo.margem(V(p.X, y, p.Z)) then s.y[k] = y; s.terra[k] = true end end; cont += 1; if cont % 160 == 0 then task.wait() end
	end end end
	local de, melhor = {}, nil; for k in pairs(s.y) do if not de[k] then local fila, a = { k }, 1; de[k] = k; while a <= #fila do local x = fila[a]; a += 1; s:viz(x, function(v) if not de[v] then de[v] = k; table.insert(fila, v) end end) end; if not melhor or #fila > #melhor then melhor = fila end end end
	s.lista = melhor or {}; for _, k in ipairs(s.lista) do s.cel[k] = true; table.insert(s.terra[k] and s.praia or s.agua, k) end; return s
end
function M:viz(k, fn) local W = self.larg; local y = self.y[k]; local j = k % W; for _, d in ipairs({ { W, 0 }, { -W, 0 }, { 1, 1 }, { -1, -1 }, { W + 1, 1 }, { W - 1, -1 }, { -W + 1, 1 }, { -W - 1, -1 } }) do local v = k + d[1]; local jj = j + d[2]; if jj >= 0 and jj < W and self.y[v] and math.abs(self.y[v] - y) < P * 0.75 then fn(v) end end end
function M:pos(k) local W = self.larg; return V(self.o.X + (k // W - self.n) * P, self.y[k], self.o.Z + (k % W - self.n) * P) end
function M:perto(p, max)
	local i0, j0 = math.round((p.X - self.o.X) / P), math.round((p.Z - self.o.Z) / P); local mel, md
	for i = i0 - 3, i0 + 3 do for j = j0 - 3, j0 + 3 do if math.abs(i) <= self.n and math.abs(j) <= self.n then local k = (i + self.n) * self.larg + j + self.n; if self.cel[k] then local d = ((self:pos(k) - p) * XZ).Magnitude; if not md or d < md then mel, md = k, d end end end end end; return md and md <= math.max(max or 40, P * 1.1) and mel or nil
end
function M:sorteio(rng, longeDe, min) local L = #self.praia > 0 and rng:NextNumber() < (S.praia or 0) and self.praia or self.agua; if #L == 0 then L = self.lista end; local o; for _ = 1, 30 do o = self:pos(L[rng:NextInteger(1, #L)]); if not longeDe or ((o - longeDe) * XZ).Magnitude > min then return o end end; return o end
function M:rota(a, b)
	local ka, kb = self:perto(a, 60), self:perto(b, 60); if not (ka and kb) then return nil end; if ka == kb then return { b } end
	local veio, fila, i = { [kb] = kb }, { kb }, 1; while i <= #fila and not veio[ka] do local x = fila[i]; i += 1; self:viz(x, function(v) if self.cel[v] and not veio[v] then veio[v] = x; table.insert(fila, v) end end) end
	if not veio[ka] then return nil end; local L, k = {}, ka; while k ~= kb do k = veio[k]; table.insert(L, k) end
	local function reta(k1, k2) local p, q = self:pos(k1), self:pos(k2); local d = (q - p).Magnitude; for t = P * 0.6, d, P * 0.6 do local w = p:Lerp(q, t / d); local ii, jj = math.round((w.X - self.o.X) / P), math.round((w.Z - self.o.Z) / P); if not self.cel[(ii + self.n) * self.larg + jj + self.n] then return false end end; return true end
	local R, at, n = {}, ka, 1; while n <= #L do local m = n; while m < #L and m - n < 14 and reta(at, L[m + 1]) do m += 1 end; table.insert(R, self:pos(L[m])); at = L[m]; n = m + 1 end
	R[#R] = b; return R
end
return M
end
