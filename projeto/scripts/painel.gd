extends Node2D
## Painel de controle ao lado do tabuleiro.


signal ajuda_pedida

# Enquanto um botão não faz nada, ele aparece apagado.
const INATIVO: Color = Color(1, 1, 1, 0.45)

func _ready() -> void:
	$ajuda.pressed.connect(ajuda_pedida.emit)
	for botao in [$desfazer, $apagar, $rascunho, $pausa, $config]:
		botao.disabled = true
		botao.modulate = INATIVO
	for tecla in $teclado.get_children():
		if tecla is BaseButton:
			tecla.disabled = true
	$teclado.modulate = INATIVO
