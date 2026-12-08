# Lote locomoção em terra — Andar e Corrida (30/11/2026)

Autorizado pelo usuário ("Prossiga" ao lote proposto): publicar SÓ estes 2 clipes na conta 4975569556, ligar e testar com 2 clientes.

| Clipe | Asset | Fonte (sha256) | Keyframes | Duração | Laço | Prioridade no asset |
|---|---|---|---|---|---|---|
| Crocodilo_Andar | **117626922825821** | `clipes/Crocodilo_Andar.json` (4cf5191f…) | 46 | 1,50 s | sim | Action (camada montada toca como Movement) |
| Crocodilo_Corrida | **92752595464599** | `clipes/Crocodilo_Corrida.json` (5f44e386…) | 17 | 0,533 s | sim | Action (camada montada toca como Movement) |

- Rig/estrutura: `Crocodilo_Corpo`(peso 0) > Raiz > 28 ossos, convenção giro180y, GLB de 34 ossos (c260b504…).
- Gerador: `gerar_kfs_clipe.py` (cópia parametrizada do gerador do Repouso, mesma conversão). Manifestos `*_manifesto.json`.
- **Conferência após publicar** (baixado com GetKeyframeSequenceAsync × KFS instalado): Andar 46/46 keyframes, 1.334 poses; Corrida 17/17, 493 poses; 0 poses só num lado; tempo 0; CFrame ≤ 1,2e-7; pesos/Easing/Loop/Priority iguais; 0 marcadores.
- **Ligação** (place 132737040932713): `TestePlayCrocodilo` hash 870746620 (PUBLICADOS = Repouso + Andar + Corrida); `PreCargaAnimCrocodilo_Cliente` hash 86341369 (pré-carga dos 3). Backup `ServerStorage.Crocodilo_ANTES_AndarCorrida`.
- **Teste servidor local + 2 clientes (A Player1 controla, B Player2 observa; movimento por atributo de teste TESTE_MontariaDir/Correr = entrada programática):** parado = Repouso; andando = Andar (1,50 s, peso 1; coxa 2–17°); correndo = Corrida (0,53 s, peso 1; 7–24°); parou = Andar → Repouso; transições com pesos cruzando (sem salto); uma faixa ativa por estado. Igual em A e B.
- Vídeo: `review/andar_corrida_publicados_3011/Crocodilo_AndarCorrida_2clientes_3011_A-esq_B-dir.mp4` (velocidade normal).
- Limites: giro parado (VirarE/D), nado, transições e poderes seguem com id temporário (não animam nos clientes; no teste um giro temporário tocou por um instante só no servidor). App publicado e celular não testados. Retorno: remover as 2 entradas de PUBLICADOS e da pré-carga (não apaga os assets).

- **30/11:** aprovado pelo usuário pelo vídeo; place salvo na nuvem versão 7 (hashes conferidos antes: PoderesTeste 630349150, TestePlay 870746620, pré-carga 86341369).
