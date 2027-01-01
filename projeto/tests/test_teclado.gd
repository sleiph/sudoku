extends "res://tests/caso_de_teste.gd"
## Jogar só com o mouse, pelo teclado virtual do painel.


func botao(nome: String) -> BaseButton:
	return jogo.get_node("painel/" + nome)


func aperta(numero: int) -> void:
	clica_em(botao("teclado/%d" % numero))


# Rascunhos aparecendo na célula.
func notas(nodo: Node) -> Array:
	return range(1, 10).filter(func(numero): return nodo.get_node("notas/%d" % numero).visible)


func test_tecla_preenche_a_celula_selecionada() -> void:
	comeca()
	var p: Array = vazias()[0]
	var nodo: Node = celula(p[0], p[1])
	clica(p[0], p[1])
	aperta(nodo.n)
	checa(nodo.visivel, "a tecla não preencheu a célula")
	checa(nodo.get_node("estado").has_focus(), "a tecla tirou a seleção da célula")
	checa_igual(vidas_restantes(), 3, "vidas")


func test_numero_errado_no_teclado_virtual_tira_vida() -> void:
	comeca()
	var p: Array = vazias()[0]
	clica(p[0], p[1])
	aperta(numero_errado(p[0], p[1]))
	checa(not celula(p[0], p[1]).visivel, "o número errado preencheu a célula")
	checa_igual(vidas_restantes(), 2, "vidas")


func test_tecla_sem_celula_vazia_selecionada_nao_faz_nada() -> void:
	comeca()
	aperta(1)
	botao("apagar").pressed.emit()
	for i in 9:
		if celula(0, i).visivel:
			clica(0, i)
			aperta(numero_errado(0, i))
			break
	checa_igual(vidas_restantes(), 3, "vidas")
	checa_igual(vazias().size(), 36, "células vazias")


func test_modo_rascunho_so_com_o_mouse() -> void:
	comeca()
	var p: Array = vazias()[0]
	var nodo: Node = celula(p[0], p[1])
	var errado: int = numero_errado(p[0], p[1])
	clica(p[0], p[1])
	clica_em(botao("rascunho"))
	checa(botao("rascunho").button_pressed, "o lápis não ficou ligado")

	aperta(errado)
	aperta(nodo.n)
	var esperados: Array = [errado, nodo.n]
	esperados.sort()
	checa_igual(notas(nodo), esperados, "rascunhos")
	aperta(errado)
	checa_igual(notas(nodo), [nodo.n], "o rascunho não saiu ao repetir o número")
	checa(not nodo.visivel, "o rascunho preencheu a célula")
	checa_igual(vidas_restantes(), 3, "vidas")

	clica_em(botao("rascunho"))
	aperta(nodo.n)
	checa(nodo.visivel, "desligar o lápis não voltou a preencher")


func test_modo_rascunho_vale_pro_teclado_fisico() -> void:
	comeca()
	var p: Array = vazias()[0]
	var nodo: Node = celula(p[0], p[1])
	var errado: int = numero_errado(p[0], p[1])
	seleciona(p[0], p[1])
	clica_em(botao("rascunho"))

	digita(errado)
	checa_igual(notas(nodo), [errado], "rascunho pelo teclado")
	checa_igual(vidas_restantes(), 3, "vidas")
	tecla(KEY_DELETE)
	checa_igual(notas(nodo), [], "Delete no modo rascunho")
	digita(errado, true)
	checa_igual(notas(nodo), [errado], "Ctrl+número no modo rascunho")


func test_borracha_apaga_os_rascunhos_e_da_pra_desfazer() -> void:
	comeca()
	var p: Array = vazias()[0]
	var nodo: Node = celula(p[0], p[1])
	clica(p[0], p[1])
	digita(1, true)
	digita(2, true)

	# A borracha funciona mesmo com o lápis desligado.
	clica_em(botao("apagar"))
	checa_igual(notas(nodo), [], "rascunhos depois da borracha")
	checa_igual(vidas_restantes(), 3, "vidas")
	clica_em(botao("desfazer"))
	checa_igual(notas(nodo), [1, 2], "rascunhos depois de desfazer")


func test_teclas_mostram_onde_o_rascunho_vai_aparecer() -> void:
	comeca()
	var nodo: Node = celula(vazias()[0][0], vazias()[0][1])
	clica_em(botao("rascunho"))
	for numero in range(1, 10):
		var tecla_virtual: Control = botao("teclado/%d" % numero)
		var na_tecla: Sprite2D = tecla_virtual.get_node("numero")
		var na_celula: Sprite2D = nodo.get_node("notas/%d" % numero)
		checa((na_tecla.global_position - tecla_virtual.global_position).is_equal_approx(
			na_celula.global_position - nodo.global_position), "lugar do %d na tecla" % numero)
		checa(na_tecla.global_scale.is_equal_approx(na_celula.global_scale), "tamanho do %d" % numero)

	clica_em(botao("rascunho"))
	for numero in range(1, 10):
		var na_tecla: Sprite2D = botao("teclado/%d" % numero).get_node("numero")
		checa_igual(na_tecla.position, Vector2.ZERO, "lugar do %d sem o lápis" % numero)
		checa_igual(na_tecla.scale, Vector2.ONE, "tamanho do %d sem o lápis" % numero)


func test_nova_partida_comeca_com_o_lapis_desligado() -> void:
	comeca()
	clica_em(botao("rascunho"))
	comeca()
	checa(not botao("rascunho").button_pressed, "o lápis continuou ligado")
	checa_igual(botao("teclado/5").get_node("numero").scale, Vector2.ONE, "tamanho na tecla")


# Só aperta ou só solta, pra montar as sequências com o Ctrl embaixo.
func evento(codigo: Key, apertada: bool, ctrl: bool = false, shift: bool = false) -> void:
	var ev: InputEventKey = InputEventKey.new()
	ev.keycode = codigo
	ev.pressed = apertada
	ev.ctrl_pressed = ctrl
	ev.shift_pressed = shift
	arvore.root.push_input(ev)


func toca_ctrl() -> void:
	evento(KEY_CTRL, true)
	evento(KEY_CTRL, false)


# Aperta outra tecla com o Ctrl embaixo, na ordem em que o jogador faz.
func com_ctrl(codigo: Key, shift: bool = false) -> void:
	evento(KEY_CTRL, true)
	evento(codigo, true, true, shift)
	evento(codigo, false, true, shift)
	evento(KEY_CTRL, false)


func lapis_ligado() -> bool:
	return botao("rascunho").button_pressed


func test_um_toque_no_ctrl_liga_e_desliga_o_rascunho() -> void:
	comeca()
	var p: Array = vazias()[0]
	var nodo: Node = celula(p[0], p[1])
	var errado: int = numero_errado(p[0], p[1])
	seleciona(p[0], p[1])

	toca_ctrl()
	checa(lapis_ligado(), "o Ctrl não ligou o lápis")
	checa(botao("teclado/5").get_node("numero").scale.x < 1.0, "as teclas não mudaram")
	digita(errado)
	checa_igual(notas(nodo), [errado], "rascunho sem segurar o Ctrl")
	checa_igual(vidas_restantes(), 3, "vidas")

	toca_ctrl()
	checa(not lapis_ligado(), "o Ctrl não desligou o lápis")
	digita(nodo.n)
	checa(nodo.visivel, "não voltou a preencher")


func test_ctrl_junto_de_outra_tecla_nao_troca_o_modo() -> void:
	comeca()
	var p: Array = vazias()[0]
	var nodo: Node = celula(p[0], p[1])
	seleciona(p[0], p[1])

	com_ctrl(KEY_1)
	checa_igual(notas(nodo), [1], "segurar Ctrl ainda anota")
	checa(not lapis_ligado(), "Ctrl+número trocou o modo")
	com_ctrl(KEY_Z)
	checa_igual(notas(nodo), [], "Ctrl+Z")
	checa(not lapis_ligado(), "Ctrl+Z trocou o modo")
	com_ctrl(KEY_Z, true)
	checa_igual(notas(nodo), [1], "Ctrl+Shift+Z")
	checa(not lapis_ligado(), "Ctrl+Shift+Z trocou o modo")
	for codigo: Key in [KEY_RIGHT, KEY_TAB]:
		com_ctrl(codigo)
		checa(not lapis_ligado(), "Ctrl+%s trocou o modo" % OS.get_keycode_string(codigo))

	# Com o Shift apertado antes, também não é um toque.
	evento(KEY_CTRL, true, false, true)
	evento(KEY_CTRL, false, false, true)
	checa(not lapis_ligado(), "Shift+Ctrl trocou o modo")

	evento(KEY_CTRL, true)
	clica(p[0], p[1])
	evento(KEY_CTRL, false)
	checa(not lapis_ligado(), "Ctrl+clique trocou o modo")

	evento(KEY_CTRL, true)
	jogo.notification(Node.NOTIFICATION_APPLICATION_FOCUS_OUT)
	evento(KEY_CTRL, false)
	checa(not lapis_ligado(), "sair da janela com o Ctrl apertado trocou o modo")


func test_ctrl_so_vale_durante_a_partida() -> void:
	toca_ctrl()
	checa(not lapis_ligado(), "ligou o lápis no menu")
	comeca()
	tecla(KEY_H)
	toca_ctrl()
	checa(not lapis_ligado(), "ligou o lápis com a ajuda aberta")
	tecla(KEY_ESCAPE)
	perde()
	toca_ctrl()
	checa(not lapis_ligado(), "ligou o lápis na tela de fim")


func test_delete_apaga_os_rascunhos_sem_o_ctrl() -> void:
	comeca()
	var p: Array = vazias()[0]
	var nodo: Node = celula(p[0], p[1])
	seleciona(p[0], p[1])
	for codigo: Key in [KEY_DELETE, KEY_BACKSPACE]:
		com_ctrl(KEY_1)
		tecla(codigo)
		checa_igual(notas(nodo), [], OS.get_keycode_string(codigo))
	checa_igual(vidas_restantes(), 3, "vidas")


func test_da_pra_vencer_so_com_o_mouse() -> void:
	comeca()
	for p in vazias():
		clica(p[0], p[1])
		aperta(celula(p[0], p[1]).n)
	checa_igual(fim.get_node("titulo").text, "Vitória", "título")
	aperta(1)
	checa_igual(vidas_restantes(), 3, "vidas depois do fim")
