extends "res://tests/caso_de_teste.gd"
## O tabuleiro gerado é um sudoku válido e bate com o que aparece na tela.

const TABULEIROS: int = 30
const TODOS: Array = [1, 2, 3, 4, 5, 6, 7, 8, 9]


func test_solucao_gerada_e_um_sudoku_valido() -> void:
	for t in TABULEIROS:
		comeca("facil")
		for a in 9:
			var linha: Array = []
			var coluna: Array = []
			var caixa: Array = []
			for b in 9:
				linha.push_back(jogo.linhas[a][b])
				coluna.push_back(jogo.linhas[b][a])
				@warning_ignore("integer_division")
				caixa.push_back(jogo.linhas[a / 3 * 3 + b / 3][a % 3 * 3 + b % 3])
			linha.sort()
			coluna.sort()
			caixa.sort()
			checa_igual(linha, TODOS, "tabuleiro %d, linha %d" % [t, a])
			checa_igual(coluna, TODOS, "tabuleiro %d, coluna %d" % [t, a])
			checa_igual(caixa, TODOS, "tabuleiro %d, caixa %d" % [t, a])


func test_cada_dificuldade_esconde_a_quantidade_certa() -> void:
	var esperado: Dictionary = {"facil": 26, "medio": 40, "dificil": 52}
	for dificuldade in esperado:
		comeca(dificuldade)
		checa_igual(vazias().size(), esperado[dificuldade], "células vazias no " + dificuldade)


func test_celulas_mostram_o_numero_da_solucao() -> void:
	comeca("medio")
	for i in 9:
		for j in 9:
			var nodo: Node = celula(i, j)
			var onde: String = "célula %d,%d" % [i, j]
			var dada: bool = jogo.visibilidade[i][j] == 1
			checa_igual(nodo.n, jogo.linhas[i][j], onde + ", número")
			checa_igual(nodo.visivel, dada, onde + ", visível")
			checa_igual(nodo.editavel, not dada, onde + ", editável")
			checa_igual(nodo.get_node("inicial").visible, dada, onde + ", sprite do número dado")
			checa(not nodo.get_node("variavel").visible, onde + " começou com número do jogador")
			checa(
				nodo.get_node("inicial").texture.resource_path.ends_with("/%d.png" % nodo.n),
				onde + " está com o sprite errado"
			)
