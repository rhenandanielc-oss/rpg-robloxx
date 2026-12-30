# Fauna dos 8 biomas: modelos, comportamento e habitat (27/12/2026)

> **29/12/2026: fauna APROVADA pelo usuário ("Aprovo a fauna"), salva no rpg_roblox v1706, sem commit.** Pendente: receitas com os materiais, celular e 2 jogadores.

Pedido do usuário em 27/12: criar os animais da fauna de todos os biomas, com desenho no Meshy, IA, habitat natural e "se ataca ou foge", sem pedir aprovação no meio. A lista das 24 espécies e as regras são as oficiais (`DOCS/fauna/<bioma>.md`). **Todos os números, nomes de material e cores são PROVISÓRIOS**, menos o Rato Espinhoso (porte de javali, foge a 16 studs/s, presa do Dragão Sombrio).

## Situação

| Parte | Situação |
|---|---|
| Modelos (20 novos no Meshy + 4 que já existiam) | prontos: 30 arquivos (as aves têm um corpo pousado e um voando) |
| Esqueletos e movimentos | prontos: 226 movimentos |
| Texturas | prontas: 90 imagens de 1024 |
| IA, habitat, coleta, sons e passos | no rpg_roblox, testados com os **corpos de verdade** |
| Corpos, movimentos e ícones no jogo | **enviados em 27/12**: 35 de 35 arquivos, 30 modelos, 226 movimentos publicados, 54 ícones |
| Realidade e ajustes do Codex | feitos em 27/12: velocidades reais, cansaço, animal fraco, bola do tatu, lebre, mariposa, 8 movimentos novos; **aguarda o usuário** |

O usuário liberou no Studio a pasta `BLENDER/Criaturas/Fauna_Biomas/export` em 27/12. **Entregue, aguardando a aprovação dele; o place não foi salvo por mim depois da versão 1383 e não há commit.** O atributo `workspace.Fauna_Blocos` só serve para testes antigos e fica desligado.

## Quem ataca e quem foge

| Bioma | Animal | O que faz |
|---|---|---|
| Pântano | Garça-do-Pântano | pesca na água rasa; voa quando alguém chega |
| | **Javali-do-Brejo** | território: avisa, **investe (derruba) e morde**; o bando ajuda |
| | Besouro Luminoso | brilha; enterra-se quando assustado |
| Montanhas | Íbex Montanhês | foge morro acima; **ferido, dá uma chifrada** e volta a fugir |
| | **Águia-real** | voa alto; **ferida, mergulha** com as garras |
| | Besouro Rochoso | parece pedra; casco protege pela frente; **ferido, morde** |
| Floresta | Cervo-do-Bosque | só foge, em bando |
| | Javali Silvestre | só foge |
| | Coruja-da-Floresta | observa do alto; voa para outra árvore |
| Planícies | Antílope-das-Planícies | o mais atento e o mais rápido; o bando inteiro dispara |
| | Avestruz Selvagem | a corrida que dura mais; **ferido, dá um chute** e volta a fugir |
| | Tatu Rochoso | fecha-se numa bola: quase não leva dano |
| Tundra | Lebre Ártica | foge em zigue-zague |
| | **Cabra-das-Neves** | foge; **ferida, o rebanho investe (derruba)** |
| | Mariposa Glacial | voa devagar, solta geada |
| Deserto | Raposa-do-Deserto | foge em zigue-zague |
| | Abutre Desértico | voa em círculos; **mergulha só em quem está com pouca vida** |
| | Escaravelho Cristalino | brilha ao sol; enterra-se |
| Costas | Gaivota Costeira | bando; levanta voo todo junto |
| | **Caranguejo-de-Recife** | território: anda de lado e **belisca** |
| | Lagarto Costeiro | corre para o mar, some debaixo d'água e volta |
| Corrompidas | Corvo Sombrio | observa de longe; voa |
| | Rato Espinhoso | foge; eriça os espinhos e fere quem encosta |
| | Besouro-de-Cinzas | levanta poeira e some nela |

- Regra 19: cervo, lebre e Javali Silvestre só fogem; os dois javalis não brigam entre si; o lobo caça as presas; o Basilisco e os dragões ignoram os miúdos.
- Regra 20: animal grande aguenta de 5 a 9 golpes médios de espada. Acertar com todos os animais juntos.
- **Coleta ativa:** quem feriu o animal segura "Coletar" no corpo. São 2 ou 3 materiais por espécie; o mais raro tem cerca de 30% de chance. Os grandes também dão carne para o animal do jogador.
- **Habitat:** 1.032 pontos calculados no terreno (chão firme, água rasa, encosta, praia), longe de vilas e ninhos. Só existe o que está perto de alguém; volta em outro ponto depois de alguns minutos. Os 4 ninhos de ave das Montanhas foram refeitos como enfeite da águia (`DOCS/biomas/montanhas-altas.md`).

## Testado no Play com os corpos de verdade (27/12)

- 24 de 24 espécies nascem no habitat certo, com os pés no chão (folga medida: 0,00); nenhum bando nasce encostado (menor distância: 4 studs).
- 19 fogem ou se fecham; 5 revidam. Golpes de espada até morrer, provisórios: cervo 5, javali 6, coruja 2, garça 4, javali-do-brejo 9, besouro luminoso 5, íbex 6, águia 5, besouro rochoso 18, antílope 5, avestruz 7, tatu 26, cabra 8, lebre 2, mariposa 2, raposa 3, abutre 4, escaravelho 5, gaivota 3, caranguejo 8, lagarto 4, rato 6, corvo 2, besouro-de-cinzas 6.
- Jogador com armadura do Soldado contra o Javali-do-Brejo: venceu nas 5 lutas, em 8 a 19 s cada, terminando com 76, 76, 63, 53 e 28 de vida.
- Alcateia pegou um cervo em 18 s, com 4 mordidas; em outra perseguição o cervo escapou.
- Coleta: o botão aparece 1,2 s depois da queda; os itens vão para o inventário com ícone.
- Custo no servidor: 0,03 a 0,15 ms, com 2 a 12 animais vivos perto do jogador. 28 a 52 quadros por segundo gravando no gráfico máximo. Nenhum erro novo no console.

**Defeitos achados e corrigidos no teste:**

- Os 24 ficavam meio em pé depois de mortos: o movimento de parado não era desligado (`Bicho.luau`, `Corpo.luau`).
- Cervo e os dois javalis caíam em pé, e a coruja voava na vertical: o osso `Raiz` não se mexia. A malha precisa se chamar `RootPart`, que é o nome usado no clipe; a peça de base virou `Base` (fim de `testes/montar_fauna.luau`).
- O jogador subia em cima das cabras: caixa de colisão mais alta nos médios e grandes.
- A barra de vida ficava sobre o corpo: some 0,5 s depois da morte (`Armas_Cliente.Efeitos`).
- Lugares ruins tirados da lista (de 1.040 para 1.032): um da águia dentro da caverna do dragão e 7 a menos de 60 studs de ninhos de Basilisco, Crocodilo, dragão e escorpião, onde um javali distrairia o guardião. Perto das tocas de lobo ficaram cervos e javalis, que são presa.

**Não testado:** celular (real ou emulado), 2 jogadores com os corpos de verdade, dragão contra a fauna com os corpos, volume dos sons ouvido por uma pessoa, raposa entrando na terra em vídeo.

## Realidade e ajustes do Codex (27/12, segunda entrega)

Pedido do usuário: "Quero realidade, por exemplo, o cervo e muito rapido [...] tambem siga o que o Codex sugeriu mudar".

**Velocidade.** Régua: o lobo do jogo corre a 21,4 studs/s, que valem 56 km/h de verdade. Números PROVISÓRIOS, menos o Rato Espinhoso (16, oficial).

| Animal | studs/s | Na vida real |
|---|---|---|
| Antílope-das-Planícies | 36 | ~88 km/h |
| Avestruz Selvagem | 30 | ~70 km/h, com muito fôlego |
| Cervo-do-Bosque | 28 | 56 a 70 km/h em arrancada |
| Lebre Ártica | 25 | ~60 km/h, quebrando o rumo |
| Íbex, Raposa, Cabra-das-Neves | 24, 22,5 e 22 | corredores curtos e ágeis |
| Lobo Ancestral (não mudou) | 21,4 | 50 a 60 km/h |
| Os dois javalis | 21 | 40 a 48 km/h |
| Jogador correndo (não mudou) | 20 | |
| Rato Espinhoso | 16 | oficial |
| Tatu, Caranguejo | 13 e 10 | lentos: a defesa é a casca e a garra |

- **Cansaço (`B:folego`):** arranca, sustenta, cai aos poucos e, na perseguição longa, esgota. Parar um instante não devolve o fôlego. O avestruz aguenta 25 s.
- **Lobos caçando:** o animal sadio quase sempre escapa. Cerca de 28% nascem com o atributo `Fraco` (velho ou doente): demoram a reagir, cansam em 2 s e são os que a alcateia pega. A mordida tira velocidade. Isso só vale quando a caça é de uma fera; para o jogador, nada ficou mais fácil (regra 20).
- **Fuga:** lebre e raposa correm retas e quebram para o lado quando o perseguidor chega a 24 studs. Cada espécie tem arranque (`acel`) e curva (`giro`) próprios. A águia mergulha a até 46, no ritmo em que consegue descer (rápido demais, passava por cima de quem estava parado).
- **Medido no Play:** cervo 28 por 9 s, 23 dos 13 aos 24 s e 17 aos 28 s; antílope 36, avestruz 30, lebre 25, javali 21. Caçadas da alcateia: cervo sadio, 0 pego em 10 tentativas; cervo fraco, 4 pegos em 13 tentativas (15 a 21 s, 4 mordidas). Águia, 3 mergulhos em cada caso: parado levou 3 golpes; andando, 2; correndo, nenhum. Custo no servidor: 0,09 ms com 6 animais vivos.

**O que o Codex tinha apontado:**

- Tatu fechado: agora entra uma bola de verdade (`tatu_bola`, a mesma casca dobrada). Fechado, leva 20% do dano. Morto dentro da casca, mostra o corpo aberto.
- Lebre: senta com as patas dianteiras no chão, anda aos pulos e corre esticada. Passada maior também para antílope, raposa e tatu (8 movimentos novos).
- Mariposa: asas azul-escuras com nervuras brancas, visíveis na neve.
- Aviso do item coletado: ganhou fundo escuro discreto, ícone que espera carregar e 3,2 s na tela (`DOCS/interface/src/cliente/Hud.luau`).
- Cabra derruba e chifra (18 e 12 de dano, com armadura do Soldado); caranguejo belisca (10); escaravelho e besouros se fecham: mostrados de perto no vídeo.

Vídeo: `BLENDER/Criaturas/Crocodilo_Primordial_Ref/review/rpg_2112/video/fauna2_2612.mp4` (8 capítulos). Opinião do Codex: 1, 2, 3 e 5 "parece bom"; 4, 6, 7 e 8 "não dá para ver nos quadros" (ele vê quadros soltos). Aguarda o usuário.

Volta: `ServerStorage.Fauna_ANTES_2712b` (scripts, corpo da mariposa e `Hud`).

## Arquivos

- Código: `DOCS/fauna/src/` ↔ `ServerScriptService.Fauna_Mundo`, `ReplicatedStorage.Fauna_Materiais`, `Fauna_Clipes`, `Sons_Bichos`, `StarterPlayerScripts.Fauna_Cliente`, `Sons_Bichos_Cliente`.
- Modelos: `BLENDER/Criaturas/Fauna_Biomas/` (`export/` é o que se envia; `build/PROGRESSO.md` explica cada um). Vídeo da entrega: `BLENDER/Criaturas/Crocodilo_Primordial_Ref/review/rpg_2112/video/fauna_2612.mp4`.
- Para ligar os corpos (feito em 27/12; guardado para refazer se precisar):
  1. liberar no Studio a pasta `BLENDER/Criaturas/Fauna_Biomas/export` (só o usuário pode; precisa do "Permitir" no PC);
  2. enviar `export/envio/`: **35 arquivos** no lugar de 346. São 30 GLB com as texturas dentro, 2 pacotes de movimentos (`clipes_lancamento.rbxm` com 118 e `clipes_depois.rbxm` com 108) e 3 folhas de ícones. Recriar com `build/embutir.py` e `build/juntar_clipes.luau`;
  3. rodar `DOCS/fauna/testes/montar_fauna.luau` no Studio: `FAUNA_MONTA` monta e confere tamanho, ossos e chão; `FAUNA_PUBLICA` publica os 226 movimentos; `FAUNA_LIGA` grava os números, guarda o piloto antigo e desliga os blocos. Se as texturas não vierem dentro do GLB, `FAUNA_TEXTURA` usa as imagens de `export/tex`;
  4. pôr os números em `export/ids.json` e rodar `build/gerar_clipes_luau.py`, para o arquivo local ficar igual ao do Studio;
  5. pôr os 3 números das folhas em `FOLHAS`, no `Fauna_Materiais.luau`.

## Ícones dos materiais

Os 54 têm desenho próprio desde 27/12, no estilo dos ícones já aprovados: `DOCS/fauna/arte/folha_1..3.png` (originais) e `ver_todos.jpg` (todos juntos). `recorta.py` tira o fundo e põe em `export/envio/icones_fauna_1..3.png`, na ordem de `Fauna_Materiais.ordem`. Enviados e no inventário desde 27/12.

## O que falta decidir ou fazer

Uso dos 54 materiais nas receitas; nomes dos materiais; números com todos os animais juntos.
