# Jogador nao empurra nenhum animal (30/12/2026) - APROVADO pelo usuario ("Aprovo, pode salvar"), SALVO v1732; anterior v1722; sem commit
**Regra do usuario:** "Um jogador nao deve empurrar nenhum animal". Vale para todos.

- **Causa:** os corpos sao fixos (a fisica nao os empurra); era o codigo de cada corpo, que tratava o jogador como outro animal e se afastava dele.
- **Agora:** encostado em jogador, ou no animal que um jogador monta, o corpo nao cede; so nao avanca para dentro dele (`firme` em `Corpo.luau` de Basilisco, Bufalo, Leao, Escorpiao e Bichos; `c.jog` em `IACrocodilo.luau`; `LoboIA.luau` nao se afasta de pessoa). Entre animais soltos nada mudou.
- **Costas:** antes o animal escorregava debaixo de quem caia em cima. Agora quem escorrega e a pessoa: `StarterPlayerScripts.CostasAnimal_Cliente` (22 studs/s [PROVISORIO]).
- Dragoes de guarda, Wyvern e fauna pequena ja nao cediam ao toque (medidos parados).

| Animal | De lado em 14 s, antes | agora | Dano, antes | agora |
|---|---|---|---|---|
| Cerbero | 63,6 | 2,2 | 120 | 235 |
| Escorpiao (anda de lado) | 146,3 | 30,0 | 202 | 191 |
| Leao | 64,5 | 19,1 | 59 | 213 |
| Leviata | 58,7 | 8,1 | 40 | 0 (47 provocado) |
| Lobo Artico | 52,6 | 6,4 | 40 | 110 |
| Bufalo | 32,7 | 0,0 | 16 | 12 |
| Serpente | 32,6 | 6,0 | 112 | 108 |
| Urso | 18,2 | 0,0 | 59 | 5 (125 provocado) |
| Basilisco | 3,6 | 15,0 | 88 | 91 |
| Lagarto | 0,6 | 0,0 | 6 | 0 (12 provocado) |

Crocodilo (29 s): 1 a 10 studs; antes cedia 13 a 17 em 3 s; dano 64 a 116. O que sobra de lado e o proprio animal virando, andando ou esquivando. Urso, Leviata, Lagarto e Bufalo so atacam perto do ninho ou se apanharem. O valor "provocado" nao tem par na versao antiga.
Montado: urso do jogador contra bufalo por ~12 s = 5 studs. Costas: no maximo 14 quadros seguidos em cima. 0 erros nossos.
- **Nao testado:** 2 jogadores, celular, dragoes em luta.
- **Voltar:** `ServerStorage.EMPURRAO_ANTES_3012`, `antes_3012/`, `versao_antes_empurrao_3012/` (Crocodilo), `antes_empurrao_3012/` (Lobo); `CostasAnimal_Cliente.Disabled = true`. Versao anterior: 1722.

## Testes depois de salvar (30/12, "Pode testar") - nada mudado no codigo nem no place
- **2 jogadores reais (servidor local), um de cada lado, 13 s por animal**, golpes recebidos (jogador 1/2): Bufalo 3/0, Leao 9/17, Lobo Artico 8/0, Crocodilo 3/1, Cerbero 4/17. Nas duas telas o animal andou sem salto (maior passo por quadro 1,9 studs). 0 erros. Bufalo: so 35 e 65 quadros medidos nas telas (os clientes ainda carregavam o mapa), entao a fluidez dele ficou pouco medida.
- **Dragoes e Wyvern provocados, 13 s cada**: ninguem os empurra (0 a 1,2 stud). O das Montanhas andou 126 studs uma vez: era ele perseguindo e voltando ao ninho; repetido 24 s, nao saiu do lugar e feriu 28 vezes. Wyvern repetido: 9 golpes, depois levantou voo.
- **Celular simulado (iPhone 14 deitado, toque)**: analogico, sacar, atacar (Cerbero 949 -> 854), esquiva e fechar o menu funcionam. Leao 0,9 e Cerbero 0,0 stud; Bufalo 8,3; Lobo Artico 32,5. Nas costas do Bufalo: no maximo 5 quadros seguidos.
- Lobo Artico: `firme` (Corpo) so tira a parte do passo que entra na pessoa, nunca move para longe; o recuo e ele rodeando o alvo entre as mordidas (IA linhas 305 e 311). Com a pessoa parada: 0,7 e 4,0; empurrando: 21,7 e 7,9.
- No celular a camera foi mantida no animal por comando de teste. Nao testado: aparelho de verdade, bloqueio pelo toque, montado no celular.
