-- Compartilhado (26/12): o mesmo EstadosDragao e o mesmo Locomotor de cada dragao de jogador servem para seguir o dono e para a montaria (o rumo nunca se perde).
return { estados = setmetatable({}, { __mode = "k" }), locos = setmetatable({}, { __mode = "k" }) }
