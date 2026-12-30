-- Urso do jogador (28/12). Mesmos tempos dos outros animais; choca na Floresta do Refugio; montaria so desde o Adulto. Vida, dano, defesa e energia: percentuais da tabela de 16/11 sobre o adulto (1100 de vida, 23 de dano). PROVISORIOS.
local todos = { golpe = true, rugido = true, carga = true, fortaleza = true }
return {
	chocarSeg = 900, cuidarSeg = 60, cuidarEspera = 45, bonusJunto = 3, perto = 80, paradoAte = 120, caidoSeg = 90, chamarEspera = 120, voltaVida = 0.5, regenApos = 18, regenParte = 0.01, recem = { k = 0.8, seg = 1800 },
	estagios = {
		{ chave = "Filhote", rotulo = "Filhote", desde = 0, S = 0.46, vida = 330, dano = 0.3, res = 0.06, rec = 1.15, esq = 0, energia = 60, energiaSeg = 2.8, vel = 18, poderes = {} },
		{ chave = "Jovem", rotulo = "Jovem", desde = 14400, S = 0.79, vida = 550, dano = 0.55, res = 0.1, rec = 1.1, esq = 0, energia = 75, energiaSeg = 3.4, vel = 19.5, luta = true, poderes = {} },
		{ chave = "PreAdulto", rotulo = "Pré-adulto", desde = 57600, S = 1.06, vida = 825, dano = 0.8, res = 0.13, rec = 1.05, esq = 0, energia = 90, energiaSeg = 3.8, vel = 21, luta = true, poderes = { golpe = true } },
		{ chave = "Adulto", rotulo = "Adulto", desde = 172800, S = 1.265, vida = 1100, dano = 1, res = 0.15, rec = 1, esq = 0, energia = 100, energiaSeg = 4, vel = 22, luta = true, poderes = todos, montar = true },
		{ chave = "Anciao", rotulo = "Ancião", desde = 1382400, S = 1.4, vida = 1265, dano = 1.1, res = 0.18, rec = 0.9, esq = 0, energia = 100, energiaSeg = 4, vel = 22, luta = true, poderes = todos, montar = true },
	},
	montado = { anda = 7.6, corre = 18.6, embala = 0.8, nada = 7, nadaCorre = 10, assento = { -0.85, 8.95 }, clipe = 1.55, inicio = 0.4, sobe = { 0.6, 0.75 }, desce = { 0.8, 0.45 } },
}
