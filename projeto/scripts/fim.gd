extends Node2D
## Tela de vitória ou derrota, que cobre o jogo terminado sem escondê-lo.


signal animacao_terminada
signal continuar

const DURACAO: float = 0.8
const INTERVALO_PISCA: float = 0.5

var aceita_enter: bool = false
var animacao: Tween = null

@onready var titulo: Label = $titulo
@onready var dificuldade: Label = $dificuldade
@onready var aviso: Label = $aviso
@onready var pisca: Timer = $pisca

func _ready() -> void:
	pisca.wait_time = INTERVALO_PISCA
	esconde()

func mostra(venceu: bool, nome_dificuldade: String) -> void:
	esconde()
	titulo.text = "Vitória" if venceu else "Derrota"
	dificuldade.text = "Dificuldade: " + nome_dificuldade
	visible = true
	modulate.a = 0.0
	animacao = create_tween()
	animacao.tween_property(self, "modulate:a", 1.0, DURACAO)
	animacao.tween_callback(_termina_animacao)

func esconde() -> void:
	if animacao:
		animacao.kill()
	pisca.stop()
	aceita_enter = false
	aviso.visible = false
	visible = false

# O Enter só vale depois que o aviso aparece, pra ninguém pular a tela sem querer.
func _termina_animacao() -> void:
	aceita_enter = true
	aviso.visible = true
	pisca.start()
	animacao_terminada.emit()

func _on_pisca_timeout() -> void:
	aviso.visible = not aviso.visible

func _unhandled_key_input(ev: InputEvent) -> void:
	var tecla := ev as InputEventKey
	if not aceita_enter or tecla == null or not tecla.pressed or tecla.echo:
		return
	if tecla.keycode in [KEY_ENTER, KEY_KP_ENTER]:
		get_viewport().set_input_as_handled()
		esconde()
		continuar.emit()
