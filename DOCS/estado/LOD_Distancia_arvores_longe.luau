
-- ARVORES LONGE (22/12/2026, aprovado pelo usuario): freixos e carvalhos da Floresta alem de LOD_ArvoreLonge (600 PC / 400 celular) usam a
-- versao simples que ja existia no jogo (L2: ~230 triangulos; antes ~1.200 a 4.200). So no cliente; colisor, servidor e arvores de perto nao mudam.
-- Moldes: ReplicatedStorage.ArvoresLonge (12 pecas). Desligar: workspace atributo LOD_ArvoreLonge=0.
do
	-- copa atual: centro (x,y,z) e altura no arquivo; assim se acha a origem da arvore, igual nas duas versoes
	local COPA={
		Carvalho_A_Copa_L0={-1.46,38.90,-3.66,52.88},Carvalho_B_Copa_L0={0.94,37.30,2.54,57.36},Carvalho_C_Copa_L0={-0.33,40.47,2.23,53.05},
		Freixo_A_Copa_L0={2.25,67.98,1.07,68.61},Freixo_B_Copa_L0={-1.75,77.31,-1.36,78.67},Freixo_C_Copa_L0={2.19,77.03,5.98,76.57},
		Carvalho_A_Copa_L1={7.60,40.58,3.60,56.54},Carvalho_B_Copa_L1={-0.90,39.34,4.34,52.84},Carvalho_C_Copa_L1={-1.55,37.61,7.12,52.98},
		Freixo_A_Copa_L1={-2.68,68.64,-3.52,72.63},Freixo_B_Copa_L1={-2.59,78.93,-1.49,78.64},Freixo_C_Copa_L1={2.92,78.23,4.24,74.47},
	}
	-- versao simples: centro e tamanho
	local SIMPLES={
		Carvalho_A_Copa={2.65,39.86,-1.22,87.71,61.30,81.00},Carvalho_A_Tronco={1.89,28.22,-1.25,58.56,58.73,52.96},
		Carvalho_B_Copa={0.94,40.08,11.83,83.98,63.28,77.45},Carvalho_B_Tronco={2.05,28.08,11.36,55.24,59.46,42.24},
		Carvalho_C_Copa={3.91,35.48,2.63,76.07,61.48,84.32},Carvalho_C_Tronco={5.22,27.22,-1.63,51.64,57.17,52.28},
		Freixo_A_Copa={2.18,68.75,-4.89,52.57,72.99,58.33},Freixo_A_Tronco={3.13,46.77,-3.09,22.19,95.78,25.99},
		Freixo_B_Copa={1.09,76.72,-5.02,55.27,87.11,49.89},Freixo_B_Tronco={-0.85,53.07,-1.97,32.02,108.63,27.73},
		Freixo_C_Copa={4.79,80.05,2.36,53.26,84.27,50.93},Freixo_C_Tronco={2.71,52.83,4.22,23.52,107.99,22.47},
	}
	local LADO,FOLGA_A,POR_QUADRO=128,100,12
	local cel,vistas={}, {}          -- [chave]={x0,z0,lista,longe}
	local fila,naFila={}, {}
	local moldes
	local function pedir(a,longe)
		a.quer=longe
		if a.longe~=longe and not naFila[a] then naFila[a]=true fila[#fila+1]=a end
	end
	local function registrar(m)
		if vistas[m] or not m:IsA("Model") then return end
		local copa,tronco
		for _,d in ipairs(m:GetChildren()) do
			if d:IsA("MeshPart") then
				if COPA[d.Name] then copa=d elseif d.Name:find("_Tronco_L[01]$") then tronco=d end
			end
		end
		if not (copa and tronco) then return end
		vistas[m]=true
		-- a copa pode estar inclinada pelo vento (Floresta_Vento gira em torno do pivo): volta para a posicao parada
		local pv=m:GetPivot() local giro=copa.CFrame.Rotation*pv.Rotation:Inverse()
		local cf=CFrame.new(pv.Position)*giro:Inverse()*CFrame.new(-pv.Position)*copa.CFrame
		local c=COPA[copa.Name] local s=copa.Size.Y/c[4]
		local a={m=m,copa=copa,tronco=tronco,tipo=copa.Name:match("^(%a+_[ABC])"),s=s,o=cf*CFrame.new(-c[1]*s,-c[2]*s,-c[3]*s),longe=false,quer=false}
		local p=pv.Position local cx,cz=p.X//LADO,p.Z//LADO local k=cx*100003+cz
		local g=cel[k] if not g then g={x0=cx*LADO,z0=cz*LADO,lista={},longe=false} cel[k]=g end
		g.lista[#g.lista+1]=a
		if g.longe then pedir(a,true) end
	end
	local function criar(a)
		a.px={}
		for _,k in ipairs({"Copa","Tronco"}) do
			local q=SIMPLES[a.tipo.."_"..k] local p=moldes[a.tipo.."_"..k.."_L2"]:Clone()
			p.Name="ArvoreLonge" p.Color=(k=="Copa" and a.copa or a.tronco).Color
			p.Size=Vector3.new(q[4],q[5],q[6])*a.s p.CFrame=a.o*CFrame.new(q[1]*a.s,q[2]*a.s,q[3]*a.s)
			a.px[#a.px+1]=p
		end
	end
	local function trocar(a)
		if a.quer==a.longe then return end
		a.longe=a.quer
		if a.longe then
			if not a.px then criar(a) end
			for _,p in ipairs(a.px) do p.Parent=a.m end
			a.copa.Parent=nil a.tronco.Parent=nil
		else
			a.copa.Parent=a.m a.tronco.Parent=a.m
			for _,p in ipairs(a.px) do p.Parent=nil end
		end
	end
	task.spawn(function()
		moldes=game:GetService("ReplicatedStorage"):WaitForChild("ArvoresLonge",30) if not moldes then return end
		for k in pairs(SIMPLES) do if not moldes:WaitForChild(k.."_L2",30) then return end end
		local CS=game:GetService("CollectionService")
		CS:GetInstanceAddedSignal("ArvoreBlender"):Connect(function(m) task.defer(registrar,m) end)
		for i,m in ipairs(CS:GetTagged("ArvoreBlender")) do registrar(m) if i%200==0 then task.wait() end end
		local ac=1
		RS.Heartbeat:Connect(function(dt)
			ac+=dt
			if ac>=0.4 then
				ac=0
				local D=workspace:GetAttribute("LOD_ArvoreLonge") or (perfilCelular() and 400 or 600)
				if D<=0 or workspace:GetAttribute("LOD_Ativo")==false then D=math.huge end
				local cp=workspace.CurrentCamera.CFrame.Position
				for _,g in pairs(cel) do
					local dx=math.max(g.x0-cp.X,0,cp.X-(g.x0+LADO)) local dz=math.max(g.z0-cp.Z,0,cp.Z-(g.z0+LADO))
					local d=math.sqrt(dx*dx+dz*dz)
					local longe=g.longe
					if d>D then longe=true elseif d<D-FOLGA_A then longe=false end
					if longe~=g.longe then g.longe=longe for _,a in ipairs(g.lista) do pedir(a,longe) end end
				end
			end
			for _=1,math.min(POR_QUADRO,#fila) do local a=table.remove(fila) naFila[a]=nil trocar(a) end
		end)
	end)
end
