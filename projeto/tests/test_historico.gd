extends "res://tests/caso_de_teste.gd"
## Desfazer e refazer as jogadas.


func botao_desfazer() -> BaseButton:
	return jogo.get_node("painel/desfazer")


func desfaz() -> void:
	tecla(KEY_Z, true)


func refaz() -> void:
	tecla(KEY_Z, true, true)


# Rascunhos aparecendo na célula.
func notas(nodo: Node) -> Array:
	return range(1, 10).filter(func(numero): return nodo.get_node("notas/%d" % numero).visible)


func preenche(p: Array) -> void:
	seleciona(p[0], p[1])
	digita(celula(p[0], p[1]).n)


func test_desfaz_e_refaz_um_numero() -> void:
	comeca()
	var p: Array = vazias()[0]
	var outra: Array = vazias()[1]
	var nodo: Node = celula(p[0], p[1])
	preenche(p)
	seleciona(outra[0], outra[1])

	desfaz()
	checa(not nodo.visivel, "o número continuou preenchido")
	checa(not nodo.get_node("variavel").visible, "o número continuou aparecendo")
	checa(nodo.editavel, "a célula não voltou a ser editável")
	checa(nodo.get_node("estado").has_focus(true), "a célula desfeita não foi selecionada")

	refaz()
	checa(nodo.visivel, "o número não voltou")
	checa(nodo.get_node("variavel").visible, "o número não voltou a aparecer")
	checa(not nodo.editavel, "a célula refeita continua editável")
	checa_igual(vazias().size(), 35, "células vazias")

	desfaz()
	digita(nodo.n)
	checa(nodo.visivel, "não deu pra preencher de novo depois de desfazer")


func test_desfaz_rascunhos() -> void:
	comeca()
	var p: Array = vazias()[0]
	var nodo: Node = celula(p[0], p[1])
	seleciona(p[0], p[1])
	digita(1, true)
	digita(2, true)
	tecla(KEY_DELETE, true)
	checa_igual(notas(nodo), [], "Ctrl+Delete")

	desfaz()
	checa_igual(notas(nodo), [1, 2], "desfazer a limpeza")
	desfaz()
	checa_igual(notas(nodo), [1], "desfazer o segundo rascunho")
	refaz()
	checa_igual(notas(nodo), [1, 2], "refazer o segundo rascunho")

	# Preencher apaga os rascunhos, e desfazer os traz de volta.
	digita(nodo.n)
	checa_igual(notas(nodo), [], "rascunhos da célula preenchida")
	desfaz()
	checa_igual(notas(nodo), [1, 2], "rascunhos depois de desfazer o número")


func test_limpar_celula_sem_rascunho_nao_e_jogada() -> void:
	comeca()
	var p: Array = vazias()[0]
	seleciona(p[0], p[1])
	tecla(KEY_DELETE, true)
	checa(botao_desfazer().disabled, "limpar o vazio entrou no histórico")


func test_erro_nao_e_desfeito() -> void:
	comeca()
	var p: Array = vazias()[0]
	var outra: Array = vazias()[1]
	preenche(p)
	seleciona(outra[0], outra[1])
	digita(numero_errado(outra[0], outra[1]))

	desfaz()
	checa(not celula(p[0], p[1]).visivel, "o último acerto não foi desfeito")
	checa_igual(vidas_restantes(), 2, "a vida voltou")
	refaz()
	checa(celula(p[0], p[1]).visivel, "o erro apagou o que dava pra refazer")


func test_jogada_nova_descarta_o_refazer() -> void:
	comeca()
	var p: Array = vazias()[0]
	var outra: Array = vazias()[1]
	preenche(p)
	desfaz()
	preenche(outra)
	refaz()
	checa(not celula(p[0], p[1]).visivel, "refez uma jogada descartada")
	checa(celula(outra[0], outra[1]).visivel, "a jogada nova se perdeu")


func test_botao_desfaz_e_apaga_sem_jogadas() -> void:
	comeca()
	checa(botao_desfazer().disabled, "começou ativo")
	checa(botao_desfazer().modulate.a < 1.0, "começou aceso")

	var p: Array = vazias()[0]
	preenche(p)
	checa(not botao_desfazer().disabled, "não ativou depois da jogada")
	checa_igual(botao_desfazer().modulate, Color.WHITE, "cor do botão ativo")

	clica_em(botao_desfazer())
	checa(not celula(p[0], p[1]).visivel, "o clique não desfez")
	checa(botao_desfazer().disabled, "continuou ativo sem jogadas")


func test_numero_completo_deixa_de_estar() -> void:
	comeca()
	var numero: int = celula(vazias()[0][0], vazias()[0][1]).n
	var faltam: Array = vazias().filter(func(p): return celula(p[0], p[1]).n == numero)
	for p in faltam:
		preenche(p)
	checa(numero_completo(numero), "o número não ficou completo")

	desfaz()
	checa(not numero_completo(numero), "continuou completo depois de desfazer")
	refaz()
	checa(numero_completo(numero), "não voltou a ficar completo")


func test_destaque_acompanha_o_desfazer() -> void:
	comeca()
	var p: Array = vazias()[0]
	preenche(p)
	refaz()
	desfaz()
	for i in 9:
		for j in 9:
			checa(fundo(i, j) != "fundo_nodo_a.png", "sobrou destaque em [%d, %d]" % [i, j])

	refaz()
	checa_igual(fundo(p[0], p[1]), "fundo_nodo_a.png", "destaque da célula refeita")


func test_da_pra_vencer_depois_de_desfazer() -> void:
	comeca()
	var p: Array = vazias()[0]
	preenche(p)
	desfaz()
	vence()
	checa_igual(fim.get_node("titulo").text, "Vitória", "título")
	checa(botao_desfazer().disabled, "dá pra desfazer com a partida vencida")
	desfaz()
	checa_igual(vazias().size(), 0, "desfez com a partida vencida")


func test_nova_partida_comeca_sem_historico() -> void:
	comeca()
	preenche(vazias()[0])
	comeca()
	checa(botao_desfazer().disabled, "o botão continuou ativo")
	desfaz()
	refaz()
	checa_igual(vazias().size(), 36, "células vazias")
	for numero in range(1, 10):
		checa(not numero_completo(numero) or vazias().all(
			func(p): return celula(p[0], p[1]).n != numero), "marcação do %d mudou" % numero)


func test_ajuda_aberta_segura_o_desfazer() -> void:
	comeca()
	var p: Array = vazias()[0]
	preenche(p)
	tecla(KEY_H)
	desfaz()
	checa(celula(p[0], p[1]).visivel, "desfez com a ajuda aberta")
