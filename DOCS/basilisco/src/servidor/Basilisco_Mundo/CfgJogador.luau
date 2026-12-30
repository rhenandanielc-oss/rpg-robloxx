-- Basilisco do jogador (27/12). Mesmos tempos dos dragoes: Ovo, Filhote, Jovem, Pre-adulto, Adulto, Anciao; choca no Pantano do Refugio, o cuidado acelera;
-- cresce tambem offline; montaria so desde o Adulto. Numeros PROVISORIOS (os finais, com todos os animais juntos).
return {
	chocarSeg = 900, cuidarSeg = 60, cuidarEspera = 45,                -- o ovo leva 15 min; cobrir de musgo adianta 1 min a cada 45 s
	bonusJunto = 3, perto = 80, paradoAte = 120,                       -- perto do dono (que se mexe): 1 s vale 4
	caidoSeg = 90, chamarEspera = 120, voltaVida = 0.5, regenApos = 18, regenParte = 0.01,
	vida = 900, dano = 1.15,
	recem = { k = 0.8, seg = 1800 },
	estagios = {
		{ chave = "Filhote", rotulo = "Filhote", desde = 0, S = 0.2, vida = 0.10, dano = 0, vel = 19, poderes = {} },
		{ chave = "Jovem", rotulo = "Jovem", desde = 14400, S = 0.36, vida = 0.32, dano = 0.35, vel = 21, luta = true, poderes = {} },
		{ chave = "PreAdulto", rotulo = "Pré-adulto", desde = 57600, S = 0.64, vida = 0.65, dano = 0.65, vel = 23, luta = true, poderes = { espiral = true } },
		{ chave = "Adulto", rotulo = "Adulto", desde = 172800, S = 1, vida = 1, dano = 1, vel = 25, luta = true, poderes = { olhar = true, espiral = true, emboscada = true }, montar = true },
		{ chave = "Anciao", rotulo = "Ancião", desde = 1382400, S = 1.07, vida = 1.15, dano = 1.1, vel = 25, luta = true, poderes = { olhar = true, espiral = true, emboscada = true }, montar = true },
	},
	montado = { anda = 13, corre = 27, nada = 15, nadaCorre = 21, some = 17, giro = 1.75, sobe = 1.25, desce = 0.7, assento = { 2.25, 6.85 } },
}
