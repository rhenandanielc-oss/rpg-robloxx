# Equilibrio: golpes para vencer cada animal (29/12/2026)
Tabela aprovada pelo usuario ("Pode aplicar"): `../criaturas/PROPOSTA-EQUILIBRIO.md`. **Aplicado, conferido e SALVO na v1709 ("Fechei, pode salvar", 30/12). Commit cac6fa2 no GitHub.**

## O que mudou (13 scripts)
- `arma` no Config de Leao 0.2027, Bufalo 0.1705, Escorpiao 0.204, Basilisco 0.173, Cerbero 0.147, Lagarto 0.2136, Leviata 0.076, Serpente 0.187, Urso 0.151.
- `armaFilhote` (valor antigo) para papel "filhote", nas IAs de Leao, Bufalo e Bichos.
- `Armas.Config`: Crocodilo 3.2 -> 0.96; Wyvern 0.974 (faltava na lista: caia em 9 golpes); `fatorLoboSolto` 0.0588.
- **Diferente da proposta:** a vida do lobo solto continua 40. E decisao do usuario de 23/12 (o lobo do jogador vence os 3 em ~1 min); subir para 170 quebraria isso. Os 36 golpes vem da arma mais fraca contra ele.
- Vale tambem para animal de jogador no PvP (adultos), porque usa o mesmo numero.

## Contagem no Play depois da mudanca (espada comum, sem errar)
Basilisco 49, Bufalo 60-61, Cerbero 71, Crocodilo 51, Dragao 120, Escorpiao 50-51, Lagarto 50-51, Leao 45, Leviata 118, lobo da toca 40, lobo solto 31 (varia: ele esquiva), Lobo Artico 39, Serpente 50, Urso 64-66, Wyvern 111. Filhotes 36-44, iguais a antes. Cervo e javali 6, iguais.

## Luta com o personagem andando ate o animal, golpeando so ao alcance, sem defesa
Escorpiao: 61 s, 54 golpes, dano recebido 16,2/s (uns 990 no total; a pessoa tem 100 de vida). Sozinho so da para vencer bloqueando, esquivando ou com o proprio animal.

Urso (30/12): 66 s, 72 golpes, dano recebido 11,6/s, maior 42.

## Dano no jogador, por segundo (30/12; medidas curtas, 1 animal, 12 a 24 s, sem defesa)
Serpente 9,4; Wyvern 8,1; Dragao 7,8; Leviata 7,7 (maior golpe 67); Crocodilo 7,1; Bufalo 5,9; lobo da toca 4,0; lobo solto 3,2. As de 29/12 estao na proposta.
Cuidado ao medir: vida de teste 1e6 esconde danos pequenos e continuos (use 5000); mover o personagem por CFrame a cada quadro solta agarroes; golpe de teste fraco (0,5) nao acorda o lobo solto; dragao fica no alto (nao use o chao do raio).

## Falta
Luta com bloqueio e esquiva; celular; 2 jogadores.
## Voltar atras
`ServerStorage.Equilibrio_ANTES_2912` (13 scripts), `antes_2912/`, ou a versao 1706.

Chat Pântano (todos os animais) — 30/12: commit cac6fa2 (animais, 860 arquivos) ENVIADO ao GitHub em 30/12 ("Pode enviar assim"; repositório público, com os 67 anteriores).

## Testes de 30/12 (defesa, 2 jogadores, celular simulado)
- **Defesa** (soldado, espada e escudo, alternando golpe e guarda; vida perdida por segundo sem -> com): Escorpiao 17,0 -> 10,8 (so guardando 1,9); Leao 9,8 -> 7,2; Cerbero 9,4 -> 8,4; Basilisco 9,6 -> 3,4; Lagarto 11,5 -> 5,9; Lobo Artico 12,1 -> 9,5. Urso e Bufalo: amostra curta, sem conclusao. A esquiva quase nao entrou nesta conta (1 dash).
- A arma e guardada ao nadar ou escalar (regra existente): e preciso sacar de novo.
- **2 jogadores** (mapa reduzido so na copia de teste): luta juntos (Leao cai em 19 s, Escorpiao em 25 s), os golpes se dividem; as duas telas a 0,8 stud do servidor (max 2,6) e vida igual; o Leao defende o dono em ~2 s; dois leoes de donos rivais brigam; cavaleiro firme na sela nas duas telas; 0 erros.
- **Celular simulado (iPhone 14 deitado)**: botoes sem sobrepor em 14 montarias (10 bichos, 3 dragoes, Wyvern); toque testado no Leao (mordida, garra, salto, andar, descer) e a pe (golpe, escudo, esquiva). Lobo Ancestral e Crocodilo nao repetidos nesta rodada. Nao e aparelho real.
- **Corrigido, SALVO v1722; revisto na tela 30/12 (Serpente, iPhone 14 simulado: inteiro):** botao de descer dos bichos do mar passava 6 pontos da borda (`Bichos_Jogador`, y 146 -> 126).
- Crocodilo na agua: ver a secao abaixo (corrigido e aprovado em 30/12, v1722).
- Sons de ambiente recusados pelo Roblox: 71529789940414 (rios), 81404060588532 (vento da Tundra e do Deserto), 96905790908554 (musica das Montanhas).

## Crocodilo: quem fica colado nele na agua (30/12) - APROVADO pelo usuario ("Aprovo, pode salvar"), SALVO v1722; anterior v1709; sem commit
- **Causa:** mergulhava reto sem estar virado para a pessoa, recuava devagar, "esperava a vez" de um crocodilo longe dali e desistia depois de 8 golpes mesmo com a pessoa encostada.
- **Agora** (`IACrocodilo.luau`, bloco `COLA`): vira rapido (150 graus/s) e recua; quem se mexe leva a mordida rapida com os dentes no corpo; quem para e agarrado; quem esta atras leva a rabada; no mergulho, sobe se a pessoa ficar ao lado; nao espera a vez nem desiste com ela encostada; crocodilo a mais de 60 studs nao segura a vez; quem brigou na agua ha menos de 15 s nao ganha novo aviso em terra. Dano, vida e animacoes iguais. Numeros [PROVISORIO].
- **Empurroes** (`PoderesTeste.luau`, `M.empurraLivre`): rabada e chacoalhao empurravam sem conferir; em um teste a pessoa caiu para fora do mapa. Depois da correcao: 0 s abaixo do chao em todos os testes.
- **Medido na versao final** (pessoa nadando colada, sem se defender): ao lado 80 em 28 s, 64 em 28 s, 40 em 26 s, 65 em 24 s; atras 84 em 24 s; parada de frente 82 em 24 s. Antes: 0 em 45 s ao lado. 0 erros.
- **Aberto:** na margem, em terra, quem anda em volta do ombro ainda leva pouco (28 em 45 s em T09). O jeito de lutar em terra nao foi mudado.
- Nao testado depois da mudanca: 2 jogadores, crocodilo de jogador defendendo o dono, filhotes.
- **Voltar:** `ServerStorage.Croc_ANTES_3012`, `studio/versao_antes_colado_3012/`, ou `COLA.ligado = false` (parcial). Video: `BLENDER/Criaturas/Crocodilo_Primordial_Ref/review/colado_3012/crocodilo_colado.mp4`.
- Codex sobre o video (1/3): nos quadros nao deu para confirmar os golpes; nao viu ninguem atravessando o chao.

## Crocodilo: quem fica colado nele em terra e na margem (30/12, "Pode corrigir") - APROVADO pelo usuario ("Aprovo, pode salvar"), SALVO v1732; anterior v1722; sem commit
- **Causa:** em terra virava a 40 graus/s e mordia parado; poste, pedra ou tronco encostado no focinho desfazia cada giro; quem corria para tras dele durante o aviso contava como "recuou".
- **Agora** (`IACrocodilo.luau`, `virarTerra`, bloco `COLA`): vira ate 150 graus/s com as patas, recua ate 13 studs/s e morde com os dentes no corpo; travou 0,5 s = anda para o lado livre; rabada em quem esta atras com intervalo de 3 s; na agua, encostou no meio do giro lento = vira rapido. O aviso continua; ficar colado atras (ate 9 studs) conta como insistir. Dano, vida e animacoes iguais. Numeros [PROVISORIO].
- **Medido** (sem se defender, boa parte do tempo e o aviso de 6 a 10 s): terra ao lado 80/25 s, 90/36 s, 50/28 s, 30/30 s; atras 58/30 s, 80/24 s; margem T09 44/40 s (antes 28/45 s); agua 72 a 98/25 s. Varia com o lugar. 0 erros; 0 s abaixo do chao.
- **Defesa:** filhote e Adulto defenderam o dono; Jovem tambem entrou em defesa. **2 jogadores:** atencao aos dois, giro maximo 15 graus por quadro na outra tela, 0 erros (o `Bootstrap` expulsa jogador de teste com id negativo: desligado so no servidor de teste).
- **Aberto (mapa, ja existia):** a Arvore-Mae do Pantano (P7) so tem um cilindro solido no meio; tronco e raizes sem colisao, qualquer corpo entra ali.
- **Voltar:** `ServerStorage.Croc_ANTES_MARGEM_3012`, `studio/versao_antes_margem_3012/`, versao 1722. Video: `review/colado_3012/crocodilo_margem.mp4`.
