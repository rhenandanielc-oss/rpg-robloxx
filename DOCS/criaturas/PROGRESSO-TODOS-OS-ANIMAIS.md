# Progresso: finalizar todos os animais (ordem do usuário, 27/12/2026 à noite)

Palavras dele: "Apos termjnar o escorpiao, prossiga com a finalizacao de todos ja criados, verifique se a fauna, os animais ja friados estao todos certos e finalizado e apos isto, crie os animais que ainda faltam, lue dou permissao ao que for necessario. Nao peca minha aprovacao, so apos terminar esse prompt".

Salvar o jogo e commit não foram pedidos. Aprovação só no fim, item por item.

## As 16 criaturas oficiais

| Criatura | Bioma | No jogo (rpg_roblox) | O que falta |
|---|---|---|---|
| Lobo Ancestral | Floresta | sim | é do chat do Lobo; só conferir |
| Urso Silvestre | Floresta | sim (28/12): corpo final em 4 idades, 3 cores, lendária, ovo, montaria e 4 poderes | vídeo feito; aguarda o usuário |
| Dragão das Montanhas | Montanhas | sim; 28/12: 2 cores novas, lendária, filhote e jovem com corpo próprio | vídeo feito; aguarda o usuário |
| Wyvern | Montanhas | sim (28/12): 5 ninhos, voo, 4 idades, 3 cores, lendária e kit completo (também no selvagem) | vídeo feito; aguarda o usuário |
| Basilisco | Pântano | sim (27/12) | aguarda o usuário |
| Crocodilo Primordial | Pântano | sim | nada novo |
| Leão Solar | Planícies | sim (27/12) | vídeo feito; aguarda o usuário |
| Búfalo Colossal | Planícies | sim (27/12) | vídeo feito; aguarda o usuário |
| Lobo Ártico | Tundra | sim (28/12): corpo final em 4 idades, 3 cores, lendária, ovo, montaria e 3 poderes | vídeo feito; aguarda o usuário |
| Dragão Glacial | Tundra | sim; 28/12: 2 cores novas, lendária, filhote e jovem com corpo próprio | vídeo feito; aguarda o usuário |
| Escorpião Colossal | Deserto | sim (27/12) | vídeo feito; aguarda o usuário |
| Lagarto Cristalino | Deserto | sim (28/12): modelo final, idades, cores, lendária, ovo, montaria e poderes | vídeo feito; aguarda o usuário |
| Serpente Marinha | Costas | sim (28/12): modelo final, idades, cores, lendária, ovo, montaria e poderes | vídeo feito; aguarda o usuário |
| Leviatã Jovem | Costas | sim (28/12): modelo final, idades, cores, lendária, ovo, montaria e poderes | vídeo feito; aguarda o usuário |
| Cérbero Sombrio | Corrompidas | sim (28/12): modelo final, idades, cores, lendária, ovo, montaria e poderes | vídeo feito; aguarda o usuário |
| Dragão Sombrio | Corrompidas | sim; 28/12: 2 cores novas, lendária, filhote e jovem com corpo próprio | vídeo feito; aguarda o usuário |

## Registro

### 28/12 (segunda rodada) — correções pedidas pelo usuário, sem salvar e sem commit; aguarda aprovação item por item
- **Serpente e Leviatã:** saltos, corpo erguido, espiada, giros e cauda no mar; poderes grandes (código em `DOCS/bichos/src`). Corrigido um erro que apagava parte do jorro de água nos saltos dos dois.
- **Lagarto e Cérbero:** poderes mais explosivos. **Demais do lote:** camadas novas por cima dos poderes aprovados; alcance, dano, energia e tempos iguais.
- **Lendárias refeitas:** Sombrio "Véu do Eclipse", Wyvern "Falcão da Tempestade" (nomes provisórios). O rasante da Wyvern deixa uma fila de redemoinhos.
- **Escorpião:** garras e cauda juntas; roubo do ovo mais difícil (números provisórios em `criaturas/escorpiao-colossal.md`).
- **Nascimento:** o filhote aparecia branco por um instante; agora a pintura carrega dentro do ovo (`Refugio_Biomas/Ovo.amostra`; este módulo não está no Rojo). Ninho e ovo do Leviatã 1,5x maiores no Refúgio.
- **Testes:** todos os poderes dos animais com 0 erros no servidor e no jogador; jogo limpo 1,49 ms por quadro. Restam só 3 sons antigos não aprovados pelo Roblox.
- **Vídeos** (`BLENDER/Criaturas/Crocodilo_Primordial_Ref/review/rpg_2112/video/`): `mar28`, `lagcer28`, `lend28`, `esc28`, `outros28`, `ovos28` (`_2612.mp4`). Opinião do Codex 3 de 3 (mar, lendárias, Lagarto/Cérbero); não é aprovação, nada foi corrigido por causa dela.
- **Não visto:** celular de verdade, 2 jogadores, esquiva e bloqueio perfeito entre jogadores.

### 28/12 (noite) — modelos finais no jogo, sem salvar e sem commit
- **Pasta liberada pelo usuário e tudo enviado:** corpos, cores, lendárias e movimentos de Urso, Lobo Ártico, Cérbero, Lagarto, Serpente, Leviatã, dragões e Wyvern. Números em `DOCS/bichos/ids/`.
- **Vídeos:** `terra_2612.mp4` (Urso, Lobo Ártico, Cérbero, Lagarto), `mar_2612.mp4` (Serpente, Leviatã), `dragoes_2612.mp4` (3 dragões e Wyvern), em `BLENDER/Criaturas/Crocodilo_Primordial_Ref/review/rpg_2112/video/`.
- **Animal preso entre troncos:** ele ficava indo para frente e para trás sem fim. Agora, depois de 5 s, procura em volta um lugar onde o corpo inteiro cabe e desliza até lá, sem atravessar nada (`Corpo:escapa`, na base comum e no Leão, Búfalo e Escorpião). Testado: no lugar onde o urso travava, saiu em 6 s; numa armadilha de duas paredes, Leão 13 s, Búfalo 14 s, Escorpião 22 s, Urso 3 s.
- **Urso coçando na árvore:** nunca chegava ao tronco (pedia uma distância menor que o passo). Agora chega, vira, encosta de costas e coça; se for atacado no meio, larga na hora.
- **Cavaleiro nos dragões e na Wyvern:** desde 26/12 ele não acompanhava o balanço das costas, porque o encaixe passou a ficar dentro do personagem. Corrigido e testado também depois de renascer e montar de novo.
- **Morder andando:** Wyvern (andando e correndo) e Dragão das Montanhas confirmados. O Glacial ainda para para morder.
- **Consulta 5 de 5 ao Codex:** "parcial", 3 defeitos, todos corrigidos.
- **Opinião do Codex sobre os 3 vídeos (3 de 3; não é aprovação, nada foi corrigido por causa dela):**
  - *Mar:* Serpente descanso e luta "parece bom"; idades "ajustar" (diferença pouco clara); montar "não dá para ver"; lendária "parece bom". Leviatã família e luta "não dá para ver"; idades "ajustar"; montar "parece bom"; lendária "ajustar" (redemoinho parecido com o normal).
  - *Dragões:* Montanhas, Glacial e Sombrio "parece bom"; Wyvern cores "ajustar" (a lendária lembra gelo, reforçar o ar); movimentos "não dá para ver"; poderes "ajustar" (pouco identificáveis).
  - *Terra:* Urso na natureza "parece bom", poderes "ajustar" (brilho azul destoa da terra; conferir o cavaleiro aos 44,9 s); Lobo Ártico luta "ajustar" (gelo forte no normal), cores e lendária "parece bom"; Cérbero "ajustar" nos dois (chamas e aura roxa fortes no normal); Lagarto "parece bom" nos dois.
- **Limpeza:** ferramentas de teste fora do jogo, guardadas em `DOCS/bichos/testes`, `DOCS/leao/testes`, `DOCS/escorpiao/testes`. Jogo aberto limpo: 0 erros de código (só 3 sons antigos que o Roblox não aprovou), 1,6 ms por quadro.
- **Não visto:** celular de verdade, 2 jogadores com estes animais, esquiva e bloqueio perfeito entre jogadores.

### 28/12 (tarde) — todos com código no jogo; falta enviar os modelos
Tudo no Studio, **sem salvar e sem commit**. "Espera a pasta" = `BLENDER/Criaturas/Envio_2712` ainda não está liberada para o Assistant do Studio; só o usuário libera.
- **Código novo:** `DOCS/bichos/` (base comum + `Especies/` Urso, Lobo Ártico, Cérbero, Lagarto, Serpente, Leviatã). Wyvern, cores e idades dos dragões em `DOCS/dragoes/src`.
- **Noite no servidor:** `Lighting.ClockTime` no servidor ficava parado; nenhum animal via a noite. Agora `ReplicatedStorage.HoraDoMundo` dá a mesma hora da tela. Lobo Ártico uiva, os diurnos dormem, o Leão tem fome à noite. O Lobo Ancestral ficou como estava: ligar a noite para ele dá o bônus "Caçador Noturno" e isso o usuário ainda vai decidir (`DOCS/sistemas/graficos.md`).
- **Corpos que se atravessavam:** separação refeita na base e no Escorpião (medida: 0 a 1% do tempo, só em golpes).
- **Consultas ao Codex, lote "Todos os animais" (4 de 5):** 11 defeitos apontados e corrigidos; 1 mantido (quem recua e fica na beira da zona de aviso só é encarado).
- **Refúgio:** as raízes da árvore da saída ganharam corpo (`Refugio_Biomas/init.luau`); antes gente e bicho atravessavam. Passagem até o portal conferida.
- **Servidor:** 1,2 a 2,2 ms por quadro nos 6 biomas medidos (cabe até 16 ms), 0 erros.
- **Instalação pronta:** `DOCS/bichos/ferramentas/gera_clipes.py` (movimentos) e `gera_cores.py` (cores e lendárias) montam tudo a partir dos números que o Roblox devolver. São 181 imagens, 34 modelos e 7 arquivos de movimento. Medidas e avisos em `BLENDER/Criaturas/Envio_2712/NOTAS_PARA_INSTALAR.md`.
- **Não visto:** tela do celular, 2 jogadores com estes animais, modelos finais dentro do jogo.

### 28/12 (madrugada) — vídeos dos três prontos e enviados como andamento
- `bufalo_2612.mp4` (204,9 s), `leao_2612.mp4` (203,7 s), `escorpiao_2612.mp4` (179,8 s). Opinião do Codex pedida uma vez para cada um (não é aprovação; nada corrigido por causa dela).
- **Leão (1/3):** 1 bando descansa e vigia: parece bom. 2 caçada: não dá para ver nos quadros (abate e alimentação não ficam claros; conferir se se sobrepõem ao cercar). 3 roubar o ovo: ajustar (texto de interação sobre o ninho; a retirada do ovo não fica evidente). 4 choca e cresce: parece bom (conferir a diferença entre as idades). 5 cores e lendária: parece bom (a lendária transmite luz solar e mantém aparência orgânica). 6 montar e poderes: não dá para ver (não distingue rugido, salto e garra). 7 poderes da lendária: não dá para ver (conferir em movimento). 8 defende o dono: parece bom (conferir contato entre os corpos). Geral: conjunto consistente. Conferir: sobreposição de corpos; texto e interface visíveis; fluidez, patas e sincronização.

### 28/12 (noite) — Som, contato e bebês: ENTREGUE, sem salvar e sem commit, aguarda o usuário
Pedido: sons discretos e sincronizados com a boca e o poder; garra, mordida e poder encostando de verdade; só o bebê com corpo diferente.
- **Sons** (`DOCS/fauna/src/replicado/Sons_Bichos.luau`, `Sons_Bichos_Cliente`, `Sons_Sincronia`): silêncio do começo de 31 trechos cortado, sons carregados antes (atrasavam 0,2–0,3 s), alturas niveladas por medição, explosões/raios/água saem no quadro do desenho (`S.em`). Voz de filhote mais fina e um pouco mais forte que antes (sumia no vento). Uivo do Lobo Ártico: 0,85 (o arquivo é grave e fraco ao ouvido, embora o medidor do Roblox diga que é alto).
- **Contato** (`DOCS/contato/src`): só no cliente, só imagem; dano, alcance e tempos iguais. Medido 0,0–0,2 studs na bancada e nas lutas. Cauda dos dragões parava a 14 studs; o quadril agora avança junto (0,0–0,1).
- **Bebês:** 11 corpos próprios no ar; do Jovem em diante, o mesmo corpo crescendo. Nascimento visto com Búfalo e Urso.
- **Desempenho:** 7,2 ms com tudo ligado, 7,3 ms sem contato e sem sons (não pesa). Jogo aberto limpo no fim: 0 erros de código.
- **Vídeos:** `sons28`, `golpes28`, `bebes28` em `BLENDER/Criaturas/Crocodilo_Primordial_Ref/review/rpg_2112/video/`.
- **Limites:** Lobo Ancestral e Crocodilo não usam a camada de contato; mordida de filhote também não; dragões não atacaram na luta gravada (contato visto na bancada, sem som); nos vídeos do deserto a música da região ficou muda. Não visto: celular real, 2 jogadores, nascimento dos outros 9.
- **Teste:** scripts em `DOCS/bichos/testes`, `leao/testes`, `escorpiao/testes`; tirados do jogo e do projeto do Rojo.
- **Opinião do Codex (3 de 3; não é aprovação, nada corrigido por causa dela):** *Sons:* Urso, Lobo, Cérbero, Lagarto, Serpente, Búfalo e Leão "parece bom"; Leviatã, Escorpião e Basilisco "não dá para ver". Ele não ouve o áudio. *Golpes:* Cérbero, Lagarto, Búfalo e Basilisco "parece bom"; Leão "ajustar" (no salto passa por cima da pessoa); os demais "não dá para ver". *Bebês:* Lobo, Lagarto, Leão e Basilisco "parece bom"; Urso, Cérbero e Búfalo "ajustar"; os demais "não dá para ver".
- **Consultas ao Codex:** nenhuma neste lote.

### 28/12 (correção) — rugidos e rostos dos bebês: ENTREGUE, sem salvar e sem commit, aguarda o usuário
Pedido do usuário depois dos 3 vídeos: rugidos mais altos; o do Urso mais longo; Leão bebê com cabeça grande demais; Cérbero bebê com cara de adulto; Búfalo bebê com cara achatada. O resto dos vídeos não foi criticado e não mudou.
- **Rugidos** (`Sons_Bichos.luau`, `Urso_Efeitos.luau`): medidos na gravação, a maioria subiu de 6 a 11 dB; Lobo Ártico cerca de 25 dB. Urso de cerca de 1 s para cerca de 3,6 s, com a boca acompanhando.
- **Defeito achado e corrigido** (`Sons_Bichos_Cliente`): se o animal estava respirando ou bufando, o rugido era barrado. Agora os sons com `forte = true` cortam a respiração (Basilisco: 6 de 6). O grave do Basilisco estourava (pico 1,33); novo campo `grave` no equalizador, pico 0,50.
- **Bebês** (`bebe.py`, `bebes_receitas.py`, `cara_bebe.py`, `tampa.py` em `DOCS/bichos/ferramentas`): Leão com cabeça e pescoço menores e juba do queixo fechada; Cérbero com rosto liso de filhote e olho escuro; Búfalo com focinho para a frente e cores próprias `<cor>_filhote`.
- **Também corrigido:** bebês de Urso, Lobo Ártico e Cérbero ficavam uns 0,6 stud acima do chão (o cálculo contava pontos soltos da "Raiz").
- **Volta:** corpos anteriores em `ServerStorage.Bebes_ANTES_2812d`; códigos em `DOCS/criaturas/antes_2812d/`.
- **Vídeo:** `ajustes28_2612.mp4` (102,6 s), mesma pasta dos outros. Música do bioma muda só em parte da gravação.
- **Teste:** Play, 1 jogador, 0 erros. Não visto: celular real, 2 jogadores.
- **Opinião do Codex:** indisponível (3 de 3 já usadas). **Consultas:** nenhuma.

### 28/12 (Leão bebê REPROVADO) — vistas do filhote novo aguardam o usuário
- Palavras dele: "O leao bebe parece que pegou a cara do adulto e colou no corpo, esta ate cortado com o corpo." Causa: o corpo Filhote é o adulto sem juba, com o rosto adulto dentro de uma "touca" lisa (degraus na testa, bochecha e garganta). Deformar não resolve.
- Plano: filhote modelado do zero no Meshy (cerca de 30 créditos; saldo 285), com os mesmos ossos e nomes para os movimentos valerem. Vistas em `BLENDER/Criaturas/Leao_Solar_Ref/filhote/imagem/` (angulo, lado, frente, costas). `lado_5pernas.png` = vista descartada.
- Nada gasto nem mudado no jogo; o bebê reprovado continua instalado até o novo ficar pronto.

### 28/12 (filhote NOVO do Leão) — APROVADO pelo usuário em 28/12 ("Aprovo o filhote"); place sem salvar por mim, sem commit
- "Pode criar" do usuário: modelo próprio no Meshy (30 créditos; saldo 255). Pasta `BLENDER/Criaturas/Leao_Solar_Ref/filhote/` (ordem: `build/calor.py`, `monta.py`, `cores2.py`, `exporta.py`; provas com `foto.sh`).
- 10.136 vértices, 15.346 triângulos; os mesmos ossos e movimentos do Leão; boca abre com língua e dentinhos; pálpebra desenrola por baixo da sobrancelha.
- No jogo: `Leao_Pacote.Corpos.Filhote` (modelo 106104524687497), 4 cores novas em `Cores.*_filhote` e caixas de colisão refeitas no tamanho novo.
- **Teste:** Play, 1 jogador, 0 erros; 4 filhotes selvagens com os pés no chão; parado, andando, bocejando, rugindo, sentado, deitado, dormindo. Não visto: celular real, 2 jogadores.
- **Volta:** `ServerStorage.LeaoBebe_ANTES_2812e`. **Vídeo:** `leaobebe28_2612.mp4` (47,7 s).
- **Opinião do Codex:** indisponível (3 de 3 já usadas). **Consultas:** nenhuma.

### 28/12 — APROVADOS pelo usuário ("Aprovo os três")
- Rugidos mais altos (o do Urso mais longo), bebê do Cérbero e bebê do Búfalo (vídeo `ajustes28_2612.mp4`). Travados. Place sem salvar por mim, sem commit.

### 28/12 — rpg_roblox SALVO na versão 1675 ("Pode salvar")
- Vai junto tudo o que ainda aguarda aprovação; salvar não é aprovar. Volta: versão 1383 (última salva por aprovação) ou 1638 (aberta antes deste salvamento). Não publicado; sem commit.

### 29/12 — Lobo Ancestral revisado
- Golpe encostando, voz com a boca, sela visível, acorda à noite, não volta invisível. Vídeo `lobo29_2612.mp4`; aguarda aprovação. Detalhes em `lobo-ancestral.md`.
