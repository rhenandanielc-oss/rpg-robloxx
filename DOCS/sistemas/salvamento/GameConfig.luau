-- Configuracao do servidor (ServerStorage: nunca replicada ao cliente).
local Config = {
	-- OFICIAL (decisao do usuario, 2026-10-19)
	InventoryCapacity = 40, -- capacidade inicial; o valor efetivo fica gravado no perfil
	CurrencyKey = "gold", -- uma unica moeda de jogo

	-- TECNICO (ajustavel; nao sao valores de economia)
	UseRealDataStore = true, -- LIGADO com autorizacao do usuario em 31/12/2026 (vale para o jogo publicado; o Studio usa sempre a gaveta _TESTE)
	StoreName = "RPG_Perfis_v1", -- 31/12: nome definitivo; no Studio vira RPG_Perfis_v1_TESTE
	LedgerStoreName = "RPG_Registro_v1", -- registro permanente de concessoes (compras/eventos); no Studio tambem _TESTE
	EsperaCarregar = 150, -- segundos tentando carregar antes de pedir para entrar de novo (maior que LockTimeoutSeconds: servidor que caiu)
	KeyPrefix = "Player_",
	LedgerKeyPrefix = "L:",
	LedgerKeyMaxLen = 50, -- limite de chave do DataStore
	AutosaveSeconds = 30, -- renova o bloqueio de sessao
	LockTimeoutSeconds = 120, -- bloqueio sem renovacao por este tempo pode ser assumido por outro servidor
	LeaseMarginSeconds = 30, -- a sessao se considera INSEGURA (LockTimeout - margem) apos a ultima escrita confirmada
	MaxRecordBytes = 3200000, -- limite preventivo do registro (perfil + backup) < 4 MB do DataStore
	LoadRetries = 3,
	StoreRetries = 3,
	RetryDelaySeconds = 1,
	GrantWindowMax = 200, -- janela de grantIds NAO permanentes lembrados por perfil
	MaxOpsPerGrant = 32,
	MaxCurrency = 1125899906842624,

	-- PLACEHOLDER: tamanho de pilha sera definido no M4. Nao e valor oficial.
	DefaultMaxStack = 99,

	-- Itens de TESTE do M1.2a. O catalogo real nasce no M4.
	Items = {
		test_material = { stackable = true, tradable = true },
		test_sword = { stackable = false, tradable = true },
		test_questitem = { stackable = false, tradable = false },

		-- OFICIAL (RPG_01, 25.10): 16 materiais regionais, 1 estrutural + 1 especial por bioma. Pilha = DefaultMaxStack (provisorio).
		madeira_ancestral = { stackable = true, tradable = true },
		resina_viva = { stackable = true, tradable = true },
		ferro_montanhes = { stackable = true, tradable = true },
		cristal_draconico = { stackable = true, tradable = true },
		fibra_mangue = { stackable = true, tradable = true },
		essencia_brejo = { stackable = true, tradable = true },
		couro_planicies = { stackable = true, tradable = true },
		ambar_solar = { stackable = true, tradable = true },
		pele_invernal = { stackable = true, tradable = true },
		cristal_glacial = { stackable = true, tradable = true },
		rocha_cristalina = { stackable = true, tradable = true },
		quartzo_luminoso = { stackable = true, tradable = true },
		escama_marinha = { stackable = true, tradable = true },
		perola_abissal = { stackable = true, tradable = true },
		minerio_sombrio = { stackable = true, tradable = true },
		essencia_corrompida = { stackable = true, tradable = true },
	},
}

-- 27/12/2026: materiais coletados dos animais da fauna (ADICIONAIS aos 16 regionais; nomes provisorios). Lista em ReplicatedStorage.Fauna_Materiais.
for _, id in ipairs(require(game:GetService("ReplicatedStorage"):WaitForChild("Fauna_Materiais")).ordem) do
	Config.Items[id] = { stackable = true, tradable = true }
end
return Config
