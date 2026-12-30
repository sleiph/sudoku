extends Control
## Retângulo com borda fina, de um pixel da arte, e as quinas vazias como
## acontece onde duas linhas do tabuleiro se cruzam.


# Os sprites do jogo aparecem três vezes maiores.
const PIXEL: float = 3.0

@export var cor: Color = Color(0.52, 0.35, 0.36, 1)
# Preenchimento; transparente deixa só a borda.
@export var papel: Color = Color(0, 0, 0, 0)

func _draw() -> void:
	var dentro: Vector2 = size - Vector2(PIXEL, PIXEL) * 2
	if papel.a > 0:
		draw_rect(Rect2(PIXEL, 0, dentro.x, size.y), papel)
		draw_rect(Rect2(0, PIXEL, size.x, dentro.y), papel)
	draw_rect(Rect2(PIXEL, 0, dentro.x, PIXEL), cor)
	draw_rect(Rect2(PIXEL, size.y - PIXEL, dentro.x, PIXEL), cor)
	draw_rect(Rect2(0, PIXEL, PIXEL, dentro.y), cor)
	draw_rect(Rect2(size.x - PIXEL, PIXEL, PIXEL, dentro.y), cor)
