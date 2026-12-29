extends Node

# Quantas células começam vazias em cada dificuldade (de 0 a 81).
const CELULAS_VAZIAS: Dictionary = {
	"facil": 36,
	"medio": 48,
	"dificil": 60,
}

const NOMES: Dictionary = {
	"facil": "Fácil",
	"medio": "Médio",
	"dificil": "Difícil",
}

const ARQUIVO_PARTIDAS: String = "user://partidas.json"

@onready var jogo_node: Node = get_node("../jogo")

@onready var difc_node: Node = get_node("botoes/novo/dificuldade")

# Um quadrado por partida, da mais recente (à esquerda) pra mais antiga.
@onready var resumos: Array[Node] = $partidas.get_children()

# As últimas partidas terminadas, que continuam salvas depois de fechar o jogo.
var partidas: Array[Dictionary] = []

# Os testes trocam o arquivo pra não mexer no histórico do jogador.
var arquivo_partidas: String = ARQUIVO_PARTIDAS

func _ready() -> void:
	jogo_node.partida_terminada.connect(registra_partida)
	carrega_partidas()

func registra_partida(nome_dificuldade: String, n_vidas: int, segundos: float) -> void:
	partidas.push_front({"dificuldade": nome_dificuldade, "vidas": n_vidas, "segundos": segundos})
	if partidas.size() > resumos.size():
		partidas.pop_back()
	salva_partidas()
	mostra_partidas()

func mostra_partidas() -> void:
	for i in partidas.size():
		var partida: Dictionary = partidas[i]
		resumos[i].mostra(partida["dificuldade"], int(partida["vidas"]), partida["segundos"])

func salva_partidas() -> void:
	var arquivo: FileAccess = FileAccess.open(arquivo_partidas, FileAccess.WRITE)
	if arquivo == null:
		push_warning("Não deu pra salvar o histórico: " + error_string(FileAccess.get_open_error()))
		return
	arquivo.store_string(JSON.stringify(partidas))

# Um arquivo que não existe ou está estragado só deixa o histórico vazio.
func carrega_partidas() -> void:
	if not FileAccess.file_exists(arquivo_partidas):
		return
	var json: JSON = JSON.new()
	if json.parse(FileAccess.get_file_as_string(arquivo_partidas)) != OK or not json.data is Array:
		return
	for partida in json.data:
		if partidas.size() < resumos.size() and partida_valida(partida):
			partidas.push_back(partida)
	mostra_partidas()

# Os números de um JSON sempre voltam como float.
func partida_valida(partida: Variant) -> bool:
	return (partida is Dictionary
		and partida.get("dificuldade") is String
		and partida.get("vidas") is float
		and partida.get("segundos") is float)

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
