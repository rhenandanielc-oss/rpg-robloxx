-- VooFilhote (26/12; pedido do usuario: "os dragoes ao nascer vai seguindo o dono somente quando filhote, voando"). Vale para os tres dragoes.
-- O filhote voa ao lado do dono: acompanha o passo, a corrida e a montaria, inclina na curva, paira olhando para ele e de vez em quando da uma
-- volta em torno. So pousa para o carinho, para descansar ou se cair. De Jovem em diante volta a andar (Companheiro). Corpo pelo Locomotor.
local SSS, CS, Players, Run = game:GetService("ServerScriptService"), game:GetService("CollectionService"), game:GetService("Players"), game:GetService("RunService")
local A = require(SSS:WaitForChild("Dragoes_Combate"):WaitForChild("Alvos"))
local V = Vector3.new; local UP = Vector3.yAxis; local PLANO = V(1, 0, 1); local M = {}
local function lerp(a, b, k) return a + (b - a) * k end

local function teto(L, p, alt) return workspace:Raycast(p, V(0, alt, 0), L.params) end
-- corpos por perto (pessoas e animais): o filhote desvia deles
local function vizinhos(self, p)
	local t = {}
	local function ver(m) if m == self.m then return end; local r = A.raiz(m); if r and (r.Position - p).Magnitude < 26 then table.insert(t, { r = r, d = A.corpo(m) + 1.9 + 8 * self.S }) end end
	for _, pl in ipairs(Players:GetPlayers()) do if pl.Character then ver(pl.Character) end end
	for _, m in ipairs(CS:GetTagged("ArmasCriatura")) do if m:IsDescendantOf(workspace) then ver(m) end end
	return t
end

function M.decolar(self)
	local L, m = self.L, self.m; if L.noAr then return true end; if teto(L, L:pos(), 5 + 14 * self.S) then return false end
	L.pitch, L.roll = 0, 0; L.atual = nil; local t = L:clipe("Decolagem", false, 1.3, 0.2); local lim = os.clock() + 3; while t.Length <= 0 and os.clock() < lim do task.wait() end
	local dur = math.max(0.5, t.Length / 1.3); local fim = os.clock() + dur * 0.5; while os.clock() < fim do if not self:livre() then return false end; task.wait() end      -- encolhe as pernas e abre as asas antes de sair do chao
	L.noAr, L.alturaVoo = true, 0; m:SetAttribute("NoAr", true); self.vooV = V(0, 7, 0); self.travaClipe = os.clock() + dur * 0.42; return true
end

-- pousa num lugar livre ao lado do dono; sem lugar (agua, encosta) continua no ar
function M.pousar(self, hrp, lugar)
	local L = self.L; if not L.noAr then return true end
	local q = hrp and hrp.Parent and lugar(hrp, self.S, A.corpos(self.m, true)); if hrp and not q then return false end
	if q then M.seguir(self, hrp, q + V(0, L.alturaPivo + 1.5, 0)) end; if not self:livre() then return false end
	L.pitch, L.roll = 0, 0; self.vooV = nil; self.travaClipe = nil; return L:pousar(function() return self:livre() end, true)
end

-- o laço do voo. 'destino' = ponto onde vai pousar (devolve true ao chegar). Sai quando o dono some, pede algo ou fica longe demais
function M.seguir(self, hrp, destino)
	local L, m, S = self.L, self.m, self.S; if not M.decolar(self) then return false end
	local v = self.vooV or Vector3.zero; local r = math.max(0.9, 5.5 * S); local ultDono, vDono = hrp.Position, Vector3.zero; local t0 = os.clock(); self.vooT = self.vooT or math.random() * 50
	local lado = self.vooLado or (math.random() < 0.5 and -1 or 1); local trocaLado = t0 + 14 + math.random() * 10; local parado, volta, proxVolta, ang = 0, nil, 4.5 + math.random() * 3, 0
	local viz, tViz, tVista, corte, preso = {}, 0, 0, 1, 0; local clipe, tClipe, planeia, proxPlaneio = nil, 0, 0, t0 + 6 + math.random() * 6; local giroV, ultPsi = 0, L.psi
	local rumo = nil; local chegou = false
	while self:livre() and not self.quebra and hrp.Parent and self.ligado do
		if not destino and (self.afagoAte or self.descansa or self.alvo or not self.est.sempreVoa) then break end
		local dt = math.min(Run.Heartbeat:Wait(), 1 / 15); if not self:livre() or not hrp.Parent then break end
		S = self.S; local agora = os.clock(); self.vooT += dt; local T = self.vooT; local p = L:pos(); local dono = hrp.Position
		vDono = vDono:Lerp((dono - ultDono) / dt, math.min(1, dt * 7)); if vDono.Magnitude > 130 then vDono = Vector3.zero end; ultDono = dono
		local d3 = p - dono; if d3.Magnitude > 110 then break end                -- viagem ou portal: o Companheiro traz para perto
		local vp = vDono * PLANO; local rapidez = vp.Magnitude
		-- onde quer estar
		local alvo
		if destino then alvo = destino; if (p - destino).Magnitude < 1.8 then chegou = true; break elseif agora - t0 > 4.5 then break end
		else
			if agora > trocaLado then lado = -lado; trocaLado = agora + 14 + math.random() * 12 end
			local dir = rapidez > 3 and vp.Unit or hrp.CFrame.LookVector * PLANO; if dir.Magnitude < 0.05 then dir = Vector3.zAxis end; dir = dir.Unit; rumo = rumo and rumo:Lerp(dir, math.min(1, dt * 4)) or dir; if rumo.Magnitude > 0.05 then dir = rumo.Unit end; local dto = dir:Cross(UP)
			if rapidez > 3 then parado = 0; volta = nil; alvo = dono + dto * lado * (4.2 + 9 * S) - dir * (0.5 + 4 * S) + V(0, 2.9 + 3 * S, 0)
			else
				parado += dt
				if volta then                                                         -- uma volta em torno do dono, por curiosidade
					ang += dt * 1.15 * lado; volta -= dt; local raio = 5.4 + 13 * S; alvo = dono + V(math.sin(ang) * raio, 2.6 + 2.5 * S + math.sin(ang * 1.7) * 0.9, math.cos(ang) * raio); if volta <= 0 then volta = nil; parado = 0; proxVolta = 7 + math.random() * 6 end
				else alvo = dono + dto * lado * (4 + 9 * S) + dir * (1.6 + 4 * S) + V(0, 2.2 + 2.5 * S, 0); if parado > proxVolta then volta = 5.6; ang = math.atan2(d3.X, d3.Z) end end
			end
			alvo += V(math.noise(T * 0.35, 3) * 1.3, math.sin(T * 2.2) * 0.34, math.noise(T * 0.35, 9) * 1.3)
			if agora - tVista > 0.2 then                                              -- parede, tronco ou teto entre o dono e o lugar: chega mais perto, por cima do ombro
				tVista = agora; local o = dono + V(0, 1.6, 0); local h = workspace:Spherecast(o, r * 0.7, alvo - o, L.params); corte = h and math.clamp((h.Distance - 0.4) / (alvo - o).Magnitude, 0, 1) or 1; if corte < 0.6 and agora - t0 > 1 then lado = -lado; trocaLado = agora + 9 end
			end
			if corte < 1 then local o = dono + V(0, 1.6 + (1 - corte) * (3.4 + 3 * S), 0); alvo = o + (alvo - o) * corte end
		end
		-- mola amortecida que acompanha a velocidade do dono
		local w = destino and 2.4 or 2.7; local ac = (alvo - p) * (w * w) + (vDono - v) * (2 * w * 0.92); if ac.Magnitude > 85 then ac = ac.Unit * 85 end
		-- o dono virou para o lado do filhote: preve o cruzamento e sobe por cima da cabeca, em vez de atravessar
		if not destino then
			local rel, vr = (p - dono) * PLANO, (v - hrp.AssemblyLinearVelocity) * PLANO; local tc = vr.Magnitude > 1 and math.clamp(-rel:Dot(vr) / vr:Dot(vr), 0, 0.55) or 0; local perto = math.min(rel.Magnitude, (rel + vr * tc).Magnitude); local vao = 2.6 + 7 * S
			if perto < vao then local falta = (4.9 + 6 * S) * math.min(1, (vao - perto) / (vao * 0.35)) - (p.Y - dono.Y); if falta > 0 then ac = V(ac.X, math.max(ac.Y, 0), ac.Z); v += UP * math.clamp(falta * 8 - v.Y, 0, 110 * dt) end end
		end
		v += ac * dt; local vmax = math.max(20, rapidez * 1.35 + 12); if v.Magnitude > vmax then v = v.Unit * vmax end
		-- nada entra em nada: corpos, paredes, chao e agua
		if agora - tViz > 0.25 then tViz = agora; viz = vizinhos(self, p) end
		for _, x in ipairs(viz) do if x.r.Parent then local a = p - x.r.Position; if math.abs(a.Y) < 9 then local q = a.Magnitude; if q < x.d and q > 0.05 then v += a.Unit * (x.d - q) * 34 * dt; p += a.Unit * math.min(x.d - q, 14 * dt) end end end end
		local passo = v * dt; local h = v.Magnitude > 0.5 and workspace:Spherecast(p, r * 0.8, v.Unit * (passo.Magnitude + 0.6 + r * 0.5), L.params)
		if h then local n = h.Normal; local e = v:Dot(n); if e < 0 then v -= n * e * 1.05 end; v += UP * 16 * dt; passo = v * dt; preso += dt else preso = math.max(0, preso - dt * 2) end
		local np = p + passo; local ch = workspace:Raycast(np + V(0, 1.2, 0), V(0, -40, 0), L.params); local min = ch and ch.Position.Y + L.alturaPivo * 0.75 + (destino and 0.2 or 1.1)
		if min and np.Y < min then np = V(np.X, math.min(min, np.Y + 14 * dt + (min - np.Y) * 0.3), np.Z); if v.Y < 0 then v *= PLANO end end
		if preso > 2 and d3.Magnitude > 12 then preso = 0; self.falhas = 6; break end
		-- rumo: para onde vai; parado, olha para o dono
		local s = v.Magnitude; local vpl = v * PLANO; local olha = destino and (dono - p) * PLANO or vpl.Magnitude > 4 and vpl or (dono - p) * PLANO; if olha.Magnitude > 0.2 then L:_girarPara(olha.Unit, vpl.Magnitude > 4 and 260 or 150, dt) end
		local dp = (L.psi - ultPsi) / dt; ultPsi = L.psi; giroV = lerp(giroV, dp, math.min(1, dt * 6)); L.roll = lerp(L.roll or 0, math.clamp(-giroV * (0.05 + s * 0.016), -0.62, 0.62), math.min(1, dt * 5))
		local sobe = v.Y; L.pitch = lerp(L.pitch or 0, s > 5 and math.clamp(math.atan2(sobe, math.max(6, vpl.Magnitude)) * 0.75, -0.6, 0.55) or 0.1, math.min(1, dt * 4))
		-- clipe: bate asa mais rapido que o adulto; plana um pouco quando segue firme
		if not self.travaClipe or agora > self.travaClipe then
			self.travaClipe = nil; if agora > proxPlaneio then proxPlaneio = agora + 7 + math.random() * 8; if s > 11 and math.abs(sobe) < 3 then planeia = agora + 0.9 + math.random() * 0.6 end end
			local novo = ((sobe < -8 and s > 9) or agora < planeia and s > 9) and "Planeio" or s < 5.5 and "Pairar" or s > 26 and "Voo_Rapido" or "Voo"
			if novo ~= clipe and agora - tClipe > 0.35 then clipe = novo; tClipe = agora; L:clipe(novo, true, novo == "Planeio" and 1 or 1.55, 0.25) elseif L.atual ~= clipe and clipe then L:clipe(clipe, true, 1.55, 0.25) end
			if clipe == "Voo" or clipe == "Pairar" then L.trilha:AdjustSpeed(1.4 + math.clamp(s / 60 + math.max(0, sobe) * 0.03, 0, 0.5)) end
		end
		L:_vel(s); L:_aplicar(np)
	end
	self.vooV, self.vooLado = v, lado; if chegou then self.vooV = nil end; return true
end
return M
