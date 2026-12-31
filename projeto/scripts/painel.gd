extends Node2D
## Painel de controle ao lado do tabuleiro.


signal ajuda_pedida
signal desfazer_pedido

# Enquanto um botão não faz nada, ele aparece apagado.
const INATIVO: Color = Color(1, 1, 1, 0.45)

func _ready() -> void:
	$ajuda.pressed.connect(ajuda_pedida.emit)
	$desfazer.pressed.connect(desfazer_pedido.emit)
	permite_desfazer(false)
	for botao in [$apagar, $rascunho, $pausa, $config]:
		_ativa(botao, false)
	for tecla in $teclado.get_children():
		if tecla is BaseButton:
			tecla.disabled = true
	$teclado.modulate = INATIVO

# Sem jogada pra desfazer o botão fica apagado.
func permite_desfazer(pode: bool) -> void:
	_ativa($desfazer, pode)

func _ativa(botao: BaseButton, ativo: bool) -> void:
	botao.disabled = not ativo
	botao.modulate = Color.WHITE if ativo else INATIVO
