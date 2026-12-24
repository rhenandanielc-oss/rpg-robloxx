-- LoboMontaria (ModuleScript filho de ServerScriptService.LoboAncestral_Kit.LoboKit_Servidor) - place isolado
-- Testes-loboancestral, 20/11/2026. Fonte: BLENDER/Criaturas/Lobo_Ancestral_Ref/studio/kit/LoboMontaria.luau.
-- Decisoes do usuario (20/11, DOCS/criaturas/lobo-ancestral.md "Montaria no Studio"): igual ao Crocodilo (E perto da sela
-- monta/desmonta pelo lado em que o jogador esta; WASD pela camera; Shift corre; o lobo vira com peso); poderes montado com
-- as mesmas teclas (o kit valida igual a pe; Mordida/Garra saem andando); cavaleiro igual ao Blender (CavaleiroLobo, M2 r3 e
-- M4 aprovados 10/11); Espaco pula (clipe Salto) so com chao embaixo.
-- AUTORIDADE DO SERVIDOR: o cliente so manda a intencao (direcao no plano + correr ~15 Hz, "pular", "desmontar"); aqui se
-- valida (cavaleiro certo, fase, vetor finito, pacote velho), integra velocidade/giro, acha o chao e move por PivotTo.
-- So o DONO monta o proprio lobo (adulto, sela leve: regra oficial). Numeros em ConfigKitLobo.Montaria [PROPOSTA].
local Players = game:GetService("Players")
local RS = game:GetService("RunService")
local Rep = game:GetService("ReplicatedStorage")
local M = {}

function M.iniciar(H)
	local K, CFG, logc = H.K, H.CFG, H.logc
	local MC = CFG.Montaria
	local modCav = Rep:WaitForChild("LoboAncestral"):WaitForChild("CavaleiroLobo", 5)
	if not modCav then error("sem ReplicatedStorage.LoboAncestral.CavaleiroLobo") end
	local CAV = require(modCav)
	local RAIZ = CFrame.new(MC.raiz)                                     -- osso Raiz (repouso) no espaco do pivo do lobo
	local pasta = Rep.LoboAncestral:FindFirstChild("Montaria") or Instance.new("Folder"); pasta.Name = "Montaria"; pasta.Parent = Rep.LoboAncestral
	local function remoto(nome, classe) local r = pasta:FindFirstChild(nome) or Instance.new(classe); r.Name = nome; r.Parent = pasta; return r end
	local Cmd, Ent = remoto("Comando", "RemoteEvent"), remoto("Entrada", "UnreliableRemoteEvent")

	local function hrpDe(plr) local c = plr and plr.Character; return c and c:FindFirstChild("HumanoidRootPart"), c and c:FindFirstChildOfClass("Humanoid") end
	local function fase(L, f)
		L.mont.fase = f; L.montada = (f ~= "livre")
		L.modelo:SetAttribute("FaseMontaria", f); L.modelo:SetAttribute("Montado", f ~= "livre")
	end
	local function cavQuadro(acao, t)                                    -- CFrame do LowerTorso no espaco do pivo (interpolado)
		local a = CAV.acoes[acao]; local n = a.n
		local x = math.clamp(t * CAV.fps, 0, n - 1); local i = math.floor(x); local u = x - i; local j = math.min(i + 1, n - 1)
		local function p(k) return Vector3.new(a.lt[3 * k + 1], a.lt[3 * k + 2], a.lt[3 * k + 3]) end
		local r = a.r.LowerTorso
		local function q(k) return CFrame.new(0, 0, 0, r[4 * k + 1], r[4 * k + 2], r[4 * k + 3], r[4 * k + 4]) end
		return RAIZ * CFrame.new(p(i):Lerp(p(j), u)) * q(i):Lerp(q(j), u)
	end
	local function hrpParaLT(plr, ltWorld)                               -- HRP tal que o LowerTorso caia em ltWorld
		local c = plr.Character; local root = c and c:FindFirstChild("LowerTorso") and c.LowerTorso:FindFirstChild("Root")
		if root and root:IsA("Motor6D") then return ltWorld * root.C1 * root.C0:Inverse() end
		if root and root.ClassName == "AnimationConstraint" and root.Attachment0 and root.Attachment1 then
			return ltWorld * root.Attachment1.CFrame * root.Attachment0.CFrame:Inverse()
		end
		return ltWorld * CFrame.new(0, 0.8, 0)
	end
	local function marcar(L, acao) L.modelo:SetAttribute("CavAcao", acao); L.modelo:SetAttribute("CavT0", workspace:GetServerTimeNow()) end
	-- r3 (26/11, montaria reprovada: subida contorcida, flutuando, sem balanco, sem salto). O cavaleiro NAO usa mais Seat nem
	-- HRP ancorada movida pelo servidor (replicava aos trancos e brigava com a pose sentada padrao): fica preso ao RootPart do
	-- lobo por uma Weld propria (MontariaSolda) com o Humanoid em PlatformStand. Cada cliente posiciona o cavaleiro
	-- localmente (LoboMontaria_Cliente), no tempo da faixa Montar/Desmontar do lobo e, montado, no dorso ANIMADO calculado
	-- dos clipes que tocam. O servidor so guarda o estado e poe a solda nas poses de referencia (inicio, sentado, chao).
	local AVISO = remoto("Aviso", "RemoteEvent")
	local function avisar(plr, txt) if plr then AVISO:FireClient(plr, txt) end end
	local function solda(L, plr)
		local hrp = plr.Character and plr.Character:FindFirstChild("HumanoidRootPart"); local rp = L.modelo.PrimaryPart
		if not (hrp and rp) then return nil end
		local w = hrp:FindFirstChild("MontariaSolda") or Instance.new("Weld"); w.Name = "MontariaSolda"
		w.Part0 = rp; w.Part1 = hrp; w.C0 = rp.CFrame:Inverse() * hrp.CFrame; w.C1 = CFrame.identity; w.Parent = hrp
		return w
	end
	local function filtroLados(L)
		local p = RaycastParams.new(); p.FilterType = Enum.RaycastFilterType.Exclude; p.RespectCanCollide = true
		local l = {L.modelo}; for _, pl in ipairs(Players:GetPlayers()) do if pl.Character then table.insert(l, pl.Character) end end
		local a = workspace:FindFirstChild("Fauna_LoboAncestral") and workspace.Fauna_LoboAncestral:FindFirstChild("Alvos"); if a then table.insert(l, a) end
		p.FilterDescendantsInstances = l; return p
	end
	-- lado seguro para subir/descer: chao firme no ponto de apoio (desnivel <= MC.desnivel_lado) e nada entre o flanco e ele
	local function ladoLivre(L, lado)
		local piv = L.modelo:GetPivot()
		if L.nadando then return false, "nadando" end                                            -- 10/12: na agua funda nao monta
		local p = (piv * CFrame.new(lado == "E" and -5.4 or 5.4, 0, -1)).Position
		local y0, y1 = K.chaoY(L, piv.Position), K.chaoY(L, p)
		if not y1 then return false, "sem chao" end
		if y0 and math.abs(y1 - y0) > MC.desnivel_lado then return false, string.format("desnivel %.1f", y1 - y0) end
		local a = (piv * CFrame.new(0, 3, -1)).Position; local b = Vector3.new(p.X, y1 + 3, p.Z)
		local hit = workspace:Raycast(a, b - a, filtroLados(L))
		if hit then return false, "obstaculo (" .. hit.Instance.Name .. ")" end
		return true
	end
	-- pose final da descida, de pe no chao REAL (o mesmo calculo roda no cliente: sem salto de posicao ao soltar)
	local function poseChao(L, plr, acao)
		local hrp, hum = hrpDe(plr)
		local cf = hrpParaLT(plr, L.modelo:GetPivot() * cavQuadro(acao, CAV.acoes[acao].dur))
		local y = K.chaoY(L, cf.Position)
		local _, ry = cf:ToOrientation()
		local alt = (hum and hum.HipHeight or 2) + (hrp and hrp.Size.Y / 2 or 1)
		return CFrame.new(cf.X, y and (y + alt) or cf.Y, cf.Z) * CFrame.Angles(0, ry, 0)
	end
	local function sentadoServidor(L, plr, w)                            -- referencia do servidor (o cliente acompanha o dorso)
		local rp = L.modelo.PrimaryPart
		if w and rp then w.C0 = rp.CFrame:Inverse() * hrpParaLT(plr, L.modelo:GetPivot() * CFrame.new(0, MC.cavaleiro_dy or 0, 0) * cavQuadro("Sentado", 0)) end
	end
	local function soltar(plr, cf)
		local hrp, hum = hrpDe(plr)
		local w = hrp and hrp:FindFirstChild("MontariaSolda"); if w then w:Destroy() end
		if hrp then hrp.Anchored = false; if cf then hrp.CFrame = cf end; hrp.AssemblyLinearVelocity = Vector3.zero end
		if hum then hum.PlatformStand = false; hum.Sit = false end
	end
	local function liberar(L, seat)
		L.mont.plr = nil; L.mont.dir = nil; L.mont.v = 0; L.mont.descerGolpe = nil; fase(L, "livre")
		L.modelo:SetAttribute("CavaleiroUserId", nil); L.modelo:SetAttribute("CavAcao", nil)
		L.seguindo = false; H.pararCurvas(L, 0.2)
		if seat and seat:FindFirstChildOfClass("ProximityPrompt") then seat:FindFirstChildOfClass("ProximityPrompt").Enabled = true end
	end

	local GOLPE_MOVE = {Investida = true, SaltoPredatorio = true, Mordida = true, Garra = true}
	local function desmontar(L, motivo, imediato)
		local mt = L.mont
		if mt.fase ~= "montado" and mt.fase ~= "subindo" then return end
		local plr = mt.plr
		local hrp, hum = hrpDe(plr)
		local seat = L.modelo:FindFirstChild("Assento_Sela", true)
		if imediato or not (hrp and hum and hum.Health > 0) or not H.vivo(L) then
			mt.tok = (mt.tok or 0) + 1
			logc("MONTARIA", L, string.format("DESMONTAR imediato (%s): %s", motivo, plr and plr.Name or "?"))
			local cf = hrp and (CFrame.new(hrp.Position + Vector3.new(0, 1, 0)) * CFrame.Angles(0, select(2, hrp.CFrame:ToOrientation()), 0)) or nil
			soltar(plr, cf)
			if L.estado == "Montaria" then L.estado = "Livre" end
			liberar(L, seat); if H.vivo(L) and L.estado == "Livre" then L.C.base("Repouso", 0.2) end; return
		end
		if mt.fase ~= "montado" then return end                              -- subindo: termina a subida antes
		if mt.pulo then mt.descerDepois = motivo; return end                   -- r5: no ar, desce depois de pousar
		if GOLPE_MOVE[L.estado] then mt.descerGolpe = motivo; return end       -- 24/12 revisao: no meio do golpe, desce assim que ele acabar (antes o lobo corria com o cavaleiro descendo)
		local lado = mt.lado or "E"
		local ok, por = ladoLivre(L, lado)
		if not ok then
			local outro = (lado == "E") and "D" or "E"
			local ok2 = ladoLivre(L, outro)
			if not ok2 then avisar(plr, "Sem espaço para descer aqui"); logc("MONTARIA", L, "DESCER recusado: os dois lados bloqueados (" .. tostring(por) .. ")"); return end
			logc("MONTARIA", L, "DESCER pelo lado " .. outro .. " (lado " .. lado .. ": " .. tostring(por) .. ")"); lado = outro
		end
		mt.tok = (mt.tok or 0) + 1; local tok = mt.tok
		mt.lado = lado
		logc("MONTARIA", L, string.format("DESMONTAR (%s): %s pelo lado %s", motivo, plr.Name, lado))
		fase(L, "descendo"); L.estado = "Montaria"; mt.v = 0; L.seguindo = false; H.pararCurvas(L, 0.15)
		local acao = "Desmontar_" .. lado
		L.C.base("Repouso", 0.15); L.C.acao(acao, 0.15); marcar(L, acao)
		task.delay(CAV.acoes[acao].dur, function()
			if mt.tok ~= tok then return end
			soltar(plr, poseChao(L, plr, acao))
			if L.estado == "Montaria" then L.estado = "Livre" end
			liberar(L, seat)
			logc("MONTARIA", L, string.format("DESMONTADO: %s no chao do lado %s", plr.Name, lado))
		end)
	end

	local function montar(L, plr)
		local mt = L.mont
		if plr ~= L.dono then logc("MONTARIA", L, "MONTAR recusado (" .. plr.Name .. "): nao e o dono"); return end
		if mt.fase ~= "livre" then logc("MONTARIA", L, "MONTAR recusado: fase " .. mt.fase); return end
		if L.modelo:GetAttribute("PodeMontar") == false then avisar(plr, "O lobo ainda é novo para montar"); logc("MONTARIA", L, "MONTAR recusado: idade"); return end   -- 20/12 (oficial: so desde o Adulto)
		if L.modelo:GetAttribute("Nadando") then avisar(plr, "O lobo está nadando"); logc("MONTARIA", L, "MONTAR recusado: nadando"); return end   -- 11/12: vale tambem pelo menu
		if L.ia and L.ia.descanso then L.ia.levanta = true; L.ia.proxima = 0; avisar(plr, "O lobo está se levantando"); return end   -- 10/12
		if L.ia and L.ia.defesa then K.IA2.encerrarDefesa(L, "o dono montou") end
		if not H.vivo(L) or L.estado ~= "Livre" or L.dashando or L.modelo:GetAttribute("Caido") then
			avisar(plr, "O lobo está ocupado"); logc("MONTARIA", L, "MONTAR recusado: lobo ocupado (" .. tostring(L.estado) .. ")"); return end
		local hrp, hum = hrpDe(plr); local seat = L.modelo:FindFirstChild("Assento_Sela", true)
		if not (hrp and hum and hum.Health > 0 and seat) then return end
		local d = (hrp.Position - seat.Position).Magnitude
		if d > MC.raio + 2 then avisar(plr, "Chegue mais perto do lobo"); logc("MONTARIA", L, string.format("MONTAR recusado: longe (%.1f)", d)); return end
		if hum.Sit or hum.SeatPart then logc("MONTARIA", L, "MONTAR recusado: ja sentado"); return end
		local xl = L.modelo:GetPivot():PointToObjectSpace(hrp.Position).X
		local lado = (xl < 0) and "E" or "D"                               -- E = -X local (frente -Z; medido no export)
		local ok, por = ladoLivre(L, lado)
		if not ok then avisar(plr, "Sem espaço para subir por este lado"); logc("MONTARIA", L, "MONTAR recusado: lado " .. lado .. " " .. tostring(por)); return end
		mt.plr = plr; mt.lado = lado; mt.v = 0; mt.dir = nil; mt.correr = false; mt.passo = false; mt.w = 0; mt.roll = 0; mt.pc = 0; mt.partidaAte = nil; mt.freadaAte = nil; mt.pulo = nil; mt.descerDepois = nil; mt.tIn = 0
		local chao = K.chaoY(L, L.modelo:GetPivot().Position); mt.alturaPiv = chao and (L.modelo:GetPivot().Position.Y - chao) or nil
		mt.tok = (mt.tok or 0) + 1; local tok = mt.tok
		seat:FindFirstChildOfClass("ProximityPrompt").Enabled = false
		fase(L, "subindo"); L.estado = "Montaria"; L.seguindo = false; H.pararCurvas(L, 0.15)
		hum.PlatformStand = true
		local w = solda(L, plr)
		L.modelo:SetAttribute("CavaleiroUserId", plr.UserId)
		local acao = "Montar_" .. lado
		logc("MONTARIA", L, string.format("MONTAR: %s pelo lado %s (x local %.1f, a %.1f da sela)", plr.Name, lado, xl, d))
		L.C.base("Repouso", 0.15); L.C.acao(acao, 0.15); marcar(L, acao)
		task.delay(CAV.acoes[acao].dur, function()
			if mt.tok ~= tok then return end
			if not (hum.Parent and hum.Health > 0) then desmontar(L, "morreu_subindo", true); return end
			sentadoServidor(L, plr, w); mt.sentouEm = os.clock()
			if L.estado == "Montaria" then L.estado = "Livre" end
			fase(L, "montado"); marcar(L, "Sentado"); L.C.base("Repouso", 0.25)
			logc("MONTARIA", L, string.format("MONTADO: %s na sela (lado %s)", plr.Name, lado))
		end)
	end

	-- r5 (27/11, pulo comum montado pelo Espaco): o pulo agora e uma FASE PROPRIA da locomocao (passoPulo, mais abaixo):
	-- preparo/freio -> impulso -> voo com arco REAL do pivo -> aterrissagem com freio -> recuperacao -> marcha so com comando.
	-- Medido antes (Play, 27/11): pivo nao subia (so a malha, pes +2,4), velocidade igual no ar e no apoio (pes deslizando) e a
	-- marcha continuava tocando por baixo do Salto e voltava sozinha (Trote ciclando com o lobo parado por 1,0 s).
	local SALTO = {Impulso = 0.3, Decolagem = 0.42, Aterrissagem = 0.9, Recuperado = 1.45}       -- marcadores do clipe (s, ritmo 1)
	do
		local okAd, Ad = pcall(require, Rep.LoboAncestral:FindFirstChild("AdaptadorLobo"))
		local okC, c = pcall(function() return Ad.clipe(MC.pulo_clipe) end)
		if okAd and okC and c then for _, mk in ipairs(c.marcadores) do if SALTO[mk.nome] then SALTO[mk.nome] = mk.t end end end
	end
	local function pular(L, plr)
		local mt = L.mont
		if plr ~= mt.plr or mt.fase ~= "montado" then return end
		if L.estado ~= "Livre" or L.dashando or L.virando or (L.basicoAte and os.clock() < L.basicoAte) then return end
		if mt.pulo then return end                                                              -- um pulo por vez
		-- r6 (27/11, usuario: "novo toque apos recuperar"): o toque so vale com o lobo recuperado. Com direcao depois do pouso,
		-- espera a passada voltar (v >= 85% da velocidade antes do pulo) ou o lobo parar; toques no meio sao IGNORADOS (nao ficam
		-- guardados). Segurar Espaco nao repete: o cliente so manda "pular" no InputBegan (um por toque).
		local pp = mt.posPulo
		if pp then
			local v = mt.v or 0
			if v >= 0.5 and v < pp.alvo * 0.85 and os.clock() < pp.ate then
				if not pp.avisou then pp.avisou = true; logc("MONTARIA", L, string.format("PULO ignorado: recuperando (v %.1f de %.1f)", v, pp.alvo)) end
				return
			end
			mt.posPulo = nil
		end
		if mt.bote and os.clock() < mt.bote.ate then return end
		local piv = L.modelo:GetPivot().Position; local ch = K.chaoY(L, piv)
		if not ch or (mt.alturaPiv and piv.Y - ch > mt.alturaPiv + 0.6) then logc("MONTARIA", L, "PULO recusado: sem chao embaixo"); return end
		local corrida = (mt.v or 0) > MC.vel_trote * L.velMult * 1.2
		local tOff = corrida and MC.pulo_preparo_corrida or 0                                   -- correndo: preparo mais curto
		mt.pulo = {t0 = os.clock(), tOff = tOff, v0 = mt.v or 0, corrida = corrida, yBase = ch}
		mt.partidaAte = nil; mt.freadaAte = nil
		-- em movimento o Salto entra aos poucos por cima da marcha (os pes seguem passando enquanto o corpo freia) e a marcha sai
		-- por baixo no IMPULSO (passoPulo); parado entra direto. A marcha nao cicla no ar nem volta sozinha no fim do clipe.
		local andando = (mt.v or 0) > 1
		mt.pulo.trocarBase = andando
		local f = L.C.acao(MC.pulo_clipe, andando and MC.pulo_fade_mov or 0.1, MC.pulo_vel)
		if f and tOff > 0 then f.TimePosition = tOff end
		if not andando then H.pararCurvas(L, 0.2); L.C.base("Repouso", 0.25); mt.anim = "Repouso" end
		logc("MONTARIA", L, string.format("PULO montado (v %.1f%s)", mt.v or 0, corrida and ", correndo" or ""))
	end

	-- locomocao montada. r4 (26/11, usuario: "o lobo pode ser menos duro de se movimentar"; velocidades mantidas):
	--  * giro com ACELERACAO angular (MC.giro_alfa) e proporcional ao erro (MC.giro_ganho): comeca e termina macio, sem o
	--    liga/desliga de taxa constante (medido 8843 graus/s2 na r3); taxas maiores (parado/trote/corrida/passo);
	--  * corpo inclina para dentro da curva no trote/corrida (inclinacao fisica atan(v*w/g) x MC.inclina_fator, ate MC.inclina_max),
	--    em volta de um ponto a MC.inclina_altura do pivo (o cavaleiro vai junto: esta soldado ao RootPart);
	--  * PASSO (Andar) montado: Ctrl alterna (botao "Passo" no celular); vira com as curvas AndarCurvaE/D (mistura reta+curva,
	--    centro O 2,196 a frente, igual ao lobo a pe);
	--  * parado com a direcao para tras (> MC.virar_ang): VirarE/D no lugar (patas giram junto), acelerado MC.virar_vel;
	--  * Partida (parado -> trote) e Freada (trote/corrida -> parado) acelerados, com a rampa de velocidade casada ao clipe.
	-- Numeros [PROPOSTA].
	local function difAng(a, b) local d = (b - a) % (2 * math.pi); if d > math.pi then d -= 2 * math.pi end; return d end
	local O_CURVA = CFrame.new(0, 0, -2.196)                                   -- centro das curvas do Andar (= kit a pe e Blender)
	local function semInclinar(cf)                                             -- tira a inclinacao lateral posta no quadro anterior
		local _, _, rz = cf:ToEulerAnglesYXZ()
		if math.abs(rz) < 1e-5 then return cf end
		local O = CFrame.new(0, MC.inclina_altura, 0)
		return cf * O * CFrame.Angles(0, 0, -rz) * O:Inverse()
	end
	-- r5: distancia do pivo ao focinho (caixa do modelo). A locomocao so olhava o chao SOB O PIVO e o focinho entrava ~7 studs na
	-- parede (medido 27/11); agora tambem confere o chao a frente do corpo.
	local function frenteDe(L)
		if not L.mont.frente then
			local piv = L.modelo:GetPivot(); local cfb, sz = L.modelo:GetBoundingBox()
			L.mont.frente = math.max(1, (cfb.Position - piv.Position):Dot(piv.LookVector) + sz.Z / 2)
		end
		return L.mont.frente
	end
	local function durAcao(L, nome, vel) local f = L.C.faixas and L.C.faixas[nome]; local len = (f and f.Length > 0) and f.Length or 1.37; return len / vel end
	-- r5: fases do pulo (tempo no relogio do clipe Salto). Devolve true enquanto o pulo controla o lobo.
	local function passoPulo(L, dt, dir)
		local mt = L.mont; local p = mt.pulo
		p.tc = (p.tc or p.tOff) + dt * (p.ritmo or MC.pulo_vel)                  -- r6: relogio acumulado (o ritmo muda na batida)
		local tc = p.tc
		local trote = MC.vel_trote * L.velMult
		-- saida: correndo com comando sai logo depois da compressao; com comando no trote/passo um pouco depois; sem comando so
		-- quando o clipe termina a recuperacao (e fica em Repouso)
		local saida = (dir and p.corrida) and MC.pulo_saida_corrida or (dir and MC.pulo_saida_marcha or SALTO.Recuperado)
		if tc >= saida then
			mt.pulo = nil
			local f = L.C.faixas[MC.pulo_clipe]; if f and f.IsPlaying then f:Stop(MC.pulo_saida_fade) end
			mt.anim = nil; mt.w = 0
			mt.posPulo = dir and {alvo = math.max(p.v0, MC.pulo_vmin), ate = os.clock() + MC.pulo_recupera_max} or nil
			logc("MONTARIA", L, string.format("PULO fim (t %.2f, v %.1f, %s%s)", tc, mt.v, dir and "com comando" or "sem comando", p.batida and ", bateu" or ""))
			if mt.descerDepois then local mot = mt.descerDepois; mt.descerDepois = nil; task.defer(desmontar, L, mot, false) end
			return false
		end
		local cf = semInclinar(L.modelo:GetPivot()); local pos = cf.Position
		local _, yaw = cf:ToOrientation()
		-- velocidade horizontal por fase
		if tc >= SALTO.Impulso and not p.vVoo then                                     -- no impulso decide o avanco no ar
			p.vVoo = dir and math.max(p.v0 * MC.pulo_avanco, MC.pulo_vmin) or p.v0 * MC.pulo_avanco * 0.5
		end
		local alvoV, tau
		if tc < SALTO.Impulso then alvoV, tau = p.v0 * MC.pulo_freio, 0.12                   -- preparo: freia e agacha
		elseif tc < SALTO.Aterrissagem then alvoV, tau = p.vVoo, 0.06                      -- impulso e voo: mantem o avanco
		elseif tc < SALTO.Aterrissagem + 0.22 then alvoV, tau = p.vVoo * MC.pulo_pouso, 0.045 -- aterrissagem: o apoio freia
		else alvoV, tau = (dir and p.corrida) and p.vVoo * MC.pulo_pouso or 0, 0.1 end      -- recuperacao
		mt.v = mt.v + (alvoV - mt.v) * math.min(1, dt / tau)
		if p.trocarBase then
			if tc >= SALTO.Impulso then
				p.trocarBase = false; H.pararCurvas(L, 0.15); L.C.base("Repouso", 0.15); mt.anim = "Repouso"
			else                                                                             -- preparo: passada acompanha o freio
				local nb = L.C.baseNome; local vb = nb and ({Andar = MC.vel_andar, Trote = MC.vel_trote, Corrida = MC.vel_corrida})[nb]
				local fb = vb and L.C.faixas[nb]; if fb then fb:AdjustSpeed(math.clamp(mt.v / vb, 0.3, 1.4)) end
			end
		end
		-- giro no ar e no apoio: bem menor (so corrige a direcao)
		local erro = dir and difAng(yaw, math.atan2(-dir.X, -dir.Z)) or 0
		local wAlvo = dir and math.clamp(erro * MC.giro_ganho, -math.rad(MC.pulo_giro), math.rad(MC.pulo_giro)) or 0
		local alfa = math.rad(MC.giro_alfa)
		mt.w = (mt.w or 0) + math.clamp(wAlvo - (mt.w or 0), -alfa * dt, alfa * dt)
		local rot = CFrame.Angles(0, yaw + mt.w * dt, 0)
		local novo = pos + rot.LookVector * mt.v * dt
		-- arco REAL do pivo entre a decolagem e o pouso (o clipe soma o agachar/estender por cima)
		local u = math.clamp((tc - SALTO.Decolagem) / (SALTO.Aterrissagem - SALTO.Decolagem), 0, 1)
		local arco = MC.pulo_altura * (p.escala or 1) * 4 * u * (1 - u)
		if p.batida then                                                                   -- r6: depois da batida cai com gravidade
			local b = p.batida
			b.vy -= MC.pulo_gravidade * dt; b.h = math.max(0, b.h + b.vy * dt); arco = b.h
			if b.h <= 0 and not b.tocou then                                               -- tocou: clipe no contato, ritmo normal
				b.tocou = true; p.ritmo = nil
				if p.tc < SALTO.Aterrissagem then p.tc = SALTO.Aterrissagem; tc = p.tc end
				local f = L.C.faixas[MC.pulo_clipe]; if f and f.IsPlaying then f.TimePosition = tc; f:AdjustSpeed(MC.pulo_vel) end
			end
		end
		local alt = mt.alturaPiv or 0
		local ch = K.chaoY(L, novo)
		-- parede/obstaculo: no ar passa por cima do que estiver abaixo do corpo (arco + degrau); mais alto, bate e cai no lugar
		local chF = K.chaoY(L, novo + rot.LookVector * frenteDe(L))
		local folga = MC.degrau_max + arco + MC.pulo_folga_clipe * 4 * u * (1 - u)      -- + patas recolhidas pelo clipe no ar
		local beira = mt.v > 0.05 and K.agua.beira(L, pos, novo, rot.LookVector)   -- 10/12: montado nao entra na funda
		if mt.v > 0.05 and (beira or not ch or ch - p.yBase > folga or (chF and chF - p.yBase > folga)) then
			novo = pos; mt.v = 0; p.vVoo = 0; ch = K.chaoY(L, pos)
			-- r6 (27/11): antes o arco seguia com o avanco travado e o lobo "subia a parede" encostado (~0,6 s no ar parado).
			-- Agora: no ar perde a subida e cai com gravidade; o clipe acelera ate o contato para chegar junto com o chao.
			-- Ainda no chao (preparo/impulso): vira um pulinho no lugar (arco reduzido).
			if not p.batida and tc < SALTO.Aterrissagem then
				if tc < SALTO.Decolagem then p.escala = MC.pulo_parede_escala
				else
					p.batida = {h = arco, vy = 0}
					local tq = math.sqrt(2 * math.max(arco, 0.01) / MC.pulo_gravidade)
					p.ritmo = math.clamp((SALTO.Aterrissagem - tc) / tq, MC.pulo_vel, MC.pulo_vel * 4)
					local f = L.C.faixas[MC.pulo_clipe]; if f and f.IsPlaying then f:AdjustSpeed(p.ritmo) end
					logc("MONTARIA", L, string.format("PULO bateu no ar (t %.2f, altura %.2f, queda %.2f s)", tc, arco, tq))
				end
			end
		end
		if ch then p.yBase = p.yBase + math.clamp(ch - p.yBase, -MC.pulo_queda_s * dt, MC.pulo_queda_s * dt) end
		local y = p.yBase + alt + arco
		if ch then y = math.max(y, ch + alt) end                                            -- nunca dentro do chao
		mt.roll = (mt.roll or 0) * math.max(0, 1 - dt * 6)
		local O = CFrame.new(0, MC.inclina_altura, 0)
		L.modelo:PivotTo(CFrame.new(novo.X, y, novo.Z) * rot * O * CFrame.Angles(0, 0, mt.roll) * O:Inverse())
		L.seguindo = false
		return true
	end
	local function passo(L, dt)
		local mt = L.mont
		local hrp, hum = hrpDe(mt.plr)
		if not (hrp and hum and hum.Health > 0) or not H.vivo(L) then desmontar(L, "cavaleiro_ou_lobo_invalido", true); return end
		if not hrp:FindFirstChild("MontariaSolda") and os.clock() - (mt.sentouEm or 0) > 0.6 then desmontar(L, "solda_perdida", true); return end
		if mt.bote and os.clock() < mt.bote.ate then mt.w = 0; return end          -- 24/11: o BOTE move o lobo
		if L.estado ~= "Livre" or L.dashando or L.ordemFin then mt.v = 0; mt.w = 0; mt.pulo = nil; L.seguindo = false; return end   -- habilidade/queda: o kit move o lobo (cancela o pulo)
		if mt.descerGolpe then local mo = mt.descerGolpe; mt.descerGolpe = nil; desmontar(L, mo, false); return end   -- 24/12 revisao: pediu para descer durante o golpe
		if L.virando then mt.v = 0; mt.w = 0; return end                            -- VirarE/D no lugar em curso
		local agora = os.clock()
		local dir = mt.dir
		if agora - (mt.tIn or 0) > MC.timeout then dir = nil end
		if mt.pulo and passoPulo(L, dt, dir) then return end                        -- r5: pulo em fases
		local cf = semInclinar(L.modelo:GetPivot()); local pos = cf.Position
		local modo = (not dir) and "parado" or (mt.correr and "Corrida" or (mt.passo and "Andar" or "Trote"))
		local vAlvo = (({Andar = MC.vel_andar, Trote = MC.vel_trote, Corrida = MC.vel_corrida})[modo] or 0) * L.velMult
		local trote = MC.vel_trote * L.velMult
		local _, yaw = cf:ToOrientation()
		local erro = dir and difAng(yaw, math.atan2(-dir.X, -dir.Z)) or 0
		local pulando = false                                                         -- r5: o pulo tem fase propria (passoPulo)
		-- meia-volta parado: VirarE/D no lugar (90 graus por vez) e depois segue
		if dir and not pulando and mt.v < 0.4 and math.abs(erro) > math.rad(MC.virar_ang) and H.virarNoLugar
			and (K.agua.funda(L, pos) or not K.agua.funda(L, (cf * O_CURVA * CFrame.Angles(0, erro > 0 and math.pi / 2 or -math.pi / 2, 0) * O_CURVA:Inverse()).Position)) then   -- 10/12: o giro nao joga o pivo na agua funda
			mt.w = 0; mt.anim = nil; mt.partidaAte = nil; H.pararCurvas(L, 0.15)
			L.modelo:PivotTo(cf); mt.roll = 0
			H.virarNoLugar(L, erro > 0 and 1 or -1, MC.virar_vel)
			logc("MONTARIA", L, string.format("VIRAR no lugar (%s, erro %.0f graus)", erro > 0 and "E" or "D", math.deg(erro)))
			return
		end
		-- Partida / Freada (acoes por cima da base; a velocidade acompanha o clipe acelerado)
		if not pulando and (modo == "Trote" or modo == "Corrida") and mt.v < 0.5 and not mt.partidaAte then
			mt.partidaDur = durAcao(L, "Partida", MC.partida_vel); mt.partidaAte = agora + mt.partidaDur; mt.freadaAte = nil
			L.C.acao("Partida", 0.12, MC.partida_vel)
		end
		if mt.partidaAte and (agora > mt.partidaAte or modo == "parado" or modo == "Andar") then
			if agora <= mt.partidaAte then local f = L.C.faixas.Partida; if f then f:Stop(0.15) end end
			mt.partidaAte = nil
		end
		if not pulando and modo == "parado" and mt.v >= trote * 0.8 and not mt.freadaAte then
			local d = durAcao(L, "Freada", MC.freada_vel); mt.freadaAte = agora + d; mt.freadaTaxa = mt.v / d
			L.C.acao("Freada", 0.12, MC.freada_vel)
		end
		if mt.freadaAte and (agora > mt.freadaAte or modo ~= "parado") then
			if agora <= mt.freadaAte then local f = L.C.faixas.Freada; if f then f:Stop(0.15) end end
			mt.freadaAte = nil
		end
		local ac
		if mt.partidaAte and mt.v < trote then ac = trote / mt.partidaDur
		elseif mt.freadaAte then ac = mt.freadaTaxa
		else ac = (vAlvo > mt.v) and MC.acel or MC.frear end
		mt.v = mt.v + math.clamp(vAlvo - mt.v, -ac * dt, ac * dt)
		-- giro: no passo pelas curvas do clipe; no resto com aceleracao angular
		local passoCurva = modo == "Andar" and mt.v > 0.2 and mt.v <= MC.vel_andar * 1.3 * L.velMult
		if passoCurva then
			local gc = math.rad(MC.giro_andar)
			local alvoPc = math.clamp(1.6 * erro / gc, -1, 1)
			mt.pc = (mt.pc or 0) + math.clamp(alvoPc - (mt.pc or 0), -3 * dt, 3 * dt)
			mt.w = mt.pc * gc
		else
			mt.pc = 0
			local taxa = math.rad(mt.v > trote * 1.2 and MC.giro_corrida or (mt.v > 0.5 and MC.giro_trote or MC.giro_parado))
			local wAlvo = dir and math.clamp(erro * MC.giro_ganho, -taxa, taxa) or 0
			local alfa = math.rad(MC.giro_alfa)
			mt.w = (mt.w or 0) + math.clamp(wAlvo - (mt.w or 0), -alfa * dt, alfa * dt)
		end
		local giro = mt.w * dt
		if dir and giro * erro > 0 and math.abs(giro) > math.abs(erro) then giro = erro end   -- nunca passa do alvo
		-- deslocamento
		local novoCf
		if passoCurva then
			local fr = cf.LookVector
			novoCf = (cf + Vector3.new(fr.X, 0, fr.Z) * mt.v * dt) * O_CURVA * CFrame.Angles(0, giro, 0) * O_CURVA:Inverse()
		else
			local rot = CFrame.Angles(0, yaw + giro, 0)
			novoCf = CFrame.new(pos + rot.LookVector * mt.v * dt) * rot
		end
		local novo = novoCf.Position
		local ch = K.chaoY(L, novo); local ch0 = K.chaoY(L, pos)
		local alt = mt.alturaPiv or 0
		local y = pos.Y
		if mt.v <= 0.05 and (novo - pos).Magnitude > 0.005 and K.agua.funda(L, novo) and not K.agua.funda(L, pos) then novo = pos; ch = ch0 end   -- girar parado na beira
		if mt.v > 0.05 then
			local chF = K.chaoY(L, novo + novoCf.LookVector * frenteDe(L))                    -- r5: parede a frente do focinho
			-- 10/12 (decisao do usuario): montado para na beira da agua funda (so barra o passo que ENTRA; de dentro, sai)
			local beira = K.agua.beira(L, pos, novo, novoCf.LookVector)
			if beira or not ch or (ch0 and ch - ch0 > MC.degrau_max) or (chF and ch0 and chF - ch0 > MC.degrau_max) then novo = pos; mt.v = 0; ch = ch0 end   -- parede/sem chao: para
		end
		if ch and mt.alturaPiv and not pulando then
			local yAlvo = ch + alt; y = pos.Y + math.clamp(yAlvo - pos.Y, -MC.subida_s * dt, MC.subida_s * dt)
		end
		local _, yawN = novoCf:ToOrientation()
		-- inclinacao para dentro da curva (trote/corrida)
		local rollAlvo = 0
		if mt.v > MC.vel_andar * 1.5 and not pulando then
			rollAlvo = math.clamp(math.atan(mt.v * mt.w / workspace.Gravity) * MC.inclina_fator, -math.rad(MC.inclina_max), math.rad(MC.inclina_max))
		end
		mt.roll = (mt.roll or 0) + (rollAlvo - (mt.roll or 0)) * math.min(1, dt * 6)
		-- 23/12 lote "Alcateia contra quem esta montado": montado NAO entra em outro lobo (regra "nada entra em nada"). Antes o passo
		-- montado so olhava chao/parede e o lobo do jogador atravessava os selvagens. Passo que deixa a silhueta (anca->focinho, a
		-- mesma da IA) abaixo do piso E pior que antes: desliza ao longo do outro; sem saida, fica no lugar e perde a velocidade
		if K.IA2 and K.IA2.folgaCapsulas and (novo - pos).Magnitude > 0.005 then
			local piso, eA = K.IA2.pisoCorpo(), L.esc or 1
			local cfA = CFrame.new(pos) * CFrame.Angles(0, yaw, 0)
			for m, x in pairs(K.lobos) do
				if x ~= L and m.Parent and not m:GetAttribute("Caido") then
					local cB, eB = m:GetPivot(), x.esc or 1
					local fA = K.IA2.folgaCapsulas(cfA, cB, eA, eB)
					local fN = K.IA2.folgaCapsulas(CFrame.new(novo) * CFrame.Angles(0, yawN, 0), cB, eA, eB)
					if fN < piso and fN < fA then
						local sep = Vector3.new(pos.X - cB.Position.X, 0, pos.Z - cB.Position.Z)
						local d = Vector3.new(novo.X - pos.X, 0, novo.Z - pos.Z)
						if sep.Magnitude > 0.1 then sep = sep.Unit; d = d - sep * math.min(0, d:Dot(sep)) end
						local tenta = Vector3.new(pos.X + d.X, novo.Y, pos.Z + d.Z)
						if K.IA2.folgaCapsulas(CFrame.new(tenta) * CFrame.Angles(0, yawN, 0), cB, eA, eB) >= math.min(fA, piso) then novo = tenta
						else novo = Vector3.new(pos.X, novo.Y, pos.Z) end
						mt.v = math.min(mt.v, MC.vel_andar)
						if not mt.logCorpo or os.clock() - mt.logCorpo > 2 then mt.logCorpo = os.clock(); logc("MONTARIA", L, string.format("montado encostou em %s (folga %.2f): desliza/para, sem entrar", m.Name, fN)) end
					end
				end
			end
		end
		local O = CFrame.new(0, MC.inclina_altura, 0)
		L.modelo:PivotTo(CFrame.new(novo.X, y, novo.Z) * CFrame.Angles(0, yawN, 0) * O * CFrame.Angles(0, 0, mt.roll) * O:Inverse())
		-- animacao (patas casadas com a velocidade do clipe)
		local andando = mt.v > 0.4
		L.seguindo = andando                                   -- basicos saem ANDANDO (clipe parcial) quando o lobo anda
		if pulando then return end
		if not andando then
			if mt.anim ~= "Repouso" then if mt.anim == "Andar" then H.pararCurvas(L, 0.25) end; mt.anim = "Repouso"; L.C.base("Repouso", 0.3) end
		elseif modo == "Andar" and mt.v <= MC.vel_andar * 1.3 * L.velMult then
			if mt.anim ~= "Andar" then mt.anim = "Andar"; L.C.base("Andar", 0.25, L.velMult) end
			local f = L.C.faixas and L.C.faixas.Andar; if f then f:AdjustSpeed(math.clamp(mt.v / MC.vel_andar, 0.4, 1.4)) end
			if H.misturarCurva then H.misturarCurva(L, mt.pc or 0) end
		elseif mt.v > trote * 1.2 then
			if mt.anim == "Andar" then H.pararCurvas(L, 0.2) end
			if mt.anim ~= "Corrida" then mt.anim = "Corrida"; L.C.base("Corrida", 0.25, L.velMult) end
			local f = L.C.faixas and L.C.faixas.Corrida; if f then f:AdjustSpeed(math.clamp(mt.v / MC.vel_corrida, 0.4, 1.4)) end
		else
			if mt.anim == "Andar" then H.pararCurvas(L, 0.2) end
			if mt.anim ~= "Trote" then mt.anim = "Trote"; L.C.base("Trote", 0.25, L.velMult) end
			local f = L.C.faixas and L.C.faixas.Trote; if f then f:AdjustSpeed(math.clamp(mt.v / MC.vel_trote, 0.4, 1.4)) end
		end
	end

	-- 24/11 BOTE montado (usuario: "faltou a mordida"): Mordida/Garra so acertam com CONTATO real da boca/pata (<= 1,0 da
	-- superficie do corpo), o que montado e trotando quase nunca acontecia. Ao pedir V/B montado, se ha alvo permitido a
	-- frente (cone MC.assist_cone) e ate alcance + MC.assist_extra, o lobo VIRA para ele e AVANCA ate a boca/pata encostar,
	-- durante MC.assist_tempo (antes do marcador de contato do clipe). O dano continua decidido pelo kit (contato real).
	local ASSIST = {Mordida = true, Garra = true}
	local function pontosDe(L, acao) return (acao == "Garra") and H.patas(L) or {K.boca(L)} end
	local function mirar(L, acao)
		local c = CFG.Basico[acao]; if not c then return end
		local cf = L.modelo:GetPivot(); local fr = Vector3.new(cf.LookVector.X, 0, cf.LookVector.Z).Unit
		local melhor, md
		for _, a in ipairs(H.candidatos(L, c.alcance + MC.assist_extra + 25)) do
			if a ~= L.modelo and H.alvoPermitido(L, a) and not (L.mont.plr and L.mont.plr.Character == a) then
				local d = K.contato(a, pontosDe(L, acao))
				local v = a:GetPivot().Position - cf.Position; v = Vector3.new(v.X, 0, v.Z)
				local ang = v.Magnitude > 0.01 and math.deg(math.acos(math.clamp(fr:Dot(v.Unit), -1, 1))) or 0
				if d <= c.alcance + MC.assist_extra and ang <= MC.assist_cone and (not md or d < md) then melhor, md = a, d end
			end
		end
		if melhor then
			L.mont.bote = {alvo = melhor, acao = acao, ate = os.clock() + MC.assist_tempo}
			logc("MONTARIA", L, string.format("BOTE montado: %s em %s (contato %.1f)", acao, melhor.Name, md))
		end
	end
	local pedidoOrig = K.pedido
	K.pedido = function(j, modelo, acao, dados)
		local L = K.lobos[modelo]
		local ok, por = pedidoOrig(j, modelo, acao, dados)                      -- 24/12 revisao: so avanca se o golpe foi aceito (em recarga o lobo corria atras do alvo sozinho)
		if ok and L and L.mont and L.mont.fase == "montado" and not L.mont.pulo and ASSIST[acao] and L.dono == j then mirar(L, acao) end
		return ok, por
	end
	RS.Heartbeat:Connect(function(dt)
		for _, L in pairs(K.lobos) do
			local b = L.mont and L.mont.bote
			if b then
				if os.clock() > b.ate or L.mont.fase ~= "montado" or not b.alvo.Parent or not H.vivo(L) or L.dashando then L.mont.bote = nil
				else
					local cf = L.modelo:GetPivot(); local pos = cf.Position
					local v = b.alvo:GetPivot().Position - pos; v = Vector3.new(v.X, 0, v.Z)
					local _, yaw = cf:ToOrientation()
					if v.Magnitude > 0.05 then
						local alvoYaw = math.atan2(-v.X, -v.Z)
						local d = (alvoYaw - yaw) % (2 * math.pi); if d > math.pi then d -= 2 * math.pi end
						yaw += math.clamp(d, -math.rad(MC.assist_giro) * dt, math.rad(MC.assist_giro) * dt)
					end
					local rot = CFrame.Angles(0, yaw, 0)
					local dc = K.contato(b.alvo, pontosDe(L, b.acao))
					local passoB = (dc > 0.9) and math.min(dc - 0.8, MC.assist_vel * dt) or 0   -- para a 0,8 (o clipe ainda avanca a cabeca)
					local novo = pos + rot.LookVector * passoB
					if passoB > 0 then                                                    -- 24/12 revisao: parede no caminho segura o avanco
						local fpB = filtroLados(L); fpB:AddToFilter({b.alvo})
						local h = workspace:Raycast(pos + Vector3.new(0, 3.2, 0), rot.LookVector * (passoB + 7), fpB)
						local bicho, mh = false, h and h.Instance:FindFirstAncestorOfClass("Model")
						while mh and not bicho do bicho = mh:GetAttribute("Criatura") == true or mh:FindFirstChildOfClass("Humanoid") ~= nil; mh = mh:FindFirstAncestorOfClass("Model") end
						if h and h.Normal.Y < 0.6 and not bicho then novo = pos end
					end
					if K.agua.funda(L, novo) and not K.agua.funda(L, pos) then novo = pos end                 -- 10/12: nem o bote montado
					L.modelo:PivotTo(CFrame.new(novo.X, pos.Y, novo.Z) * rot)
				end
			end
		end
	end)

	-- 02/12 Lote B (decisao do usuario): se o LOBO MONTADO TOMBA (queda; manca/lento nao), o cavaleiro sai da sela, e lancado
	-- ~6 studs para o lado de CIMA do tombo, cai (corpo mole ~1 s) e levanta sozinho, SEM dano. O botao Montar fica escondido
	-- ate o lobo levantar (montar() ja recusa com o lobo caido). O servidor decide; o cliente do cavaleiro so faz a fisica
	-- do proprio personagem (dono da rede). [PROVISORIO: velocidades e tempo no chao]
	local ARR = remoto("Arremesso", "RemoteEvent")
	local ARR_DIST, ARR_VOO, ARR_CHAO = MC.arremesso_dist or 7, MC.arremesso_voo or 0.5, MC.arremesso_chao or 1.0
	-- r2 (02/12): o servidor calcula o PONTO DE POUSO (lado de cima do tombo, no chao, sem obstaculo) e o cliente do cavaleiro
	-- faz o voo em arco ate la. Antes (velocidade fisica) o pouso variava 3-8 studs: caia nas patas do lobo tombado e era
	-- arrastado de volta quando ele levantava (logo apos soltar a solda o servidor ainda simulava o personagem).
	local function arremessar(L)
		local mt = L.mont
		if not (mt and mt.plr and (mt.fase == "montado" or mt.fase == "subindo")) then return end
		local plr = mt.plr; local hrp = hrpDe(plr)
		local ladoQ = L.modelo:GetAttribute("CaidoLado") or mt.lado or "E"
		local piv = L.modelo:GetPivot()
		local fora = piv:VectorToWorldSpace(Vector3.new((ladoQ == "E") and 1 or -1, 0, 0))   -- tomba para E (-X local) -> lado de cima = +X
		fora = Vector3.new(fora.X, 0, fora.Z); fora = fora.Magnitude > 0.01 and fora.Unit or Vector3.xAxis
		local ini = piv.Position + Vector3.new(0, 3, 0)
		local dist = ARR_DIST
		local hit = workspace:Raycast(ini, fora * ARR_DIST, filtroLados(L))                 -- parede/rocha no caminho: pousa antes dela
		if hit then dist = math.max(0, (hit.Position - ini).Magnitude - 1.5) end   -- colado ao obstaculo, nunca alem dele (sem piso: o piso de 2,5 atravessava parede a < 4 studs)
		local p = piv.Position + fora * dist
		local y = K.chaoY(L, p)
		local alvo = Vector3.new(p.X, (y or (piv.Position.Y - (mt.alturaPiv or 0))) + 1.2, p.Z)   -- deitado no chao
		mt.pulo = nil; mt.descerDepois = nil
		desmontar(L, "queda do lobo", true)                                   -- tira a solda, PlatformStand false, fase livre
		local seat = L.modelo:FindFirstChild("Assento_Sela", true); local pr = seat and seat:FindFirstChildOfClass("ProximityPrompt")
		if pr then pr.Enabled = false; mt.bloqueioQueda = true end              -- Montar escondido ate o lobo levantar
		if hrp then pcall(function() hrp:SetNetworkOwner(plr) end) end          -- a fisica do personagem volta ja ao cliente dele
		ARR:FireClient(plr, alvo, ARR_CHAO, ARR_VOO)
		logc("MONTARIA", L, string.format("ARREMESSO: lobo tombou para %s -> %s lancado para o lado de cima, pouso a %.1f studs%s (voo %.1f s; chao %.1f s; sem dano)",
			ladoQ, plr.Name, dist, hit and (" (obstaculo " .. hit.Instance.Name .. ")") or "", ARR_VOO, ARR_CHAO))
	end
	K.arremessarCavaleiro = arremessar
	-- assento + botao em cada lobo COM dono (criado aqui se faltar; o modelo do place ja traz um)
	local function prepararLobo(L)
		if L.mont then return end
		L.mont = {fase = "livre"}
		local seat = L.modelo:FindFirstChild("Assento_Sela", true)
		if not seat then logc("MONTARIA", L, "sem Assento_Sela: montaria indisponivel neste lobo"); return end
		if seat:IsA("Seat") then seat.Disabled = true end                  -- r3: o Seat so segura o botao (ninguem senta nele)
		local pr = seat:FindFirstChildOfClass("ProximityPrompt")
		pr.Triggered:Connect(function(plr) if L.dono then montar(L, plr) end end)
		L.modelo:GetAttributeChangedSignal("Caido"):Connect(function()      -- 02/12 Lote B
			if L.modelo:GetAttribute("Caido") then
				if L.mont.fase == "montado" or L.mont.fase == "subindo" then task.defer(arremessar, L) end   -- defer: CaidoLado ja definido
			elseif L.mont.bloqueioQueda then
				L.mont.bloqueioQueda = nil
				if L.mont.fase == "livre" then pr.Enabled = L.modelo:GetAttribute("PodeMontar") ~= false end
				logc("MONTARIA", L, "lobo levantou: Montar liberado")
			end
		end)
		L.modelo:GetAttributeChangedSignal("Nadando"):Connect(function()    -- 10/12: nadando nao se monta; o botao some
			pr.Enabled = L.modelo:GetAttribute("PodeMontar") ~= false and not L.modelo:GetAttribute("Nadando") and L.mont.fase == "livre" and not L.mont.bloqueioQueda
		end)
		fase(L, "livre")
	end
	local function loboDoCavaleiro(plr)
		for _, L in pairs(K.lobos) do if L.mont and L.mont.plr == plr then return L end end
	end
	Cmd.OnServerEvent:Connect(function(plr, acao)
		if acao == "montar" then                                           -- 11/12 lote "Tocar no lobo": Montar pelo menu (mesmas regras do botao)
			for _, L2 in pairs(K.lobos) do if L2.dono == plr and L2.mont then montar(L2, plr); return end end
			return
		end
		local L = loboDoCavaleiro(plr); if not L then return end
		if acao == "desmontar" then desmontar(L, "pedido", false) elseif acao == "pular" then pular(L, plr) end
	end)
	Ent.OnServerEvent:Connect(function(plr, dir, correr, passo)
		local L = loboDoCavaleiro(plr)
		if not L or L.mont.fase ~= "montado" then return end
		if typeof(dir) ~= "Vector3" or dir ~= dir or dir.Magnitude > 1.05 then L.mont.recusados = (L.mont.recusados or 0) + 1; return end
		local p = Vector3.new(dir.X, 0, dir.Z)
		L.mont.dir = (p.Magnitude > 0.1) and p.Unit or nil; L.mont.correr = (correr == true); L.mont.passo = (passo == true) and not L.mont.correr; L.mont.tIn = os.clock()
	end)
	Players.PlayerRemoving:Connect(function(plr) local L = loboDoCavaleiro(plr); if L then desmontar(L, "jogador_saiu", true) end end)
	RS.Heartbeat:Connect(function(dt)
		for _, L in pairs(K.lobos) do
			if L.dono and not L.mont then prepararLobo(L) end
			if L.mont and L.mont.fase == "montado" then passo(L, dt) end
		end
	end)
	K.montariaEstado = function(L) local mt = L and L.mont; return mt and {fase = mt.fase, cavaleiro = mt.plr and mt.plr.Name, lado = mt.lado, v = mt.v, recusados = mt.recusados or 0} or nil end
	K.montar = montar; K.desmontar = desmontar; K.pularMontado = pular
	logc("MONTARIA", nil, "montaria ligada (Assento_Sela + botao Montar [E])")
end
return M
