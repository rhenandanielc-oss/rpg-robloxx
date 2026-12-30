-- lune run aplicar.luau : aplica mudancas.luau nos arquivos do repositorio (tudo ou nada)
local fs=require("@lune/fs") local luau=require("@lune/luau")
local R=require("./mudancas_2")
local C="BLENDER/Criaturas/Crocodilo_Primordial_Ref/studio/CrocodiloMapa_Servidor.server.luau"
local function arq(n)
	if n=="CrocodiloMapa_Servidor" then return C end
	local d=({Leao="leao",Bufalo="bufalo",Bichos="bichos",Escorpiao="escorpiao",Basilisco="basilisco",IA="dragoes"})[n:match("^[^_]+")]
	return "DOCS/"..d.."/src/servidor/"..(n:gsub("%.","/"))..".luau"
end
local novo,ord,err={},{},{}
for i,q in R do local a=arq(q[1]) if not novo[a] then novo[a]=(fs.readFile(a):gsub("\r\n","\n")) table.insert(ord,a) end
	local s=novo[a] local x,y=s:find(q[2],1,true) if not x or s:find(q[2],y,true) then table.insert(err,i.." "..q[1]..(x and " repetido" or " nao achou")) else novo[a]=s:sub(1,x-1)..q[3]..s:sub(y+1) end end
for _,a in ord do local ok,e=pcall(luau.compile,novo[a]) if not ok then table.insert(err,a.." "..tostring(e)) end end
if #err>0 then print("NADA APLICADO\n"..table.concat(err,"\n")) return end
for _,a in ord do fs.writeFile(a,novo[a]) local z,h=novo[a],0 for k=1,#z do h=(h*31+z:byte(k))%1000000007 end print(a,#z,h) end
