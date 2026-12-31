extends RefCounted
## As jogadas da partida, pra desfazer e refazer. Cada uma guarda o retrato da
## célula antes e depois, então serve pra número e pra rascunho.


var feitas: Array[Dictionary] = []
var desfeitas: Array[Dictionary] = []

func limpa() -> void:
	feitas.clear()
	desfeitas.clear()

func pode_desfazer() -> bool:
	return not feitas.is_empty()

# Uma jogada nova descarta o que dava pra refazer. O que não mudou a célula não conta.
func registra(nodo: Node, antes: Dictionary, depois: Dictionary) -> void:
	if antes == depois:
		return
	feitas.push_back({"nodo": nodo, "antes": antes, "depois": depois})
	desfeitas.clear()

# Devolve a jogada a desfazer, ou vazio se não sobrou nenhuma.
func desfaz() -> Dictionary:
	if feitas.is_empty():
		return {}
	var jogada: Dictionary = feitas.pop_back()
	desfeitas.push_back(jogada)
	return jogada

func refaz() -> Dictionary:
	if desfeitas.is_empty():
		return {}
	var jogada: Dictionary = desfeitas.pop_back()
	feitas.push_back(jogada)
	return jogada
