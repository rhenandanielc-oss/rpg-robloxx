# Mira fixa em todos os animais (29/12/2026)

**Regra do usuário:** sem mira travada, o animal ataca para a frente; com a mira travada, mordida e poderes vão no alvo marcado; os selvagens também miram no alvo. Vale para todos os animais.

- Antes: só o Lobo Ancestral e os dragões/Wyvern tinham mira travada. Agora também: Urso, Lobo Ártico, Leão, Búfalo, Escorpião, Cérbero, Lagarto, Serpente, Leviatã, Basilisco e Crocodilo.
- Uso: T, botão do meio, R3 ou toque no corpo do alvo; a mesma ação solta. O anel branco é o mesmo do Lobo.
- Números PROVISÓRIOS: trava até 90 studs, solta a 130.
- Código: `src/MiraAnimais.luau` (servidor), `src/Mira_Cliente.client.luau` (cliente), `Companheiro.luau` de cada animal e `PoderesTeste.luau` do Crocodilo. Originais em `antes_2912/` e `ServerStorage.Mira_ANTES_2912`. Dano, alcance, energia e tempos não mudaram.

## Testes
- Montado, um alvo à frente e outro a 90°: sem mira acerta o da frente, com mira o do lado, nos 11 animais. O olhar do Basilisco só foi medido pelo giro (88°). A emboscada do Crocodilo (só na água) não foi testada com mira.
- Selvagens contra alvo andando em volta: 71 de 74 golpes acertaram (Urso, Lobo Ártico, Cérbero, Lagarto, Leão, Búfalo, Escorpião, Basilisco). Serpente, Leviatã, Crocodilo e dragões selvagens não foram medidos neste teste.
- Tecla T de verdade: trava e solta. Andando em outra direção, o cometa do Lobo Ártico foi no alvo.
- 0 erro novo de script. Falta: toque em celular real e 2 jogadores.
- Alvo de teste com `Estado=Morto` ou no Refúgio é ignorado pela mira (certo).

## Boca do Lobo Ancestral
Um ponto da malha era dividido pelos dois lábios e esticava como uma linha. Separado nas 5 idades. A correção vive só na malha do jogo (enviada à conta do usuário); os .blend/.glb locais não mudaram.
Adulto 115688631055151; Filhote 123474002936794; Jovem 103639788784253; PreAdulto 128134289686260; Ancião 110855838016928.

Situação: **APROVADO pelo usuário em 29/12/2026** (mira e boca), sem salvar por ordem.

## Exceções retiradas (29/12, ordem do usuário: "todos os ataques devem seguir a mira, ou nao se nao houver")
- Dragões/Wyvern: sem alvo travado, sopro, mordida, garra e poderes saem para a frente do corpo (antes seguiam o cursor). O cursor só escolhe quem travar. Nos dragões a tecla de travar é **C** (T é o rugido).
- Lobo Ancestral: salto e investida sem mira vão à frente (antes seguiam mouse/câmera). A mira do Lobo agora alcança todos os animais.
- Teste com o cursor no alvo do lado: dragão das Montanhas (sopro no chão) livre 8 acertos no da frente e 0 no do lado, com mira 6 só no do lado; Lobo salto e investida livre = frente, com mira = lado. 0 erro. Não testados: Glacial, Sombrio, Wyvern (mesmo código) e ataque voando.
- Arquivos: `Montaria_Cliente.client.luau` (no Studio, `Montaria_Dragao_Cliente`) e `LoboKit_Cliente.luau`. Cópias: `antes_2912b/` e `ServerStorage.Mira_ANTES_2912b`.
