-- AgarraoPorTamanho (29/12/2026, pedido do usuario: "Pode criar"): uma regra so para todo poder que PRENDE outro ANIMAL. Pessoa a pe nao passa por aqui (bloqueio perfeito ou dash).
-- menor (bem menor que quem ataca) = preso o tempo todo | parecido = preso, escapa antes | maior = so fica lento | colossal = nao e preso, leva so o golpe.
-- Preso nao sai do lugar, mas ainda vira e pode revidar. Numeros PROVISORIOS.
local RunService = game:GetService("RunService"); local M = {}
M.limites = { menor = 0.65, parecido = 1.25, maior = 1.9 }                  -- tamanho do alvo / tamanho de quem prende
M.efeito = { menor = { f = 0, parte = 1 }, parecido = { f = 0, parte = 0.6 }, maior = { f = 0.4, parte = 1 } }      -- f = quanto da velocidade sobra; parte = quanto do tempo dura
-- porte = raiz cubica de largura x altura x comprimento do corpo na escala 1, sem asas, cauda fina, juba e pincas (studs)
M.porte = { LoboAncestral = 7.55, Lobo_Artico = 6.4, Urso_Silvestre = 8.85, Leao_Solar = 15.3, Bufalo_Colossal = 17.4, Basilisco = 12.5, CrocodiloPrimordial = 12.6, Cerbero_Sombrio = 15.8,
	Escorpiao_Colossal = 13.5, Lagarto_Cristalino = 10, Leviata_Jovem = 25.9, Serpente_Marinha = 11, Dragao = 17.6, Wyvern = 16.4 }
local medidos = setmetatable({}, { __mode = "k" })
local function pelaMalha(m)                                                 -- fauna e o que nao esta na tabela: a maior malha
	if medidos[m] then return medidos[m] end; local v = 0; for _, p in ipairs(m:GetDescendants()) do if p:IsA("MeshPart") then v = math.max(v, p.Size.X * p.Size.Y * p.Size.Z) end end
	local r = v > 0 and v ^ (1 / 3) or 4; if v > 0 then medidos[m] = r end; return r
end
function M.tamanho(m)
	local p = M.porte[m:GetAttribute("Especie") or ""]; if not p then return pelaMalha(m) end
	local e = m:GetAttribute("Escala"); return p * (type(e) == "number" and e > 0 and e or m:GetScale())
end
function M.classe(quem, alvo) local r = M.tamanho(alvo) / math.max(0.1, M.tamanho(quem)); local L = M.limites; return r <= L.menor and "menor" or r <= L.parecido and "parecido" or r < L.maior and "maior" or "colossal", r end

-- ------------------------------------------------------------------ quem esta preso agora
local presos = {}                                                           -- [modelo] = { [chave] = { f, de, ate, entra } }
local function ehDragao(m) local e = m:GetAttribute("Especie"); return e == "Dragao" or e == "Wyvern" end
local function impeto(m) return m:GetAttribute("Especie") == "Bufalo_Colossal" and (m:GetAttribute("Vida") or 1) < (m:GetAttribute("VidaMax") or 1) * 0.5 end      -- Impeto Selvagem: abaixo de metade da vida nada o deixa lento (preso, ainda fica)
function M.fator(m)
	local L = presos[m]; if not L then return 1 end; local t, k = os.clock(), 1
	for _, x in pairs(L) do if t < x.ate and not (x.f > 0 and impeto(m)) then k = math.min(k, 1 + (x.f - 1) * math.clamp((t - x.de) / x.entra, 0, 1)) end end
	return k < 0.03 and 0 or k
end
local function limpar(m) presos[m] = nil; if m.Parent then m:SetAttribute("SeguroFator", nil); if ehDragao(m) then m:SetAttribute("PresoFator", nil) end end end
function M.segurar(m, chave, f, seg, entra) local L = presos[m]; if not L then L = {}; presos[m] = L end; L[chave] = { f = f, de = os.clock(), ate = os.clock() + seg, entra = math.max(entra or 0.2, 0.01) }; m:SetAttribute("SeguroFator", f) end
function M.soltar(m, chave) local L = presos[m]; if not L then return end; L[chave] = nil; if next(L) == nil then limpar(m) end end
-- aplica a regra; devolve a classe e por quantos segundos (0 = nao prende)
function M.prender(quem, alvo, chave, seg, entra)
	local c = M.classe(quem, alvo); local e = M.efeito[c]; if not e then return c, 0 end; M.segurar(alvo, chave, e.f, seg * e.parte, entra); return c, seg * e.parte
end
-- animal que se move pelo proprio lugar no mundo (Lobo Ancestral): o passo dado e devolvido no fim do quadro. O preso na boca do crocodilo (Agarrado) nao entra
local ultimo = {}
RunService.Heartbeat:Connect(function()
	local t = os.clock()
	for m, L in pairs(presos) do
		for k, x in pairs(L) do if t >= x.ate then L[k] = nil end end
		if not m.Parent or next(L) == nil then limpar(m); ultimo[m] = nil continue end
		if ehDragao(m) then m:SetAttribute("PresoFator", M.fator(m)) end
		if m:GetAttribute("Especie") == "LoboAncestral" then
			task.defer(function()
				if not m.Parent or not presos[m] or m:GetAttribute("Agarrado") then ultimo[m] = nil return end; local p = m:GetPivot(); local u = ultimo[m]
				if u then local d = (p.Position - u) * Vector3.new(1, 0, 1); if d.Magnitude > 0.001 and d.Magnitude < 12 then p -= d * (1 - M.fator(m)); m:PivotTo(p) end end; ultimo[m] = p.Position
			end)
		end
	end
	for m in pairs(ultimo) do if not presos[m] then ultimo[m] = nil end end
end)
-- animal com corpo proprio (modulo Corpo, funcao passo): uma linha no fim do Corpo liga a regra
function M.envolver(C)
	local passo = C.passo
	C.passo = function(self, dt, ...)
		local f = M.fator(self.m); if f >= 1 then return passo(self, dt, ...) end
		local fv, av, p0 = self.fatorVel, self.alvoVel, self.pos; self.fatorVel = math.min(fv or 1, f); local fauna = C.passoChao ~= nil; local posto = fauna and (av or 0) * f or av; self.alvoVel = posto
		if f == 0 then self.vel = 0; if self.lat then self.lat = 0 end; if self.vy then self.vy = 0 end end
		passo(self, dt, ...); self.fatorVel = fv; if self.alvoVel == posto then self.alvoVel = av end
		if f == 0 and p0 and self.pos then local d = (self.pos - p0) * Vector3.new(1, 0, 1); if d.Magnitude > 0.0005 and d.Magnitude < 12 then self.pos -= d; local r = self.raiz or self.m.PrimaryPart; if r then r.CFrame -= d end end end
	end
end
return M
