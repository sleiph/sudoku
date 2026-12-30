extends Node2D
## Janela com as regras e os atalhos, por cima do jogo.


signal abriu
signal fechou

const ATALHO: Key = KEY_H
const COR_FECHAR_DESTAQUE: Color = Color(0.675, 0.196, 0.196, 1)

func _ready() -> void:
	$fundo.gui_input.connect(_clique_no_fundo)
	var fechar: TextureButton = $janela/fechar
	var cor: Color = fechar.self_modulate
	fechar.pressed.connect(fecha)
	fechar.mouse_entered.connect(func(): fechar.self_modulate = COR_FECHAR_DESTAQUE)
	fechar.mouse_exited.connect(func(): fechar.self_modulate = cor)

func abre() -> void:
	if visible:
		return
	visible = true
	abriu.emit()

func fecha() -> void:
	if not visible:
		return
	visible = false
	fechou.emit()

# Usa _input pra que nenhuma tecla chegue ao tabuleiro com a ajuda aberta,
# nem as setas, que a interface trataria antes do _unhandled_key_input.
func _input(ev: InputEvent) -> void:
	var tecla := ev as InputEventKey
	if tecla == null:
		return
	var apertou: bool = tecla.pressed and not tecla.echo
	var atalho: bool = apertou and tecla.keycode == ATALHO and not (
		tecla.ctrl_pressed or tecla.alt_pressed or tecla.meta_pressed)
	if visible:
		get_viewport().set_input_as_handled()
		if atalho or (apertou and tecla.keycode == KEY_ESCAPE):
			fecha()
	elif atalho and pode_abrir():
		get_viewport().set_input_as_handled()
		abre()

# Só durante a partida: não no menu nem na tela de fim.
func pode_abrir() -> bool:
	var jogo: Node2D = get_parent()
	return jogo.is_visible_in_tree() and not jogo.get_node("fim").visible

func _clique_no_fundo(ev: InputEvent) -> void:
	var clique := ev as InputEventMouseButton
	if clique != null and clique.pressed and clique.button_index == MOUSE_BUTTON_LEFT:
		fecha()
