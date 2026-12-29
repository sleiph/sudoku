extends Node2D
## Estatísticas de uma partida terminada, num quadrado da tela inicial.


const CHEIA: Texture2D = preload("res://assets/sprites/ui/vida.png")
const PERDIDA: Texture2D = preload("res://assets/sprites/ui/vida_perdida.png")

@onready var dificuldade: Label = $dificuldade
@onready var vidas: Array[Node] = $vidas.get_children()
@onready var tempo: Node = $tempo

# A derrota aparece como os três corações partidos.
func mostra(nome_dificuldade: String, n_vidas: int, segundos: float) -> void:
	dificuldade.text = nome_dificuldade
	for i in vidas.size():
		vidas[i].texture = CHEIA if i < n_vidas else PERDIDA
	tempo.mostra(segundos)
	visible = true
