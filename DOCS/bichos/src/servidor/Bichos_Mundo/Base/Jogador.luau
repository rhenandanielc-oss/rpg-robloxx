-- Bichos_Mundo/Base/Jogador (28/12; copia do jogador do Leao, ja testado): o ovo levado choca na regiao do Refugio e vira o animal do jogador. Cresce em idades, segue e defende o dono (regra 19),
-- e montado desde o Adulto e obedece aos poderes. Um de cada especie por jogador. Quem cai volta a descansar no Refugio. Tudo decidido aqui; a tela so pede.
-- Atributos no jogador: Ovo<Id>, Meu<Id> (json do cartao). No animal: DonoUserId, Estagio, IdadeNome, PodeMontar, Pronto_<poder> (hora em que volta), Energia.
return function(X)
local RS, SSS, Players, SS = game:GetService("ReplicatedStorage"), game:GetService("ServerScriptService"), game:GetService("Players"), game:GetService("ServerStorage")
local CS, Http, Run = game:GetService("CollectionService"), game:GetService("HttpService"), game:GetService("RunService")
local ID, C, K = X.id, X.C, X.K; local T, B = C.txt, C.corpo; local IA, Comp, Corpo, Dados, Vestir = X.pega("IA"), X.pega("Companheiro"), X.pega("Corpo"), X.pega("Dados"), X.pega("Vestir"); local Com = require(script.Parent.Comum)
local Obst = require(SSS:WaitForChild("Obstaculos_Mapa")); local V = Vector3.new; local XZ = V(1, 0, 1); local J = {}; local reg = {}      -- [uid] = {plr, d, s, area}
local H                                                                       -- {mods, costas, tema, pacote}
local function log(f, ...) print("[" .. ID .. "Jogador] " .. string.format(f, ...)) end
local function evento(classe, nome, pai) local e = pai:FindFirstChild(nome) or Instance.new(classe); e.Name = nome; e.Parent = pai; return e end
local RE = evento("RemoteEvent", ID .. "Jogador", RS); local DIR = evento("UnreliableRemoteEvent", ID .. "Jogador_Dir", RS); local donoEv = evento("BindableEvent", ID .. "_DonoAtacado", SS)
local function hrpDe(plr) local c = plr.Character; local h = c and c:FindFirstChildOfClass("Humanoid"); return h and h.Health > 0 and c:FindFirstChild("HumanoidRootPart") or nil, h end
local function aviso(plr, t) RE:FireClient(plr, "aviso", t) end

-- ------------------------------------------------------------------ idade
local function idadeDe(b, t)
	local s = math.max(0, (t or os.time()) - b.nasc + (b.bonus or 0)); local n = 1; for i, e in ipairs(K.estagios) do if s >= e.desde then n = i end end
	local e, p = K.estagios[n], K.estagios[n + 1]; if not p then return e, n, e.S, nil end; local novo = n == 1 and 1 - (1 - K.recem.k) * (1 - math.clamp(s / K.recem.seg, 0, 1)) or 1
	return e, n, (e.S + (p.S - e.S) * math.clamp((s - e.desde) / (p.desde - e.desde), 0, 1)) * novo, (t or os.time()) + (p.desde - s)
end
local function corpoDe(chave) return C.corpos[chave] and chave or "Adulto" end      -- o Anciao usa o corpo do adulto, maior
local function cartao(r)
	local d, plr = r.d, r.plr; local ovo = d.ovo and true or nil; if plr:GetAttribute("Ovo" .. ID) ~= ovo and not plr:GetAttribute("OvoFuga" .. ID) then plr:SetAttribute("Ovo" .. ID, ovo); H.costas(plr) end
	plr:SetAttribute("Ovo" .. ID .. "Fim", ovo and (d.ovoFim or 0) > 0 and d.ovoFim or nil); local b = d.bicho; local t = nil
	if b then local e, _, _, prox = idadeDe(b); t = Http:JSONEncode({ i = e.rotulo, p = prox, fora = r.s ~= nil, espera = (b.caido or 0) + K.chamarEspera, montar = e.montar == true, pad = b.pad, pele = d.pele, len = d.peles and d.peles.lendario }) end; if plr:GetAttribute("Meu" .. ID) ~= t then plr:SetAttribute("Meu" .. ID, t) end
end
local function mudou(r, logo) r.sujo = true; if logo ~= false then r.logo = r.logo or os.clock() + 4 end; cartao(r) end
local function vidaDe(s) return math.clamp((s.m:GetAttribute("Vida") or 1) / math.max(1, s.m:GetAttribute("VidaMax") or 1), 0.01, 1) end
local function salvar(r) r.logo = nil; r.sujo = false; r.gravando = (r.gravando or 0) + 1; if r.s and r.d.bicho then r.d.bicho.vida = vidaDe(r.s) end; local ok, fez = pcall(Dados.salvar, r.plr.UserId, r.d); r.gravando -= 1; if not (ok and fez) then r.sujo = true; r.logo = os.clock() + 30 end; return ok and fez end

-- ------------------------------------------------------------------ corpo no mundo
local soltar
local function tamanho(s, S) Vestir.tamanho(s.m, s.corpo, S); s.c:tamanho(S); s.S = S; s.c.assentou = nil; s.m:SetAttribute("Escala", S); s.m:SetAttribute("CorpoRaio", B.raio * S); s.m:SetAttribute("Porte", S * B.comprimento > 34 and "gigante" or S * B.comprimento > 13 and "grande" or "medio") end
-- pele lendaria: so aparencia (outra pintura; a aura e da tela). Como nos outros animais, ainda "em breve": d.peles.lendario so sera dado quando o usuario decidir como se conquista
local function lendario(d) return d.pele == "lendario" and d.peles ~= nil and d.peles.lendario == true end
local function pintar(r, m) local p = Vestir.padrao(m:GetAttribute("Padrao")); Vestir.cor(m, lendario(r.d) and "lendario" or p and p[2] or C.padroes[1][2]) end
-- guardar e chamar (ou crescer) nao devolve energia nem zera a espera dos poderes
local saiuCom = {}                                                            -- [uid]: sair e voltar para o mesmo servidor tambem nao devolve energia nem zera esperas
local function lembrar(r, s) r.antes = { t = os.clock(), energia = s.energia, rec = table.clone(s.rec), ultDano = s.ultDano } end
local function retomar(r, s) local a = r.antes; if not a then return end; local t = os.clock(); s.energia = math.min(s.eMax, a.energia + (t - a.t) * s.eSeg); s.m:SetAttribute("Energia", math.floor(s.energia)); s.ultDano = a.ultDano; for n, ate in pairs(a.rec) do if ate > t then s.rec[n] = ate; s.m:SetAttribute("Pronto_" .. n, workspace:GetServerTimeNow() + ate - t) end end end
local function criar(r, p, d)
	local plr, b = r.plr, r.d.bicho; if not b or r.s then return end; local e, _, S = idadeDe(b); local corpo = corpoDe(e.chave); local m = Vestir.novo(corpo, e.montar); m.Name = ID .. "_J" .. plr.UserId
	m.ModelStreamingMode = Enum.ModelStreamingMode.Persistent; m:PivotTo(CFrame.lookAt(p, p + d)); local s = IA.novo(m, { k = S, vida = e.vida, dano = e.dano, res = e.res, esq = e.esq, papel = "jogador", mods = H.mods }); s.corpo = corpo
	if not Vestir.padrao(b.pad) then b.pad = C.padroes[math.random(#C.padroes)][1] end; m:SetAttribute("Padrao", b.pad); pintar(r, m)      -- o filhote puxa a mae do ovo
	m:SetAttribute("DonoUserId", plr.UserId); m:SetAttribute("Selvagem", nil); m:SetAttribute("Estagio", e.chave); m:SetAttribute("IdadeNome", e.rotulo); m:SetAttribute("PodeMontar", e.montar == true); local L = {}; for n in pairs(e.poderes) do table.insert(L, n) end; m:SetAttribute("Poderes", table.concat(L, ","))
	m:SetAttribute("Vida", math.max(1, math.floor(e.vida * (b.vida or 1)))); Comp.vestir(s, plr, e); retomar(r, s); tamanho(s, S); s.c.yaw = math.atan2(-d.X, -d.Z); s.c.pos = p
	CS:AddTag(m, ID .. "Selvagem"); m.Parent = workspace; r.s = s; r.idade = e.chave
	s.aoCair = function() if s.carona then soltar(r, "caiu") end; r.caiu = os.clock(); aviso(plr, T.seu .. " caiu") end
	log("%s no mundo (S %.2f)", e.rotulo, S); cartao(r); return s
end
local function tirar(r) local s = r.s; if not s then return end; if s.carona then soltar(r, "saiu") end; if r.d.bicho then r.d.bicho.vida = vidaDe(s) end; lembrar(r, s); r.s = nil; r.caiu = nil; s.m:Destroy(); cartao(r) end
local function trazer(r)
	local plr, b = r.plr, r.d.bicho; local h = hrpDe(plr); if not (b and h) then return false end; if os.time() < (b.caido or 0) + K.chamarEspera then return false, "Ainda se recupera no Refúgio" end
	if r.s then if r.s.carona then return false end; local x = r.s; if (x.est == "luta" or x.est == "segura") and (h.Position - x.c.pos).Magnitude > 60 then x:parar(6) end; return x:junto(), T.semLugar or "Sem espaço aqui" end; local e, _, S = idadeDe(b); if b.caido then b.caido = nil; b.vida = math.max(b.vida or 0, K.voltaVida) end
	local molde = H.pacote.Corpos[corpoDe(e.chave)]; local falso = { c = setmetatable({ k = S, m = molde }, { __index = Corpo }), m = molde }; local q = Comp.P.lugar(falso, h); if not q then return false, T.semLugar or "Sem espaço para ele aqui" end
	r.d.fora = true; criar(r, q[1], q[2]); mudou(r); return true
end
local function guardar(r) local s = r.s; if not s then return false end; if s.carona then return false, "Desça " .. T.do_ .. " primeiro" end; local caiu = s.est == "caido"; tirar(r); r.d.fora = false; if caiu then r.d.bicho.caido = os.time(); r.d.bicho.vida = K.voltaVida end; mudou(r); return true end

-- ------------------------------------------------------------------ montar e descer: o leao deita, a pessoa sobe pelo lado, senta e ele levanta (clipes Montar e Desmontar)
local L0 = math.max(6, B.meia + 4)
local function assento(s) local k, a = s.c.k, K.montado.assento; return CFrame.new(0, a[2] * k + 1.15, -a[1] * k) end      -- em cima da sela, no osso Coluna1 em repouso (a tela segue o osso de verdade)
local function saida(s, lado)
	local c = s.c; local f = c:frente(); local l = V(-f.Z, 0, f.X) * (lado or 1); local fora = { s.m }; for _, q in ipairs(Players:GetPlayers()) do if q.Character then table.insert(fora, q.Character) end end
	local rp = RaycastParams.new(); rp.FilterType = Enum.RaycastFilterType.Exclude; rp.FilterDescendantsInstances = fora; rp.RespectCanCollide = true; rp.IgnoreWater = true; local op = OverlapParams.new(); op.RespectCanCollide = true; op.FilterType = Enum.RaycastFilterType.Exclude; op.FilterDescendantsInstances = fora
	for i, o in ipairs({ l * L0 - f * 4, -l * L0 - f * 4, l * (L0 + 1) + f * 3, -l * (L0 + 1) + f * 3, l * (L0 + 5), -l * (L0 + 5), f * (B.frente + 5) }) do
		local p = c.pos + o * c.k; local h = workspace:Raycast(p + V(0, 9, 0), V(0, -20, 0), rp); if h and h.Normal.Y > 0.6 then local q = h.Position + V(0, 3.1, 0); if Obst.livre(q, 1.5) and #workspace:GetPartBoundsInBox(CFrame.new(q + V(0, 0.4, 0)), V(3, 4.4, 3), op) == 0 then return CFrame.lookAt(q, q + f), (o:Dot(V(-f.Z, 0, f.X)) >= 0) and "D" or "E" end end
	end; if c.nadando then local q = c.pos + l * (K.montado.saiLado or 8) * c.k + V(0, (K.montado.saiAlto or 10) * c.k, 0); return CFrame.lookAt(q, q + f), "D" end
end
soltar = function(r, por, destino)
	local s = r.s; local M = s and s.carona and r.M; if not M then return end; r.M = nil; for _, c in ipairs(M.L) do c:Disconnect() end; if M.w then M.w:Destroy() end; s.carona = nil; s.montada = nil; s.c.carona = nil; s.c.direto = nil; s.c.giro = nil; s.entrada = nil; s.emb = 0
	local h, hrp = M.h, M.hrp; if h.Parent then h.JumpPower, h.JumpHeight = M.pulo[1], M.pulo[2]; h.Sit = false; if hrp.Parent then hrp.Anchored = false; if destino or por == "caiu" then hrp.CFrame = destino or saida(s) or hrp.CFrame + V(0, 2, 0); hrp.AssemblyLinearVelocity = Vector3.zero end end end
	local m = s.m; m:SetAttribute("CavaleiroUserId", nil); m:SetAttribute("Cavaleiro", nil); m:SetAttribute("FaseMontaria", nil); r.plr:SetAttribute("No" .. ID, nil); if s.est ~= "caido" then s:postura(nil); s:estado("segue") end
end
local function montadoEm(plr) for _, m in ipairs(CS:GetTagged("ArmasCriatura")) do if m:GetAttribute("CavaleiroUserId") == plr.UserId then return true end end; return false end
local function montar(r)
	local s, plr = r.s, r.plr; local hrp, h = hrpDe(plr); if not (s and hrp) or s.carona then return end; local m, c, Q = s.m, s.c, K.montado
	if not s.idade.montar then return aviso(plr, "Só dá para montar quando ele for adulto") end; if s.est ~= "segue" and s.est ~= "descanso" then return end
	if montadoEm(plr) or h.Sit or hrp.Anchored or plr.Character:GetAttribute("Derrubado") then return aviso(plr, "Desça do outro animal primeiro") end; if not c:perto(hrp.Position, 7) then return aviso(plr, "Chegue mais perto") end
	if C.mar and c.postura then s:postura(nil); s:estado("sobe"); c:parar(hrp.Position); task.wait(1.4); if not hrp.Parent or r.s ~= s or s.est ~= "sobe" then return end; if not c:perto(hrp.Position, 9) then s:estado("segue") return aviso(plr, "Chegue mais perto") end end      -- primeiro se desenrola
	local M = { h = h, hrp = hrp, L = {}, pulo = { h.JumpPower, h.JumpHeight } }; r.M = M; s.carona = plr; s.montada = true; c.carona = plr.Character; local deitado = c.postura == "Deitado"; if c.postura then c.postura = nil; m:SetAttribute("Postura", nil) end; s:estado("sobe"); c:parar(); c.calmo = "Repouso"; m:SetAttribute("CavaleiroUserId", plr.UserId); m:SetAttribute("Cavaleiro", plr.UserId); m:SetAttribute("FaseMontaria", "subindo"); plr:SetAttribute("No" .. ID, "subindo")
	local function vale() return r.M == M and hrp.Parent and h.Health > 0 and m.Parent end; table.insert(M.L, h.Died:Connect(function() soltar(r, "morreu") end)); table.insert(M.L, plr.CharacterRemoving:Connect(function() soltar(r, "sumiu") end)); h.JumpPower = 0; h.JumpHeight = 0
	local f = c:frente(); local lado = ((hrp.Position - c.pos) * XZ):Dot(V(-f.Z, 0, f.X)) >= 0 and "D" or "E"; local agua = c.nadando and not C.mar; local ini, sobe, tot = Q.sobe[1], Q.sobe[2], 0; if agua then ini, sobe, tot = 0.1, 0.8, 1.1 else tot = c:agir((C.mar and not c.nadando and c:clipe("MontarAreia_" .. lado) and "MontarAreia_" or "Montar_") .. lado, { trava = true, vel = Q.clipe, inicio = deitado and 1.3 or Q.inicio, mistura = 0.3, solta = 0.5 }); if deitado then ini = 0.12 end end      -- ja estava deitado: comeca no meio
	hrp.Anchored = true; local w = Instance.new("Weld"); w.Name = "SelaBicho"; w.Part0 = m.PrimaryPart; w.Part1 = hrp; w.C0 = assento(s); w:SetAttribute("De", m.PrimaryPart.CFrame:ToObjectSpace(hrp.CFrame)); w:SetAttribute("T0", workspace:GetServerTimeNow()); w:SetAttribute("Ini", ini); w:SetAttribute("Sobe", sobe); w:SetAttribute("Lado", lado == "D" and 1 or -1); w.Parent = hrp; M.w = w; hrp.Anchored = false; h.Sit = true
	table.insert(M.L, h:GetPropertyChangedSignal("Sit"):Connect(function() if M.w and M.w.Parent and not h.Sit and h.Health > 0 then h.Sit = true end end))
	task.wait(math.max(tot - 0.05, ini + sobe)); if not vale() then return end; s:estado("montado"); m:SetAttribute("FaseMontaria", "montado"); plr:SetAttribute("No" .. ID, "montado")
end
local function descer(r)
	local s = r.s; local M = r.M; if not (s and M) or s.est ~= "montado" or s.ch then return end; local c, Q = s.c, K.montado; if math.abs(c.vel) > 2 then s.entrada = nil; c:parar(); local t = os.clock(); while math.abs(c.vel) > 1.5 and os.clock() - t < 1.6 do task.wait(0.05); s.entrada = nil end end
	if c.parede then c:largaParede(); local t = os.clock(); while c.parede and os.clock() - t < 5 do task.wait(0.05) end end      -- agarrado numa parede: primeiro volta ao chao
	if r.M ~= M then return end; local q, lado = saida(s); if not q then return aviso(r.plr, "Sem espaço para descer aqui") end; s:estado("sobe"); c:parar(); s.m:SetAttribute("FaseMontaria", "descendo"); local ini, dur = Q.desce[1], Q.desce[2]; if c.nadando and not C.mar then ini, dur = 0.1, 0.7 else c:agir((C.mar and not c.nadando and c:clipe("DesmontarAreia_" .. lado) and "DesmontarAreia_" or "Desmontar_") .. lado, { trava = true, vel = Q.clipe, inicio = Q.inicio, mistura = 0.3, solta = 0.5 }) end
	task.wait(ini); if r.M ~= M then return end; M.w:SetAttribute("Ate", s.m.PrimaryPart.CFrame:ToObjectSpace(q)); M.w:SetAttribute("DurD", dur); M.w:SetAttribute("T1", workspace:GetServerTimeNow()); task.wait(dur); if r.M == M then soltar(r, "desceu", q) end
end

-- ------------------------------------------------------------------ Refugio: ninho, chocar, nascer
local Bi; local areas = {}
local function pedido(p, nome, texto, seg) local pr = Instance.new("ProximityPrompt"); pr.Name = nome; pr.ObjectText = "Ninho " .. T.do_; pr.ActionText = texto; pr.HoldDuration = seg; pr.MaxActivationDistance = 15; pr.RequiresLineOfSight = false; pr.KeyboardKeyCode = Enum.KeyCode.E; pr.Enabled = false; pr.Parent = p; return pr end
local function amostra(a, r) local d = r.d; if not Vestir.padrao(d.ovoPad) then d.ovoPad = C.padroes[math.random(#C.padroes)][1] end; local c = Vestir.novo(corpoDe("Filhote"), false); c:SetAttribute("Padrao", d.ovoPad); pintar(r, c); if a.ovo and a.ovo.Parent then Bi.Ovo.amostra(a.ovo, c) end; c:Destroy() end      -- 28/12: a pintura do filhote ja carrega enquanto o ovo choca (ele aparecia branco)
local function atualizar(uid)
	local a, r = areas[uid], reg[uid]; if not (a and a.m.Parent and r) then return end; local d = r.d; local choca = d.ovo and (d.ovoFim or 0) > 0; a.colocar.Enabled = d.ovo == true and not choca and not a.nascendo
	if choca and not a.ovo then a.ovo = Bi.Ovo.novo(a.m, a.centro, C.choco, uid, 0.4); task.spawn(amostra, a, r) elseif not choca and a.ovo and not a.nascendo then a.ovo:Destroy(); a.ovo = nil end
	if a.ovo and choca then Bi.Ovo.tempo(a.ovo, d.ovoFim, K.chocarSeg) end; a.cuidar.Enabled = choca == true and not a.nascendo and os.time() >= (d.cuidado or 0) + K.cuidarEspera and os.time() < d.ovoFim
end
local nE = C.ninhoEsc or 1                                                       -- tamanho do ninho do Refugio (o filhote do Leviata precisa de um maior)
local function lugarVago(p, R)                                                   -- o ninho do bufalo fica no ponto da regiao; o do leao, num pedaco plano e livre ali perto (sempre o mesmo lugar)
	local rp = RaycastParams.new(); rp.RespectCanCollide = true; rp.IgnoreWater = false; local op = OverlapParams.new(); op.FilterType = Enum.RaycastFilterType.Exclude; op.FilterDescendantsInstances = { workspace.Terrain }; local mel, nota
	for _, d in ipairs(C.refugio == "floresta" and { 60, 72, 84, 96, 48 } or { 34, 40, 46, 52, 58 }) do for i = 0, 23 do local a = i / 24 * 6.2832; local q = p + V(math.cos(a), 0, math.sin(a)) * d; local h = workspace:Raycast(q + V(0, 14, 0), V(0, -30, 0), rp)
		if h and h.Instance == workspace.Terrain and h.Material ~= Enum.Material.Water and h.Normal.Y > 0.94 then local pior, ok = 0, true
			for j = 0, 11 do for _, x in ipairs({ 6 * nE, 11 * nE }) do local b = j / 12 * 6.2832; local g = workspace:Raycast(h.Position + V(math.cos(b) * x, 14, math.sin(b) * x), V(0, -30, 0), rp); if not g or g.Instance ~= workspace.Terrain or g.Material == Enum.Material.Water then ok = false break end; pior = math.max(pior, math.abs(g.Position.Y - h.Position.Y)) end; if not ok then break end end
			if ok and pior < 2.2 and #workspace:GetPartBoundsInBox(CFrame.new(h.Position + V(0, 6, 0)), V(22 * nE, 9, 22 * nE), op) == 0 then local n = pior + d * 0.03; if not nota or n < nota then mel, nota = h.Position, n end end end
	end end; return mel
end
local function montarNinho(R, onde)                                             -- onde: so no teste do Studio
	local uid = tonumber(R.Name:match("^Refugio_(%d+)$")); if not uid then return end; local p = onde; if not p then repeat task.wait(1); p = Bi.lugar(R, C.refugio); if not p and C.refugio == "floresta" and not R:FindFirstChild("CercaClareira") and R.PrimaryPart then p = R.PrimaryPart.Position end until p or not R.Parent end      -- na Floresta (a do centro) nao ha ponto marcado: vale quando a clareira ja abriu
	if not R.Parent or R:FindFirstChild("NinhoDo" .. ID) then return end; p = onde or lugarVago(p, R) or p + V(38, 0, 0); if not R.Parent or R:FindFirstChild("NinhoDo" .. ID) then return end; Bi.Ninhos.temas[ID] = H.tema; local m = Bi.Ninhos.selvagem(R, p, ID, nE, "palha"); local c = Bi.Ninhos.chao(p) + V(0, 0.22, 0); m.Name = "NinhoDo" .. ID; if not onde and Bi.recem(R, C.refugio) then Bi.Ninhos.crescer(m) end
	local a = { R = R, m = m, centro = c, colocar = pedido(m.PrimaryPart, "Colocar", "Colocar o ovo", 1), cuidar = pedido(m.PrimaryPart, "Cuidar", C.cuidar or "Cobrir com palha", 1.5) }; areas[uid] = a
	a.colocar.Triggered:Connect(function(plr) local r = reg[plr.UserId]; if plr.UserId ~= uid or not r or not a.colocar.Enabled or r.d.bicho then return end; r.d.ovoFim = os.time() + K.chocarSeg; r.d.cuidado = 0; plr:SetAttribute("Ovo" .. ID, nil); H.costas(plr); mudou(r); atualizar(uid) end)
	a.cuidar.Triggered:Connect(function(plr) local r = reg[plr.UserId]; if plr.UserId ~= uid or not r or not a.cuidar.Enabled then return end; r.d.cuidado = os.time(); r.d.ovoFim -= K.cuidarSeg; mudou(r); atualizar(uid); if a.ovo then a.ovo:SetAttribute("Aquecido", workspace:GetServerTimeNow()) end end); atualizar(uid)
end
local function nascer(r, pos, olhar) local d = r.d; if d.bicho then return end; d.ovo = false; d.ovoFim = 0; d.tem = true; d.bicho = { nasc = os.time(), bonus = 0, vida = 1, pad = d.ovoPad }; d.ovoPad = nil; d.fora = true; olhar = olhar * XZ; local s = criar(r, pos, olhar.Magnitude > 0.1 and olhar.Unit or V(0, 0, 1)); if s then s:estado("nasce") end; mudou(r); log("nasceu") end
local function chocar(uid, a, r, hrp) a.nascendo = true; a.cuidar.Enabled = false; Bi.Ovo.nascer(a.ovo, function() nascer(r, a.centro, hrp.Position - a.centro) end); a.ovo = nil; a.nascendo = nil; atualizar(uid) end

-- ------------------------------------------------------------------ defesa do dono (regra 19)
local function ameaca(plr, quem) local r = plr and reg[plr.UserId]; if r and r.s and typeof(quem) == "Instance" and quem:IsA("Model") and quem ~= plr.Character and quem ~= r.s.m then r.s:defender(quem) end end
local function vigiar(plr, ch)                                                -- quem nao avisa: o golpe poe o mesmo UltimoCombate em quem bateu e em quem apanhou
	local h = ch:WaitForChild("Humanoid", 15); if not h then return end; local vida, perdeu = h.Health, -9; h.HealthChanged:Connect(function(v) if v < vida then perdeu = os.clock() end; vida = v end)
	ch:GetAttributeChangedSignal("UltimoCombate"):Connect(function() local t = ch:GetAttribute("UltimoCombate"); local r = reg[plr.UserId]; if not t or os.clock() - perdeu > 0.5 or not (r and r.s) then return end; for _, m in ipairs(CS:GetTagged("ArmasCriatura")) do if m ~= r.s.m and m:GetAttribute("UltimoCombate") == t and math.abs((m:GetAttribute("UltimoDano") or 0) - t) > 0.1 then ameaca(plr, m) return end end end)
end

-- ------------------------------------------------------------------ pedidos da tela
local ult = {}
RE.OnServerEvent:Connect(function(plr, acao, x, z)
	local r = reg[plr.UserId]; if type(acao) ~= "string" or not r or os.clock() - (ult[plr] or 0) < 0.1 then return end; ult[plr] = os.clock(); local s = r.s; local ok, por = true, nil
	if acao == "pele_base" or acao == "pele_lendario" then                 -- troca so no Refugio e so do que ja e dele
		if not plr:GetAttribute("NoRefugioPessoal") or not r.d.bicho then return end; if acao == "pele_lendario" and not (r.d.peles and r.d.peles.lendario) then return aviso(plr, "Você ainda não tem esta aparência") end
		local q = acao == "pele_lendario" and "lendario" or nil; if r.d.pele ~= q then r.d.pele = q; if s then pintar(r, s.m) end; mudou(r) end; return
	end
	if acao == "chamar" then ok, por = trazer(r) elseif acao == "refugio" then ok, por = guardar(r) elseif acao == "montar" then montar(r) elseif acao == "descer" then descer(r)
	elseif not s then return elseif acao == "descansar" then s:descansar() elseif acao == "parar" then s:parar(12)
	elseif acao == "carinho" then if s:carinho() and os.time() >= (r.d.carinho or 0) + 600 then r.d.carinho = os.time(); r.d.bicho.bonus = (r.d.bicho.bonus or 0) + 600; mudou(r, false) end
	elseif s.est == "montado" and s.carona == plr and (acao == "basico" or C.poderes[acao]) then
		local d; if type(x) == "number" and type(z) == "number" and x == x and z == z and math.abs(x) <= 90 and math.abs(z) <= 90 then d = V(x, 0, z) end; if s:poder(acao, d) == false and C.poderes[acao] and C.poderes[acao].salta and s:pronto(acao) and s.c:livre() and not s.c.nadando then aviso(plr, "Sem espaço para pousar ali") end      -- salto: do leao ate o ponto da mira
	end
	if not ok and por then aviso(plr, por) end
end)
DIR.OnServerEvent:Connect(function(plr, x, z, corre, vert)
	local r = reg[plr.UserId]; local s = r and r.s; if not s or s.carona ~= plr or type(x) ~= "number" or type(z) ~= "number" or x ~= x or z ~= z or math.abs(x) > 2 or math.abs(z) > 2 then return end
	local d = V(x, 0, z); s.entrada = { t = os.clock(), dir = d.Magnitude > 1 and d.Unit or d, corre = corre == true, vert = C.mar and (vert == 1 or vert == -1) and vert or 0 }
end)

-- ------------------------------------------------------------------ entrar, sair, relogio
function J.entrou(plr, d)
	local r = { plr = plr, d = d, antes = saiuCom[plr.UserId] }; saiuCom[plr.UserId] = nil; reg[plr.UserId] = r; d.volta = d.volta or 0; cartao(r)
	local function corpo(ch) task.spawn(vigiar, plr, ch); ch:WaitForChild("HumanoidRootPart", 15); task.wait(1.5); if r.d.fora and r.d.bicho and not r.s then for _ = 1, 8 do if plr.Character ~= ch or r.s or reg[plr.UserId] ~= r or trazer(r) then break end; task.wait(3) end end end
	plr.CharacterAdded:Connect(corpo); if plr.Character then task.spawn(corpo, plr.Character) end
end
function J.gravar(plr) local r = reg[plr.UserId]; if r then mudou(r); task.spawn(salvar, r) end end      -- se falhar, fica marcado e tenta de novo (e ao sair)
function J.saiu(plr) local r = reg[plr.UserId]; ult[plr] = nil; if not r then return end; reg[plr.UserId] = nil; local sujo = r.sujo or r.s ~= nil or (r.gravando or 0) > 0; if r.s then if r.s.carona then pcall(soltar, r, "saiu") end; if r.d.bicho then r.d.bicho.vida = vidaDe(r.s) end; local s = r.s; lembrar(r, s); saiuCom[plr.UserId] = r.antes; local a, uid = r.antes, plr.UserId; task.delay(180, function() if saiuCom[uid] == a then saiuCom[uid] = nil end end); r.s = nil; if s.est == "caido" then r.d.bicho.caido = os.time(); r.d.fora = false end; s.m:Destroy() end; if sujo then for _ = 1, 3 do local ok, fez = pcall(Dados.salvar, plr.UserId, r.d); if ok and fez then break end; task.wait(5) end end end
local function segundo(r, dt)
	local plr, d = r.plr, r.d; local hrp = hrpDe(plr); if hrp then if not r.ultP or (r.ultP - hrp.Position).Magnitude > 2 then r.andou = os.clock() end; r.ultP = hrp.Position end
	local uid = plr.UserId; local a = areas[uid]; if a then if not a.m.Parent then areas[uid] = nil elseif not a.nascendo then atualizar(uid); if a.ovo and (d.ovoFim or 0) > 0 and os.time() >= d.ovoFim and hrp and (hrp.Position - a.centro).Magnitude < 45 and not d.bicho then task.spawn(chocar, uid, a, r, hrp) end end end
	local s, b = r.s, d.bicho; if not (s and b) then return end; if not s.m.Parent then r.s = nil; cartao(r) return end
	if s.est == "caido" then if r.caiu and os.clock() - r.caiu > K.caidoSeg then guardar(r) end return end
	if hrp and (hrp.Position - s.c.pos).Magnitude < K.perto and os.clock() - (r.andou or 0) < K.paradoAte then b.bonus = (b.bonus or 0) + K.bonusJunto * dt; r.sujo = true end
	local e, _, S = idadeDe(b); if s.est == "luta" or s.est == "nasce" or s.carona or not s.c:livre() then return end
	if e.chave ~= r.idade then local p, f = s.c.pos, s.c:frente(); tirar(r); local n = criar(r, p, f); if n then n.m:SetAttribute("CresceuEm", workspace:GetServerTimeNow()); RE:FireClient(plr, "cresceu", n.m) end; mudou(r) elseif S > s.S * 1.004 then tamanho(s, math.min(S, s.S * 1.02)) end
end
function J.iniciar(h)
	H = h; task.spawn(function()
		Bi = require(SSS:WaitForChild("Refugio_Biomas")); local function pasta(p) p.ChildAdded:Connect(function(R) task.spawn(montarNinho, R) end); for _, R in ipairs(p:GetChildren()) do task.spawn(montarNinho, R) end end
		local p = workspace:FindFirstChild("Refugios"); if p then pasta(p) else local c; c = workspace.ChildAdded:Connect(function(o) if o.Name == "Refugios" then c:Disconnect(); pasta(o) end end) end
	end)
	donoEv.Event:Connect(ameaca); for _, n in ipairs(Com.AVISOS) do if n ~= ID .. "_DonoAtacado" then task.spawn(function() local e = SS:WaitForChild(n, 60); if e then e.Event:Connect(ameaca) end end) end end
	do local chaves = { "lendario" }; for i, q in ipairs(C.padroes) do table.insert(chaves, i, q[2]) end; local f = RS:FindFirstChild(ID .. "_Retrato") or Instance.new("Folder"); f.Name = ID .. "_Retrato"; f:ClearAllChildren(); for _, q in ipairs(chaves) do local m = Vestir.novo("Adulto", false); m.Name = q; Vestir.cor(m, q); for _, x in ipairs(m:GetDescendants()) do if x:IsA("LuaSourceContainer") or x:IsA("Sound") then x:Destroy() elseif x:IsA("BasePart") then x.Anchored = true end end; m.Parent = f end; for _, q in ipairs(C.padroes) do f:SetAttribute((q[1]:gsub("[^%w]", "")), q[2]) end
		local g = Instance.new("Folder"); g.Name = "Peles"; local P = game:GetService("ServerStorage"):FindFirstChild(C.pacote); if P then for _, x in ipairs(P:GetDescendants()) do if x:IsA("SurfaceAppearance") then local y = x:Clone(); y.Name = x.Parent.Name .. "_" .. x.Name; y.Parent = g end end end; g.Parent = f      -- a tela baixa estas imagens antes, para o animal nao aparecer branco
		f.Parent = RS end
	task.spawn(function() local t0, tS = os.clock(), os.clock(); while true do task.wait(1); local dt = math.min(3, os.clock() - t0); t0 = os.clock(); for _, r in pairs(reg) do local ok, e = pcall(segundo, r, dt); if not ok then warn("[" .. ID .. "Jogador] " .. tostring(e)) end; if r.logo and os.clock() > r.logo then task.spawn(salvar, r) end end; if os.clock() - tS > 15 then tS = os.clock(); for _, r in pairs(reg) do cartao(r) end end end end)
	task.spawn(function() while true do task.wait(120); for _, r in pairs(reg) do if r.sujo then salvar(r) end end end end)
	game:BindToClose(function() local n = 0; for _, r in pairs(reg) do n += 1; task.spawn(function() salvar(r); n -= 1 end) end; local t = os.clock(); while n > 0 and os.clock() - t < 20 do task.wait(0.1) end end)
	Run.Heartbeat:Connect(function(dt)
		dt = math.min(dt, 0.1); local t = os.clock()
		for _, r in pairs(reg) do local s = r.s; if s and s.m.Parent then
			s.fase = (s.fase or 0) + dt; local cada = s.carona and 0.05 or 0.1; if s.fase >= cada then local ok, e = pcall(s.pensar, s, s.fase); s.fase = 0; if not ok and t > (s.tErro or 0) then s.tErro = t + 5; warn("[" .. ID .. "Jogador] " .. tostring(e)) end end
			local ok, e = pcall(s.c.passo, s.c, dt); if not ok and t > (s.tErro or 0) then s.tErro = t + 5; warn("[" .. ID .. "Jogador] " .. tostring(e)) end
		end end
	end)
end
function J.teste(cmd, plr, a, b)                                             -- so no Studio
	local r = reg[plr.UserId]; if not r then return "sem dados" end; local d = r.d
	if cmd == "jInfo" then local s = r.s; return { d = Http:JSONEncode(d), est = s and s.est, sub = s and s.sub, pos = s and s.c.pos, vel = s and s.c.vel, S = s and s.S, preso = s and s.c.preso, m = s and s.m, energia = s and s.energia, emb = s and s.emb, alvo = s and s.alvo and s.alvo.Name, area = areas[plr.UserId] and areas[plr.UserId].centro, nadando = s and s.c.nadando, loco = s and s.c.loco, acao = s and s.c.acao and s.c.acao.nome }
	elseif cmd == "jLimpar" then tirar(r); r.antes = nil; d.ovo = false; d.ovoFim = 0; d.tem = false; d.bicho = nil; d.fora = false; mudou(r); return "ok"
	elseif cmd == "jDar" then local e; for _, x in ipairs(K.estagios) do if x.chave == a then e = x end end; tirar(r); d.ovo = false; d.ovoFim = 0; d.tem = true; d.bicho = { nasc = os.time() - e.desde - (tonumber(b) or 0), bonus = 0, vida = 1, pad = type(b) == "string" and b or nil }; return trazer(r)
	elseif cmd == "jNinho" then local x = workspace:FindFirstChild("Refugio_" .. plr.UserId); if x then x:Destroy() end; areas[plr.UserId] = nil; x = Instance.new("Folder"); x.Name = "Refugio_" .. plr.UserId; x.Parent = workspace; montarNinho(x, a); return "ok"
	elseif cmd == "jOvo" then tirar(r); d.bicho = nil; d.tem = false; d.ovo = true; d.ovoFim = 0; mudou(r); return "ok" elseif cmd == "jFim" then d.ovoFim = os.time() + (a or 1); return "ok" elseif cmd == "jTempo" then d.bicho.nasc -= a; return "ok"
	elseif cmd == "jPele" then d.peles = d.peles or {}; d.peles.lendario = a and true or nil; d.pele = a and b ~= "so_ter" and "lendario" or nil; if r.s then pintar(r, r.s.m) end; mudou(r); return "ok"
	elseif cmd == "jMontar" then task.spawn(montar, r); return "ok" elseif cmd == "jDescer" then task.spawn(descer, r); return "ok" elseif cmd == "jPoder" then return r.s and r.s:poder(a, b) elseif cmd == "jDefender" then return r.s and r.s:defender(a) elseif cmd == "jPor" then r.s:por(a, b) return "ok" elseif cmd == "jPronto" then r.antes = nil; r.s.energia = r.s.eMax; for n in pairs(r.s.rec) do r.s.rec[n] = 0; r.s.m:SetAttribute("Pronto_" .. n, nil) end; return "ok"
	elseif cmd == "jAcao" then return r.s and r.s[a](r.s, b) elseif cmd == "jSaiVolta" then J.saiu(plr); task.wait(tonumber(a) or 0.5); J.entrou(plr, d); return "ok" elseif cmd == "jSalvar" then return salvar(r) elseif cmd == "jGuardar" then return guardar(r) elseif cmd == "jTrazer" then return trazer(r) end
end
return J
end
