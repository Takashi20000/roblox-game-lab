--!strict
-- Configuração central do Obby: todos os números ficam aqui para ajuste rápido.
type Upgrade = {
	Custo: number,
	WalkSpeed: number?,
	JumpPower: number?,
}

local loja: { [string]: Upgrade } = {
	VelocidadeExtra = { Custo = 50, WalkSpeed = 24 },
	SuperPulo = { Custo = 80, JumpPower = 65 },
}

local Config = {
	TotalFases = 8,

	-- Centro de cada plataforma, avançando no eixo Z.
	Plataformas = {
		Vector3.new(0, 0, 0),
		Vector3.new(14, 1, 18),
		Vector3.new(-8, 2, 36),
		Vector3.new(8, 3, 54),
		Vector3.new(-14, 4, 72),
		Vector3.new(0, 5, 90),
		Vector3.new(14, 6, 108),
		Vector3.new(0, 7, 126),
	},

	-- Medida padrão das plataformas.
	TamanhoPlataforma = Vector3.new(12, 1, 12),

	-- Lava: centro e tamanho dos blocos entre as fases 2→3 e 6→7.
	Lava = {
		{ Centro = Vector3.new(3, -1, 27), Tamanho = Vector3.new(44, 1, 12) },
		{ Centro = Vector3.new(7, 1, 99), Tamanho = Vector3.new(44, 1, 12) },
	},

	-- Plataforma móvel (fase 4) desliza suavemente entre estes dois pontos.
	Movel = {
		Inicio = Vector3.new(-6, 3, 54),
		Fim = Vector3.new(10, 3, 54),
		Duracao = 2.5,
	},

	-- Barra giratória fica na penúltima fase (índice 7).
	Barra = {
		Fase = 7,
		Altura = 3,
		Comprimento = 18,
		Velocidade = 1.2, -- radianos por segundo
	},

	-- Economia: valor por moeda, tempo de respawn e posições relativas.
	Moedas = {
		Valor = 10,
		TempoRespawn = 5,
		Offsets = {
			Vector3.new(-3, 2, 0),
			Vector3.new(3, 2, 0),
		},
	},

	-- Catálogo da loja, validado sempre no servidor.
	Loja = loja,
}

return Config
