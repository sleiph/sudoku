extends Node


const CHEIA: Texture2D = preload("res://assets/sprites/ui/vida.png")
const PERDIDA: Texture2D = preload("res://assets/sprites/ui/vida_perdida.png")

@onready var vidas: Array[Node] = [get_node("1"), get_node("2"), get_node("3")]

var n_vidas = 3

func get_vidas() -> int:
	return n_vidas

func carrega_vidas() -> void:
	n_vidas = 3
	for vida in vidas:
		vida.texture = CHEIA

func dano() -> void:
	if n_vidas >= 1:
		n_vidas = n_vidas-1
		vidas[n_vidas].texture = PERDIDA
