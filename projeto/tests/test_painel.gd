extends "res://tests/caso_de_teste.gd"
## O painel de controle e a janela de ajuda.


func ajuda() -> Node:
	return jogo.get_node("ajuda")


func botao(nome: String) -> BaseButton:
	return jogo.get_node("painel/" + nome)


func tempo() -> Node:
	return jogo.get_node("interface/tempo")


func test_so_a_ajuda_esta_ativa_no_painel() -> void:
	comeca()
	checa(not botao("ajuda").disabled, "o botão de ajuda está desativado")
	for nome in ["desfazer", "apagar", "rascunho", "pausa", "config"]:
		checa(botao(nome).disabled, nome + " deveria estar desativado")
	for numero in range(1, 10):
		checa(botao("teclado/%d" % numero).disabled, "a tecla %d deveria estar desativada" % numero)


func test_botao_abre_e_x_fecha_sem_perder_a_selecao() -> void:
	comeca()
	var p: Array = vazias()[0]
	var estado: Control = celula(p[0], p[1]).get_node("estado")
	clica(p[0], p[1])

	clica_em(botao("ajuda"))
	checa(ajuda().visible, "o clique no botão não abriu a ajuda")
	checa(not tempo().rodando, "o tempo continuou contando")
	clica_em(ajuda().get_node("janela/fechar"))
	checa(not ajuda().visible, "o X não fechou a ajuda")
	checa(tempo().rodando, "o tempo não voltou a contar")
	checa(estado.has_focus(), "a célula perdeu a seleção")


func test_atalho_abre_e_fecha_a_ajuda() -> void:
	comeca()
	tecla(KEY_H)
	checa(ajuda().visible, "H não abriu a ajuda")
	tecla(KEY_H)
	checa(not ajuda().visible, "H não fechou a ajuda")
	tecla(KEY_H)
	tecla(KEY_ESCAPE)
	checa(not ajuda().visible, "Esc não fechou a ajuda")
	checa(tempo().rodando, "o tempo não voltou a contar")


func test_tabuleiro_nao_recebe_nada_com_a_ajuda_aberta() -> void:
	comeca()
	var p: Array = vazias()[0]
	var nodo: Node = celula(p[0], p[1])
	seleciona(p[0], p[1])
	tecla(KEY_H)

	digita(nodo.n)
	digita(numero_errado(p[0], p[1]))
	tecla(KEY_RIGHT)
	tecla(KEY_TAB)
	checa(not nodo.visivel, "deu pra preencher com a ajuda aberta")
	checa_igual(vidas_restantes(), 3, "vidas")
	checa(nodo.get_node("estado").has_focus(), "a seleção andou com a ajuda aberta")

	# A janela cobre o tabuleiro: clicar nela não seleciona a célula de baixo.
	var fixa: int = range(9).filter(func(i): return celula(i, 0).visivel)[0]
	clica(fixa, 0)
	checa(ajuda().visible, "o clique dentro da janela fechou a ajuda")
	checa(nodo.get_node("estado").has_focus(), "o clique atravessou a ajuda")

	clica_em(botao("pausa"))
	checa(not ajuda().visible, "o clique fora não fechou a ajuda")
	checa(nodo.get_node("estado").has_focus(), "a célula perdeu a seleção")
	digita(nodo.n)
	checa(nodo.visivel, "o tabuleiro não voltou a responder")


func test_ajuda_so_abre_durante_a_partida() -> void:
	tecla(KEY_H)
	checa(not ajuda().visible, "a ajuda abriu no menu")
	comeca()
	perde()
	tecla(KEY_H)
	checa(not ajuda().visible, "a ajuda abriu na tela de fim")
	checa(not tempo().rodando, "o tempo voltou a contar no fim")


func test_nova_partida_comeca_com_a_ajuda_fechada() -> void:
	comeca()
	tecla(KEY_H)
	comeca()
	checa(not ajuda().visible, "a ajuda continuou aberta")
	checa(tempo().rodando, "o tempo não começou a contar")


func test_ajuda_cobre_o_tabuleiro() -> void:
	comeca()
	tecla(KEY_H)
	var janela: Control = ajuda().get_node("janela")
	checa_igual(janela.get_global_rect().position, celula(0, 0).global_position, "canto da janela")
	checa_igual(janela.size, Vector2(651, 651), "tamanho da janela")


# Cada quadro cabe na área dos atalhos, sem passar por cima de outro.
func confere_quadros(grade: Control, quantidade: int) -> void:
	checa_igual(grade.get_child_count(), quantidade, "quadros")
	var areas: Array[Rect2] = []
	for quadro: Control in grade.get_children():
		var area: Rect2 = quadro.get_rect()
		checa(Rect2(Vector2.ZERO, grade.size).encloses(area), "quadro fora da área: %s" % area)
		for outra in areas:
			checa(not area.intersects(outra), "quadros sobrepostos: %s e %s" % [area, outra])
		areas.push_back(area)
		for tecla: Control in quadro.get_children():
			if not tecla is Label:
				checa(Rect2(Vector2.ZERO, quadro.size).encloses(tecla.get_rect()), "tecla fora do quadro")


func test_atalhos_se_arrumam_ate_oito_quadros() -> void:
	var grade: Control = ajuda().get_node("janela/atalhos")
	confere_quadros(grade, 6)

	var oito: Array[Dictionary] = grade.ATALHOS.duplicate()
	oito.append_array(grade.ATALHOS.slice(0, 2))
	grade.monta(oito)
	confere_quadros(grade, 8)
