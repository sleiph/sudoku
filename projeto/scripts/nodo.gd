extends Node2D


var n: int = 0
var jogo: Node = null

var pressed: bool = false
var editavel: bool = true
var visivel: bool = false

const TEX_NORMAL: Texture2D = preload("res://assets/sprites/nodo/fundo_nodo_b.png")
const TEX_PRESS: Texture2D = preload("res://assets/sprites/nodo/fundo_nodo_a.png")
const TEX_FIXA: Texture2D = preload("res://assets/sprites/nodo/fundo_nodo_d.png")

const TECLAS_NUMEROS: Dictionary = {
	KEY_1: 1, KEY_2: 2, KEY_3: 3, KEY_4: 4, KEY_5: 5,
	KEY_6: 6, KEY_7: 7, KEY_8: 8, KEY_9: 9,
	KEY_KP_1: 1, KEY_KP_2: 2, KEY_KP_3: 3, KEY_KP_4: 4, KEY_KP_5: 5,
	KEY_KP_6: 6, KEY_KP_7: 7, KEY_KP_8: 8, KEY_KP_9: 9,
}

func _on_estado_focus_entered() -> void:
	if visivel:
		jogo.tipo_selec(n)
	else:
		jogo.tipo_selec(0)
	pressed = true

func _on_estado_focus_exited() -> void:
	pressed = false

func _unhandled_key_input(ev: InputEvent) -> void:
	var tecla := ev as InputEventKey
	if tecla == null or not pressed or not tecla.is_released():
		return
	joga(get_input(tecla), tecla.ctrl_pressed or jogo.em_rascunho())

# Número de 1 a 9, ou -1 pra apagar, vindo do teclado ou do painel.
func joga(input: int, rascunho: bool) -> void:
	if not editavel or input == 0:
		return
	# Apagar só vale pros rascunhos: um número certo sai desfazendo a jogada.
	if rascunho or input < 0:
		input_notas(input)
	else:
		input_principal(input)

func input_principal(input: int) -> void:
	if (checa_input(input)):
		var antes: Dictionary = retrato()
		preenche_valor(input)
		jogo.registra_jogada(self, antes)
		jogo.acerto(input)
	else:
		jogo.dano()

func get_input(ev: InputEventKey) -> int:
	if ev.keycode in [KEY_DELETE, KEY_BACKSPACE]:
		return -1
	return TECLAS_NUMEROS.get(ev.keycode, 0)

func input_notas(input: int) -> void:
	var antes: Dictionary = retrato()
	
	if input > 0:
		$notas.toggle_nota(input)
	else:
		$notas.remove_notas()
	jogo.registra_jogada(self, antes)

func carregar_nodo(numero: int, v: bool, vizinhos: Array[NodePath], sequencia: Array[NodePath], nodo_jogo: Node) -> void:
	n = numero
	jogo = nodo_jogo
	editavel = !v
	visivel = v
	$notas.remove_notas()
	$inicial.preenche(numero, v)
	$variavel.preenche(numero, false)
	if numero > 0:
		var cor: Color = $notas.cor_numero(numero)
		$variavel.self_modulate = cor
		$inicial.self_modulate = cor.darkened(0.2)
	$estado.disabled = !editavel
	$estado.focus_mode = Control.FOCUS_ALL
	$estado.mouse_filter = Control.MOUSE_FILTER_STOP
	destaca(0)
	preenche_vizinhos(vizinhos)
	preenche_sequencia(sequencia)

# Tira a célula do controle do jogador sem mudar a aparência dela.
func trava() -> void:
	editavel = false
	$estado.release_focus()
	$estado.focus_mode = Control.FOCUS_NONE
	$estado.mouse_filter = Control.MOUSE_FILTER_IGNORE

func preenche_valor(valor: int) -> void:
	if valor > 0:
		editavel = false
		$notas.remove_notas()
		visivel = true
		$variavel.set_visivel(true)

# O que o jogador pode mudar na célula, pra desfazer depois.
func retrato() -> Dictionary:
	return {"visivel": visivel, "notas": $notas.marcadas()}

func restaura(retrato_antigo: Dictionary) -> void:
	visivel = retrato_antigo.visivel
	editavel = not visivel
	$variavel.set_visivel(visivel)
	$notas.restaura(retrato_antigo.notas)

func seleciona() -> void:
	$estado.grab_focus()

func preenche_vizinhos(vizinhos: Array[NodePath]) -> void:
	$estado.focus_neighbor_left = vizinhos[0]
	$estado.focus_neighbor_right = vizinhos[1]
	$estado.focus_neighbor_top = vizinhos[2]
	$estado.focus_neighbor_bottom = vizinhos[3]

func preenche_sequencia(sequencia: Array[NodePath]) -> void:
	$estado.focus_previous = sequencia[0]
	$estado.focus_next = sequencia[1]

func get_estado() -> NodePath:
	return $estado.get_path()

func checa_input(input: int) -> bool:
	return input == n

func destaca(s: int) -> void:
	var destacada: bool = s == n and visivel
	$estado.set_texture_normal(TEX_PRESS if destacada else TEX_NORMAL)
	# As células fixas são botões desativados, que desenham outra textura.
	$estado.set_texture_disabled(TEX_PRESS if destacada else TEX_FIXA)
