# Árvores e vegetação dura sólidas (30/12/2026)

**Estado:** APROVADO pelo usuário e SALVO no rpg_roblox v1740 (30/12/2026). Versão salva anterior: v1735.
Pedido: "Pode fazer isso em todas, TODAS as arvores e vegetacoes que nao devem ser passadas, a nao ser que seja por exemplo, um arbusto."

## O que mudou (nada visível)
- `CascaPessoas` (11.991 peças): cópia invisível da madeira, para pessoas. Árvores (7.639 peças em 6.840 modelos) e soltos (troncos caídos, cogumelos grandes, raízes, corais, rochas).
- `SemSubir` (6,2 mil): colar invisível a 8,5 studs do chão; impede subir no tronco e ficar fora do alcance dos animais.
- `ObstaculoAnimais/Contorno`: 268 árvores grandes, para os animais.
- `Colisor` antigos recentrados no tronco (estavam 2 a 17 studs ao lado): 4.504 + 492 salgueiros + 783 mangues. Original em `PosAntes`/`TamAntes`.
- Continuam livres: arbustos, capim, flores, samambaias, espinheiros, agaves, folhagem, algas; 1.303 peças pequenas demais.
- Movimento (`Corpo` de Bichos, Basilisco, Búfalo, Leão, Escorpião): encostado de frente, o animal pode girar se o giro não o põe dentro de nada (antes ficava preso). Basilisco: mais uma esfera no meio do corpo. Backup: `ServerStorage.Corpo_ANTES_GIRO_3012` e `arvores_solidas/antes_3012/`.

## Testes (Play, 1 jogador, PC)
- Pessoa: 52 casos em 26 espécies, 0 quadros dentro da madeira; todas saem; pés até ~10 studs.
- Urso montado, 7 árvores, empurrão de 7 s+: não entra e sai de todas (meia-volta em até 2,8 s; de lado até ~8 s na acácia).
- Basilisco: 5 em perseguição, 25 s cada, nenhum dentro de mangue, maior parada 5 s. Antes da esfera extra, 1 caso com o centro 2,1 studs dentro do cilindro de um mangue, não reproduzido.
- Outros selvagens: 24 observados andando, só o caso acima.
- Entrada da Caverna_Montanha_Urso livre. ~1.500 pontos (ninhos, baús, coletas) sem bloqueio.
- Peso no PC: 44,8 x 45,1 FPS; física e memória iguais. 0 erros no log.

## Desfazer
Apagar as peças com tags `CascaPessoas`/`SemSubir` e as pastas `ObstaculoAnimais` (menos as da Árvore-Mãe); voltar `Colisor` por `PosAntes`/`TamAntes`; restaurar os `Corpo` do backup.
Vídeo: `review_arvores/arvores_solidas.mp4`.

## Testes de 30/12 à noite (depois da v1740) e correção do Crocodilo — APROVADO pelo usuário e SALVO v1746
- **Crocodilo selvagem (alarme do ovo, 3 guardas):** encostava o focinho num mangue e ficava até ~25 s parado, sem virar. Causa: `moverSeguro` desfaz todo passo ou giro que toca em algo, e `irPara` não sabia recuar. Não medido se já acontecia antes das árvores sólidas (com os cilindros antigos recolocados ele seguiu preso).
- **Correção em `IACrocodilo.irPara`:** preso ~0,6 s = ré curta, depois mira um ponto ao lado do obstáculo e dá a volta (`pontoVolta`; troca de lado se falhar); sem espaço nem para a ré, escorrega para o lado livre. Dano, alcance e velocidade iguais. Desligar: `DESV.ligado = false`. Backup: `ServerStorage.Croc_ANTES_CONTORNO_3012` e `arvores_solidas/croc/IACrocodilo_antes.luau`. Os `patch*.py` são as etapas; o final é `IACrocodilo_depois.luau` (hash 935723385).
- **Depois:** em 2 ninhos diferentes, com a pessoa atrás da árvore, 3 de 3 chegaram (9 a 17 s num; 10 a 22 s no outro, saindo de até 170 studs). 0 erros. Vídeo: `review_arvores/crocodilo_contorna.mp4`. A mais de ~200 studs eles adormecem, como antes. O corpo pode encostar nas raízes.
- **Crocodilo montado:** 3 árvores, para na madeira e sai de todas em 5 a 7 s.
- **iPhone 14 simulado:** 56 FPS com e sem as peças (Floresta); 56–60 no Pântano; física +0,1 ms. 26 tipos de árvore: ninguém entrou. Um caso preso era o teste largando a pessoa dentro do tronco vizinho. Aparelho real: não testado.
- **2 jogadores (servidor local, mapa reduzido só na cópia):** 3 árvores, um de cada lado; ninguém entra, as duas telas veem a mesma posição.
- A pasta `arvores_solidas/` (cópias antes/depois e patches) fica só no PC; o histórico do git guarda as versões.
