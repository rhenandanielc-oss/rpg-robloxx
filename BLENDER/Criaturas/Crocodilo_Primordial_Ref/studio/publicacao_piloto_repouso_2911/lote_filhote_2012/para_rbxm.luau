-- converte os .rbxmx do lote para .rbxm (a Open Cloud so aceita Animation em binario). Uso: lune run para_rbxm.luau
local fs = require("@lune/fs")
local roblox = require("@lune/roblox")
for _, n in { "Brincar", "Rabo", "Rolar", "Chamar" } do
	local i = roblox.deserializeModel(fs.readFile("Crocodilo_Filhote" .. n .. ".rbxmx"))
	local b = roblox.serializeModel(i)
	fs.writeFile("Crocodilo_Filhote" .. n .. ".rbxm", b)
	print(n, #i, i[1].ClassName, #i[1]:GetChildren(), buffer and type(b))
end
