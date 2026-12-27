extends Node

# Quantas células começam vazias em cada dificuldade (de 0 a 81).
const CELULAS_VAZIAS: Dictionary = {
	"facil": 32,
	"medio": 48,
	"dificil": 60,
}

const NOMES: Dictionary = {
	"facil": "Fácil",
	"medio": "Médio",
	"dificil": "Difícil",
}

@onready var jogo_node: Node = get_node("../jogo")

@onready var difc_node: Node = get_node("botoes/novo/dificuldade")

func novo_jogo(dificuldade: String) -> void:
	jogo_node.comeca_jogo(9, CELULAS_VAZIAS[dificuldade], NOMES[dificuldade])
	difc_node.visible = false
	self.visible = false
	jogo_node.visible = true

func esconde_jogo() -> void:
	jogo_node.visible = false
	self.visible = true

func _on_novo_pressed() -> void:
	difc_node.visible = true

func _on_sair_pressed() -> void:
	get_tree().quit()

func _on_facil_pressed() -> void:
	novo_jogo("facil")

func _on_medio_pressed() -> void:
	novo_jogo("medio")

func _on_dificil_pressed() -> void:
	novo_jogo("dificil")
