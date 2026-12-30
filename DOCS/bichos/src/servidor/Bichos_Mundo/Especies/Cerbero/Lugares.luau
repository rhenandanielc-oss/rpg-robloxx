-- Onde os cerberos moram (28/12): marcadores em Habitats.Cerbero_Sombrio. Os covis tem tuneis de 9 a 12 studs e o adulto mede quase 20: ele guarda a BOCA do covil, e o ninho fica do lado de fora, no fundo da garganta.
-- Na planicie e na borda da floresta ele so ronda (os ninhos sao poucos e ficam nos covis).
local V = Vector3.new; local XZ = V(1, 0, 1)
return function(C)
	local L = {}; local T = workspace:WaitForChild("Terras_Corrompidas", 60); local h = T and T:WaitForChild("Habitats", 20); h = h and h:WaitForChild("Cerbero_Sombrio", 20); if not h then return L end
	local function p(n) local x = h:FindFirstChild(n, true); return x and x.Position end; local g = p("CE2_Territorio_Gargantas")
	for _, d in ipairs({ { "Covil_Elegivel_Oeste", 1, 230 }, { "Covil_Elegivel_Leste", -1, 262 } }) do local c = p(d[1]); if c and g then
		local b = V(c.X + d[2] * d[3], g.Y, c.Z); local v = V(d[2], 0, 0); local l = V(0, 0, 1); table.insert(L, { nome = d[1], centro = b + v * 60, raio = 200, toca = V(c.X + d[2] * 170, c.Y - 4, c.Z), olha = b + v * 120, descanso = { b, b + l * 24, b - l * 24, b + v * 50 }, casa = { b, b + v * 30, b + v * 20 + l * 22, b + v * 20 - l * 22, b + v * 60, b + v * 70 + l * 26, b + v * 70 - l * 26 } }) end end
	for _, n in ipairs({ "CE1_Territorio_Planicies", "CE3_Territorio_Borda_da_Floresta" }) do local c = p(n); if c then table.insert(L, { nome = n, centro = c, raio = 260, toca = c, olha = c + V(0, 0, 80), descanso = { c, c + V(60, 0, 20), c - V(50, 0, 40) }, casa = {} }) end end
	return L
end
