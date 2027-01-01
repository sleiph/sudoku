extends Node2D
## Painel de controle ao lado do tabuleiro.


signal ajuda_pedida
signal desfazer_pedido
signal apagar_pedido
signal numero_pedido(numero: int)

# Enquanto um botão não faz nada, ele aparece apagado.
const INATIVO: Color = Color(1, 1, 1, 0.45)

func _ready() -> void:
	$ajuda.pressed.connect(ajuda_pedida.emit)
	$desfazer.pressed.connect(desfazer_pedido.emit)
	$apagar.pressed.connect(apagar_pedido.emit)
	$rascunho.toggled.connect(_mostra_rascunho)
	for tecla: BaseButton in _teclas():
		tecla.pressed.connect(numero_pedido.emit.bind(int(str(tecla.name))))
	permite_desfazer(false)
	for botao in [$pausa, $config]:
		_ativa(botao, false)

# O teclado também tem as bordas, que não são teclas.
func _teclas() -> Array[Node]:
	return $teclado.find_children("*", "BaseButton", false, false)

func em_rascunho() -> bool:
	return $rascunho.button_pressed

func alterna_rascunho() -> void:
	$rascunho.button_pressed = not $rascunho.button_pressed

func desliga_rascunho() -> void:
	$rascunho.button_pressed = false

# No modo rascunho cada tecla mostra o número pequeno, no lugar em que ele vai
# aparecer na célula.
func _mostra_rascunho(ligado: bool) -> void:
	for tecla: BaseButton in _teclas():
		var numero: Sprite2D = tecla.get_node("numero")
		var indice: int = int(str(tecla.name)) - 1
		@warning_ignore("integer_division")
		var lugar: Vector2 = Vector2(indice % 3, 2 - indice / 3) * tecla.size / 3
		numero.position = lugar if ligado else Vector2.ZERO
		numero.scale = Vector2.ONE / 3 if ligado else Vector2.ONE

# Sem jogada pra desfazer o botão fica apagado.
func permite_desfazer(pode: bool) -> void:
	_ativa($desfazer, pode)

func _ativa(botao: BaseButton, ativo: bool) -> void:
	botao.disabled = not ativo
	botao.modulate = Color.WHITE if ativo else INATIVO
