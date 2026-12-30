# Ataque como na vida real (29/12/2026)
Pedido: "atacar em bando ee atacar um". Proposta aprovada com "pode" (29/12). **APROVADO pelo usuario ("Aprovo e salve", 29/12) e SALVO no rpg_roblox v1706; sem commit.** Para voltar: v1696. Vida e dano de cada animal: iguais.

## O que mudou
- **Leao:** insistiu, vai o bando todo (`investir(a, 9)`); `H:cerco` espalha quem luta em volta do alvo; 2 com a vez, um da a volta; nunca dois golpes juntos (`H.tBote`); filhotes correm (`correm`).
- **Lobo Artico:** `matilha = true`, 4 por toca (antes 1; substitui a decisao de 20/11). Andam e dormem a menos de ~40 do lider, cacam e defendem o ninho juntos (`H:chama`).
- **Bufalo:** `defende` 0.94 -> 0.87 (a reducao de tamanho tinha deixado so o lider defendendo); o quarto adulto fica entre a ameaca e os novos e so entra se chegarem a 27 dele. Leao: `luta` 0.8 -> 0.72 (pelo mesmo motivo o pre-adulto nao lutava).
- **Casais** (Escorpiao, Lagarto, Serpente, Leviata): um ajuda o outro num raio de 110 mesmo sem ninho.
- **Crocodilo:** briga com pessoa na agua atrai ate 2 vizinhos a 160 (`atrai`, por 14 s, descanso de 40 s).
- **Ferido recua** (menos de 25% da vida, longe do ninho, 1 vez a cada 90 s): Urso, Cerbero, Basilisco, 3 dragoes e Wyvern. Seguido de perto depois de 3 s, vira e luta. O Crocodilo ja fugia para a agua.
- Lobo Ancestral: ja tinha alcateia; nao mexi.
Todas as distancias e tempos sao PROVISORIOS.

## Testes (Studio, 1 jogador)
Leao: 3 lutando, mediana 0,95 s entre golpes, de 65-76 studs tambem entram. Lobo: 4 lutando. **Fuga a pe (passo de luta, 16):** quem se afasta no aviso (34 studs) sai sem dano, leao em 3 s e lobos em 14 s. Quem ja esta cercado e so anda em linha reta, sem esquiva nem bloqueio, NAO se solta em 28 s: 100 de vida acabam em 21 s (leoes) e 7,4 s (lobos). A 24 studs/s escapa dos dois. Bufalo ferido a 75 studs: 3 investem, filhotes a mais de 100. Crocodilo: 2 na mesma pessoa. Escorpiao e Lagarto: casal junto. Urso, Cerbero, Basilisco: recuam. Wyvern: levado a 190 do ninho, voltou voando. Servidor 16,9 ms por quadro.
**Nao testado:** celular, 2 jogadores, Serpente e Leviata em casal, os 3 dragoes recuando (mesmo codigo do Wyvern), Lobo Ancestral.

## Voltar atras
`ServerStorage.Realista_ANTES_2912` (16 scripts) e `antes_2912/` aqui. `mudancas*.luau` guardam so as duas primeiras levas; o resto esta nas fontes.

## Opiniao do Codex sobre o video (1/3)
Cinco itens "parece bom"; Crocodilo "ajustar": o segundo se aproxima e se afasta, conferir se os dois atacam. Nada foi corrigido por causa disso.
Video: `BLENDER/Criaturas/Crocodilo_Primordial_Ref/review/rpg_2112/video/real29_2612.mp4`.
