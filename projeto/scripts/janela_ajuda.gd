extends "res://scripts/moldura.gd"
## Moldura da ajuda, com a linha que separa as regras dos atalhos e o canto do X.


# As regras ocupam a altura de três linhas do tabuleiro,
# e o canto do X tem o tamanho de uma célula.
const ALTURA_REGRAS: float = 216.0
const CELULA: float = 72.0

func _draw() -> void:
	super()
	var direita: float = size.x - PIXEL
	var canto: float = direita - CELULA
	draw_rect(Rect2(PIXEL, ALTURA_REGRAS, direita - PIXEL, PIXEL), cor)
	draw_rect(Rect2(canto, PIXEL, PIXEL, CELULA - PIXEL), cor)
	draw_rect(Rect2(canto, CELULA, direita - canto, PIXEL), cor)
	# O pixel onde uma linha cruza com outra fica vazio, como no tabuleiro.
	for cruzamento in [Vector2(0, ALTURA_REGRAS), Vector2(direita, ALTURA_REGRAS),
			Vector2(canto, 0), Vector2(canto, CELULA), Vector2(direita, CELULA)]:
		draw_rect(Rect2(cruzamento, Vector2(PIXEL, PIXEL)), papel)
