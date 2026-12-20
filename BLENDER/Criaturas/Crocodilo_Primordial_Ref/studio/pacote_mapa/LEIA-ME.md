# Pacote do Crocodilo Primordial (mapa do jogo)

Versão de 20/12/2026, lote "Crocodilo completo para o jogo" (lista aprovada pelo usuário: "sim prossiga").
Substitui a versão de 18/12. A anterior está em `studio/versao_antes_completo_2012/pacote_mapa/`.
No place do Crocodilo (132737040932713), `ServerStorage.PACOTE_CrocodiloPrimordial` tem **tudo o que é preciso**: cerca de 7 mil objetos (antes eram 162 mil).

## O que vem no pacote
- **Selvagens:** 2 por território, sempre em água que cobre o corpo. Usam o território todo, margens, tocas e travessias. Voltam curados em outro ponto da água 180 s depois de cair.
- **Guarda do ninho:** se o ninho ficar fora dos territórios, nasce um crocodilo só para ele.
- **Ninho e ovo:** 1 ovo por jogador, só com a guarda longe. O ninho volta em 30–60 min. O ovo choca em terra e nasce um crocodilo adulto.
- **Um crocodilo por jogador:** montaria, poderes, roda, Refúgio/Chamar, vida e aparência de cada um. Ninguém ganha crocodilo ao entrar.
- **Aparências por missão** (quantidades provisórias). A lendária fica "Em breve".
- **Regra 19:** briga com outras espécies, defesa do dono e respeito ao PvP.
- **Pele, bancada e armaduras** do Crocodilo e do Basilisco.

## Como instalar
1. Copie o conteúdo de cada pasta do pacote para o serviço de mesmo nome:
   - `ServerStorage`
   - `ServerScriptService`
   - `StarterPlayerScripts` (dentro de StarterPlayer)
   - `ReplicatedStorage`
2. `ReplicatedStorage.Comum` (`MenuRodaAnimal` e `PainelMeusAnimais`) é compartilhado. **Se o jogo já tiver a pasta, não copie por cima.**
3. `MissoesCrocodilo_Servidor` se desliga sozinho quando o jogo já tem `LoboKit_Servidor` ou `MissoesJogador`. Nesse caso, junte as missões como mostra a tabela de encaixes. `MissoesJogador_Cliente` é o mesmo arquivo do Lobo: não duplique.
4. Ponha os marcadores (peças; ficam invisíveis no jogo):

| Marcador | Para quê | Sem ele |
|---|---|---|
| `TerritorioCrocodilo`, ou filhos de `Habitats/Crocodilo_Primordial/Territorios` | território (atributo `Raio`; `Populacao` só se for número) | não há selvagens |
| `Descanso_Margem`, `Tocas_Submersas`, `Emboscadas_Travessia` (pastas irmãs de `Territorios`) | rotina dos selvagens | patrulham só a água |
| `NinhoCrocodiloPrimordial`, ou um da pasta `Ninhos_Elegiveis` | lugar do ninho | não há ninho |
| `BancaSkinsCrocodilo` | banca das aparências (a face da frente olha para o jogador) | não há banca |
| `BancadaPelesPantano` | bancada e expositor das armaduras (mesma regra) | não há bancada |

## Encaixes com o resto do jogo
| Encaixe | Onde | O que o jogo faz |
|---|---|---|
| Dados do jogador | `ServerStorage.CrocodiloDados` | já grava no DataStore `CrocodiloPrimordial_v1` (20/12). No Studio usa sempre a gaveta `CrocodiloPrimordial_v1_TESTE`; sem "Studio access to API Services" ligado, usa memória e avisa no log. O atributo `CrocodiloDados` do jogador diz `ok` ou `erro` |
| Ovo no ninho da região | `CrocodiloJogador.aoReceberOvo = function(plr, volta) return true end` | guardar o ovo no Refúgio e chamar `J.nascer(plr)` quando chocar |
| Pele na mochila do Refúgio | `CrocodiloJogador.aoPegarItem = function(plr, item, n) return true end` | por exemplo, `darItem` |
| Missões na aba da pata | `CrocodiloJogador.missoes(uid, nomes)` | juntar a lista à do jogo, com uma só fixada na tela |
| Golpe de arma ou animal | `modelo.ReceberDano:Invoke(valor, elemento, quemBateu)` | mesma conta de dano, morte e PvP |
| Golpe de script do servidor | `ServerStorage.CrocodiloMapa_Mods["<nome>"].ReceberGolpe:Fire(dano, ponto, passiva, {de = nome, agressor = personagem})` | como antes |
| Avisos | `ServerStorage.Crocodilo_Derrotou`, `Crocodilo_DonoAtacado` e `Crocodilo_Ferido` | ouvir, se precisar |
| PvP | `workspace:SetAttribute("PvPAtivo", true)` | sem isso, jogador não fere jogador nem animal dele |
| Área segura | peça com a tag `ZonaSegura` | ninguém é atacado dentro dela |

Outro animal entra na regra 19 se for um Model com `Criatura = true`, `Vida`, `VidaMax`, `Especie`, `DonoUserId` (0 = selvagem) e, se tiver, o BindableFunction `ReceberDano`. É o contrato do kit do Lobo.

## Animações leves
Os 76 clipes publicados tocam pelo id. No pacote fica só o nome e a duração deles. Quatro clipes sem id (Mordida Esmagadora, Rolar da Morte, Segurar Presa e Segurar Presa na Água) vão completos. Os quadros originais continuam no place do Crocodilo e nesta pasta do repositório.

## Não instale
- `Teste_Crocodilo`, o painel, o religar e a montaria de teste do servidor;
- `EspadaTeste_Servidor`;
- as Configs do place de teste: use as deste pacote (`SkinsCrocodilo_Config.luau` e `PelesArmaduras_Config.luau`).

## Pendente no jogo
- Conferir a gravação num DataStore de verdade (testada só com DataStore simulado).
- Ligação com o Refúgio (arquivos do Lobo, só com autorização).
- Equilíbrio: a Mordida tira 10 e o crocodilo tem 950 de vida.

## Testes
Os resultados estão em `DOCS/criaturas/crocodilo-primordial.md`, seção "20/12/2026 — Lote Crocodilo completo".

## Para voltar atrás
- Selvagens: desligue `CrocodiloMapa_Servidor` e apague `workspace.Fauna_CrocodiloPrimordial`.
- Crocodilo do jogador: desligue `CrocodiloJogador_Servidor`, `NinhoCrocodilo_Servidor` e `MissoesCrocodilo_Servidor`.
- Aparências: apague `SkinsCrocodilo_*`, `AuraCrocodilo_Cliente` e `ReplicatedStorage.SkinsCrocodilo`.
- Armaduras: apague `PelesArmaduras_*` e `ReplicatedStorage.PelesArmaduras`.
- Versões anteriores: `studio/versao_antes_completo_2012/` e, no Studio, `ServerStorage.Crocodilo_ANTES_Completo_2012`.
