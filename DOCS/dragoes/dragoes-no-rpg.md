# Dragões das Montanhas, Glacial e Sombrio no jogo principal (26/12/2026) — APROVADO pelo usuário em 26/12, salvo (versão 1364)

Pedido: "Se puder ate trazer o dragao do place pro rpg... e finalizar eles no que faltar, o dragao da montanha, glacial e sombrio, tambem faca o ninhk dos lobos dos crocodilos e dos dragoes, mantendo dificuldade como um requisito, arrume o combate dos dragoes seguindo a regra de ataques e perigo".
Código: `DOCS/dragoes/src/` (vai ao place por Rojo com `DOCS/equipamentos/armas.project.json`). Modelos, clipes e efeitos: `ServerStorage.Dragoes_Pacote` (asset 73909437354825). Malha do ovo 104490825444685; ícones do HUD montado 76401667951441. Todos os números são PROVISÓRIOS.

## Ninhos (regra oficial RPG_01 §8)
| Dragão | Lugares possíveis |
|---|---|
| Montanhas | Cume do Vento e 3 cavernas altas |
| Glacial | Coração Glacial, Agulha Azul, Vigia Branco (Tundra) |
| Sombrio | Pico Oeste, Crista Norte (Terras Corrompidas) |

1 ninho de cada até 10 jogadores, 2 acima disso; ovo levado: o ninho volta em 30 a 60 min **em outro lugar**. Lançamento com 4 biomas: Glacial e Sombrio ficam fora do alcance até abrir Tundra e Corrompidas; `Dragoes_Mundo/Config.luau` desliga tudo com `ligado = false`.

## Roubar o ovo (difícil de propósito, regra 20)
- Segurar 4 s no ninho. O guardião percebe sempre e ataca na hora, de onde estiver.
- Levar golpe solta o ovo. Só se pega com o guardião longe, derrotado ou distraído por outra pessoa.
- O ovo vai nas costas. O dragão persegue, corre para a saída da caverna e levanta voo. Só a 470 studs o ovo é seu; quem cai antes perde e ele volta ao ninho.

## Combate do guardião
- 2.800 de vida, dano 1,45x o do dragão de jogador; recupera a vida se a pessoa foge da luta.
- Depois de 2 ou 3 golpes comuns seguidos, usa um poder de perto. Quem se afasta apanha do ar. Subir nas costas não protege: em 1,2 s ele se sacode e derruba.
- Paredes, pedras e troncos protegem dos poderes.
- Arremetida derruba; Correntes da Noite e o congelamento cheio prendem (só bloqueio perfeito ou dash evitam): `DOCS/criaturas/REGRA-DERRUBAR-E-PRENDER.md`.
- Regra 19: os três contam como uma espécie; brigam com lobos e crocodilos.

## Dragão do jogador
- O ovo vai ao ninho do campo do Refúgio (precisa da Floresta do Refúgio aberta), choca em 15 min; aquecer adianta 1 min a cada 45 s.
- Cresce aos poucos, também com o jogador fora: Filhote, Jovem (4 h), Pré-adulto (16 h), Adulto (2 dias), Ancião (16 dias). Perto do dono, o tempo rende 4x.
- Filhote não luta. Jovem só morde. Pré-adulto ganha o Sopro. Adulto tem todos os poderes e **só então pode ser montado**. Voo montado depende da missão (3.000 studs montado, 5 animais, 1 ninho).
- Segue o dono, defende, descansa, recebe carinho, volta ao Refúgio. Derrotado, espera no Refúgio antes de voltar.
- **Câmera:** o próprio dragão fica translúcido só na tela do dono quando está entre a câmera e ele. Dragão selvagem fica translúcido só com a asa colada na câmera.

## Defeitos achados e corrigidos nos testes
- Dragão deitado para sempre depois de "Descansar".
- Dragão parado sem animação por 5 s (um clipe pedido cedo demais nunca chegava): agora ele é pedido de novo e outra pose entra no lugar.
- Descer do dragão no ar o deixava planando sozinho.

## Testado (Play, 1 jogador)
Roubo com o comando real em Coração Glacial, dano da fuga em 5 lugares (125 a 278), troca de lugar do ninho, ovo no Refúgio até nascer, as 4 primeiras idades, recusa de montar antes do Adulto, Jovem matando um lobo só com mordidas, montar, correr, Sopro, decolar, planar, pousar, HUD no celular simulado.
Correntes da Noite de um Dragão Sombrio: prende sem defesa e com bloqueio de costas; o dash e o bloqueio perfeito de frente livram (sem dano).
**Não testado:** 2 jogadores; celular real; congelamento com bloqueio perfeito; dragão contra crocodilo.
**Falta:** corpo próprio de filhote (hoje é o adulto reduzido); fôlego de voo; regra de 1 animal de combate + 1 de apoio ao mesmo tempo; 3 sons sem aprovação do Roblox.
Vídeo: `BLENDER/Criaturas/Crocodilo_Primordial_Ref/review/rpg_2112/video/` `animais_2612.mp4`.

## Lote "Dragão difícil, choco por bioma e cavernas" (26/12, refeito no lote abaixo e salvo junto, versão 1364; números PROVISÓRIOS)
**Pedido:** luta fácil demais; o dragão não ia atrás de quem levou o ovo; ovo só choca na região do seu bioma no Refúgio; choco mais chamativo; textura antiga nas cavernas.
**Luta (`IA_Dragao/Luta`, `Locomotor`, `Config`):** perto de 14 de dano por segundo, sem pausas longas, com mordida, garra, cauda, voo curto e os 4 poderes. Soldado completo com 100 de vida durou 6,2 / 10,5 / 10,8 / 17 s, tirando perto de 220 dos 2.800 de vida do dragão.
**Ovo:** colher leva 6 s e qualquer golpe interrompe. Três tentativas com 100 de vida: mortes em 6,3 / 8,2 / 9,7 s, sem o ovo. Quem consegue levar é caçado (`OvoFuga`): sai da caverna, segue por centenas de studs; o portal do Refúgio não abre durante a fuga; morreu, o ovo volta ao ninho.
**Choco por bioma (`Refugio_Biomas`, `Choco`, `Choco_Cliente`):** lobo na Floresta, crocodilo no Pântano, dragão nas Montanhas. Região fechada = o ovo espera na mochila e aparece "Este ovo só choca em: …". As regiões abrem em ordem, com as missões do bioma; a mata que fecha some na hora. Cada ovo tem ninho próprio (palha, junco e lama, brasas), racha, solta luz e o filhote aparece; o lobinho pula para fora do ninho.
**Câmera (achado ao filmar, `CameraSemAtravessar_Cliente`):** o corpo do dragão e os galhos do ninho espremiam a câmera para dentro do capacete. Animal e galho não seguram mais a câmera; parede e pedra seguram (medido: dragão colado, 1.402 quadros, distância mínima 12,1; parede a 5 studs, câmera a 3,2, sem atravessar). Os galhos visíveis dos ninhos do mapa não colidem mais; a colisão ficou em cópias invisíveis `GalhoColisao` (349). Para voltar: apagar as cópias e religar `CanCollide`/`CanQuery` nos galhos com o atributo `ColideAntes`.
**Fogo:** o miolo do Coração Infernal era uma placa branca de bordas duras; agora é chama. Com a câmera dentro do jato de um sopro, as chamas ficam quase transparentes só naquela tela (`Combate_Dragoes/ForaDaLente`), nos 3 dragões.
**Entrada do Refúgio:** 12 studs mais longe da árvore (`spawnDist` 46): a raiz tapava a câmera.
**Não testado:** 2 jogadores; celular; a caça completa do Glacial. O Dragão Glacial e o Sombrio só entram quando Tundra e Corrompidas forem lançadas.
Voltas em ServerStorage: `Dragoes_ANTES_2612b`, `Lobo_ANTES_2612`, `Croc_ANTES_2612`, `Cavernas_ANTES_2612`.
Vídeo: `BLENDER/Criaturas/Crocodilo_Primordial_Ref/review/rpg_2112/video/dragao_2612.mp4`.

## Lote "Nascimento, ninhos e regiões que se formam" (26/12, APROVADO pelo usuário e SALVO, versão 1364; tempos PROVISÓRIOS)
**Pedido:** nascimento e quebra do ovo melhores, com o elemento do animal; filhote de dragão segue o dono voando (só Filhote); a IA nos três dragões; ninho sem galhos por dentro dos ovos; no Refúgio, o solo e a vegetação se formam quando a missão termina e o jogador entra.
**Nascimento (`Choco`, `EfeitosNascer`, `Choco_Cliente`):** a casca abre em rachaduras e 28 pedaços caem no ninho. Lobo: redemoinho de vento e folhas. Crocodilo: bolha de água que estoura. Montanhas: chamas e brasas. Glacial: cristais e geada. Sombrio: sombra que se recolhe e se abre.
**Filhote voando (`Dragao_Jogador/VooFilhote`):** acompanha o passo e a corrida, paira, dá uma volta em torno do dono e sobe por cima da cabeça quando o dono vira para o lado dele (0 toques em 1.590 quadros, folga mínima 0,90). Pousa para carinho e descanso. De Jovem em diante anda. Sob teto baixo (raiz da Árvore Ancestral) espera no chão.
**IA nos três (`IA_Dragao`, a mesma para todos):** testada nos 9 ninhos, todos perseguem e atacam com os próprios poderes. Defeito achado e corrigido: nas cavernas das Montanhas, se o ladrão sumia sem deixar rastro, o dragão ficava preso no túnel. Agora ele conhece a saída do covil (`Luta: boca`) e termina de virar antes de andar (`Locomotor: virando`); sai em 7 a 10 s.
**Ninhos:** coroa de galhos trançados com o meio livre (`Refugio_Biomas/Ninhos`, malhas em `ServerStorage.NinhosMalha`). Os três ovos ficam em roda no meio, cada um apoiado no fundo. O do Cume do Vento perdeu 118 galhos soltos que atravessavam os ovos (volta: `ServerStorage.NinhoCume_ANTES_2612`). Ninho ao ar livre procura o chão mais plano num raio de 20 studs.
**Regiões (`Refugio_Biomas/Formacao`, `FormacaoCliente`, `LoboRefugio.formarPendentes`):** ao entrar no Refúgio com a missão pronta, o chão cresce, a água corre e as plantas nascem, uma região por vez, perto de 10 s cada. Quem volta depois encontra a região pronta, sem repetir a cena.
**Sopro dos três dragões:** o disco chapado que tapava a tela de quem fugia virou um anel de luz (`VFXFogo`, `VFXGelo`, `VFXSombra`); alcance, dano e tempos iguais.
**Não testado:** 2 jogadores; celular. **Falta:** corpo próprio de filhote de dragão; ovo do Urso.
Voltas em ServerStorage: `Choco_ANTES_2612c`, `NinhoCume_ANTES_2612`, `Lobo_ANTES_2612`, `Croc_ANTES_2612`, `Dragoes_ANTES_2612b`.
Vídeo: `BLENDER/Criaturas/Crocodilo_Primordial_Ref/review/rpg_2112/video/nascer_2612.mp4`.

## Lote "Pedras novas e ninhos certos" (26/12, APROVADO pelo usuário e SALVO, versão 1375)
Pergunta do usuário: "O ninho dos dragoes, crocodilo, lobo ja estao todo certos? O certo seria um ninho do animal no bioma". Não estavam: a Floresta tinha 151 ovos soltos e 83 ninhos falsos, e o ninho do Cume era um ninho dentro de um anel de troncos.
- 343 peças falsas foram para `ServerStorage.Ninhos_ANTES_2612`. Ficou um ninho por animal no bioma dele: lobo na Floresta, crocodilo no Pântano, dragões nas Montanhas, Tundra e Corrompidas (cada partida sorteia um ponto por bioma).
- Lobo e crocodilo selvagens usam o mesmo ninho trançado e o mesmo ovo do Refúgio; pedras do ninho do dragão seguem o bioma.
- Lobo e crocodilo calmos não passam mais por dentro do ninho; na briga o lobo pisa em cima da coroa. Medido: 0 de 214 e 0 de 266 medições dentro. Quem sobe no ninho continua atacado (11 golpes do lobo e 7 do crocodilo em 25 s).
- Pendente: o urso ainda não tem ovo nem ninho (não existe o sistema dele para o jogador).

## Correção "dragão fora do ninho" (26/12, pedida pelo usuário na aprovação do lote acima; SALVA, versão 1383, volta 1375; APROVADA pelo usuário em 26/12: "Ficou bom")
**Pedido:** "Por que os dragoes estao quase dentro do ninho? so arrume essa IA".
**Causa:** a IA media a distância pelo meio do corpo (borda do ninho + 8). Pescoço, cauda e asas passavam por cima dos ovos; o Glacial descansava com a cauda sobre o ninho em 33 de 34 medições.
**Agora (`IA_Dragao/Cerebro`, `Locomotor`, `Dragoes_Mundo`):** cada ninho tem um posto de guarda (`Posto`, `PostoDir`, `Centro`, `Beira`), a 49 studs do centro (60 no Cume). O dragão nasce, descansa e dorme ali, de costas para os ovos e olhando a saída. Fora da luta ele contorna o ninho (`beira`, `foraCalmo`, `rodeia`) e pousa direto no posto. Na luta a regra antiga continua: ele chega até a beira e se inclina sobre quem está no ninho.
**Achados e corrigidos no caminho:** (1) na encosta o corpo inclinava ao contrário e as patas ficavam até 6,6 studs no ar; agora mede o chão embaixo de cada pata; (2) voltando de longe pousava em cima da coroa ou perto demais; (3) na caverna Vigia Branco o dragão subia no arco da entrada em vez de passar por baixo (`chaoLocal`).
**Medido:** posto nos 9 ninhos; com os ossos reais na tela, 0 medições baixas sobre o ninho nos 9, voltando a pé e voando (a Caverna DS foi medida antes dos últimos ajustes; Agulha Azul só por um lado, os outros eram parede); só cruza por cima voando alto (38 studs ou mais). Patas, parado: a no máximo 1,3 do chão no pior ninho (Pico Oeste, em encosta), quase zero nos demais. Dragão do jogador (Jovem e Adulto) andando numa encosta de 12 graus: patas a no máximo 0,4.
**Dificuldade:** mexeu no ovo, o guardião acerta em 1,1 / 1,1 / 2,9 s (cauda), e o ovo pede 6 s. Quem só sobe no ninho ouve o rugido e leva o primeiro golpe em 7 a 9 s, como já era a regra do aviso.
**Não testado:** 2 jogadores; celular.
Volta em ServerStorage: `DragaoPosto_ANTES_2612`. Fotos: `BLENDER/Criaturas/Crocodilo_Primordial_Ref/review/rpg_2112/dragoes_fora_do_ninho_2612.jpg`.

## Lote "Todos os animais": dragões e Wyvern (28/12) — ENTREGUE em vídeo, sem salvar, aguarda o usuário
- **Cores e lendárias:** 2 cores oficiais novas para cada um, além da atual, e uma pele lendária: Montanhas "Coração de Magma", Glacial "Aurora Eterna", Sombrio "Véu do Eclipse", Wyvern "Falcão da Tempestade" (as duas refeitas em 28/12: o usuário reprovou "Noite Estelar" e "Senhor dos Ventos", "feias e sem sentido no dragão") (nomes provisórios). Ficam como "Em breve" até o usuário decidir como se ganha.
- **Idades:** filhote e jovem dos 3 dragões e as 3 idades menores da Wyvern têm corpo próprio, sem sela.
- **Wyvern selvagem** usa o kit inteiro; ninhos, roubo do ovo, voo e montaria. Voa 15% mais rápido (provisório).
- **Cavaleiro:** acompanha de novo as costas do dragão (`Montaria_Cliente`); desde 26/12 ele ficava parado enquanto o corpo balançava.
- **Peças do Import 3D giram 180° em relação aos GLB enviados por número:** ver `BLENDER/Criaturas/Envio_2712/NOTAS_PARA_INSTALAR.md`.
- Vídeo `dragoes_2612.mp4`. Volta em ServerStorage: `Dragoes_ANTES_2812`.
- Falta: celular de verdade, 2 jogadores. O Glacial ainda para para morder. Espinhos da nuca do Sombrio adulto se soltam quando ele dorme (defeito antigo do modelo).
