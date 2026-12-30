-- junta os 226 movimentos em pacotes .rbxm (um por grupo de biomas) para enviar como modelo; no Studio cada um vira animacao propria (CreatePlatformContentAsync). lune run build/juntar_clipes.luau
local fs, roblox, serde = require("@lune/fs"), require("@lune/roblox"), require("@lune/serde")
local E = "export/"; local C = serde.decode("json", fs.readFile(E .. "clipes.json"))
local G = { { "clipes_lancamento", { "garca", "garca_voo", "javali_brejo", "besouro_luminoso", "ibex", "aguia", "aguia_voo", "besouro_rochoso", "cervo", "javali", "coruja", "coruja_voo", "antilope", "avestruz", "tatu" } }, { "clipes_depois", { "lebre", "cabra_neves", "mariposa", "raposa", "abutre", "abutre_voo", "escaravelho", "gaivota", "gaivota_voo", "caranguejo", "lagarto", "corvo", "corvo_voo", "rato_espinhoso", "besouro_cinzas" } } }
local usados = {}
for _, g in G do
	local P = roblox.Instance.new("Folder"); P.Name = g[1]; local n = 0
	for _, nome in g[2] do
		usados[nome] = true; local F = roblox.Instance.new("Folder"); F.Name = nome; F.Parent = P
		for k in C[nome] do local x = roblox.deserializeModel(fs.readFile(E .. "clipes/" .. nome .. "_" .. k .. ".rbxmx"))[1]; assert(x.ClassName == "KeyframeSequence", nome .. k); x.Name = nome .. "_" .. k; x.Parent = F; n += 1 end
	end
	local b = roblox.serializeModel({ P }); fs.writeFile(E .. "envio/" .. g[1] .. ".rbxm", b); print(g[1], n, "movimentos", math.floor(#b / 1e4) / 100, "MB")
end
for nome in C do assert(usados[nome], "faltou " .. nome) end
