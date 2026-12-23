extends Sprite2D


const TEXTURAS: Array[Texture2D] = [
	preload("res://assets/sprites/numeros/0.png"),
	preload("res://assets/sprites/numeros/1.png"),
	preload("res://assets/sprites/numeros/2.png"),
	preload("res://assets/sprites/numeros/3.png"),
	preload("res://assets/sprites/numeros/4.png"),
	preload("res://assets/sprites/numeros/5.png"),
	preload("res://assets/sprites/numeros/6.png"),
	preload("res://assets/sprites/numeros/7.png"),
	preload("res://assets/sprites/numeros/8.png"),
	preload("res://assets/sprites/numeros/9.png"),
]

func preenche(n: int, v: bool) -> void:
	self.texture = TEXTURAS[n]
	set_visivel(v)

func limpa() -> void:
	self.texture = null;

func set_visivel(valor: bool) -> void:
	self.visible = valor
