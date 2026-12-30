extends Node2D


const LARGURA: int = 20

var texturas: Array[Texture2D] = []
var dois_pontos: Texture2D = preload("res://assets/sprites/ui/dois_pontos.png")
var digitos: Array[Sprite2D] = []

var segundos: float = 0.0
var rodando: bool = false

func _ready() -> void:
	for i in 10:
		texturas.push_back(load("res://assets/sprites/numeros/%d.png" % i))
	# Posições: M M : S S
	for i in 5:
		var sprite: Sprite2D = Sprite2D.new()
		sprite.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
		sprite.centered = false
		sprite.position = Vector2(i * LARGURA, 0)
		if i == 2:
			sprite.texture = dois_pontos
		else:
			digitos.push_back(sprite)
		add_child(sprite)
	atualiza()

func _process(delta: float) -> void:
	if rodando:
		segundos += delta
		atualiza()

# Zera o contador e começa a contar
func inicia() -> void:
	segundos = 0.0
	rodando = true
	atualiza()

# Mostra um tempo já contado, sem contar mais
func mostra(total: float) -> void:
	segundos = total
	rodando = false
	atualiza()

# Para a contagem, mantendo o valor atual
func para() -> void:
	rodando = false

# Volta a contar de onde parou
func continua() -> void:
	rodando = true

func atualiza() -> void:
	var total: int = int(segundos)
	@warning_ignore("integer_division")
	var minutos: int = mini(total / 60, 99)
	var seg: int = total % 60
	@warning_ignore("integer_division")
	digitos[0].texture = texturas[minutos / 10]
	digitos[1].texture = texturas[minutos % 10]
	@warning_ignore("integer_division")
	digitos[2].texture = texturas[seg / 10]
	digitos[3].texture = texturas[seg % 10]
