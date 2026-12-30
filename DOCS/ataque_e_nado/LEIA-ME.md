# Quando ataca, quem nada e rios maiores (29/12/2026)
Pedido e proposta: `../criaturas/PROPOSTA-ATAQUE-NADO-RIOS.md` ("Pode fazer"). Estado: **APROVADO pelo usuario ("Aprovo e salve", 29/12) e SALVO no rpg_roblox v1706; sem commit.** Para voltar: v1696.
Números PROVISÓRIOS. Dano e vida não mudaram.

## 1. Quando ataca
- Perto dele (avisa antes): Leão, Lobos, Cérbero, Escorpião, Basilisco, Serpente, Wyvern. Crocodilo: avisa em terra, sem aviso na água.
- Só perto do ninho ou se apanhar: Búfalo, Urso, Lagarto, Leviatã, os três dragões (`soNinho` nos Configs; dragões a 150 studs do ninho).
- Quem rouba ovo continua caçado por todos.
- Falha achada ao gravar e corrigida: Búfalo e Leão desistiam na hora quando a pessoa estava no ninho e eles a mais de 62/66 studs dela. Agora conta também a distância da pessoa até o ninho.
## 2. Quem nada
- Bem: Crocodilo, Basilisco, Serpente, Leviatã. Devagar: Leão, Lobos, Urso, Búfalo, Cérbero, Lagarto. Não nada: Escorpião. Voam: dragões e Wyvern.
- Falha achada ao gravar e corrigida: em água com mais de ~60 studs de fundo o Urso travava na beira (não achava o chão). `Corpo:nivel` agora se apoia na superfície.
## 3. Rios do Pântano (só terreno rebaixado)
Principal 88 de largura/19 de fundo; Central e Norte 62; Névoa, Coração, Leste, Lagoa Sul 56; Lagoa Norte 54; Entrada 52; Oeste 50. Mais estreito só junto a pontes e troncos. Os 11 territórios do Crocodilo ficam ligados pela água; `Raio` maior (antigo em `Raio_antes`).
Passarela nova `Travessias.Passarela_Pantano_8` em (5724, 976). Itens: 139 baixados, 205 levados à margem, 11 retirados (guardados), 48 árvores assentadas; varredura final: 0 flutuando.
## Testado / não testado
- Ataque testado: Leão, Búfalo, Urso, Lagarto, Leviatã, Lobo Ártico, Cérbero, Serpente, Escorpião, Basilisco, Dragão das Montanhas, Wyvern. Glacial e Sombrio usam o mesmo código (não testados um a um). Lobo Ancestral não mudou.
- Nado testado: Leão, Búfalo, Cérbero, Urso, Basilisco, Escorpião. Lobo Ártico e Lagarto: sem rio fundo perto da casa deles.
- Não testado: celular, 2 jogadores, FPS.
## Desfazer
`ServerStorage.Ataque_ANTES_2912` (16 scripts; os IA do Búfalo e do Leão são os de antes do lote) e `Rios_ANTES_2912` (54 pedaços de terreno `T_x_z`, `Itens_antes`, `Itens_retirados`). Local: `antes_2912/`. Código: `mudancas.luau`, `rios.py`, `cavar_*.luau`.
## Achado à parte (não mexido)
Buraco antigo no fundo do mar a nordeste do Pântano (x 7972–7996, z −3000 a −1732).
