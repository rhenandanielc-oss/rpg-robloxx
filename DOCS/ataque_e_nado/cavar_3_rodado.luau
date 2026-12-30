-- 29/12: blocos rodados no Studio (Edit), em ordem, para cavar os rios, reassentar itens e criar a passarela 8. Registro; nao rodar de novo.

local T=workspace.Terrain
local CX,CZ,A,B,W=-300,-305,40,45,12
local X0,X1,Z0,Z1=-360,-240,-368,-236
local nx,nz,ny=(X1-X0)/4,(Z1-Z0)/4,4
local function info(x,z)
 local dx,dz=x-CX,z-CZ local r=math.sqrt((dx/A)^2+(dz/B)^2)
 local praia=(dz/B)>0.35
 if r<1 then local e=(1-r)*A local L=praia and 30 or 18 return W-math.clamp(e/L,0,1)*W,true,praia
 else local o=(r-1)*A local L=praia and 24 or 16 return math.max(0,13*(1-o/L)),false,praia,o end
end
local mat,so,lo={}, {}, {}
local agua,solidos=0,0
for i=1,nx do mat[i],so[i],lo[i]={}, {}, {}
 for k=1,ny do mat[i][k],so[i][k],lo[i][k]={}, {}, {}
  for j=1,nz do
   local x,z=X0+(i-0.5)*4,Z0+(j-0.5)*4 local h,dentro,praia,o=info(x,z) local y0=(k-1)*4
   local s=math.clamp((h-y0)/4,0,1) local l=0
   if dentro then l=math.max(0,math.clamp((W-y0)/4,0,1)-s) end
   local m=Enum.Material.Grass
   if dentro then m=(praia and h>W-5) and Enum.Material.Sand or Enum.Material.Mud
   elseif praia and (o or 99)<10 then m=Enum.Material.Sand elseif (o or 99)<5 then m=Enum.Material.Mud end
   if s<=0 then m=Enum.Material.Air end
   mat[i][k][j]=m so[i][k][j]=s lo[i][k][j]=l
   if l>0 then agua+=1 end if s>0 then solidos+=1 end
  end end end
local reg=Region3.new(Vector3.new(X0,0,Z0),Vector3.new(X1,16,Z1))
T:WriteVoxelChannels(reg,4,{"SolidMaterial","SolidOccupancy","LiquidOccupancy"},{SolidMaterial=mat,SolidOccupancy=so,LiquidOccupancy=lo})
return string.format("grade %dx%dx%d | celulas com agua %d | solidas %d",nx,ny,nz,agua,solidos)

-- ====================
local T=workspace.Terrain
local CX,CZ,A,B,W=-300,-305,40,45,12
local X0,X1,Z0,Z1=-360,-240,-368,-236
local nx,nz,ny=(X1-X0)/4,(Z1-Z0)/4,4
local function info(x,z)
 local dx,dz=x-CX,z-CZ local r=math.sqrt((dx/A)^2+(dz/B)^2)
 local praia=(dz/B)>0.35
 if r<1 then local e=(1-r)*A local L=praia and 30 or 18 return W-math.clamp(e/L,0,1)*W,true,praia
 else local o=(r-1)*A local L=praia and 24 or 16 return math.max(0,13*(1-o/L)),false,praia,o end
end
local mat,so,lo={}, {}, {}
local agua,solidos=0,0
for i=1,nx do mat[i],so[i],lo[i]={}, {}, {}
 for k=1,ny do mat[i][k],so[i][k],lo[i][k]={}, {}, {}
  for j=1,nz do
   local x,z=X0+(i-0.5)*4,Z0+(j-0.5)*4 local h,dentro,praia,o=info(x,z) local y0=(k-1)*4
   local s=math.clamp((h-y0)/4,0,1) local l=0
   if dentro then l=math.max(0,math.clamp((W-y0)/4,0,1)-s) end
   local m=Enum.Material.Grass
   if dentro then m=(praia and h>W-5) and Enum.Material.Sand or Enum.Material.Mud
   elseif praia and (o or 99)<10 then m=Enum.Material.Sand elseif (o or 99)<5 then m=Enum.Material.Mud end
   if s<=0 then m=Enum.Material.Air end
   mat[i][k][j]=m so[i][k][j]=s lo[i][k][j]=l
   if l>0 then agua+=1 end if s>0 then solidos+=1 end
  end end end
local reg=Region3.new(Vector3.new(X0,0,Z0),Vector3.new(X1,16,Z1))
T:WriteVoxelChannels(reg,4,{SolidMaterial=mat,SolidOccupancy=so,LiquidOccupancy=lo})
return string.format("grade %dx%dx%d | celulas com agua %d | solidas %d",nx,ny,nz,agua,solidos)

-- ====================
local T=workspace.Terrain local SS=game.ServerStorage
local X0,X1,Z0,Z1=-236,-148,-312,-248
local m,oc=T:ReadVoxels(Region3.new(Vector3.new(X0,-4,Z0),Vector3.new(X1,24,Z1)),4) local cheio=0
for x=1,#m do for y=1,#m[x] do for z=1,#m[x][y] do if oc[x][y][z]>0 then cheio+=1 end end end end
if cheio>0 then return "area nao vazia: "..cheio end
local bk=SS:FindFirstChild("Crocodilo_ANTES_Encostas") or Instance.new("Folder") bk.Name="Crocodilo_ANTES_Encostas" bk.Parent=SS
local function h(x,z)
 local crista=11
 local function base(x) if x<-230 then return 0 elseif x<-200 then return (x+230)/30*crista elseif x<-194 then return crista end return nil end
 local b=base(x) if b then return b end
 if z>=-281 then -- faixa A: descida forte, plano, degrau
  if x<-178 then return crista*(1-(x+194)/16) elseif x<-170 then return 0 elseif x<-160 then return 1.2 else return 0 end
 else -- faixa B: crista ate -178 e beira de queda
  if x<-178 then return crista else return 0 end
 end
end
local nx,nz,ny=(X1-X0)/4,(Z1-Z0)/4,4
local mat,so,lo={}, {}, {}
for i=1,nx do mat[i],so[i],lo[i]={}, {}, {} for k=1,ny do mat[i][k],so[i][k],lo[i][k]={}, {}, {}
 for j=1,nz do local x,z=X0+(i-0.5)*4,Z0+(j-0.5)*4 local hh=h(x,z) local y0=(k-1)*4 local s=math.clamp((hh-y0)/4,0,1)
  mat[i][k][j]=s>0 and Enum.Material.Grass or Enum.Material.Air so[i][k][j]=s lo[i][k][j]=0 end end end
T:WriteVoxelChannels(Region3.new(Vector3.new(X0,0,Z0),Vector3.new(X1,16,Z1)),4,{SolidMaterial=mat,SolidOccupancy=so,LiquidOccupancy=lo})
local f=Instance.new("StringValue") f.Name="Pista_Encostas_criada" f.Value="area x -236..-148 z -312..-248 estava vazia; para remover: preencher com Air" f.Parent=bk
-- perfil medido
local p=RaycastParams.new() p.FilterType=Enum.RaycastFilterType.Include p.FilterDescendantsInstances={T,workspace.Baseplate}
local o={}
for _,z in ipairs({-266,-296}) do local lin={} for x=-234,-152,6 do local r=workspace:Raycast(Vector3.new(x,60,z),Vector3.new(0,-80,0),p) lin[#lin+1]=string.format("%.1f",r and r.Position.Y or -1) end o[#o+1]="z"..z..": "..table.concat(lin," ") end
return table.concat(o,"\n")

-- ====================
local T=workspace.Terrain
local reg=Region3.new(Vector3.new(-172,0,-280),Vector3.new(-160,4,-248))
local nx,nz=3,8 local mat,so,lo={}, {}, {}
for i=1,nx do mat[i],so[i],lo[i]={{}},{{}},{{}} for j=1,nz do mat[i][1][j]=Enum.Material.Grass so[i][1][j]=0.12 lo[i][1][j]=0 end end
T:WriteVoxelChannels(reg,4,{SolidMaterial=mat,SolidOccupancy=so,LiquidOccupancy=lo})
task.wait(1)
local p=RaycastParams.new() p.FilterType=Enum.RaycastFilterType.Include p.FilterDescendantsInstances={T,workspace.Baseplate}
local lin={} for x=-176,-156,2 do local r=workspace:Raycast(Vector3.new(x,60,-266),Vector3.new(0,-80,0),p) lin[#lin+1]=string.format("%.1f",r and r.Position.Y or -1) end
return table.concat(lin," ")

-- ====================
local B=_G.B or {} _G.B=B
local SS=game:GetService('ServerStorage') local T=workspace.Terrain
local bk=SS:FindFirstChild('Vilas_ANTES_2312') or Instance.new('Folder') bk.Name='Vilas_ANTES_2312' bk.Parent=SS B.bk=bk
local function ss(t) t=math.clamp(t,0,1) return t*t*(3-2*t) end
B.dist=function(p,x,z) local c,s=math.cos(p.g or 0),math.sin(p.g or 0) local dx,dz=x-p.x,z-p.z local u,v=dx*c-dz*s,dx*s+dz*c
 if p.r then return math.max(0,math.sqrt(dx*dx+dz*dz)-p.r) end local a,b=math.max(0,math.abs(u)-p.hx),math.max(0,math.abs(v)-p.hz) return math.sqrt(a*a+b*b) end
-- area={x0,z0,x1,z1,y0,y1}; pads={ {x,z,r|hx,hz,g,y,borda,mat,agua} }; trilhas={ {larg,mat,{pts}} }
B.terreno=function(nome,area,pads,tr)
 local f=function(v) return math.floor(v/4)*4 end local x0,z0,x1,z1,y0,y1=f(area[1]),f(area[2]),f(area[3])+4,f(area[4])+4,f(area[5]),f(area[6])
 if not bk:FindFirstChild('Terreno_'..nome) then
  local fo=Instance.new('Folder') fo.Name='Terreno_'..nome fo.Parent=bk local reg=T:CopyRegion(Region3int16.new(Vector3int16.new(x0/4,y0/4,z0/4),Vector3int16.new(x1/4,y1/4,z1/4))) reg.Name='R' reg.Parent=fo fo:SetAttribute('Canto',Vector3.new(x0/4,y0/4,z0/4)) end
 local n=0
 for bx=x0,x1-1,128 do for bz=z0,z1-1,128 do local ex,ez=math.min(bx+128,x1),math.min(bz+128,z1)
  local R=Region3.new(Vector3.new(bx,y0,bz),Vector3.new(ex,y1,ez)) local C=T:ReadVoxelChannels(R,4,{'SolidMaterial','SolidOccupancy','LiquidOccupancy'}) local M,S,L=C.SolidMaterial,C.SolidOccupancy,C.LiquidOccupancy
  local nx,ny,nz=#S,#S[1],#S[1][1] local mud=false
  for i=1,nx do for k=1,nz do local x,z=bx+i*4-2,bz+k*4-2 local top for j=ny,1,-1 do if S[i][j][k]>0 and M[i][j][k]~=Enum.Material.Air then top=j break end end
   if top then local g=y0+(top-1)*4+S[i][top][k]*4 local h,w0,pm,ag,wm=g,0,nil,nil,1
    for _,p in pads do local d=B.dist(p,x,z) local w=1-ss(d/(p.borda or 12)) if w>0 then if p.y then h=h+(p.y-h)*w end if w>.85 and p.mat then pm=p.mat end if p.agua then ag=true end end end
    for _,t in tr or {} do for q=1,#t[3]-1 do local a,b=t[3][q],t[3][q+1] local ax,az,ux,uz=a[1],a[2],b[1]-a[1],b[2]-a[2] local tt=math.clamp(((x-ax)*ux+(z-az)*uz)/(ux*ux+uz*uz+.001),0,1) local dx,dz=x-ax-ux*tt,z-az-uz*tt if math.sqrt(dx*dx+dz*dz)<t[1]/2+math.noise(x/9,z/9)*1.6 then pm=t[2] end end end
    if math.abs(h-g)>.08 or pm then mud=true n+=1 local m0=M[i][top][k] local hj=math.clamp(math.ceil((h-y0)/4),1,ny)
     if math.abs(h-g)>.08 then for j=math.max(1,math.min(top,hj)-1),math.max(top,hj) do local b=y0+(j-1)*4 local o=math.clamp((h-b)/4,0,1) if o<.02 then o=0 end S[i][j][k]=o M[i][j][k]=o>0 and ((M[i][j][k]~=Enum.Material.Air and M[i][j][k]) or m0) or Enum.Material.Air if o<1 and (ag or L[i][j][k]>0) and b<8 then L[i][j][k]=1-0 elseif b>=8 or o>=1 then L[i][j][k]=0 end end end
     if pm then for j=math.max(1,hj-1),math.min(ny,hj+1) do if M[i][j][k]~=Enum.Material.Air then M[i][j][k]=pm end end end end end end end
  if mud then T:WriteVoxelChannels(R,4,{SolidMaterial=M,SolidOccupancy=S,LiquidOccupancy=L}) end task.wait() end end
 return n end
-- pecas
B.CEN=B.CEN or {} B.COL=B.COL or {} B.TEX=B.TEX or {}
B.pasta=function(nome) local v=workspace:FindFirstChild('Vilas_Biomas') or Instance.new('Folder') v.Name='Vilas_Biomas' v.Parent=workspace local f=v:FindFirstChild(nome) if not f then f=Instance.new('Folder') f.Name=nome f.Parent=v end return f end
local COR={luz=Color3.fromRGB(255,176,92),osso=Color3.fromRGB(214,200,170),gelo=Color3.fromRGB(128,190,222),escuro=Color3.fromRGB(4,4,6)}
B.por=function(nome,cf,pai,op) op=op or {} local e=op.esc or 1 local mo=Instance.new('Model') mo.Name=nome local pri
 for _,s in {'','_luz','_escuro','_osso','_gelo'} do local c=B.CEN[nome..s] local src=c and SS.Vilas_Moldes:FindFirstChild(nome..s,true)
  if src and not (s=='_luz' and op.apagado) then local p=src:Clone() p.Size=src.Size*e p.CFrame=cf*CFrame.new(c[1]*e,c[2]*e,c[3]*e)*CFrame.Angles(0,math.pi,0) p.Anchored=true p.CanCollide=false p.CanTouch=false p.CanQuery=false p.CollisionFidelity=Enum.CollisionFidelity.Box p.Material=Enum.Material.SmoothPlastic
   for _,d in p:GetChildren() do d:Destroy() end
   if s=='' then p.TextureID=B.TEX[nome:sub(1,3)] pri=p else p.TextureID='' p.Color=COR[s:sub(2)] end
   if s=='_luz' then p.Material=Enum.Material.Neon p.CastShadow=false for _,q in (op.luz or {{0,0,0}}) do local l=Instance.new('PointLight') l.Color=Color3.fromRGB(255,170,90) l.Range=op.alcance or 26 l.Brightness=op.brilho or 1.1 l.Shadows=false l.Parent=p end elseif s=='_gelo' then p.Material=Enum.Material.Ice elseif s=='_escuro' then p.CastShadow=false end
   p.DoubleSided=(s=='' and op.duplo) or false p.Parent=mo end end
 for _,q in B.COL[nome] or {} do local p=Instance.new('Part') p.Name=q[8] or 'Colisor' p.Anchored=true p.Transparency=1 p.CastShadow=false p.CanTouch=false p.Size=Vector3.new(q[4],q[6],q[5])*e
  local r=CFrame.Angles(0,-math.rad(q[7]),0) if p.Name:sub(1,5)=='Rampa' then r=CFrame.Angles(math.rad(tonumber(p.Name:sub(7))),0,0) end p.CFrame=cf*CFrame.new(q[1]*e,q[3]*e,-q[2]*e)*r p.Parent=mo end
 mo.PrimaryPart=pri mo.Parent=pai return mo end
B.olha=function(x,y,z,ax,az) return CFrame.lookAt(Vector3.new(x,y,z),Vector3.new(ax,y,az)) end
-- maior chao sob um retangulo
B.chao=function(cf,hx,hz,st) local mx,mn=-1e9,1e9 for u=-hx,hx,st or 3 do for v=-hz,hz,st or 3 do local p=cf*Vector3.new(u,0,v) local g=_G.G(p.X,p.Z,300) if g then mx=math.max(mx,g) mn=math.min(mn,g) end end end return mx,mn end
local o={} for _,p in {{-1950,3355},{-1960,3345},{1300,-2732},{1320,-2732},{4450,5050},{4470,5080},{11350,-150},{4300,7330},{6420,1050},{7422,1250},{-2960,2560}} do table.insert(o,p[1]..','..p[2]..' '..tostring(select(3,_G.G(p[1],p[2])))) end
for _,b in {workspace.Tundra_Congelada,workspace.Deserto_de_Cristal,workspace.Costas_Selvagens,workspace.Terras_Corrompidas} do for _,t in b.Exploracao.Trilhas:GetChildren() do local pts={} for _,c in t:GetChildren() do if c:IsA('BasePart') then table.insert(pts,math.floor(c.Position.X)..','..math.floor(c.Position.Z)) end end table.insert(o,b.Name..' '..t.Name..' '..t.ClassName..' '..#pts..' '..(pts[1] or '')..' '..(pts[#pts] or '')) end end
return table.concat(o,'\n')

-- ====================
local MS=game.MaterialService local E=Enum.Material local T=workspace.Terrain local C=Color3.fromRGB
local M={Pedra_Gelida={"83385490330850","97540216212666","133575750007146",E.Slate,34},Pedra_Sombria={"99440040388004","99403296964987","105323139953962",E.Slate,36},Neve_Vento={"78468171194915","73506359583740","85079073846909",E.Snow,40}}
for n,m in pairs(M) do local v=MS:FindFirstChild(n) or Instance.new("MaterialVariant") v.Name=n v.BaseMaterial=m[4] v.StudsPerTile=m[5] v.MaterialPattern=Enum.MaterialPattern.Organic v:SetAttribute("Carregar",true) v.ColorMap="rbxassetid://"..m[1] v.NormalMap="rbxassetid://"..m[2] v.RoughnessMap="rbxassetid://"..m[3] v.Parent=MS end
local bk=game.ServerStorage.Pedras_ANTES_2612 bk:SetAttribute("Slots","23 caverna<-Slate 29 caverna<-Rock | 24 nevada<-Slate 30 nevada<-Rock | 25 gelida<-Slate 31 gelida<-Rock 32 gelida<-Glacier | 26 sombria<-Slate 27 sombria<-Rock 28 sombria<-Snow | slot 10 Snow era sem variante, cor f0f4f8")
local cv=C(205,200,194) local S={{23,E.Rock,"Pedra_Caverna",cv},{29,E.Rock,"Pedra_Caverna",cv},{24,E.Rock,"Pedra_Nevada",C(225,228,232)},{30,E.Rock,"Pedra_Nevada",C(225,228,232)},{25,E.Slate,"Pedra_Gelida",C(222,228,236)},{31,E.Slate,"Pedra_Gelida",C(222,228,236)},{32,E.Slate,"Pedra_Gelida",C(222,228,236)},{26,E.Slate,"Pedra_Sombria",C(196,186,198)},{27,E.Slate,"Pedra_Sombria",C(206,196,206)},{28,E.Slate,"Pedra_Sombria",C(196,186,198)},{10,E.Snow,"Neve_Vento",C(240,244,248)}}
for _,s in ipairs(S) do T:SetMaterialSlot(s[1],s[2],s[3],s[4]) end
local p=bk:FindFirstChild("Pintor") or Instance.new("ModuleScript") p.Name="Pintor" p.Source=[==[
-- troca materiais do terreno por slot: Pintor(min,max,{[de]=para},mascara(x,y,z,de)) ; nao mexe em ocupacao nem em agua
local T=workspace.Terrain
return function(mn,mx,mapa,masc) local R=4 local n,ch,t0=0,0,os.clock() local function dn(v) return math.floor(v/R)*R end
local x0,y0,z0,x1,y1,z1=dn(mn.X),dn(mn.Y),dn(mn.Z),dn(mx.X)+R,dn(mx.Y)+R,dn(mx.Z)+R local P=64*R
for x=x0,x1-1,P do for z=z0,z1-1,P do for y=y0,y1-1,P do
 local a=Vector3.new(x,y,z) local b=Vector3.new(math.min(x+P,x1),math.min(y+P,y1),math.min(z+P,z1)) local rg=Region3.new(a,b) local d=T:ReadVoxelChannels(rg,R,{"SolidMaterialIndex","SolidOccupancy"}) local I,O=d.SolidMaterialIndex,d.SolidOccupancy local m=0
 for i=1,#I do local Ii,Oi=I[i],O[i] local px=a.X+(i-.5)*R for j=1,#Ii do local Ij,Oj=Ii[j],Oi[j] local py=a.Y+(j-.5)*R for k=1,#Ij do local q=mapa[Ij[k]] if q and Oj[k]>0 and (not masc or masc(px,py,a.Z+(k-.5)*R,Ij[k])) then Ij[k]=q m+=1 end end end end
 if m>0 then T:WriteVoxelChannels(rg,R,{SolidMaterialIndex=I,SolidOccupancy=O}) n+=m end ch+=1 if os.clock()-t0>.25 then task.wait() t0=os.clock() end
end end end return n,ch end]==] p.Parent=bk
-- teste: caverna DS, agua intacta
local pint=require(p:Clone()) local c=Vector3.new(-5212,1208,-1650) local e=Vector3.new(-5058,1205,-1754) local dir=(e-c) local L=dir.Magnitude dir=dir.Unit
local function perto(q) local t=math.clamp((q-c):Dot(dir),0,L+6) return (q-(c+dir*t)).Magnitude end
local t=os.clock() local n,ch=pint(c-Vector3.new(130,90,130),e+Vector3.new(60,110,130),{[3]=23,[8]=29},function(x,y,z) local q=Vector3.new(x,y,z) return (q-c).Magnitude<112 or perto(q)<44 end)
return n.." "..ch.." "..os.clock()-t

-- ====================
local T=workspace.Terrain T:FillBlock(CFrame.new(0,60,0),Vector3.new(160,100,160),Enum.Material.Slate) T:FillBall(Vector3.new(0,60,0),40,Enum.Material.Air) T:FillBall(Vector3.new(0,30,0),14,Enum.Material.Water)
T:SetMaterialSlot(23,Enum.Material.Rock,"",Color3.fromRGB(205,120,80)) local rg=Region3.new(Vector3.new(-80,0,-80),Vector3.new(80,112,80)) local d=T:ReadVoxelChannels(rg,4,{"SolidMaterialIndex","SolidOccupancy"}) local n=0 local I,O=d.SolidMaterialIndex,d.SolidOccupancy for i=1,#I do for j=1,#I[i] do for k=1,#I[i][j] do if I[i][j][k]==3 and O[i][j][k]>0 then I[i][j][k]=23 n+=1 end end end end
local a=T:ReadVoxelChannels(rg,4,{"LiquidOccupancy"}).LiquidOccupancy local function soma(q) local s=0 for i=1,#q do for j=1,#q[i] do for k=1,#q[i][j] do s+=q[i][j][k] end end end return s end local s0=soma(a)
T:WriteVoxelChannels(rg,4,{SolidMaterialIndex=I,SolidOccupancy=O}) local s1=soma(T:ReadVoxelChannels(rg,4,{"LiquidOccupancy"}).LiquidOccupancy)
local r=workspace:Raycast(Vector3.new(0,200,0),Vector3.new(0,-300,0)) return n.." agua "..s0.." "..s1.." ray "..tostring(r and r.Material).." "..game.Name.." team "..tostring(game:GetService("TeamCreateService") and pcall(function() return game:GetService("TeamCreateService") end))

-- ====================
local T=workspace.Terrain local E=Enum.Material local o={}
for i=24,32 do T:SetMaterialSlot(i,i%2==0 and E.Rock or E.Slate,"",Color3.fromHSV(i/40,.5,.8)) end
task.wait(1) local r=workspace:Raycast(Vector3.new(0,200,0),Vector3.new(0,-300,0)) table.insert(o,"ray "..r.Material.Name.." "..tostring(r.Position))
-- grade grande, varias passadas, com yield entre blocos
T:FillBlock(CFrame.new(0,-60,0),Vector3.new(1000,100,1000),E.Slate) local t0=os.clock() local n=0
for volta=1,3 do for x=-512,511,256 do for z=-512,511,256 do local rg=Region3.new(Vector3.new(x,-256,z),Vector3.new(x+256,0,z+256)) local d=T:ReadVoxelChannels(rg,4,{"SolidMaterialIndex","SolidOccupancy"}) local I,O=d.SolidMaterialIndex,d.SolidOccupancy for i=1,#I do for j=1,#I[i] do for k=1,#I[i][j] do local v=I[i][j][k] if O[i][j][k]>0 and (v==3 or v>=23) then I[i][j][k]=23+(volta*3+i)%10 n+=1 end end end end T:WriteVoxelChannels(rg,4,{SolidMaterialIndex=I,SolidOccupancy=O}) task.wait() end end end
table.insert(o,n.." em "..os.clock()-t0) return table.concat(o,"\n")

-- ====================
local r=workspace:GetAttribute("Passo") -- passo 2: uma pintura com 1 slot; passo 3: 2 blocos seguidos
task.delay(1,function() local T=workspace.Terrain local rg=Region3.new(Vector3.new(-80,0,-80),Vector3.new(80,112,80)) for v=1,4 do local d=T:ReadVoxelChannels(rg,4,{"SolidMaterialIndex","SolidOccupancy"}) local I,O=d.SolidMaterialIndex,d.SolidOccupancy for i=1,#I do for j=1,#I[i] do for k=1,#I[i][j] do if O[i][j][k]>0 and I[i][j][k]>=3 then I[i][j][k]=23+v end end end end T:WriteVoxelChannels(rg,4,{SolidMaterialIndex=I,SolidOccupancy=O}) workspace:SetAttribute("Passo","pintou"..v) task.wait(1.5) end end) return r

-- ====================
_G.x=0 task.delay(.5,function() local T=workspace.Terrain local rg=Region3.new(Vector3.new(-80,0,-80),Vector3.new(80,112,80)) for v=1,6 do workspace:SetAttribute("Passo","vai com "..v.." slots") print("PASSO vai com "..v) task.wait(.4) local d=T:ReadVoxelChannels(rg,4,{"SolidMaterialIndex","SolidOccupancy"}) local I,O=d.SolidMaterialIndex,d.SolidOccupancy for i=1,#I do for j=1,#I[i] do for k=1,#I[i][j] do if O[i][j][k]>0 and I[i][j][k]>=3 then I[i][j][k]=23+(i%v) end end end end T:WriteVoxelChannels(rg,4,{SolidMaterialIndex=I,SolidOccupancy=O}) workspace:SetAttribute("Passo","passou "..v) print("PASSO passou "..v) task.wait(1.2) end end) return "ok"

-- ====================
task.delay(.5,function() local T=workspace.Terrain local function P(s) print("PASSO "..s) task.wait(.35) end
P("raio") local r=workspace:Raycast(Vector3.new(0,200,0),Vector3.new(0,-300,0)) P("raio ok "..r.Material.Name) P("fill grande") T:FillBlock(CFrame.new(0,-60,0),Vector3.new(1000,100,1000),Enum.Material.Slate) P("fill ok")
for _,L in ipairs({32,48,64}) do local S=L*4 local rg=Region3.new(Vector3.new(-256,-256,-256),Vector3.new(-256+S,-256+S,-256+S)) P("le "..L) local d=T:ReadVoxelChannels(rg,4,{"SolidMaterialIndex","SolidOccupancy"}) P("leu "..L) local I,O=d.SolidMaterialIndex,d.SolidOccupancy for i=1,#I do for j=1,#I[i] do for k=1,#I[i][j] do if O[i][j][k]>0 and I[i][j][k]>=3 then I[i][j][k]=25 end end end end P("escreve "..L) T:WriteVoxelChannels(rg,4,{SolidMaterialIndex=I,SolidOccupancy=O}) P("escreveu "..L) end end) return "ok"

-- ====================
task.delay(.5,function() local T=workspace.Terrain local function P(s) print("PASSO "..s) task.wait(.3) end
local function pinta(a,b,f) local rg=Region3.new(a,b) local d=T:ReadVoxelChannels(rg,4,{"SolidMaterialIndex","SolidOccupancy"}) local I,O=d.SolidMaterialIndex,d.SolidOccupancy for i=1,#I do for j=1,#I[i] do for k=1,#I[i][j] do if O[i][j][k]>0 and I[i][j][k]>=3 then I[i][j][k]=f(i,j,k) end end end end T:WriteVoxelChannels(rg,4,{SolidMaterialIndex=I,SolidOccupancy=O}) end
P("rapida 1 slot") for x=-512,511,256 do for z=-512,511,256 do pinta(Vector3.new(x,-256,z),Vector3.new(x+256,0,z+256),function() return 24 end) task.wait() end end P("rapida ok")
for v=7,10 do P("mistura "..v) pinta(Vector3.new(-80,0,-80),Vector3.new(80,112,80),function(i) return 23+i%v end) P("ok "..v) task.wait(.5) end
P("mistura 10 rapida") for x=-512,511,256 do for z=-512,511,256 do pinta(Vector3.new(x,-256,z),Vector3.new(x+256,0,z+256),function(i) return 23+i%10 end) task.wait() end end P("tudo ok") end) return "ok"

-- ====================
task.delay(.5,function() local T=workspace.Terrain local function P(s) print("PASSO "..s) task.wait(.3) end
P("um novo") T:SetMaterialSlot(33,Enum.Material.Rock,"",Color3.new(1,.5,.5)) P("ok um") P("re-set usado") T:SetMaterialSlot(25,Enum.Material.Slate,"",Color3.new(.5,1,.5)) P("ok reset") P("varios novos") for i=34,42 do T:SetMaterialSlot(i,Enum.Material.Rock,"",Color3.new(.5,.5,1)) end P("ok varios") task.wait(1) P("novos+pinta") for i=43,50 do T:SetMaterialSlot(i,Enum.Material.Rock,"",Color3.new(.5,.9,1)) end
for x=-512,511,256 do for z=-512,511,256 do local rg=Region3.new(Vector3.new(x,-256,z),Vector3.new(x+256,0,z+256)) local d=T:ReadVoxelChannels(rg,4,{"SolidMaterialIndex","SolidOccupancy"}) local I,O=d.SolidMaterialIndex,d.SolidOccupancy for i=1,#I do for j=1,#I[i] do for k=1,#I[i][j] do if O[i][j][k]>0 and I[i][j][k]>=3 then I[i][j][k]=43+i%8 end end end end T:WriteVoxelChannels(rg,4,{SolidMaterialIndex=I,SolidOccupancy=O}) task.wait() end end P("tudo ok 2") end) return "ok"

-- ====================
workspace.CurrentCamera.CFrame=CFrame.lookAt(Vector3.new(200,140,220),Vector3.new(0,30,0)) task.delay(.5,function() local T=workspace.Terrain local E=Enum.Material local R=Random.new(1)
for r=1,45 do for i=23,33 do T:SetMaterialSlot(i,(i+r)%2==0 and E.Rock or E.Slate,"",Color3.fromHSV(R:NextNumber(),.5,.8)) end if r%5==0 then print("PASSO rajada "..r) end task.wait(.25) end
for r=1,25 do local a=Vector3.new(-256+256*(r%2),-256,-256) local rg=Region3.new(a,a+Vector3.new(256,384,256)) local d=T:ReadVoxelChannels(rg,4,{"SolidMaterialIndex","SolidOccupancy"}) local I,O=d.SolidMaterialIndex,d.SolidOccupancy for i=1,#I do for j=1,#I[i] do for k=1,#I[i][j] do if O[i][j][k]>0 and I[i][j][k]>=3 then I[i][j][k]=23+(i+j+r)%11 end end end end T:WriteVoxelChannels(rg,4,{SolidMaterialIndex=I,SolidOccupancy=O}) if r%5==0 then print("PASSO pintura "..r) end task.wait(.25) end print("PASSO fim") end) return "ok"

-- ====================
local bk=game.ServerStorage.Pedras_ANTES_2612 local p=bk:FindFirstChild("Pintor") or Instance.new("ModuleScript") p.Name="Pintor" p.Source=[==[
-- troca materiais do terreno por slot, sem mexer em ocupacao nem em agua
local T=workspace.Terrain local R=4 local CH={"SolidMaterialIndex","SolidOccupancy"} local M={}
local function dn(v) return math.floor(v/R)*R end
-- area(min,max,{[de]=para},mascara(x,y,z,de))
function M.area(mn,mx,mapa,masc) local n,t0=0,os.clock()
 local x0,y0,z0,x1,y1,z1=dn(mn.X),dn(mn.Y),dn(mn.Z),dn(mx.X)+R,dn(mx.Y)+R,dn(mx.Z)+R local P=64*R
 for x=x0,x1-1,P do for z=z0,z1-1,P do for y=y0,y1-1,P do
  local a=Vector3.new(x,y,z) local rg=Region3.new(a,Vector3.new(math.min(x+P,x1),math.min(y+P,y1),math.min(z+P,z1))) local d=T:ReadVoxelChannels(rg,R,CH) local I,O=d.SolidMaterialIndex,d.SolidOccupancy local m=0
  for i=1,#I do local Ii,Oi=I[i],O[i] local px=a.X+(i-.5)*R for j=1,#Ii do local Ij,Oj=Ii[j],Oi[j] local py=a.Y+(j-.5)*R for k=1,#Ij do local q=mapa[Ij[k]] if q and Oj[k]>0 and (not masc or masc(px,py,a.Z+(k-.5)*R,Ij[k])) then Ij[k]=q m+=1 end end end end
  if m>0 then T:WriteVoxelChannels(rg,R,{SolidMaterialIndex=I,SolidOccupancy=O}) n+=m task.wait(.05) end if os.clock()-t0>.1 then task.wait() t0=os.clock() end
 end end end return n end
-- dentro(semente,raio,mapa,fundo): enche o vazio coberto a partir da semente e pinta a rocha ate 'fundo' celulas
function M.dentro(s,raio,mapa,fundo,ry) ry=ry or raio local a=Vector3.new(dn(s.X-raio),dn(s.Y-ry),dn(s.Z-raio)) local b=Vector3.new(dn(s.X+raio)+R,dn(s.Y+ry)+R,dn(s.Z+raio)+R) local rg=Region3.new(a,b) local d=T:ReadVoxelChannels(rg,R,CH) local I,O=d.SolidMaterialIndex,d.SolidOccupancy local X,Y,Z=#I,#I[1],#I[1][1] task.wait()
 local cob={} for i=1,X do cob[i]={} for k=1,Z do local t=0 for j=Y,1,-1 do if O[i][j][k]>=.5 then t=j break end end cob[i][k]=t end end
 local function ar(i,j,k) return O[i][j][k]<.5 and j<cob[i][k] end local vis={} local function id(i,j,k) return ((i-1)*Y+(j-1))*Z+k end
 local i,j,k=math.floor((s.X-a.X)/R)+1,math.floor((s.Y-a.Y)/R)+1,math.floor((s.Z-a.Z)/R)+1 local t=0 while j<Y and not ar(i,j,k) and t<14 do j+=1 t+=1 end if not ar(i,j,k) then return 0,"semente fora" end
 local fila={{i,j,k}} vis[id(i,j,k)]=true local h=1 local D={{1,0,0},{-1,0,0},{0,1,0},{0,-1,0},{0,0,1},{0,0,-1}} local t0=os.clock()
 while h<=#fila do local q=fila[h] h+=1 for _,e in ipairs(D) do local x,y,z=q[1]+e[1],q[2]+e[2],q[3]+e[3] if x>=1 and y>=1 and z>=1 and x<=X and y<=Y and z<=Z then local w=id(x,y,z) if not vis[w] and ar(x,y,z) then vis[w]=true fila[#fila+1]={x,y,z} end end end if h%4000==0 and os.clock()-t0>.1 then task.wait() t0=os.clock() end end
 local n=0 local F=fundo or 2 for q=1,#fila do local c=fila[q] for dx=-F,F do local x=c[1]+dx if x>=1 and x<=X then for dy=-F,F do local y=c[2]+dy if y>=1 and y<=Y then local L=I[x][y] local oo=O[x][y] for z=math.max(1,c[3]-F),math.min(Z,c[3]+F) do local m=mapa[L[z]] if m and oo[z]>0 then L[z]=m n+=1 end end end end end end if q%3000==0 and os.clock()-t0>.1 then task.wait() t0=os.clock() end end
 if n>0 then T:WriteVoxelChannels(rg,R,{SolidMaterialIndex=I,SolidOccupancy=O}) end return n,#fila end
return M]==] p.Parent=bk
task.delay(.3,function() local M=require(p:Clone()) for _,c in ipairs({{"DS",Vector3.new(-5212,1222,-1650),190},{"SN",Vector3.new(-3661,1075,1295),200},{"MG",Vector3.new(-4181,755,296),200}}) do print("PASSO vai "..c[1]) task.wait(.3) local n,f=M.dentro(c[2],c[3],{[3]=23,[8]=29},2,110) print("PASSO "..c[1].." pintou "..tostring(n).." vazio "..tostring(f)) task.wait(1) end print("PASSO fim cavernas") end) return "ok"

-- ====================
local bk=game.ServerStorage.Pedras_ANTES_2612 local p=bk.Pintor local s=p.Source s=s:gsub("return M%s*$","") p.Source=s..[==[
-- faixa(x0,x1,z0,z1,mapa,masc,neve,nome): so a casca visivel (raios a cada 32) ; masc(x,z)->0..1 ; neve(x,y,z,perto)->bool usa a neve vizinha
local rp=RaycastParams.new() rp.FilterType=Enum.RaycastFilterType.Include rp.FilterDescendantsInstances={T} rp.IgnoreWater=true
function M.faixa(x0,x1,z0,z1,mapa,masc,neve,nome,ymin) local P,n,t0,cz=256,0,os.clock(),0 local V=Vector3.new
 for x=x0,x1-1,P do for z=z0,z1-1,P do local lo,hi=1e9,-1e9 local tem=false for i=0,8 do for k=0,8 do local a,b=x+i*32,z+k*32 if not masc or masc(a,b)>0 then tem=true local r=workspace:Raycast(V(a,2300,b),V(0,-2700,0),rp) if r then lo=math.min(lo,r.Position.Y) hi=math.max(hi,r.Position.Y) end end end end
  if tem and hi>-1e8 then lo=math.max(lo-60,ymin or -400) hi+=44 for y=dn(lo),hi,P do local pad=neve and 12 or 0 local a=V(x-pad,y-pad,z-pad) local b=V(x+P+pad,math.min(y+P,dn(hi)+R)+pad,z+P+pad) local rg=Region3.new(a,b) local d=T:ReadVoxelChannels(rg,R,CH) local I,O=d.SolidMaterialIndex,d.SolidOccupancy local X,Y,Z=#I,#I[1],#I[1][1] local q=pad/R local m=0 local muda={}
   for i=1+q,X-q do local px=a.X+(i-.5)*R local Ii,Oi=I[i],O[i] for j=1+q,Y-q do local py=a.Y+(j-.5)*R local Ij,Oj=Ii[j],Oi[j] for k=1+q,Z-q do local de=Ij[k] local pr=mapa[de] if pr and Oj[k]>0 then local pz=a.Z+(k-.5)*R local ok=true
     if masc then ok=masc(px,pz)+math.noise(px/70,pz/70,py/70)*.35>.5 end
     if ok and neve then local perto=false for h=1,3 do if Ii[j+h][k]==10 or I[i+h][j][k]==10 or I[i-h][j][k]==10 or Ij[k+h]==10 or Ij[k-h]==10 or Ii[j-h][k]==10 then perto=true break end end ok=neve(px,py,pz,perto) end
     if ok then if neve then muda[#muda+1]={Ij,k,pr} else Ij[k]=pr end m+=1 end end end end if os.clock()-t0>.06 then task.wait() t0=os.clock() end end
   for _,c in ipairs(muda) do c[1][c[2]]=c[3] end
   if m>0 then T:WriteVoxelChannels(rg,R,{SolidMaterialIndex=I,SolidOccupancy=O}) n+=m task.wait(.05) end cz+=1 if cz%40==0 then print("PASSO "..nome.." blocos "..cz.." x "..x.." trocados "..n) end end end end end return n,cz end
return M]==]
local function s01(a,b,v) local t=math.clamp((v-a)/(b-a),0,1) return t*t*(3-2*t) end
task.delay(.3,function() local M=require(p:Clone()) local t=os.clock() local n,c=M.faixa(-3072,11776,7168,12800,{[3]=26,[8]=27,[10]=28},function(x,z) return s01(7350,8050,z)*s01(-3000,-2400,x)*(1-s01(11000,11600,x)) end,nil,"corr") print("PASSO FIM corr "..n.." blocos "..c.." em "..math.floor(os.clock()-t)) end) return "ok"

-- ====================
local bk=game.ServerStorage.Pedras_ANTES_2612 local p=bk.Pintor local s=p.Source
if not s:find("neveTeto") then s=s:gsub("function M%.dentro%(s,raio,mapa,fundo,ry%)","function M.dentro(s,raio,mapa,fundo,ry,neveTeto)") local a="if n>0 then T:WriteVoxelChannels(rg,R,{SolidMaterialIndex=I,SolidOccupancy=O}) end return n,#fila end" local i,j=s:find(a,1,true) assert(i) s=s:sub(1,i-1)..[[if neveTeto then for q=1,#fila do local c=fila[q] for dx=-1,1 do local x=c[1]+dx if x>=1 and x<=X then for dy=1,F+1 do local y=c[2]+dy if y<=Y then local L=I[x][y] for z=math.max(1,c[3]-1),math.min(Z,c[3]+1) do if L[z]==10 and O[x][y][z]>0 then L[z]=neveTeto n+=1 end end end end end end if q%6000==0 and os.clock()-t0>.1 then task.wait() t0=os.clock() end end end
 ]]..s:sub(i) p.Source=s end
-- LoboKit por UpdateSourceAsync (mais de 200 mil letras)
local L=game.ServerScriptService.LoboAncestral_Kit.LoboKit_Servidor local t=L.Source local r="" if not t:find("Ovo.parado",1,true) then local i=t:find('				local m = Instance.new("Model"); m.Name = "Ninho_LoboAncestral"',1,true) local j=t:find('				local pr = Instance.new("ProximityPrompt"); pr.ActionText = "Pegar ovo"; pr.ObjectText = "Ovo de Lobo Ancestral"',1,true) assert(i and j and j>i and j-i<1800,"bloco lobo")
 t=t:sub(1,i-1)..[[
				-- 26/12 (usuario: "o certo seria um ninho do animal no bioma"): o mesmo ninho trancado e o mesmo ovo do Refugio
				local Bi = require(game:GetService("ServerScriptService"):WaitForChild("Refugio_Biomas"))
				local m, forro = Bi.Ninhos.folhas(workspace, base.Position); m.Name = "Ninho_LoboAncestral"
				local ovo = Bi.Ovo.parado(m, "Ovo", forro, "lobo", 0.6)
]]..t:sub(j) local a="				m.PrimaryPart = fundo; m.Parent = workspace\n" local i2,j2=t:find(a,1,true) assert(i2) t=t:sub(1,i2-1)..t:sub(j2+1) local f,e=loadstring(t) assert(f,e) game:GetService("ScriptEditorService"):UpdateSourceAsync(L,function() return t end) r="lobo "..#L.Source end
local function acha(n) for _,s in ipairs({game.StarterPlayer,game.ReplicatedStorage,game.StarterGui,game.ReplicatedFirst}) do for _,d in ipairs(s:GetDescendants()) do if d.Name==n and d:IsA('LuaSourceContainer') then return d end end end end
for _,c in ipairs({{'LoboKit_Cliente','			local pr = ovo:FindFirstChildOfClass("ProximityPrompt"); if pr then pr.Enabled = not pegou end','			ovo.CanCollide = not pegou; local pr = ovo:FindFirstChildOfClass("ProximityPrompt"); if pr then pr.Enabled = not pegou end'},{'CrocodilosJogador_Cliente','			local pr = o:FindFirstChildOfClass("ProximityPrompt"); if pr and pr.Enabled == some then','			o.CanCollide = not some; local pr = o:FindFirstChildOfClass("ProximityPrompt"); if pr and pr.Enabled == some then'}}) do local d=acha(c[1]) local q=d.Source if not q:find(c[3],1,true) then local i,j=q:find(c[2],1,true) assert(i,c[1]) q=q:sub(1,i-1)..c[3]..q:sub(j+1) assert(loadstring(q)) d.Source=q end r..=" | "..c[1].." "..#d.Source end
task.delay(.3,function() local T=workspace.Terrain T:SetMaterialSlot(33,Enum.Material.Slate,"Pedra_Gelida",Color3.fromRGB(222,228,236)) task.wait(.5) T:SetMaterialSlot(34,Enum.Material.Glacier,"Pedra_Geleira",Color3.fromRGB(238,242,246)) task.wait(.5) local M=require(p:Clone()) for _,c in ipairs({{"Coracao",Vector3.new(944,345,-6613),190},{"Agulha",Vector3.new(2755,430,-6607),190},{"Vigia",Vector3.new(-1758,385,-5596),190}}) do local n,a=M.dentro(c[2],c[3],{[3]=25,[8]=31,[9]=32,[24]=25,[30]=31,[18]=34},4,80,33) print("PASSO gruta "..c[1].." "..n.." ar "..tostring(a)) task.wait(.4) end bk:SetAttribute("Slots",tostring(bk:GetAttribute("Slots")).."; 33<-Snow(teto de gruta) 34<-Ice(gruta)") end)
return r

-- ====================
local bk=game.ServerStorage.Pedras_ANTES_2612 local p=bk.Pintor local s=p.Source
if not s:find("function M.interior") then s=s:gsub("return M%s*$","")..[==[
-- interior(min,max,mapa,neveTeto): pinta a rocha a ate 2 blocos de ar coberto e fechado dos lados (cavernas e minas)
function M.interior(mn,mx,mapa,neveTeto) local n,t0=0,os.clock() local P,pad=192,24 local V=Vector3.new
 for x=dn(mn.X),mx.X,P do for z=dn(mn.Z),mx.Z,P do for y=dn(mn.Y),mx.Y,P do local a=V(x-pad,y-pad,z-pad) local b=V(x+P+pad,y+P+pad+96,z+P+pad) local rg=Region3.new(a,b) local d=T:ReadVoxelChannels(rg,R,CH) local I,O=d.SolidMaterialIndex,d.SolidOccupancy local X,Y,Z=#I,#I[1],#I[1][1] local cob={} for i=1,X do cob[i]={} for k=1,Z do local t=0 for j=Y,1,-1 do if O[i][j][k]>=.5 then t=j break end end cob[i][k]=t end end
  local m=0 local muda={} local q=pad/R for i=1+q,X-q do for j=1+q,Y-q-24 do local Oj=O[i][j] for k=1+q,Z-q do if Oj[k]<.5 and j<cob[i][k] and j<cob[i-3][k] and j<cob[i+3][k] and j<cob[i][k-3] and j<cob[i][k+3] and (j<cob[i-6][k] or j<cob[i+6][k]) and (j<cob[i][k-6] or j<cob[i][k+6]) then for dx=-2,2 do for dy=-2,2 do local L=I[i+dx][j+dy] local oo=O[i+dx][j+dy] for e=k-2,k+2 do local pr=mapa[L[e]] if L[e]==10 then pr=dy>0 and neveTeto or nil end if pr and oo[e]>0 then L[e]=pr m+=1 end end end end end end end if os.clock()-t0>.08 then task.wait() t0=os.clock() end end
  if m>0 then local r2=Region3.new(V(x-pad,y-pad,z-pad),b) T:WriteVoxelChannels(r2,R,{SolidMaterialIndex=I,SolidOccupancy=O}) n+=m task.wait(.06) end end end end return n end
return M]==] assert(loadstring(s)) p.Source=s end
-- lista de cavernas
local o={} local lista={} local function add(d,mapa,teto) local lo,hi if d:IsA("Model") then local c,t=d:GetBoundingBox() lo,hi=c.Position-t/2,c.Position+t/2 else for _,q in ipairs(d:GetDescendants()) do if q:IsA("BasePart") then lo=lo and lo:Min(q.Position-q.Size/2) or q.Position-q.Size/2 hi=hi and hi:Max(q.Position+q.Size/2) or q.Position+q.Size/2 end end end if lo then table.insert(lista,{d.Name,lo-Vector3.new(24,20,24),hi+Vector3.new(24,20,24),mapa,teto}) end end
local W=workspace local CAV={[3]=23,[8]=29} local GEL={[3]=25,[8]=31,[9]=32,[24]=25,[30]=31}
for _,d in ipairs(W.Floresta_Blender:GetDescendants()) do if (d.Name:find("^Caverna_Urso") or d.Name=="Caverna_Montanha_Urso" or (d.Parent.Name=="Exp_Ursos")) and (d:IsA("Model") or d:IsA("Folder")) then add(d,CAV) end end
local m5=W.Montanhas_Altas:FindFirstChild("M5_Cavernas",true) if m5 then for _,c in ipairs(m5:GetChildren()) do add(c,CAV) end end
for _,r in ipairs(W:GetChildren()) do local e=r:FindFirstChild("Exploracao") local c=e and e:FindFirstChild("Cavernas") if c then for _,k in ipairs(c:GetChildren()) do add(k,r.Name:find("Tundra") and GEL or CAV,r.Name:find("Tundra") and 33 or nil) end end end
for _,n in ipairs({"Mina_Abandonada","Mina_do_Penhasco","SM2_Grutas_Marinhas","Formacoes_Gelo_Gruta"}) do local d=W:FindFirstChild(n,true) if d then add(d,n:find("Gelo") and GEL or CAV,n:find("Gelo") and 33 or nil) end end
local vol=0 for _,l in ipairs(lista) do local t=l[3]-l[2] vol+=math.max(1,t.X*t.Y*t.Z/192^3) table.insert(o,string.format("%s %d,%d,%d t %d,%d,%d",l[1],(l[2].X+l[3].X)/2,(l[2].Y+l[3].Y)/2,(l[2].Z+l[3].Z)/2,t.X,t.Y,t.Z)) end
_G.listaCav=lista return "blocos "..math.floor(vol).." cavernas "..#lista.."\n"..table.concat(o,"\n"):sub(1,5000)

-- ====================
local S=game.ServerScriptService.Basilisco_Mundo; local P=game.ServerStorage.Basilisco_Pacote; local V=Vector3.new
local cs=S:FindFirstChild("Casa") or Instance.new("ModuleScript"); cs.Name="Casa"; cs.Source=[==[
-- Basilisco_Mundo/Casa (26/12): o lugar onde o Basilisco vive. Troca o gramado por lama em volta do ninho (e das camas de descanso) e poe raizes, troncos, juncos,
-- samambaias e ossos do proprio Pantano na beira, assentados no chao. A lama so troca o material do terreno (a altura nao muda) e volta ao que era quando o ninho some.
local V = Vector3.new; local XZ = V(1, 0, 1); local T = workspace.Terrain; local Casa = {}
local rT = RaycastParams.new(); rT.FilterType = Enum.RaycastFilterType.Include; rT.FilterDescendantsInstances = { T }; rT.IgnoreWater = true
local function chao(x, z, y) local r = workspace:Raycast(V(x, y + 14, z), V(0, -34, 0), rT); return r and r.Position.Y, r and r.Normal end; Casa.chao = chao
local TROCA = {}; for _, n in ipairs({ "Grass", "LeafyGrass", "Ground", "Mud", "Sand" }) do TROCA[Enum.Material[n]] = true end
-- circulos: { {Vector3, raio}, ... }. Devolve a funcao que desfaz.
function Casa.lama(circulos, semente)
	local a, b = V(1e9, 1e9, 1e9), V(-1e9, -1e9, -1e9); for _, c in ipairs(circulos) do a = a:Min(c[1] - V(c[2] + 4, 9, c[2] + 4)); b = b:Max(c[1] + V(c[2] + 4, 9, c[2] + 4)) end
	local reg = Region3.new(a, b):ExpandToGrid(4); local canais = { "SolidMaterial" }; local d = T:ReadVoxelChannels(reg, 4, canais); local M = d.SolidMaterial; local canto = reg.CFrame.Position - reg.Size / 2; local mudou = {}
	for x = 1, #M do for y = 1, #M[x] do for z = 1, #M[x][y] do local m = M[x][y][z]
		if TROCA[m] and m ~= Enum.Material.Mud then local p = canto + V(x - 0.5, y - 0.5, z - 0.5) * 4; for _, c in ipairs(circulos) do local v = (p - c[1]) * XZ; if v.Magnitude < c[2] * (0.94 + 0.3 * math.noise(p.X / 9, p.Z / 9, semente or 0)) then table.insert(mudou, { x, y, z, m }); M[x][y][z] = Enum.Material.Mud; break end end end
	end end end
	if #mudou == 0 then return function() end end; T:WriteVoxelChannels(reg, 4, { SolidMaterial = M })
	return function() local q = T:ReadVoxelChannels(reg, 4, canais); for _, k in ipairs(mudou) do if q.SolidMaterial[k[1]][k[2]][k[3]] == Enum.Material.Mud then q.SolidMaterial[k[1]][k[2]][k[3]] = k[4] end end; T:WriteVoxelChannels(reg, 4, { SolidMaterial = q.SolidMaterial }) end, #mudou
end
-- assenta um molde: gira, inclina com o chao e afunda ate o ponto mais alto da base ficar enterrado (nada flutua)
local function assentar(pai, molde, p, giro, k, fundo, deita)
	local m = molde:Clone(); if k ~= 1 then m:ScaleTo(k) end; local _, n = chao(p.X, p.Z, p.Y); n = deita and n or V(0, 1, 0); local r = V(math.cos(giro), 0, math.sin(giro)); local f = r:Cross(n).Unit; r = n:Cross(f).Unit
	m:PivotTo(CFrame.fromMatrix(p, r, n, r:Cross(n).Unit)); local e = m:GetExtentsSize(); local lo = 1e9; local hx, hz = e.X * 0.34, e.Z * 0.34
	for _, q in ipairs({ { 0, 0 }, { hx, hz }, { -hx, hz }, { hx, -hz }, { -hx, -hz } }) do local w = m:GetPivot() * V(q[1], 0, q[2]); local y = chao(w.X, w.Z, p.Y); if y then lo = math.min(lo, y - (w.Y - p.Y)) end end
	m:PivotTo(m:GetPivot() + V(0, (lo < 1e8 and lo or p.Y) - p.Y - (fundo or 0) * k, 0)); m.Parent = pai; return m
end
-- plano: { {molde, quantos, raioMin, raioMax, escalaMin, escalaMax, fundo, folga, deita} }. evita: { {Vector3, raio} } (posto da mae, caminho)
function Casa.enfeitar(pai, c0, plano, evita, rng, moldes)
	local lv = OverlapParams.new(); lv.RespectCanCollide = true; lv.FilterType = Enum.RaycastFilterType.Exclude; lv.FilterDescendantsInstances = { T }; local postos = {}; local n = 0
	for _, L in ipairs(plano) do local mo = moldes:FindFirstChild(L[1]); if mo then
		for _ = 1, L[2] do for _ = 1, 24 do
			local a = rng:NextNumber(0, 6.2832); local d = rng:NextNumber(L[3], L[4]); local x, z = c0.X + math.cos(a) * d, c0.Z + math.sin(a) * d; local y, nm = chao(x, z, c0.Y); local ok = y ~= nil and math.abs(y - c0.Y) < 5 and nm.Y > 0.86; local p = ok and V(x, y, z)
			if ok then local w = workspace:Raycast(p + V(0, 20, 0), V(0, -21, 0)); if w and w.Material == Enum.Material.Water then ok = L[10] == true end end
			if ok then for _, e in ipairs(evita) do if ((p - e[1]) * XZ).Magnitude < e[2] + L[8] then ok = false; break end end end
			if ok then for _, e in ipairs(postos) do if ((p - e[1]) * XZ).Magnitude < (e[2] + L[8]) * 0.85 then ok = false; break end end end
			if ok and #workspace:GetPartBoundsInRadius(p + V(0, 3, 0), L[8], lv) > 0 then ok = false end
			if ok then assentar(pai, mo, p, L[11] and a + 1.5708 + rng:NextNumber(-0.3, 0.3) or rng:NextNumber(0, 6.2832), rng:NextNumber(L[5], L[6]), L[7], L[9]); table.insert(postos, { p, L[8] }); n += 1; break end
		end end
	end end; return n
end
-- {molde, quantos, de, ate, escala de, escala ate, enterra, folga, acompanha o chao, aceita agua rasa, de lado para o centro}
Casa.NINHO = { { "Raizes", 3, 15, 19, 1.1, 1.5, 0.5, 5, false, false, true }, { "Tronco", 2, 17, 23, 1.2, 1.6, 0.5, 4.5, true, false, true }, { "Ossos", 2, 13, 17, 0.8, 1.0, 0.1, 3.5, true }, { "Junco", 7, 17, 25, 0.8, 1.15, 0.2, 2.5, false, true }, { "Samambaia", 4, 18, 26, 0.6, 0.85, 0.2, 3.5, false }, { "Cogumelos", 3, 14, 22, 0.9, 1.3, 0.15, 1.5, true } }
Casa.CAMA = { { "Tronco", 1, 15, 19, 1.2, 1.6, 0.5, 4.5, true, false, true }, { "Raizes", 1, 15, 19, 1.0, 1.4, 0.5, 5, false, false, true }, { "Ossos", 1, 12, 16, 0.7, 0.9, 0.1, 3.5, true }, { "Junco", 6, 15, 23, 0.8, 1.15, 0.2, 2.5, false, true }, { "Samambaia", 2, 17, 24, 0.6, 0.85, 0.2, 3.5, false } }
return Casa
]==]; cs.Parent=S
local function rep(s,a,b) local x,y=s:find(a,1,true); assert(x and not s:find(a,y+1,true),a:sub(1,60)); return s:sub(1,x-1)..b..s:sub(y+1) end
local s=S.Source
s=rep(s,'local Corpo, IA, Mapa, Dados = require(script.Corpo), require(script.IA), require(script.Mapa), require(script.Dados)','local Corpo, IA, Mapa, Dados, Casa = require(script.Corpo), require(script.IA), require(script.Mapa), require(script.Dados), require(script.Casa)')
s=rep(s,'	local x = { m = n, marca = marca, c0 = c0, ovo = ovos[1] }; local s\n',[==[	-- a casa: chao de lama embaixo do ninho e do posto da mae, com raizes, troncos, juncos e ossos na beira (nada no lugar onde ela deita nem na frente dela)
	local desfaz = Casa.lama({ { c0, 17 }, { posto + dir * 7, 9 }, { posto - dir * 7, 9 } }, c0.X % 17); local enf = Instance.new("Model"); enf.Name = "Casa"; enf.Parent = n; local evita = { { c0, 10.4 } }; for f = -20, 26, 5 do table.insert(evita, { posto + dir * f, 5 }) end
	if pacote:FindFirstChild("Casa") then Casa.enfeitar(enf, c0, Casa.NINHO, evita, rng, pacote.Casa) end
	local x = { m = n, marca = marca, c0 = c0, ovo = ovos[1], desfaz = desfaz, posto = posto }; local s
]==])
s=rep(s,'x.mae.m:Destroy() end; n:Destroy() end end','x.mae.m:Destroy() end; n:Destroy(); x.desfaz() end end')
s=rep(s,'if s.est == "luta" then s:voltar() end end end','if s.est == "luta" then s:voltar() end; if s.mae and s.op.ninho.Parent and not perto(s.op.posto, C.dorme) then s.c.pos = s.op.posto; s.c.vel = 0; s:estado("guarda", 25) end end end      -- ninguem por perto: a mae ja esta de volta ao lado do ninho')
s=rep(s,'Finos = Color3.fromRGB(70, 82, 44), palha','Finos = Color3.fromRGB(96, 112, 56), palha'); S.Source=s
-- moldes
local K=P:FindFirstChild("Casa") or Instance.new("Folder"); K.Name="Casa"; K:ClearAllChildren(); K.Parent=P
local L=workspace.Pantano_Nebuloso; local o={}
local function molde(nome,fonte)
 local m=Instance.new("Model"); m.Name=nome; local ps={}; local c=fonte:Clone(); if c:IsA("BasePart") then ps={c} else for _,q in ipairs(c:GetDescendants()) do if q:IsA("BasePart") then ps[#ps+1]=q end end end
 for _,q in ipairs(ps) do q.Anchored=true; q.Parent=m; for _,x in ipairs(q:GetChildren()) do if x:IsA("BasePart") then x.Parent=m end end end
 local cf,sz=m:GetBoundingBox(); m.WorldPivot=CFrame.new(cf.Position-V(0,sz.Y/2,0)); m:PivotTo(CFrame.new()); m.Parent=K; o[#o+1]=("%s %s partes=%d col=%s"):format(nome,tostring(sz),#ps,tostring(ps[1] and ps[1].CanCollide)); return m
end
molde("Raizes",L.Vegetacao_Solo:FindFirstChild("raizes",true)); molde("Cogumelos",L.Vegetacao_Solo:FindFirstChild("cogumelos",true)); molde("Tronco",workspace.Agua_Fundo.Pantano:FindFirstChild("tronco",true))
molde("Ossos",workspace.Floresta_Blender.Exp_Ursos.Caverna_Montanha_Urso.Vestigios.Ossos_Alcova_Leste); 
local j=L.Vegetacao_Solo:FindFirstChild("Junco_Brejo",true); local jj; for _,q in ipairs(L.Vegetacao_Solo:GetDescendants()) do if q.Name=="Junco_Brejo" and q:IsA("Model") then local n=0 for _,x in ipairs(q:GetDescendants()) do if x:IsA("BasePart") then n+=1 end end if n==1 then jj=q break end end end molde("Junco",jj or j)
molde("Samambaia",L.Vegetacao_Solo:FindFirstChild("Samambaia_R_B",true))
return table.concat(o,"\n")

-- ====================
local R=_G.RIOS local T=workspace.Terrain local AIR,MUD=Enum.Material.Air,Enum.Material.Mud local t0=os.clock() local Y0,Y1=-32,72 local n,cols,vol=0,0,0 local ch={"SolidMaterial","SolidOccupancy","LiquidOccupancy"}
local ks={} for k in R.grade do ks[#ks+1]=k end
for _,k in ks do local gz=((k+5000)%10000)-5000 local gx=(k-gz)/10000 local x0,z0=gx*64,gz*64 local C=table.create(256) local tem=false
 for i=0,15 do for j=0,15 do local c=R.cap(x0+i*4+2,z0+j*4+2) if c then C[i*16+j+1]=c tem=true end end end
 if tem then local reg=Region3.new(Vector3.new(x0,Y0,z0),Vector3.new(x0+64,Y1,z0+64)) local D=T:ReadVoxelChannels(reg,4,ch) local M,S,L=D.SolidMaterial,D.SolidOccupancy,D.LiquidOccupancy local ny=(Y1-Y0)/4 local mudou=false
  for i=1,16 do for j=1,16 do local c=C[(i-1)*16+j] if c then local top for y=ny,1,-1 do if S[i][y][j]>0 then top=y break end end
   if top then local h=Y0+(top-1)*4+S[i][top][j]*4 if c<h-0.3 then local mt=M[i][top][j] cols+=1 mudou=true local fundo=c<9.2
    for y=1,top do local yb=Y0+(y-1)*4 local o=math.clamp((c-yb)/4,0,1) if o<0.04 then o=0 end if o<S[i][y][j] then vol+=S[i][y][j]-o S[i][y][j]=o if o==0 then M[i][y][j]=AIR end end
     if S[i][y][j]>0 and yb+4>c-5 then M[i][y][j]=fundo and MUD or mt end
     if yb<8 and S[i][y][j]<1 then L[i][y][j]=1 end end end end end end end
  if mudou then T:WriteVoxelChannels(reg,4,D) n+=1 end if n%6==0 then task.wait() end end end
return string.format("%d blocos, %d colunas, %.0f mil studs3, %.1fs",n,cols,vol*64/1000,os.clock()-t0)

-- ====================
local R=_G.RIOS local T=workspace.Terrain local AIR,MUD=Enum.Material.Air,Enum.Material.Mud local t0=os.clock() local Y0,Y1=-32,72 local n,cols,vol=0,0,0 local ch={"SolidMaterial","SolidOccupancy","LiquidOccupancy"}
local ks={} for k in R.grade do ks[#ks+1]=k end
for _,k in ks do local gz=((k+5000)%10000)-5000 local gx=(k-gz)/10000 local x0,z0=gx*64,gz*64 local C=table.create(256) local tem=false
 for i=0,15 do for j=0,15 do local c=R.cap(x0+i*4+2,z0+j*4+2) if c then C[i*16+j+1]=c tem=true end end end
 if tem then local reg=Region3.new(Vector3.new(x0,Y0,z0),Vector3.new(x0+64,Y1,z0+64)) local D=T:ReadVoxelChannels(reg,4,ch) local M,S,L=D.SolidMaterial,D.SolidOccupancy,D.LiquidOccupancy local ny=(Y1-Y0)/4 local mudou=false
  for i=1,16 do for j=1,16 do local c=C[(i-1)*16+j] if c then local top for y=ny,1,-1 do if S[i][y][j]>0 then top=y break end end
   if top then local h=Y0+(top-1)*4+S[i][top][j]*4 if c<h-0.3 then local mt=M[i][top][j] cols+=1 mudou=true local fundo=c<9.2
    for y=1,top do local yb=Y0+(y-1)*4 local o=math.clamp((c-yb)/4,0,1) if o<0.04 then o=0 end if o<S[i][y][j] then vol+=S[i][y][j]-o S[i][y][j]=o if o==0 then M[i][y][j]=AIR end end
     if S[i][y][j]>0 and yb+4>c-5 then M[i][y][j]=fundo and MUD or mt end
     if yb<8 and S[i][y][j]<1 then L[i][y][j]=1 end end end end end end end
  if mudou then T:WriteVoxelChannels(reg,4,{SolidMaterial=M,SolidOccupancy=S,LiquidOccupancy=L}) n+=1 end if n%6==0 then task.wait() end end end
return string.format("%d blocos, %d colunas, %.0f mil studs3, %.1fs",n,cols,vol*64/1000,os.clock()-t0)

-- ====================
local R=_G.RIOS local V3=Vector3.new local P=workspace.Pantano_Nebuloso local bk=game.ServerStorage.Rios_ANTES_2912 local G=Instance.new("Folder") G.Name="Itens_antes" local fora=Instance.new("Folder") fora.Name="Itens_retirados" fora.Parent=bk
local arv={} for _,f in P.Vegetacao_Arvores:GetChildren() do for _,m in f:GetChildren() do local p=m:GetPivot().Position arv[m]=p end end
local rng=Random.new(29) local c={baixou=0,mudou=0,retirou=0,ficou=0,fundo=0} local function perto(q,d,eu) for m,p in arv do if m~=eu and math.abs(p.X-q.X)<d and (p.X-q.X)^2+(p.Z-q.Z)^2<d*d then return true end end end
for k,i in R.itens do local m=i.m local g1=i.g0 and R.chao(i.p.X,i.p.Z) if g1 and g1<i.g0-0.25 then local x=m:Clone() x.Parent=G
 local function vai(q,dy) local off=V3(q.X-i.p.X,dy,q.Z-i.p.Z) m:PivotTo(i.cf+off) i.novo=q end
 local vit=m.Name:find("Vitoria") local junco=m.Name:find("Junco")
 if i.t=="fundo" then vai(i.p,g1-i.g0) c.fundo+=1 elseif vit then c.ficou+=1
 elseif g1>8.4 or junco and g1>5.6 then vai(i.p,g1-i.g0) c.baixou+=1
 else local s,md for _,a in R.amostras do local d=(a.x-i.p.X)^2+(a.z-i.p.Z)^2 if not md or d<md then md,s=d,a end end local base=math.atan2(i.p.Z-s.z,i.p.X-s.x) local ok
  for t=1,90 do local a=base+rng:NextNumber(-1,1)*(0.35+t*0.03) local alvo=i.t=="arvore" and rng:NextNumber(12,40) or i.t=="solo" and rng:NextNumber(junco and -3 or 3,junco and 5 or 22) or rng:NextNumber(10,22) local r=s.w+alvo+(t>45 and rng:NextNumber(0,25) or 0) local q=V3(s.x+math.cos(a)*r,0,s.z+math.sin(a)*r) local g,nn=R.chao(q.X,q.Z) local min=junco and 5.8 or i.t=="arvore" and 9 or 8.5
   if g and g>min and nn.Y>0.86 and not (i.t=="arvore" and perto(q,13,m)) and not (i.t~="arvore" and perto(q,3.5,m)) then local livre=true for _,z in R.prot do local l=z.c:PointToObjectSpace(V3(q.X,z.c.Y,q.Z)) if math.abs(l.X)<z.s.X+9 and math.abs(l.Z)<z.s.Z+9 then livre=false break end end if livre then vai(q,g-i.g0) if arv[m] then arv[m]=q end ok=true break end end end
  if ok then c.mudou+=1 else m.Parent=fora c.retirou+=1 end end end if k%60==0 then task.wait() end end
G.Parent=bk local s="" for k,v in c do s..=k.."="..v.." " end return s

-- ====================
local R=_G.RIOS local V3=Vector3.new local P=workspace.Pantano_Nebuloso.Travessias local c=V3(5724,0,976) local best for a=-25,25,5 do local d=V3(math.cos(math.rad(a)),0,math.sin(math.rad(a))) for dx=-10,10,2 do local m=c+d*dx local g1,g2=R.chao(m.X+d.X*45,m.Z+d.Z*45),R.chao(m.X-d.X*45,m.Z-d.Z*45) if g1 and g2 and g1>9.5 and g2>9.5 then local n=math.abs(g1-g2)+math.abs(a)*.02 if not best or n<best.n then best={n=n,d=d,m=m,g1=g1,g2=g2} end end end end
if not best then local s={} for t=-60,60,6 do s[#s+1]=t..":"..math.floor(R.chao(5724+t,976)) end return table.concat(s," ") end
local n=P.Passarela_Pantano_7:Clone() n.Name="Passarela_Pantano_8" local y=(best.g1+best.g2)/2+0.35+1.316-0.5 local inc=math.atan2(best.g2-best.g1,90) n:PivotTo(CFrame.lookAt(V3(best.m.X,y,best.m.Z),V3(best.m.X,y,best.m.Z)+best.d)*CFrame.Angles(-inc,0,0)) n.Parent=P
local s={} for _,d in n:GetDescendants() do if d.Name=="Colisor_Piso" then local p=d.Position local g=R.chao(p.X,p.Z) s[#s+1]=string.format("%.0f piso %.1f chao %.1f",p.X,p.Y+.5,g) end end
local cm=workspace.CurrentCamera cm.CFrame=CFrame.lookAt(V3(5660,48,1030),V3(5735,9,970)) cm.Focus=CFrame.new(5735,9,970) task.wait(22) return best.g1.." "..best.g2.." | "..table.concat(s,"; ")