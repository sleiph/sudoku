extends "res://tests/caso_de_teste.gd"
## O caminho do jogador: menu, teclado, vidas, vitória e derrota.


func test_jogo_abre_no_menu() -> void:
	checa(menu.visible, "o menu não está visível")
	checa(not jogo.visible, "o tabuleiro aparece antes de começar")
	checa_igual(jogo.grade.size(), 9, "linhas da grade")
	for linha in jogo.grade:
		checa_igual(linha.size(), 9, "células na linha")


func test_novo_jogo_mostra_o_tabuleiro() -> void:
	aperta_botao("novo")
	checa(menu.get_node("botoes/novo/dificuldade").visible, "as dificuldades não apareceram")
	aperta_botao("novo/dificuldade/facil")
	checa(jogo.visible, "o tabuleiro não apareceu")
	checa(not menu.visible, "o menu continuou visível")
	checa_igual(vidas_restantes(), 3, "vidas")
	checa(jogo.get_node("interface/tempo").rodando, "o tempo não começou a contar")


func test_numero_certo_preenche_a_celula() -> void:
	comeca()
	var p: Array = vazias()[0]
	var nodo: Node = celula(p[0], p[1])
	seleciona(p[0], p[1])
	digita(nodo.n)
	checa(nodo.visivel, "a célula não foi preenchida")
	checa(nodo.get_node("variavel").visible, "o número não apareceu")
	checa(not nodo.editavel, "a célula preenchida continua editável")
	checa_igual(vidas_restantes(), 3, "vidas")


func test_teclado_numerico_funciona() -> void:
	comeca()
	var p: Array = vazias()[0]
	var nodo: Node = celula(p[0], p[1])
	seleciona(p[0], p[1])
	tecla((KEY_KP_0 + nodo.n) as Key)
	checa(nodo.visivel, "o teclado numérico não preencheu a célula")


func test_numero_errado_tira_uma_vida() -> void:
	comeca()
	var p: Array = vazias()[0]
	seleciona(p[0], p[1])
	digita(numero_errado(p[0], p[1]))
	checa(not celula(p[0], p[1]).visivel, "o número errado preencheu a célula")
	checa_igual(vidas_restantes(), 2, "vidas")
	checa_igual(coracoes(), ["vida.png", "vida.png", "vida_perdida.png"], "corações")


func test_celula_ja_preenchida_nao_tira_vida() -> void:
	comeca()
	for i in 9:
		if celula(0, i).visivel:
			seleciona(0, i)
			digita(numero_errado(0, i))
			break
	checa_igual(vidas_restantes(), 3, "vidas")


func test_tres_erros_mostram_a_derrota() -> void:
	comeca("medio")
	perde()
	checa(jogo.visible, "o tabuleiro sumiu")
	checa(not menu.visible, "o menu apareceu antes do Enter")
	checa(fim.visible, "a tela de fim não apareceu")
	checa_igual(fim.get_node("titulo").text, "Derrota", "título")
	checa_igual(fim.get_node("dificuldade").text, "Dificuldade: Médio", "dificuldade")
	checa(not jogo.get_node("interface/tempo").rodando, "o tempo continuou contando")
	checa(jogo.get_node("interface/tempo").z_index > fim.z_index, "o tempo ficou embaixo")

	await volta_ao_menu()
	checa(menu.visible, "o menu não voltou depois do Enter")
	checa(not jogo.visible, "o tabuleiro continuou visível")


func test_preencher_tudo_vence_a_partida() -> void:
	comeca("dificil")
	var faltam: Array = vazias()
	for indice in faltam.size():
		var p: Array = faltam[indice]
		if indice == faltam.size() - 1:
			checa(jogo.visible, "a partida acabou antes da última célula")
		seleciona(p[0], p[1])
		digita(celula(p[0], p[1]).n)
	for numero in range(1, 10):
		checa(numero_completo(numero), "número %d não foi marcado como completo" % numero)
	checa(jogo.visible, "o tabuleiro sumiu")
	checa_igual(fim.get_node("titulo").text, "Vitória", "título")
	checa_igual(fim.get_node("dificuldade").text, "Dificuldade: Difícil", "dificuldade")
	checa(jogo.get_node("interface/vidas").z_index > fim.z_index, "as vidas ficaram embaixo")

	await volta_ao_menu()
	checa(menu.visible, "o menu não voltou depois do Enter")


func test_tela_de_fim_trava_o_tabuleiro() -> void:
	comeca()
	var p: Array = vazias()[0]
	var nodo: Node = celula(p[0], p[1])
	perde()

	clica(p[0], p[1])
	checa(not nodo.get_node("estado").has_focus(), "o clique selecionou uma célula")
	checa_igual(nodo.get_node("estado").focus_mode, Control.FOCUS_NONE, "foco da célula")
	digita(nodo.n)
	checa(not nodo.visivel, "deu pra jogar com a partida terminada")
	checa(fim.visible, "a tela de fim sumiu")


func test_enter_so_vale_depois_da_animacao() -> void:
	comeca()
	perde()
	tecla(KEY_ENTER)
	checa(not menu.visible, "o Enter pulou a animação")
	checa(not fim.get_node("aviso").visible, "o aviso apareceu antes da hora")

	await fim.animacao_terminada
	checa(fim.get_node("aviso").visible, "o aviso não apareceu")
	await arvore.create_timer(fim.INTERVALO_PISCA * 1.5).timeout
	checa(not fim.get_node("aviso").visible, "o aviso não piscou")
	tecla(KEY_KP_ENTER)
	checa(menu.visible, "o Enter do teclado numérico não voltou ao menu")

	tecla(KEY_ENTER)
	checa(menu.visible, "o Enter fora da tela de fim mudou alguma coisa")


func test_nova_partida_depois_do_fim_libera_o_tabuleiro() -> void:
	comeca()
	var cor: Color = jogo.get_node("interface/tempo").modulate
	perde()
	checa_igual(coracoes(), ["vida_perdida.png", "vida_perdida.png", "vida_perdida.png"], "corações")
	await volta_ao_menu()
	comeca()
	checa_igual(coracoes(), ["vida.png", "vida.png", "vida.png"], "corações da nova partida")
	checa(not fim.visible, "a tela de fim continuou na frente")
	checa_igual(jogo.get_node("interface/tempo").modulate, cor, "cor do tempo")
	checa_igual(jogo.get_node("interface/tempo").z_index, 0, "altura do tempo")
	var p: Array = vazias()[0]
	clica(p[0], p[1])
	checa(celula(p[0], p[1]).get_node("estado").has_focus(), "o clique não selecionou")
	digita(celula(p[0], p[1]).n)
	checa(celula(p[0], p[1]).visivel, "o tabuleiro continuou travado")


# O que o quadrado da tela inicial mostra, ou vazio se ele está escondido.
func resumo(posicao: int) -> Dictionary:
	var no: Node = menu.get_node("partidas/%d" % posicao)
	if not no.visible:
		return {}
	return {
		"dificuldade": no.get_node("dificuldade").text,
		"coracoes": no.get_node("vidas").get_children().map(
			func(vida): return vida.texture.resource_path.get_file()),
		"tempo": no.get_node("tempo").segundos,
	}


func test_tela_inicial_comeca_sem_partidas() -> void:
	for posicao in [1, 2, 3]:
		checa_igual(resumo(posicao), {}, "quadrado %d" % posicao)


func test_tela_inicial_mostra_a_ultima_partida() -> void:
	comeca("medio")
	seleciona(vazias()[0][0], vazias()[0][1])
	digita(numero_errado(vazias()[0][0], vazias()[0][1]))
	jogo.get_node("interface/tempo").segundos = 582.0
	vence()
	await volta_ao_menu()

	checa_igual(resumo(1), {
		"dificuldade": "Médio",
		"coracoes": ["vida.png", "vida.png", "vida_perdida.png"],
		"tempo": jogo.get_node("interface/tempo").segundos,
	}, "quadrado 1")
	checa(resumo(1).get("tempo", 0.0) >= 582.0, "o tempo da partida se perdeu")
	checa_igual(resumo(2), {}, "quadrado 2")
	checa_igual(resumo(3), {}, "quadrado 3")


func test_tela_inicial_guarda_as_tres_ultimas_partidas() -> void:
	for dificuldade in ["facil", "medio", "dificil", "facil"]:
		comeca(dificuldade)
		if dificuldade == "medio":
			vence()
		else:
			perde()
		await volta_ao_menu()

	var nomes: Array = [1, 2, 3].map(func(p): return resumo(p).get("dificuldade", ""))
	checa_igual(nomes, ["Fácil", "Difícil", "Médio"], "da mais recente pra mais antiga")
	checa_igual(resumo(1).get("coracoes"),
		["vida_perdida.png", "vida_perdida.png", "vida_perdida.png"], "derrota")
	checa_igual(resumo(3).get("coracoes"), ["vida.png", "vida.png", "vida.png"], "vitória")


func test_historico_continua_depois_de_reabrir() -> void:
	comeca("medio")
	vence()
	await volta_ao_menu()
	comeca("dificil")
	perde()
	await volta_ao_menu()
	var antes: Array = [resumo(1), resumo(2)]

	await reabre()
	checa_igual([resumo(1), resumo(2)], antes, "histórico depois de reabrir")
	checa_igual(resumo(3), {}, "quadrado 3")

	comeca("facil")
	perde()
	await volta_ao_menu()
	await reabre()
	var nomes: Array = [1, 2, 3].map(func(p): return resumo(p).get("dificuldade", ""))
	checa_igual(nomes, ["Fácil", "Difícil", "Médio"], "partida nova junto das salvas")


func test_historico_estragado_nao_atrapalha_o_jogo() -> void:
	for conteudo in ["isso não é json", "{}", "[1, {\"dificuldade\": \"Fácil\"}]"]:
		FileAccess.open(ARQUIVO_PARTIDAS, FileAccess.WRITE).store_string(conteudo)
		await reabre()
		checa_igual(resumo(1), {}, "quadrado 1 com o arquivo " + conteudo)

	comeca()
	perde()
	await volta_ao_menu()
	await reabre()
	checa_igual(resumo(1).get("dificuldade"), "Fácil", "o arquivo não foi regravado")


func test_segunda_partida_comeca_do_zero() -> void:
	comeca()
	vence()
	await volta_ao_menu()

	comeca()
	for numero in range(1, 10):
		# Um número só começa completo se as 9 células dele já vierem preenchidas.
		var dadas: int = 0
		for i in 9:
			for j in 9:
				if celula(i, j).visivel and celula(i, j).n == numero:
					dadas += 1
		checa_igual(numero_completo(numero), dadas == 9, "número %d marcado como completo" % numero)
	vence()
	await volta_ao_menu()
	checa(menu.visible, "a segunda partida não pôde ser vencida")


func test_rascunho_nao_conta_como_jogada() -> void:
	comeca()
	var p: Array = vazias()[0]
	var nodo: Node = celula(p[0], p[1])
	var errado: int = numero_errado(p[0], p[1])
	var nota: Node = nodo.get_node("notas/%d" % errado)
	seleciona(p[0], p[1])

	digita(errado, true)
	checa(nota.visible, "o rascunho não apareceu")
	digita(errado, true)
	checa(not nota.visible, "o rascunho não saiu ao repetir o número")
	digita(errado, true)
	tecla(KEY_BACKSPACE, true)
	checa(not nota.visible, "Ctrl+Backspace não limpou os rascunhos")

	checa(not nodo.visivel, "o rascunho preencheu a célula")
	checa_igual(vidas_restantes(), 3, "vidas")


func test_setas_dao_a_volta_no_tabuleiro() -> void:
	comeca()
	var esquerda: Control = celula(0, 0).get_node("estado")
	checa_igual(esquerda.focus_neighbor_left, celula(0, 8).get_estado(), "vizinho da esquerda")
	checa_igual(esquerda.focus_neighbor_top, celula(8, 0).get_estado(), "vizinho de cima")
	checa_igual(esquerda.focus_neighbor_right, celula(0, 1).get_estado(), "vizinho da direita")
	checa_igual(esquerda.focus_neighbor_bottom, celula(1, 0).get_estado(), "vizinho de baixo")


func test_mesmo_numero_e_destacado_em_celulas_fixas_e_preenchidas() -> void:
	comeca()
	var p: Array = vazias()[0]
	var numero: int = celula(p[0], p[1]).n
	seleciona(p[0], p[1])
	digita(numero)

	# Seleciona outra célula com o mesmo número e confere o tabuleiro todo.
	var iguais: Array = []
	for i in 9:
		for j in 9:
			if celula(i, j).visivel and celula(i, j).n == numero:
				iguais.push_back([i, j])
	var fixa: Array = iguais.filter(func(q): return q != p)[0]
	seleciona(fixa[0], fixa[1])

	for i in 9:
		for j in 9:
			if not celula(i, j).visivel:
				continue
			var destacada: bool = fundo(i, j) == "fundo_nodo_a.png"
			checa_igual(destacada, celula(i, j).n == numero, "destaque em [%d, %d]" % [i, j])


func test_nova_partida_comeca_sem_destaque() -> void:
	comeca()
	for i in 9:
		if celula(0, i).visivel:
			seleciona(0, i)
			break
	comeca()
	for i in 9:
		for j in 9:
			checa(fundo(i, j) != "fundo_nodo_a.png", "sobrou destaque em [%d, %d]" % [i, j])


func test_clique_do_mouse_mostra_a_selecao() -> void:
	comeca()
	var vazia: Array = vazias()[0]
	var fixa: Array = []
	for i in 9:
		if celula(0, i).visivel:
			fixa = [0, i]
			break
	for p in [vazia, fixa]:
		clica(p[0], p[1])
		var botao: Control = celula(p[0], p[1]).get_node("estado")
		checa(botao.has_focus(), "o clique não selecionou [%d, %d]" % p)
		checa(botao.has_focus(true), "a seleção de [%d, %d] ficou invisível" % p)
