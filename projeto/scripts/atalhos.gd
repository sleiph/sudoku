extends Control
## Os quadros de atalhos da ajuda. Pra incluir um atalho basta uma entrada em
## ATALHOS: os quadros se arrumam sozinhos, em duas linhas de três (até seis
## atalhos) ou de quatro (até oito).


const MOLDURA: GDScript = preload("res://scripts/moldura.gd")

# "teclas" são as linhas de teclas, de cima pra baixo. "^", "<", "v" e ">" viram setas.
const ATALHOS: Array[Dictionary] = [
	{"nome": "navegar no\ntabuleiro", "teclas": [["^"], ["<", "v", ">"]]},
	{"nome": "preencher", "teclas": [["7", "8", "9"], ["4", "5", "6"], ["1", "2", "3"]]},
	{"nome": "modo\nrascunho", "teclas": [["CTRL"]]},
	{"nome": "limpar\nrascunho", "teclas": [["DEL"]]},
	{"nome": "próxima/\nanterior", "teclas": [["TAB"], ["SHIFT"]]},
	{"nome": "desfazer/\nrefazer", "teclas": [["Z"], ["CTRL"], ["SHIFT"]]},
	{"nome": "ajuda", "teclas": [["H"]]},
	{"nome": "fechar", "teclas": [["ESC"]]},
]

const COR: Color = Color(0.65, 0.45, 0.47, 1)
const ESPACO: float = 12.0
const PIXEL: float = MOLDURA.PIXEL
# Meio da área das teclas e lugar do nome, a partir do topo do quadro.
const MEIO_TECLAS: float = 57.0
const TOPO_NOME: float = 106.0
const ALTURA_NOME: float = 44.0
# Ponta de seta pra cima, em pixels da arte.
const SETA: Array[String] = [
	"...#...",
	"..###..",
	".##.##.",
	"##...##",
]
const GIROS: Dictionary = {"^": 0.0, ">": PI / 2, "v": PI, "<": -PI / 2}

# Fonte e cor do texto; o tamanho muda conforme o uso.
@export var texto: LabelSettings

func _ready() -> void:
	monta(ATALHOS)

func monta(atalhos: Array[Dictionary]) -> void:
	for quadro in get_children():
		quadro.free()
	var colunas: int = 3 if atalhos.size() <= 6 else 4
	var tamanho: Vector2 = Vector2(
		snappedf((size.x - ESPACO * (colunas - 1)) / colunas - 1, PIXEL),
		(size.y - ESPACO) / 2)
	var passo: Vector2 = Vector2((size.x - tamanho.x) / (colunas - 1), tamanho.y + ESPACO)
	for i in atalhos.size():
		@warning_ignore("integer_division")
		var posicao: Vector2 = Vector2(i % colunas, i / colunas) * passo
		var quadro: Control = _moldura(self, Rect2(posicao.round(), tamanho))
		_monta_teclas(quadro, atalhos[i]["teclas"])
		var nome: Label = _texto(quadro, atalhos[i]["nome"], 24,
			Rect2(0, TOPO_NOME, tamanho.x, ALTURA_NOME))
		nome.name = "nome"

func _monta_teclas(quadro: Control, linhas: Array) -> void:
	# Quanto mais linhas, menor a tecla de um só caractere.
	var lado: float = [57.0, 33.0, 27.0, 24.0][linhas.size() - 1]
	var tamanhos: Array[Vector2] = []
	var vaos: Array[float] = []
	var altura: float = 0.0
	for i in linhas.size():
		var palavra: bool = linhas.size() > 1 and linhas[i][0].length() > 1
		var largo: float = 90.0 if linhas[i][0].length() > 3 else lado
		tamanhos.push_back(Vector2(75, 27) if palavra else Vector2(largo, lado))
		# As teclas numéricas são coladas, dividindo a borda como as células.
		var colada: bool = i > 0 and linhas[i][0].is_valid_int() and linhas[i - 1][0].is_valid_int()
		vaos.push_back(0.0 if i == 0 else (-PIXEL if colada else PIXEL * (2 if palavra else 1)))
		altura += tamanhos[i].y + vaos[i]

	var y: float = roundf(MEIO_TECLAS - altura / 2)
	for i in linhas.size():
		y += vaos[i]
		var vao: float = -PIXEL if linhas[i][0].is_valid_int() else PIXEL
		var largura: float = linhas[i].size() * (tamanhos[i].x + vao) - vao
		var x: float = roundf((quadro.size.x - largura) / 2)
		for rotulo: String in linhas[i]:
			var tecla: Control = _moldura(quadro, Rect2(Vector2(x, y), tamanhos[i]))
			if GIROS.has(rotulo):
				_seta(tecla, GIROS[rotulo])
			else:
				var fonte: int = 40 if linhas.size() == 1 else (22 if rotulo.is_valid_int() else 28)
				_texto(tecla, rotulo, fonte, Rect2(Vector2.ZERO, tamanhos[i]))
			x += tamanhos[i].x + vao
		y += tamanhos[i].y

func _moldura(pai: Control, area: Rect2) -> Control:
	var moldura: Control = MOLDURA.new()
	moldura.cor = COR
	moldura.position = area.position
	moldura.size = area.size
	pai.add_child(moldura)
	return moldura

func _texto(pai: Control, conteudo: String, tamanho: int, area: Rect2) -> Label:
	var estilo: LabelSettings = texto.duplicate()
	estilo.font_size = tamanho
	estilo.line_spacing = 0
	var label: Label = Label.new()
	label.label_settings = estilo
	label.text = conteudo
	label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	# A folga em cima e embaixo mantém o texto centrado em teclas mais baixas que a fonte.
	label.position = area.position - Vector2(0, 12)
	label.size = area.size + Vector2(0, 24)
	pai.add_child(label)
	return label

# A seta é desenhada num filho, pra ficar por cima da tecla sem girar a borda dela.
func _seta(tecla: Control, giro: float) -> void:
	var seta: Control = Control.new()
	seta.size = tecla.size
	seta.mouse_filter = Control.MOUSE_FILTER_IGNORE
	seta.draw.connect(_desenha_seta.bind(seta, giro))
	tecla.add_child(seta)

func _desenha_seta(seta: Control, giro: float) -> void:
	var meio: Vector2 = Vector2(SETA[0].length(), SETA.size()) * PIXEL / 2
	seta.draw_set_transform(seta.size / 2, giro)
	for linha in SETA.size():
		for coluna in SETA[linha].length():
			if SETA[linha][coluna] == "#":
				seta.draw_rect(Rect2(Vector2(coluna, linha) * PIXEL - meio, Vector2(PIXEL, PIXEL)),
					texto.font_color)
