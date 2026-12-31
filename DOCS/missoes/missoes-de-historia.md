# Missões de história (24/12/2026) — NO JOGO (4 biomas); retestado 30/12
Pedido: "sim, construa as missões, lembrando que, para começar, vou lançar somente 4 biomas, sendo o pântano, montanhas, floresta ancestral e planícies. Faça todas as missões pensando em prender o jogador e fazê-lo se divertir e sem ser curtas, mas sem entediar."
rpg_roblox, em Edit, SEM salvar. `UseRealDataStore=false`: recomeça a cada sessão.

## O que existe
- 4 histórias de 6 missões: Rastros na Mata (Floresta), As Minas Silenciosas (Montanhas), Águas Alteradas (Pântano), A Rota Interrompida (Planícies). Mais 8 secundárias (2 por bioma). 189 passos.
- Títulos, NPC principal, estrutura e pistas: OFICIAIS (RPG_01 26.8 a 26.12). Falas, nomes dos outros personagens, chefes e números: PROVISÓRIOS.
- Prêmios (provisórios, combinados com o usuário): 200 por principal, 100 por secundária, 600 ao fechar a história; projeto à escolha (arma, armadura, escudo) guardado; XP só registrado.
- Tipos de passo: falar com escolhas, ouvir vários, achar pistas, marcar as certas, rastro, quente e frio, dedução, ordem, memória, luzes/comportas, minijogo, entregar material, furtivo OU luta (mesmo prêmio), defender, corrida, perseguição, escolta, chefe.
- "Ir junto": em passos longe, o personagem leva o jogador (opcional, uma vez por passo). Caiu na luta: levanta a ~50 studs, sem perder o passo.
- Espada simples só aparece durante a luta e só fere inimigo de missão. Números provisórios.
- Segredo da entidade: nenhum texto a menciona (teste automático procura as palavras).

## Peças
- `ServerStorage.Missoes`: Hist_flo/mon/pan/pla (textos), Pontos (posições), Pessoas, Motor (regras puras), Luta, Inimigos, Carroca.
- `ServerScriptService.Missoes_Servidor`, `StarterPlayerScripts.Missoes_Cliente`, `Remotes.Missoes`, `ReplicatedStorage.Missoes_Modelos` (26 pessoas, 45 objetos; assets 83215328080062 e 83948736877658).
- Mudou na base: `Perfis` (fila, preparar), `Exploracao.Nucleo` (op.aplicar, op.pressa, N.retirar), `Exploracao_Servidor` (op.fim), `Exploracao_Cliente` (nome das agulhas). Backup: `ServerStorage.Missoes_ANTES_2412`.
- Nenhum arquivo do Lobo mudou. A missão fixada da pata sai da tela quando se segue uma história, e vice-versa (usa o remoto público `MissoesJogador`).
- Desligar: `workspace:SetAttribute("Missoes", false)`. Cópias: `DOCS/missoes/src/` (`_remendos_cliente.txt` = ajustes finais aplicados no cliente).

## Testes
- Regras: 21/21 (pagar 1 vez, falha antes/depois de gravar, reconectar em outro servidor, dado antigo). Exploração: 44/44.
- Jogador automático no Play: as 32 missões do começo ao fim, colhendo material, comprando ferramenta, lutando e caindo 4 vezes; 0 erros; 8.000 moedas = conta certa.
- Celular simulado: conversa legível. NÃO testado: 2 jogadores em pessoa, celular real, montado no animal, pessoa de verdade (ritmo e dificuldade). Sem sons.
- Vídeo: `review/rpg_2112/video/missoes_2412.mp4` (as cenas do capítulo 2 são de antes do brilho nas pistas).

## Armadilhas
- Em 24/12 o Studio (11 GB de memória) perdeu a ligação e voltou alguns minutos: scripts recentes sumiram. Guardar sempre a fonte no repositório.
- NPC de vila não tem Humanoid (senão o lobo do jogador pode feri-lo).
- Terreno com capim alto esconde objeto pequeno: aumentar e pôr brilho.

## Reteste de 30/12/2026 (rpg_roblox v1751)
Pergunta do usuário: "Pode fazer todo o sistema de missoes agora, ou ja esta feito?"
- Regras 21/21 e exploração 51/51. Pontos das missões: nenhuma árvore sólida nova em cima.
- Jogador automático refez as missões dos 4 biomas (com as árvores sólidas e os animais novos); resultado no relatório do chat. Ele se teletransporta: não mede ritmo nem dificuldade.
- FALTA: 4 biomas (Tundra, Deserto, Costas, Corrompidas: 24 + 8), missões repetíveis, prólogo com Aldren/Elyra/Tavian/Mirela, investigação da guilda (3 oficiais), masmorra final, salvamento real, sons das missões, teste com pessoas.
- Conflito a respeitar: a masmorra final exige as 8 pistas (OFICIAL); com lançamento de 4 biomas ela não abre.

## Missões que faltavam para o lançamento (30/12/2026, lote aprovado "Pode construir")
**Nada salvo no place até o usuário aprovar item por item.** Falas, prêmios, quantidades e as 2 pistas exigidas são PROVISÓRIOS. Nada fala do segredo da entidade (teste automático proíbe as palavras).
1. **Começo** (`Hist_pro`, 4 missões): o jogador nasce virado para o Pouso dos Viajantes, um acampamento novo a 40 passos (`Workspace.Vilas_Biomas.Pouso_dos_Viajantes`, em -577, 18, 325). Conhece Aldren, Elyra, Tavian, Mirela e Bruna (Guilda do Horizonte). Termina com carona até Maera, na vila da Floresta.
2. **Pedidos do quadro** (`Hist_ctr`, 24 pedidos; 5 quadros: acampamento e 4 vilas): 2 papéis por vez, trocam a cada 10 min, iguais para todos (dá para fazer junto); cada pedido usa 3 lugares diferentes. Um pedido por vez, pode largar. 45 ou 60 moedas; depois de 8 no mesmo dia, 15.
3. **Sons** (`StarterPlayerScripts.Missoes_Sons`): papel, folhear, madeira, chama, moedas, espada, golpe levado, alarme, missão feita, fim de história, carroça. Biblioteca do Roblox. Desligar: `workspace:SetAttribute("Missoes_Sons", false)`.
4. **Investigação** (`Hist_gui`, 4 missões): abre com 2 pistas dos biomas e o começo feito; quem dá é Elyra. Não dá pista nova (continuam 4).

**Testes:** regras 35/35 (paga 1 vez com falha e reconexão, limite do dia, um por vez, largar, trava das pistas); jogador automático fez começo + Floresta + Planícies + investigação (111 passos, 0 erros) e os 72 casos dos pedidos (24 × 3 lugares; 0 falhas); 2 jogadores: começo ao mesmo tempo, mesmo pedido de luta, mesmos inimigos, os dois pagos.
**Teste de 2 jogadores:** o Studio dá número negativo aos jogadores de mentira e `DataService` recusa (certo). Para testar, trocar `userId <= 0` por `userId == 0` em Edit e DESFAZER depois.
**Mudou no que já existia:** `Proto_Spawn` girado para o acampamento (giro antigo no atributo `Giro_do_Nascer` do backup); 8 plantas movidas para `ServerStorage.Missoes_ANTES_3012.Plantas_do_Pouso`; chão de terra pintado no acampamento e na trilha. Voltar atrás: `ServerStorage.Missoes_ANTES_3012`.
**Colocação dos pontos novos:** mesma regra de `ferramenta_colocacao.luau` (chão firme, caminho até a vila, sem peça em cima); variantes `~2` e `~3` em `Pontos`.
**NÃO testado:** pessoa de verdade (ritmo, dificuldade), celular real. **FALTA:** 4 biomas (24 + 8), confronto com os três oficiais, masmorra final, salvamento real.

## Diálogo estilo cinema (30/12/2026) — APROVADO e salvo v1777 (31/12/2026)
- Onde: `StarterPlayerScripts.Missoes_Cliente.Dialogo` (`DOCS/missoes/src/Dialogo.luau`). O servidor continua decidindo tudo; a tela só mostra.
- Linhas: `"texto"`; `{ op, r }` escolha; `{ per = { { pergunta, resposta } }, sair }` roda de perguntas (sem efeito no servidor); enigma da missão.
- Sem personagem (nota, objeto): só legenda, sem câmera. Montado ou sentado: só legenda. Golpe, morte ou distância acima de 26: devolve a tela na hora.
- Teclas: E/Enter/Espaço passa; setas ou W/S e E escolhem; 1 a 5 escolhem direto; Backspace sai. Controle: A, B, Y e direcional. Toque: em qualquer lugar.
- Desligar a câmera: `workspace:SetAttribute("Dialogo_Cinema", false)`.
- Camera: escolhe um lado sem nada na frente do rosto. Peças do grupo `ObstaculoCamera` precisam de raio com esse grupo (o raio comum não as vê). Sem ângulo livre, a peça some só na tela de quem conversa.
- Teste 31/12/2026 (hash do Dialogo 3747776641): 90 cenas ao redor dos 30 personagens, 0 rosto coberto, 0 câmera presa. As 13 histórias zeradas pelo robô na tela nova, 0 erro; 2 jogadores ao mesmo tempo; celular simulado com toque.
- Armadilha de teste: o `execute_luau` guarda a câmera no início e devolve no fim. Comando que espera durante uma cena deixa a câmera presa. Rodar em `task.delay` e ler só no fim.
- Falas: `DOCS/missoes/falas/*.txt` ("começo da fala antiga => fala nova").
