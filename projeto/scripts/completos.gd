extends Node


@onready var numeros: Array[Node] = [
	get_node("1"), get_node("2"), get_node("3"),
	get_node("4"), get_node("5"), get_node("6"),
	get_node("7"), get_node("8"), get_node("9")
]

@onready var completos: Array[int] = [
	0, 0, 0,
	0, 0, 0,
	0, 0, 0
]

var terminados = 0


# Zera a contagem e esconde os números completos da partida anterior
func reinicia() -> void:
	completos.fill(0)
	terminados = 0
	for numero in numeros:
		numero.visible = false

func add_certo(n: int) -> void:
	completos[n] = completos[n]+1

# Desfaz um acerto, e o número deixa de estar completo se estava.
func tira_certo(n: int) -> void:
	if checa_completo(n):
		numeros[n].visible = false
		terminados = terminados - 1
	completos[n] = completos[n]-1

func checa_completo(n: int) -> bool:
	return completos[n] == 9

func checa_terminado() -> bool:
	return terminados == 9

func set_completo(n: int) -> void:
	numeros[n].visible = true
	terminados = terminados + 1
