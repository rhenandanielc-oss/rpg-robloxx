-- Sons_Bichos_Cliente (27/12): passos conforme o chao, vozes e golpes da fauna e do Basilisco. So na tela do jogador, so de perto, poucos ao mesmo tempo.
local CS, Run, RS, Players = game:GetService("CollectionService"), game:GetService("RunService"), game:GetService("ReplicatedStorage"), game:GetService("Players")
local S = require(RS:WaitForChild("Sons_Bichos")); if not S.ligado then return end
local V = Vector3.new; local XZ = V(1, 0, 1); local rng = Random.new(); local ativos, ultimo = {}, {}
local function longe(p) local c = workspace.CurrentCamera; return c and (c.CFrame.Position - p).Magnitude or 1e9 end

-- os arquivos ficam carregados: sem isto a primeira vez de cada som sai 0,3 s atrasada e fora da boca (medido em 28/12; so vale dentro do SoundService)
task.spawn(function() task.wait(4); local f, ja, n = Instance.new("Folder"), {}, 0; f.Name = "Sons_Bichos_Guardados"; f.Parent = game:GetService("SoundService"); for _, c in pairs(S.som) do for _, i in ipairs(c.ids) do if not ja[i[1]] then ja[i[1]] = true; n += 1; local s = Instance.new("Sound"); s.SoundId = "rbxassetid://" .. i[1]; s.Volume = 0; s.Parent = f; if n % 8 == 0 then task.wait(0.15) end end end end end)

-- ------------------------------------------------------------------ tocar
local function tocar(nome, parte, k)                                      -- k = { vol, tom, alcance; onde = osso de onde o som sai, f + ate + auge = movimento e segundos em que a boca fecha e mais abre }
	local c = S.som[nome]; if not c or not parte or not parte.Parent then return end; k = k or {}; if c.voz and k.alcance and k.alcance < 1 then k.vol = (k.vol or 1) * k.alcance ^ -0.8; k.alcance ^= 0.25 end      -- voz de filhote: mais fina, mas ainda se ouve (28/12)
	local max = c.max * (k.alcance or 1); if #ativos >= S.maximo or longe(parte.Position) > max then return end
	if not c.voz then for _, a in ipairs(ativos) do if a.nome == nome and (a.em or k.em) and os.clock() - a.t < 0.3 and a.s.Parent and a.p and (a.p - parte.Position).Magnitude < 45 then return end end end      -- o mesmo golpe na agua ou o mesmo raio nao soa duas vezes
	local t = os.clock(); local u = ultimo[parte]; if not u then u = {}; ultimo[parte] = u end; if t - (u[nome] or -9) < (c.cada or 0.05) or c.voz and t < (u.voz or 0) and not (c.forte and not u.forte) then return end; u[nome] = t; if c.voz then u.forte = c.forte; if c.forte then for _, a in ipairs(ativos) do if a.dono == parte then a.dur = math.min(a.dur, t - a.t); a.sai = math.min(a.sai, 0.12); a.solto = a.solto or t - a.t end end end; u.voz = t + (k.ate and k.f and math.max(0.1, (k.ate - k.f.TimePosition) / math.max(0.3, math.abs(k.f.Speed))) or c.dur or 0.6) + 0.12 end
	local id = c.ids[rng:NextInteger(1, #c.ids)]; local s = Instance.new("Sound"); s.Name = "Som_" .. nome; s.SoundId = "rbxassetid://" .. id[1]; s.RollOffMode = Enum.RollOffMode.InverseTapered; s.RollOffMinDistance = c.min * (k.alcance or 1); s.RollOffMaxDistance = max
	s.PlaybackSpeed = (c.tom or 1) * (k.tom or 1) * (1 + rng:NextNumber(-1, 1) * (c.varia or 0.07)); s.TimePosition = id[2]; s.Volume = 0
	if c.abafa or c.medio then local e = Instance.new("EqualizerSoundEffect"); e.HighGain = c.abafa or 0; e.MidGain = c.medio or 0; e.LowGain = c.grave or 0; e.Parent = s end
	s.Parent = k.onde or parte; s:Play(); table.insert(ativos, { s = s, nome = nome, dono = c.voz and parte or nil, em = k.em, p = parte.Position, t = t, f = k.f, ate = k.ate, auge = k.auge, de = k.f and k.f.TimePosition, vol = c.vol * (k.vol or 1) * S.volume * math.min(c.ganho or S.ganhoMax, 150 / id[3]), entra = c.entra or 0.02, dur = c.dur or 1.2, sai = c.sai or 0.3 })
	if c.boca then local m, q = parte:FindFirstAncestorWhichIsA("Model"), RS:FindFirstChild("Urso_Efeitos"); if m and q then require(q).bocaSom(m, s, c.boca, ativos[#ativos].vol) end end      -- a boca segue o rugido ate o fim dele
end
-- som de um efeito desenhado (explosao, raio, corpo na agua): sai no mesmo quadro e no mesmo lugar do desenho. Quem chama: Bichos_Visual e Efeitos_Grandes
function S.em(nome, pos, vol, tom)
	local c = S.som[nome]; if not c or longe(pos) > c.max * 1.5 then return end; local p = Instance.new("Part"); p.Anchored = true; p.CanCollide = false; p.CanQuery = false; p.CanTouch = false; p.Transparency = 1; p.Size = Vector3.one; p.Position = pos; p.Parent = workspace; tocar(nome, p, { vol = vol or 1, tom = tom or 1, alcance = 1.5, em = true }); game:GetService("Debris"):AddItem(p, (c.dur or 1) + (c.sai or 0.5) + 1)
end
local function volumes()
	local t = os.clock(); for i = #ativos, 1, -1 do local a = ativos[i]; local q = t - a.t; if a.ate and not a.solto then local f = a.f; local p = f.TimePosition; if not f.IsPlaying or p >= a.ate - 0.04 or p < a.de - 0.05 then a.solto = q; a.dur = math.min(a.dur, q); a.sai = math.min(a.sai, 0.28) end end      -- a boca fechou: a voz acaba junto
		local fim = q > a.dur + a.sai or not a.s.Parent or q > 0.4 and a.s.IsLoaded and not a.s.IsPlaying; if fim then a.s:Destroy(); table.remove(ativos, i) else local d = q > a.dur and 1 - (q - a.dur) / a.sai or 1; local boca = 1; if a.auge and not a.solto then boca = math.clamp((a.f.TimePosition - a.de) / math.max(0.05, a.auge - a.de), 0, 1) * 0.6 + 0.4 end; a.s.Volume = a.vol * math.min(1, q / a.entra) * d * d * boca end end
end

-- ------------------------------------------------------------------ som preso ao movimento (28/12, pedido do usuario): cada som espera o segundo certo do proprio movimento, qualquer que seja a velocidade, e a voz sai da boca
local SINC = {}; task.spawn(function() local q = RS:WaitForChild("Sons_Sincronia", 60); if q then SINC = require(q) end end)
local fila = {}
local function agendar(ID, nome, velha, f, m, toca)                       -- toca(som, vol, extra)
	local L = SINC[ID] and SINC[ID][nome] or velha; if not L then return end; for _, x in ipairs(L) do local o = x[5] and m:FindFirstChild(x[5], true); table.insert(fila, { f = f, t = x[1], ate = x[4] or nil, som = x[2], vol = x[3], onde = o, auge = x[6], toca = toca, de = f.TimePosition }) end
end
local function rodarFila() for i = #fila, 1, -1 do local x = fila[i]; local f = x.f; local p = f.TimePosition; if not f.IsPlaying or p < x.de - 0.05 or x.t < x.de - 0.12 then table.remove(fila, i) elseif p >= x.t - 0.02 * math.abs(f.Speed) then table.remove(fila, i); x.toca(x.som, x.vol, x) end end end
local function junta(k, x) if x and x.onde then k.onde = x.onde end; if x and x.ate then k.f, k.ate, k.auge = x.f, x.ate, x.auge end; return k end

-- ------------------------------------------------------------------ chao
local raio = RaycastParams.new(); raio.FilterType = Enum.RaycastFilterType.Exclude; raio.IgnoreWater = false; local tFora = -9
local function solo(p)
	if os.clock() - tFora > 2 then tFora = os.clock(); local f = {}; for _, x in ipairs(workspace:GetChildren()) do if x:IsA("Folder") and x.Name:sub(1, 6) == "Fauna_" then table.insert(f, x) end end; for _, q in ipairs(Players:GetPlayers()) do if q.Character then table.insert(f, q.Character) end end; for _, g in ipairs({ "BasiliscoSelvagem", "BufaloSelvagem", "LeaoSelvagem" }) do for _, m in ipairs(CS:GetTagged(g)) do table.insert(f, m) end end; raio.FilterDescendantsInstances = f end
	local r = workspace:Raycast(p + V(0, 2.5, 0), V(0, -7, 0), raio); if not r then return nil end; local n = r.Material.Name; return r.Instance:IsA("Terrain") and S.materialTerreno[n] or S.material[n] or "terra"
end

-- ------------------------------------------------------------------ a fauna
local F = {}
local function porF(m)
	local r = m.PrimaryPart or m:WaitForChild("Raiz", 10); local c = S.fauna[m:GetAttribute("FaunaId") or ""]; if not r or not c or not m.Parent then return end; local s = { r = r, c = c, d = 0, vida = m:GetAttribute("Vida") or 0, prox = os.clock() + rng:NextNumber(2, c.cada and c.cada[2] or 20), m = m }; F[m] = s
	local function voz(n, v) if n then tocar(n, r, { vol = v }) end end
	m:GetAttributeChangedSignal("Fugindo"):Connect(function() if m:GetAttribute("Fugindo") and rng:NextNumber() < 0.6 then voz(c.susto) end end)
	m:GetAttributeChangedSignal("Vida"):Connect(function() local v = m:GetAttribute("Vida") or 0; if v < s.vida - 0.5 then tocar("golpeado", r); if v > 0 then voz(c.dor) else voz(c.dor, 0.8); if not m:GetAttribute("Voando") then task.delay(0.5, tocar, "baque", r, { vol = math.min(1.2, 0.5 + (c.peso or 0.5) * 0.6) }) end end end; s.vida = v end)
	m:GetAttributeChangedSignal("Efeito"):Connect(function() local e = (m:GetAttribute("Efeito") or ""):match("^(%a+)#"); if not e then return end; if S.efeito[e] then tocar(S.efeito[e], r) end; if e == "aviso" then voz(c.aviso) elseif e == "golpe" then voz(c.golpe) elseif e == "decola" and c.asas then tocar(c.asas, r, { vol = c.mudaAsa }) elseif e == "raspa" then voz(c.aviso, 1.2) end end)
end
local function passoF(s, dt, t)
	local r = s.r; if not r.Parent then return end; local p = r.Position; local d = longe(p); if d > 120 or s.m:GetAttribute("Estado") == "Morto" then s.p = nil return end; local c = s.c; local voa = s.m:GetAttribute("Voando")
	if c.calma and t > s.prox then s.prox = t + rng:NextNumber(c.cada[1], c.cada[2]); if not s.m:GetAttribute("Submerso") then tocar(c.calma, r, { vol = 0.8 }) end end
	if voa then if c.asas and d < 45 and t > (s.asa or 0) then s.asa = t + rng:NextNumber(2.5, 5); tocar(c.asas, r, { vol = 0.45 * (c.mudaAsa or 1) }) end; s.p = nil return end
	if s.p and c.peso > 0 and d < 48 then local a = ((p - s.p) * XZ).Magnitude; if a < 6 then s.d += a; local v = a / math.max(dt, 1e-3); local ps = c.passo * math.clamp(v / 9, 1, 2.4); if s.d > ps then s.d = 0; local g = solo(p); if g then tocar(g, r, { vol = c.peso * math.clamp(0.6 + v / 28, 0.6, 1.3), tom = c.pt }) end end end end; s.p = p
end
for _, m in ipairs(CS:GetTagged("FaunaAnimal")) do task.spawn(porF, m) end; CS:GetInstanceAddedSignal("FaunaAnimal"):Connect(porF); CS:GetInstanceRemovedSignal("FaunaAnimal"):Connect(function(m) F[m] = nil end)

-- ------------------------------------------------------------------ o Basilisco (pelos movimentos que o servidor toca)
local nomes = {}; task.spawn(function() for n, t in pairs(require(RS:WaitForChild("Basilisco_Clipes"))) do if t.id ~= "" then nomes[t.id:match("%d+")] = { n = n, dur = t.dur, loop = t.loop } end end end)
local B = {}
local function porB(m)
	local r = m.PrimaryPart or m:WaitForChild("Raiz", 10); if not r or not m.Parent then return end; local s = { m = m, r = r, d = 0, prox = 0 }; B[m] = s
	local function k(v) local e = math.clamp(m:GetAttribute("Escala") or 1, 0.15, 1.2); return { vol = (v or 1) * e ^ S.idade.vol, tom = e ^ S.idade.tom, alcance = e ^ S.idade.alcance } end; s.k = k
	local function ouvir(an) an.AnimationPlayed:Connect(function(f) local c = nomes[((f.Animation and f.Animation.AnimationId) or ""):match("%d+") or ""]; if c then agendar("Basilisco", c.n, S.basilisco[c.n], f, m, function(n, v, x) if not m:GetAttribute("Invisivel") then tocar(n, r, junta(k(v), x)) end end) end end) end
	for _, x in ipairs(m:GetDescendants()) do if x:IsA("Animator") then ouvir(x) end end; m.DescendantAdded:Connect(function(x) if x:IsA("Animator") then ouvir(x) end end)
	m:GetAttributeChangedSignal("Invisivel"):Connect(function() if m:GetAttribute("Invisivel") then tocar("bas_some", r, k()) end end)
	m:GetAttributeChangedSignal("Contragolpe"):Connect(function() tocar("baque", r, k(1.2)) end)
	m:GetAttributeChangedSignal("FaseMontaria"):Connect(function() if m:GetAttribute("FaseMontaria") == "subindo" then task.delay(0.9, tocar, "bas_sela", r, k()) end end)
end
local function passoB(s, dt, t)
	local r, m = s.r, s.m; if not r.Parent or m:GetAttribute("Estado") == "Morto" then return end; local p = r.Position; local d = longe(p); if d > 110 then s.p = nil return end; local e = m:GetAttribute("Escala") or 1
	if t > s.prox then s.prox = t + rng:NextNumber(8, 13); if d < 36 and not m:GetAttribute("EmAtaque") and not m:GetAttribute("Invisivel") then tocar("bas_respira", r, s.k()) end end
	if s.p then local a = ((p - s.p) * XZ).Magnitude; if a < 6 then s.d += a; local v = a / math.max(dt, 1e-3); if s.d > S.basPasso * e * math.clamp(v / 10, 1, 2) then s.d = 0; s.pe = (s.pe or 0) % 2 + 1; local g = solo((r.CFrame * CFrame.new(0, 0, (s.pe == 1 and -8 or 3) * e)).Position); local inv = m:GetAttribute("Invisivel"); if g then tocar(g, r, s.k(S.basPeso * (inv and 0.35 or 1))) end end end end; s.p = p
end
for _, m in ipairs(CS:GetTagged("BasiliscoSelvagem")) do task.spawn(porB, m) end; CS:GetInstanceAddedSignal("BasiliscoSelvagem"):Connect(porB); CS:GetInstanceRemovedSignal("BasiliscoSelvagem"):Connect(function(m) B[m] = nil end)

-- ------------------------------------------------------------------ o Bufalo (movimentos e atributos de Bufalo_Mundo). A manada tem 6: de longe so os passos dos 3 mais perto
local nomesU = {}; task.spawn(function() local c = RS:WaitForChild("Bufalo_Clipes", 60); if c then for n, t in pairs(require(c)) do if t.id ~= "" then nomesU[t.id:match("%d+")] = n end end end end)
local U = {}
local function porU(m)
	local r = m.PrimaryPart or m:WaitForChild("RootPart", 10); if not r or not m.Parent then return end; local s = { m = m, r = r, d = 0, prox = os.clock() + rng:NextNumber(4, 30) }; U[m] = s
	local function k(v) local e = math.clamp(m:GetAttribute("Escala") or 1, 0.15, 1.2); return { vol = (v or 1) * e ^ S.idade.vol, tom = e ^ S.idade.tom, alcance = e ^ S.idade.alcance } end; s.k = k
	local function ouvir(an) an.AnimationPlayed:Connect(function(f) local c = nomesU[((f.Animation and f.Animation.AnimationId) or ""):match("%d+") or ""]; if c then agendar("Bufalo", c, S.bufalo[c], f, m, function(n, v, x) tocar(n, r, junta(k(v), x)) end) end end) end
	for _, x in ipairs(m:GetDescendants()) do if x:IsA("Animator") then ouvir(x) end end; m.DescendantAdded:Connect(function(x) if x:IsA("Animator") then ouvir(x) end end)
	m:GetAttributeChangedSignal("Pisou"):Connect(function() tocar("buf_tremor", r, k()); task.delay(0.06, tocar, "buf_racha", r, k()); task.delay(0.12, tocar, "terra_voa", r, k(1.6)) end)
	m:GetAttributeChangedSignal("Guardou"):Connect(function() tocar("buf_muge", r, k()); tocar("terra_voa", r, k(1.3)) end)
	m:GetAttributeChangedSignal("Impacto"):Connect(function() tocar("baque", r, k(1.4)) end)
	m:GetAttributeChangedSignal("FimCarga"):Connect(function() if (m:GetAttribute("FimCarga") or ""):find("trombou") then tocar("buf_tremor", r, k(0.8)); task.delay(0.1, tocar, "buf_geme", r, k()) end end)
	m:GetAttributeChangedSignal("FaseMontaria"):Connect(function() if m:GetAttribute("FaseMontaria") == "subindo" then task.delay(0.9, tocar, "bas_sela", r, k()) end end)
end
local function passoU(s, dt, t)
	local r, m = s.r, s.m; if not r.Parent or m:GetAttribute("Estado") == "Morto" then return end; local p = r.Position; if s.longe and t < s.longe then return end; local d = longe(p); if d > 130 then s.p = nil; s.longe = t + 0.4 return end; s.longe = nil; local e = m:GetAttribute("Escala") or 1
	if t > s.prox then s.prox = t + rng:NextNumber(14, 34); if d < 40 and not m:GetAttribute("EmAtaque") then tocar(rng:NextNumber() < 0.7 and "buf_respira" or "buf_bufa", r, s.k(0.8)) end end
	if s.p and not m:GetAttribute("Nadando") then local a = ((p - s.p) * XZ).Magnitude; if a < 6 then s.d += a; local v = a / math.max(dt, 1e-3); if s.d > S.bufPasso * e * math.clamp(v / 9, 1, 2.6) then s.d = 0; s.pe = (s.pe or 0) % 2 + 1; if #ativos < S.maximo - 3 or d < 40 then local g = solo((r.CFrame * CFrame.new(0, 0, (s.pe == 1 and -6 or 7.6) * e)).Position); if g then local q = s.k(S.bufPeso * math.clamp(0.7 + v / 36, 0.7, 1.35)); q.tom *= S.bufTom; tocar(g, r, q) end end end end end; s.p = p
end
for _, m in ipairs(CS:GetTagged("BufaloSelvagem")) do task.spawn(porU, m) end; CS:GetInstanceAddedSignal("BufaloSelvagem"):Connect(porU); CS:GetInstanceRemovedSignal("BufaloSelvagem"):Connect(function(m) U[m] = nil end)

-- ------------------------------------------------------------------ o Leao (movimentos e atributos de Leao_Mundo): pata macia, quase calado andando; o rugido e o unico som que vai longe
local nomesG = {}; task.spawn(function() local c = RS:WaitForChild("Leao_Clipes", 60); if c then for n, t in pairs(require(c)) do if t.id ~= "" then nomesG[t.id:match("%d+")] = n end end end end)
local G = {}
local function porG(m)
	local r = m.PrimaryPart or m:WaitForChild("RootPart", 10); if not r or not m.Parent then return end; local s = { m = m, r = r, d = 0, prox = os.clock() + rng:NextNumber(4, 30) }; G[m] = s
	local function k(v) local e = math.clamp(m:GetAttribute("Escala") or 1, 0.15, 1.2); return { vol = (v or 1) * e ^ S.idade.vol, tom = e ^ S.idade.tom, alcance = e ^ S.idade.alcance } end; s.k = k
	local function ouvir(an) an.AnimationPlayed:Connect(function(f) local c = nomesG[((f.Animation and f.Animation.AnimationId) or ""):match("%d+") or ""]; if c then agendar("Leao", c, S.leao[c], f, m, function(n, v, x) if (m:GetAttribute("Escala") or 1) < 0.35 and (n == "leo_ruge" or n == "leo_ataca" or n == "leo_rosna") then n = "leo_filhote" end; tocar(n, r, junta(k(v), x)) end) end end) end
	for _, x in ipairs(m:GetDescendants()) do if x:IsA("Animator") then ouvir(x) end end; m.DescendantAdded:Connect(function(x) if x:IsA("Animator") then ouvir(x) end end)
	m:GetAttributeChangedSignal("Pousou"):Connect(function() if m:GetAttribute("Pousou") then tocar("baque", r, k(1.5)); tocar("terra_voa", r, k(1.2)); if m:GetAttribute("Skin") == "lendario" then tocar("leo_luz", r, k()) end end end)
	m:GetAttributeChangedSignal("Garrou"):Connect(function() if m:GetAttribute("Garrou") then tocar("vento", r, k(1.2)); tocar("terra_voa", r, k()); if m:GetAttribute("Skin") == "lendario" then tocar("leo_luz", r, k(0.8)) end end end)
	m:GetAttributeChangedSignal("FaseMontaria"):Connect(function() if m:GetAttribute("FaseMontaria") == "subindo" then task.delay(0.9, tocar, "bas_sela", r, k()) end end)
end
local function passoG(s, dt, t)
	local r, m = s.r, s.m; if not r.Parent or m:GetAttribute("Estado") == "Morto" then return end; local p = r.Position; if s.longe and t < s.longe then return end; local d = longe(p); if d > 110 then s.p = nil; s.longe = t + 0.4 return end; s.longe = nil; local e = m:GetAttribute("Escala") or 1
	if t > s.prox then s.prox = t + rng:NextNumber(16, 36); if d < 34 and not m:GetAttribute("EmAtaque") and not m:GetAttribute("Espreita") then tocar("leo_respira", r, s.k(0.9)) end end
	if s.p and not m:GetAttribute("Nadando") and not m:GetAttribute("NoAr") then local a = ((p - s.p) * XZ).Magnitude; if a < 6 then s.d += a; local v = a / math.max(dt, 1e-3); if s.d > S.leoPasso * e * math.clamp(v / 9, 1, 2.6) then s.d = 0; s.pe = (s.pe or 0) % 2 + 1; if #ativos < S.maximo - 3 or d < 30 then local g = solo((r.CFrame * CFrame.new(0, 0, (s.pe == 1 and -8 or 5) * e)).Position); if g then local q = s.k(S.leoPeso * math.clamp(0.35 + v / 26, 0.4, 1.25)); q.tom *= S.leoTom; tocar(g, r, q) end end end end end; s.p = p
end
for _, m in ipairs(CS:GetTagged("LeaoSelvagem")) do task.spawn(porG, m) end; CS:GetInstanceAddedSignal("LeaoSelvagem"):Connect(porG); CS:GetInstanceRemovedSignal("LeaoSelvagem"):Connect(function(m) G[m] = nil end)

-- ------------------------------------------------------------------ os animais da base Bichos_Mundo (Urso, Lobo Artico, Cerbero, Lagarto, Serpente, Leviata): um bloco so; a tabela de cada um fica em Bichos_Sons
local BS = {}; task.spawn(function()
	local q = RS:WaitForChild("Bichos_Sons", 60); if not q then return end
	for ID, C in pairs(require(q)) do
		local nomes = {}; task.spawn(function() local c = RS:WaitForChild(ID .. "_Clipes", 60); if c then for n, t in pairs(require(c)) do if t.id ~= "" then nomes[t.id:match("%d+")] = n end end end end)
		local function por(m)
			local r = m.PrimaryPart or m:WaitForChild("RootPart", 10); if not r or not m.Parent or BS[m] then return end; local s = { m = m, r = r, d = 0, C = C, prox = os.clock() + rng:NextNumber(4, 30) }; BS[m] = s
			local function k(v, voz) local e = math.clamp((m:GetAttribute("Escala") or 1), 0.15, 1.2); return { vol = (v or 1) * (voz and C.vol or 1) * e ^ S.idade.vol, tom = e ^ S.idade.tom * (voz and C.voz or 1), alcance = e ^ S.idade.alcance } end; s.k = k
			local function toca(n, v, x) if (m:GetAttribute("Escala") or 1) < 0.5 and (n == "leo_ruge" or n == "urso_ruge" or n == "leo_ataca" or n == "leo_rosna") then n = "leo_filhote" end; tocar(n, r, junta(k(v, n:sub(1, 4) == "leo_" or C.vozes and C.vozes[n]), x)) end; s.toca = toca
			local function ouvir(an) an.AnimationPlayed:Connect(function(f) local c = nomes[((f.Animation and f.Animation.AnimationId) or ""):match("%d+") or ""]; if c and longe(r.Position) < 160 then agendar(ID, c, C.clipes[c], f, m, toca) end end) end
			for _, x in ipairs(m:GetDescendants()) do if x:IsA("Animator") then ouvir(x) end end; m.DescendantAdded:Connect(function(x) if x:IsA("Animator") then ouvir(x) end end)
			for chave, L in pairs(C.at or {}) do local n, quer = chave:match("^(.-)_(.+)$"); n = n or chave; m:GetAttributeChangedSignal(n):Connect(function() local v = m:GetAttribute(n); if v ~= nil and (not quer or tostring(v):find(quer, 1, true)) then for _, x in ipairs(L) do task.delay(x[1], toca, x[2], x[3]) end end end) end
		end
		for _, m in ipairs(CS:GetTagged(ID .. "Selvagem")) do task.spawn(por, m) end; CS:GetInstanceAddedSignal(ID .. "Selvagem"):Connect(por); CS:GetInstanceRemovedSignal(ID .. "Selvagem"):Connect(function(m) BS[m] = nil end)
	end
end)
local function passoBS(s, dt, t)
	local r, m, C = s.r, s.m, s.C; if not r.Parent or m:GetAttribute("Estado") == "Morto" then return end; local p = r.Position; if s.longe and t < s.longe then return end; local d = longe(p); if d > 120 then s.p = nil; s.longe = t + 0.4 return end; s.longe = nil; local e = m:GetAttribute("Escala") or 1
	if C.respira and t > s.prox then s.prox = t + rng:NextNumber(C.respira[2], C.respira[3]); if d < 36 and not m:GetAttribute("EmAtaque") and not m:GetAttribute("Submerso") then s.toca(C.respira[1], 0.9) end end
	if C.passo and s.p and not m:GetAttribute("Nadando") and not m:GetAttribute("NoAr") then local a = ((p - s.p) * XZ).Magnitude; if a < 6 then s.d += a; local v = a / math.max(dt, 1e-3); if s.d > C.passo * e * math.clamp(v / 9, 1, 2.6) then s.d = 0; if #ativos < S.maximo - 3 or d < 34 then local g = solo(p); if g then local q = s.k(C.peso * math.clamp(0.45 + v / 28, 0.45, 1.3)); q.tom *= C.tomPasso; tocar(g, r, q) end end end end end; s.p = p
end

-- ------------------------------------------------------------------ o Escorpiao (movimentos e atributos de Escorpiao_Mundo): sem voz; casco seco, pincas, areia e o toque leve de muitas patas
local nomesE = {}; task.spawn(function() local c = RS:WaitForChild("Escorpiao_Clipes", 60); if c then for n, t in pairs(require(c)) do if t.id ~= "" then nomesE[t.id:match("%d+")] = n end end end end)
local X = {}
local function porE(m)
	local r = m.PrimaryPart or m:WaitForChild("RootPart", 10); if not r or not m.Parent then return end; local s = { m = m, r = r, d = 0 }; X[m] = s
	local function k(v) local e = math.clamp(m:GetAttribute("Escala") or 1, 0.15, 1.2); return { vol = (v or 1) * e ^ S.idade.vol, tom = e ^ S.idade.tom, alcance = e ^ S.idade.alcance } end; s.k = k
	local function ouvir(an) an.AnimationPlayed:Connect(function(f) local c = nomesE[((f.Animation and f.Animation.AnimationId) or ""):match("%d+") or ""]; if c then agendar("Escorpiao", c, S.escorpiao[c], f, m, function(n, v, x) tocar(n, r, junta(k(v), x)) end) end end) end
	for _, x in ipairs(m:GetDescendants()) do if x:IsA("Animator") then ouvir(x) end end; m.DescendantAdded:Connect(function(x) if x:IsA("Animator") then ouvir(x) end end)
	local function ao(n, f) m:GetAttributeChangedSignal(n):Connect(function() if m:GetAttribute(n) then f() end end) end; ao("Estourou", function() task.delay(0.25, function() tocar("baque", r, k(1.4)); tocar("terra_voa", r, k(1.3)) end) end); ao("Apertou", function() tocar("esc_aperta", r, k()) end); ao("FaseMontaria", function() if m:GetAttribute("FaseMontaria") == "subindo" then task.delay(0.9, tocar, "bas_sela", r, k(0.8)) end end)
end
local function passoE(s, dt, t)
	local r, m = s.r, s.m; if not r.Parent or m:GetAttribute("Estado") == "Morto" or m:GetAttribute("Enterrado") then s.p = nil return end; local p = r.Position; if s.longe and t < s.longe then return end; local d = longe(p); if d > 70 then s.p = nil; s.longe = t + 0.4 return end; s.longe = nil; local e = m:GetAttribute("Escala") or 1
	if s.p then local a = ((p - s.p) * XZ).Magnitude; if a < 6 then s.d += a; local v = a / math.max(dt, 1e-3); if s.d > S.escPasso * e * math.clamp(v / 8, 1, 2.2) then s.d = 0; s.pe = (s.pe or 0) % 4 + 1; if #ativos < S.maximo - 5 or d < 26 then local g = solo((r.CFrame * CFrame.new((s.pe % 2 == 0 and -7 or 7) * e, 0, (s.pe < 3 and -4 or 4) * e)).Position); if g then local q = s.k(S.escPeso * math.clamp(0.4 + v / 26, 0.45, 1.1)); q.tom *= S.escTom; tocar(g, r, q) end end end end end; s.p = p
end
for _, m in ipairs(CS:GetTagged("EscorpiaoSelvagem")) do task.spawn(porE, m) end; CS:GetInstanceAddedSignal("EscorpiaoSelvagem"):Connect(porE); CS:GetInstanceRemovedSignal("EscorpiaoSelvagem"):Connect(function(m) X[m] = nil end)

-- quem vira pedra
local function gente(plr) local function ch(c) c:GetAttributeChangedSignal("Petrificado"):Connect(function() local r = c:FindFirstChild("HumanoidRootPart"); if c:GetAttribute("Petrificado") then tocar("vira_pedra", r) else tocar("quebra_pedra", r) end end) end; if plr.Character then ch(plr.Character) end; plr.CharacterAdded:Connect(ch) end
for _, p in ipairs(Players:GetPlayers()) do gente(p) end; Players.PlayerAdded:Connect(gente)

Run.Heartbeat:Connect(function(dt) local t = os.clock(); rodarFila(); volumes(); for _, s in pairs(F) do passoF(s, dt, t) end; for _, s in pairs(B) do passoB(s, dt, t) end; for _, s in pairs(U) do passoU(s, dt, t) end; for _, s in pairs(G) do passoG(s, dt, t) end; for _, s in pairs(X) do passoE(s, dt, t) end; for _, s in pairs(BS) do passoBS(s, dt, t) end end)
task.spawn(function() while true do task.wait(20); for p in pairs(ultimo) do if not p.Parent then ultimo[p] = nil end end end end)
