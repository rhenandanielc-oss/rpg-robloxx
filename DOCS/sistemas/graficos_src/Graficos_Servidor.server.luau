-- Graficos_Servidor (24/12/2026): guarda a escolha Baixo/Medio/Alto de cada jogador no perfil (campo graficos = 1, 2 ou 3).
-- So preferencia de tela: nao muda nada do jogo. O cliente pede; aqui so passa numero inteiro de 1 a 3.
local Players=game:GetService("Players")
local Perfis=require(script.Parent.Services.Perfis)
local remoto=game:GetService("ReplicatedStorage").Remotes.Graficos
local quer,gravado,rodando,ultimo={}, {}, {}, {}
local function carregar(plr)
	for _=1,400 do if not plr.Parent then return end
		local h=Perfis.ds and Perfis.handle(plr.UserId)
		if h then local ok,p=pcall(function() return Perfis.ds:Read(h) end) local g=ok and p and p.graficos
			if g==1 or g==2 or g==3 then gravado[plr]=g if plr:GetAttribute("Graficos")==nil then plr:SetAttribute("Graficos",g) end end
			plr:SetAttribute("GraficosPronto",true) return end
		task.wait(0.5) end
	plr:SetAttribute("GraficosPronto",true)
end
local function gravar(plr)                       -- espera a mao parar e grava so o ultimo valor
	if rodando[plr] then return end rodando[plr]=true
	task.spawn(function()
		while plr.Parent and quer[plr] and quer[plr]~=gravado[plr] do
			task.wait(2) local n=quer[plr] local h=Perfis.handle(plr.UserId) if not (h and Perfis.fila and n) then continue end
			local pronto=false local entrou=Perfis.fila:pedir(plr.UserId,h,{tipo="graficos",id="nivel",t=os.time(),aplicar=function(staged) if staged.graficos==n then return false,"igual" end staged.graficos=n return true end,fim=function(ok,motivo) if ok or motivo=="igual" then gravado[plr]=n if plr.Parent then plr:SetAttribute("GraficosGravado",n) end end pronto=true end})
			if entrou then local t0=os.clock() while not pronto and os.clock()-t0<30 do task.wait(0.2) end end
		end
		rodando[plr]=nil
	end)
end
remoto.OnServerEvent:Connect(function(plr,n)
	if type(n)~="number" or n~=n or (n~=1 and n~=2 and n~=3) then return end
	local t=os.clock() if ultimo[plr] and t-ultimo[plr]<0.2 then return end ultimo[plr]=t
	plr:SetAttribute("Graficos",n) quer[plr]=n gravar(plr)
end)
Players.PlayerAdded:Connect(carregar) for _,p in Players:GetPlayers() do task.spawn(carregar,p) end
Players.PlayerRemoving:Connect(function(p) quer[p],gravado[p],ultimo[p]=nil,nil,nil end)
