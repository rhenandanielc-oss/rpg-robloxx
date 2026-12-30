# Equilibrio: quanto dura a luta com cada animal (29/12/2026)
Pedido: "Pode comecar" (lote de equilibrio, regra 20). **APROVADA ("Pode aplicar", 29/12) e salva na v1709; ver `../equilibrio/LEIA-ME.md`.**

## Como foi medido (rpg_roblox v1706, no Play, sem editar)
Espada comum, golpes 20/20/30 sem parar e sem errar, chamando o `ReceberDano` de cada animal. O tempo e so o de golpear; luta de verdade, com esquiva e bloqueio, dura mais (estimativa: 2 vezes, nao medido).
A arma e multiplicada pela vida do animal (`C.fatorDe`), entao a VIDA nao muda quantos golpes a pessoa precisa dar; quem muda e `arma` no Config de cada especie. A vida so vale nas lutas entre animais.

| Animal (adulto) | Golpes hoje | Proposta | Batendo sem parar |
|---|---|---|---|
| Lobo Ancestral sozinho | 9 | 36 (como os da toca) | 32 s |
| Lobo Ancestral da toca / Lobo Artico (bando) | 36-37 | 37 | 33 s |
| Leao (bando) | 38 | 45 | 40 s |
| Lagarto | 44 | 50 | 45 s |
| Escorpiao | 42 | 50 | 45 s |
| Basilisco | 32 | 50 | 45 s |
| Serpente | 39 | 50 | 45 s |
| Crocodilo | 15 | 50 | 45 s |
| Bufalo | 46 | 60 | 54 s |
| Urso | 40 | 65 | 58 s |
| Cerbero | 46 | 75 | 67 s |
| Wyvern | **9 (erro)** | 110 | 99 s |
| Leviata | 38 | 120 | 108 s |
| 3 dragoes | 120 | 120 | 108 s |

Wyvern: ficou fora de `C.fatorEspecie` (que tem Dragao = 1), por isso a arma vale 13 vezes nela.
Crocodilo: os 15 golpes eram escolha do usuario para a fase de teste.

## Ficam como estao
- Vida de cada animal, menos a do lobo sozinho (40 -> 170, igual aos da toca), para nao mexer nas lutas entre animais.
- Dano dos animais. Parado, sem defender, com 100 de vida (medida curta, um animal ou o bando): Cerbero 28,8 por segundo, Escorpiao 20,3, Leao 20,2, Lobo Artico 14,3, Urso 13,9, Lagarto 9,8, Basilisco 8,9. Maior golpe visto: 44 (Urso); nenhum mata de uma vez. Bufalo e Crocodilo comecaram longe, a medida nao serve. Falta: Serpente, Leviata, dragoes, Wyvern, Lobo Ancestral.
- Filhotes: os golpes de hoje (36-44), abaixo dos adultos.
- Presas (cervo, lebre, javali e outros): 2 a 9 golpes, porque dao material.

## Aberto
Defesa e Forca (atributos) e o bonus dos conjuntos ainda nao tem efeito na luta; quando tiverem, os golpes caem um pouco para quem evoluiu.
