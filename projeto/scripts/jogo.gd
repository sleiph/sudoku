extends Node


signal partida_terminada(nome_dificuldade: String, n_vidas: int, segundos: float)

const Historico: GDScript = preload("res://scripts/historico.gd")

@onready var vidas: Node = get_node("interface/vidas")

@onready var completos: Node = get_node("interface/completos")

@onready var tempo: Node = get_node("interface/tempo")

@onready var menu_node: Node = get_node("../menu")

@onready var fim: Node = get_node("fim")

@onready var painel: Node = get_node("painel")

@onready var ajuda: Node = get_node("ajuda")

@onready var cor_tempo: Color = tempo.modulate

var grade: Array[Array] = []
var linhas: Array[Array]
var visibilidade: Array[Array]
var nodos: Array[Node]

var n: int = 0
var srn: int = 0
var n_selec: int = 0
var dificuldade: String = ""
var animacao_tempo: Tween = null
var historico: Historico = Historico.new()
# Verdadeiro enquanto o Ctrl está apertado e ainda pode contar como um toque.
var toque_ctrl: bool = false

func _ready() -> void:
	monta_grade()
	fim.continuar.connect(volta_ao_menu)
	painel.ajuda_pedida.connect(ajuda.abre)
	painel.desfazer_pedido.connect(desfaz)
	painel.numero_pedido.connect(joga_na_selecionada)
	painel.apagar_pedido.connect(apaga_selecionada)
	# O tempo não conta enquanto o jogador lê a ajuda.
	ajuda.abriu.connect(tempo.para)
	ajuda.fechou.connect(tempo.continua)

# Agrupa as células em grade[linha][coluna], sem depender dos nomes dos nós.
func monta_grade() -> void:
	for linha in get_children():
		if linha.get_child_count() > 0 and linha.get_child(0).has_method("carregar_nodo"):
			grade.push_back(linha.get_children())

func comeca_jogo(tamanho: int, faltantes: int, nome_dificuldade: String) -> void:
	dificuldade = nome_dificuldade
	ajuda.fecha()
	esconde_fim()
	painel.desliga_rascunho()
	inicia_arrays()
	vidas.carrega_vidas()
	completos.reinicia()
	inicia_tabuleiro(tamanho, faltantes)
	popula_nodos()
	checa_completos()
	limpa_historico()
	tempo.inicia()

func inicia_arrays() -> void:
	linhas = [
		[0,0,0,0,0,0,0,0,0],[0,0,0,0,0,0,0,0,0],[0,0,0,0,0,0,0,0,0],
		[0,0,0,0,0,0,0,0,0],[0,0,0,0,0,0,0,0,0],[0,0,0,0,0,0,0,0,0],
		[0,0,0,0,0,0,0,0,0],[0,0,0,0,0,0,0,0,0],[0,0,0,0,0,0,0,0,0]
	]
	visibilidade = [
		[1,1,1,1,1,1,1,1,1],[1,1,1,1,1,1,1,1,1],[1,1,1,1,1,1,1,1,1],
		[1,1,1,1,1,1,1,1,1],[1,1,1,1,1,1,1,1,1],[1,1,1,1,1,1,1,1,1],
		[1,1,1,1,1,1,1,1,1],[1,1,1,1,1,1,1,1,1],[1,1,1,1,1,1,1,1,1]
	]

func inicia_tabuleiro(tamanho: int, k: int) -> void:
	n = tamanho
	srn = sqrt(tamanho)
	preenche_valores(k)
	
func preenche_valores(k: int) -> void:
	preenche_diagonal()
	preenche_resto(0, srn)
	removeDigitos(k);
	
func preenche_diagonal() -> void:
	for i in range(0, n, srn):
		preenche_caixa(i, i)

func preenche_caixa(linha:int, coluna: int) -> void:
	var num: int = 0
	
	for i in srn:
		for j in srn:
			while not valido_caixa(linha, coluna, num):
				num = gerador_aleatorio(n)
			
			linhas[linha+i][coluna+j] = num

func valido_linha(i: int, num: int) -> bool:
	for j in n:
		if (linhas[i][j] == num):
			return false
	return true

func valido_coluna(j: int, num: int) -> bool:
	for i in n:
		if linhas[i][j] == num:
			return false
	return true

func valido_caixa(linha: int, coluna: int, num: int) -> bool:
	for i in srn:
		for j in srn:
			if linhas[linha+i][coluna+j]==num:
				return false
	return true

func gerador_aleatorio(num: int) -> int:
	return floor(randi()%num+1)

func preenche_resto(i: int, j: int) -> bool:
	if j >= n and i < n-1:
		i = i+1
		j = 0
	
	if i>=n and j>=n:
		return true
	
	if i<srn:
		if j<srn:
			j = srn
	elif i< n-srn:
		var isrn: int = (i/srn)*srn
		if j==isrn:
			j = j+srn
	else:
		if j == n-srn:
			i = i+1
			j = 0
			if i>=n:
				return true
	
	for num in range(1, n+1):
		if is_seguro(i, j, num):
			linhas[i][j] = num
			if preenche_resto(i, j+1):
				return true
			
			linhas[i][j] = 0
	
	return false

func is_seguro(i: int, j: int, num: int) -> bool:
	return valido_linha(i, num) and valido_coluna(j, num) and valido_caixa(i-i%srn, j-j%srn, num)

func removeDigitos(k: int) -> void:
	var cont: int = k
	while cont > 0:
		var celula = gerador_aleatorio(n*n)-1;
		
		var i: int = celula/n
		var j: int = celula%n
		
		if visibilidade[i][j] != 0:
			cont=cont-1
			visibilidade[i][j] = 0

func popula_nodos() -> void:
	nodos.clear()
	for i in 9:
		for j in 9:
			var nodo: Node = grade[i][j]
			var vizinhos: Array[NodePath] = get_vizinhos(i, j)
			var sequencia: Array[NodePath] = get_sequencia(i, j)
			nodo.carregar_nodo(linhas[i][j], visibilidade[i][j] == 1, vizinhos, sequencia, self)
			nodos.push_back(nodo)

func get_vizinhos(i: int, j: int) -> Array[NodePath]:
	var esq: Node = grade[i][(j+8) % 9]
	var dir: Node = grade[i][(j+1) % 9]
	var topo: Node = grade[(i+8) % 9][j]
	var baixo: Node = grade[(i+1) % 9][j]
	
	return [esq.get_estado(), dir.get_estado(), topo.get_estado(), baixo.get_estado()]

func get_sequencia(i: int, j: int) -> Array[NodePath]:
	var indice: int = i*9 + j
	var ant: Node = grade[((indice+80) % 81) / 9][((indice+80) % 81) % 9]
	var prx: Node = grade[((indice+1) % 81) / 9][((indice+1) % 81) % 9]
	
	return [ant.get_estado(), prx.get_estado()]

func game_over() -> void:
	termina_jogo(false)

func vitoria() -> void:
	termina_jogo(true)

# Trava o tabuleiro e cobre o jogo com a tela de fim, deixando o tempo por cima.
# Quem venceu também continua vendo as vidas que sobraram.
func termina_jogo(venceu: bool) -> void:
	tempo.para()
	# Partida terminada não se desfaz.
	limpa_historico()
	for nodo in nodos:
		nodo.trava()
	tempo.z_index = fim.z_index + 1
	if venceu:
		vidas.z_index = fim.z_index + 1
	animacao_tempo = create_tween()
	animacao_tempo.tween_property(tempo, "modulate", Color.WHITE, fim.DURACAO)
	fim.mostra(venceu, dificuldade)
	partida_terminada.emit(dificuldade, vidas.get_vidas(), tempo.segundos)

func esconde_fim() -> void:
	if animacao_tempo:
		animacao_tempo.kill()
	tempo.modulate = cor_tempo
	tempo.z_index = 0
	vidas.z_index = 0
	fim.esconde()

func volta_ao_menu() -> void:
	menu_node.esconde_jogo()

func carrega_vidas() -> void:
	vidas.carrega_vidas()

func dano() -> void:
	vidas.dano()
	if vidas.get_vidas() < 1:
		game_over()

func acerto(i: int) -> void:
	completos.add_certo(i-1)
	if completos.checa_completo(i-1):
		completos.set_completo(i-1)
		if completos.checa_terminado():
			vitoria()

func checa_completos() -> void:
	for i in 9:
		for j in 9:
			if visibilidade[i][j] == 1:
				completos.add_certo(linhas[i][j]-1)
				if completos.checa_completo(linhas[i][j]-1):
					completos.set_completo(linhas[i][j]-1)

# Ctrl+Z desfaz e Ctrl+Shift+Z refaz. Com a ajuda aberta a tecla nem chega aqui.
func _unhandled_key_input(ev: InputEvent) -> void:
	var tecla := ev as InputEventKey
	if tecla == null or not tecla.pressed or tecla.keycode != KEY_Z:
		return
	if not tecla.ctrl_pressed or tecla.alt_pressed or tecla.meta_pressed:
		return
	get_viewport().set_input_as_handled()
	if tecla.shift_pressed:
		refaz()
	else:
		desfaz()

# Um toque no Ctrl liga e desliga o rascunho. Só vale se nada mais foi apertado
# enquanto ele estava embaixo, senão um Ctrl+Z também trocaria o modo. Usa _input
# porque as setas e o Tab não chegam ao _unhandled_key_input.
func _input(ev: InputEvent) -> void:
	var clique := ev as InputEventMouseButton
	if clique != null and clique.pressed:
		toque_ctrl = false
	var tecla := ev as InputEventKey
	if tecla == null or tecla.echo:
		return
	if tecla.keycode != KEY_CTRL:
		if tecla.pressed:
			toque_ctrl = false
	elif tecla.pressed:
		toque_ctrl = not (tecla.shift_pressed or tecla.alt_pressed or tecla.meta_pressed)
	elif toque_ctrl:
		toque_ctrl = false
		if not menu_node.visible and not fim.visible:
			painel.alterna_rascunho()

# Trocando de janela ou de aba com o Ctrl apertado, o que vier depois não é um toque.
func _notification(aviso: int) -> void:
	if aviso in [NOTIFICATION_APPLICATION_FOCUS_OUT, NOTIFICATION_WM_WINDOW_FOCUS_OUT]:
		toque_ctrl = false

func registra_jogada(nodo: Node, antes: Dictionary) -> void:
	historico.registra(nodo, antes, nodo.retrato())
	painel.permite_desfazer(historico.pode_desfazer())

func limpa_historico() -> void:
	historico.limpa()
	painel.permite_desfazer(false)

func desfaz() -> void:
	var jogada: Dictionary = historico.desfaz()
	if not jogada.is_empty():
		volta_celula(jogada.nodo, jogada.antes)

func refaz() -> void:
	var jogada: Dictionary = historico.refaz()
	if not jogada.is_empty():
		volta_celula(jogada.nodo, jogada.depois)

# Deixa a célula como no retrato e a seleciona, pra mostrar o que mudou.
func volta_celula(nodo: Node, retrato: Dictionary) -> void:
	var preenchida: bool = nodo.visivel
	nodo.restaura(retrato)
	painel.permite_desfazer(historico.pode_desfazer())
	nodo.seleciona()
	# A célula pode já estar selecionada, e aí o destaque não se atualiza sozinho.
	tipo_selec(nodo.n if nodo.visivel else 0)
	if preenchida and not nodo.visivel:
		completos.tira_certo(nodo.n-1)
	elif nodo.visivel and not preenchida:
		acerto(nodo.n)

# A célula com o foco, ou null. Os botões do painel não tiram o foco dela.
func celula_selecionada() -> Node:
	for nodo in nodos:
		if nodo.pressed:
			return nodo
	return null

func em_rascunho() -> bool:
	return painel.em_rascunho()

func joga_na_selecionada(numero: int) -> void:
	var nodo: Node = celula_selecionada()
	if nodo:
		nodo.joga(numero, em_rascunho())

# Apaga os rascunhos da célula, com o modo de rascunho ligado ou não.
func apaga_selecionada() -> void:
	var nodo: Node = celula_selecionada()
	if nodo:
		nodo.joga(-1, true)

func tipo_selec(s: int) -> void:
	n_selec = s
	for nodo in nodos:
		nodo.destaca(s)
