extends RefCounted
## Base dos arquivos test_*.gd: checagens e atalhos para jogar como o jogador.

const CENA_PRINCIPAL: String = "res://cenas/ontqsu.tscn"
# Histórico só dos testes, pra não apagar o do jogador.
const ARQUIVO_PARTIDAS: String = "user://partidas_teste.json"

var arvore: SceneTree
var raiz: Node
var falhas: Array[String] = []
var checagens: int = 0
var menu: Node:
	get: return raiz.get_node("menu")
var jogo: Node:
	get: return raiz.get_node("jogo")
var fim: Node:
	get: return jogo.get_node("fim")


# Abre o jogo na tela inicial.
func abre() -> void:
	# Sem tela a janela nasce pequena demais e o clique cairia fora dela. O
	# tamanho é ajustado antes, porque a câmera só o considera no quadro seguinte.
	arvore.root.size = Vector2i(1086, 792)
	raiz = load(CENA_PRINCIPAL).instantiate()
	raiz.get_node("menu").arquivo_partidas = ARQUIVO_PARTIDAS
	arvore.root.add_child(raiz)
	await arvore.process_frame


# Fecha o jogo e abre de novo.
func reabre() -> void:
	await arvore.process_frame
	raiz.free()
	await abre()


func apaga_historico() -> void:
	if FileAccess.file_exists(ARQUIVO_PARTIDAS):
		DirAccess.remove_absolute(ARQUIVO_PARTIDAS)


func checa(condicao: bool, mensagem: String) -> void:
	checagens += 1
	if not condicao:
		falhas.push_back(mensagem)


func checa_igual(obtido: Variant, esperado: Variant, mensagem: String) -> void:
	checa(obtido == esperado, "%s: esperado %s, obtido %s" % [mensagem, esperado, obtido])


func aperta_botao(caminho: String) -> void:
	menu.get_node("botoes/" + caminho).pressed.emit()


# Começa uma partida pelos botões do menu: "facil", "medio" ou "dificil".
func comeca(dificuldade: String = "facil") -> void:
	aperta_botao("novo")
	aperta_botao("novo/dificuldade/" + dificuldade)


func celula(i: int, j: int) -> Node:
	return jogo.grade[i][j]


# Posições [linha, coluna] das células que o jogador ainda precisa preencher.
func vazias() -> Array:
	var lista: Array = []
	for i in 9:
		for j in 9:
			if not celula(i, j).visivel:
				lista.push_back([i, j])
	return lista


func seleciona(i: int, j: int) -> void:
	celula(i, j).get_node("estado").grab_focus()


# Clica com o mouse no meio da célula, como o jogador.
func clica(i: int, j: int) -> void:
	clica_em(celula(i, j).get_node("estado"))


func clica_em(botao: Control) -> void:
	for apertado in [true, false]:
		var evento: InputEventMouseButton = InputEventMouseButton.new()
		evento.button_index = MOUSE_BUTTON_LEFT
		evento.pressed = apertado
		evento.position = botao.get_global_transform_with_canvas() * (botao.size / 2)
		arvore.root.push_input(evento, true)


# Nome da imagem de fundo que o botão da célula desenha quando não está em uso.
func fundo(i: int, j: int) -> String:
	var botao: TextureButton = celula(i, j).get_node("estado")
	var textura: Texture2D = botao.texture_disabled if botao.disabled else botao.texture_normal
	return textura.resource_path.get_file()


# Aperta e solta uma tecla, passando pelo mesmo caminho de input do jogo.
func tecla(codigo: Key, ctrl: bool = false, shift: bool = false) -> void:
	for apertada in [true, false]:
		var evento: InputEventKey = InputEventKey.new()
		evento.keycode = codigo
		evento.ctrl_pressed = ctrl
		evento.shift_pressed = shift
		evento.pressed = apertada
		arvore.root.push_input(evento)


func digita(numero: int, ctrl: bool = false) -> void:
	tecla((KEY_0 + numero) as Key, ctrl)


# Preenche todas as células que faltam, vencendo a partida.
func vence() -> void:
	for p in vazias():
		seleciona(p[0], p[1])
		digita(celula(p[0], p[1]).n)


# Erra três vezes na primeira célula vazia, perdendo a partida.
func perde() -> void:
	var p: Array = vazias()[0]
	seleciona(p[0], p[1])
	for erro in 3:
		digita(numero_errado(p[0], p[1]))


# Espera a animação da tela de fim e aperta Enter.
func volta_ao_menu() -> void:
	checa(fim.visible, "a tela de fim não apareceu")
	if not fim.visible:
		return
	if not fim.aceita_enter:
		await fim.animacao_terminada
	tecla(KEY_ENTER)


func numero_errado(i: int, j: int) -> int:
	return celula(i, j).n % 9 + 1


func vidas_restantes() -> int:
	return jogo.get_node("interface/vidas").get_vidas()


# Nome da imagem de cada coração visível, da esquerda para a direita.
func coracoes() -> Array:
	var lista: Array = []
	for nome in ["1", "2", "3"]:
		var vida: Sprite2D = jogo.get_node("interface/vidas/" + nome)
		lista.push_back(vida.texture.resource_path.get_file() if vida.visible else "")
	return lista


func numero_completo(numero: int) -> bool:
	return jogo.get_node("interface/completos/%d" % numero).visible
