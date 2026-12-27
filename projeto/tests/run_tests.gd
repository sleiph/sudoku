extends SceneTree
## Roda todos os arquivos tests/test_*.gd e sai com código 1 se algo falhar.
##
##   godot --headless --path projeto -s res://tests/run_tests.gd

const PASTA: String = "res://tests"
const CENA_PRINCIPAL: String = "res://cenas/ontqsu.tscn"
const LIMITE_SEGUNDOS: float = 120.0
const SEMENTE: int = 1234


# Um erro de script só interrompe a função onde aconteceu, sem falhar o teste.
# Por isso os erros do motor são capturados e contados.
class CapturaErros extends Logger:
	var erros: Array[String] = []

	func _log_error(function: String, file: String, line: int, code: String,
			rationale: String, _editor_notify: bool, error_type: int,
			_script_backtraces: Array[ScriptBacktrace]) -> void:
		if error_type != ERROR_TYPE_WARNING:
			var texto: String = rationale if rationale else code
			erros.push_back("%s (%s:%d em %s)" % [texto, file, line, function])


var captura: CapturaErros = CapturaErros.new()
var total: int = 0
var falhas: int = 0


func _initialize() -> void:
	OS.add_logger(captura)
	# Se um teste travar, a execução termina com erro em vez de ficar parada.
	create_timer(LIMITE_SEGUNDOS).timeout.connect(_estourou_tempo)
	roda_tudo()


func _estourou_tempo() -> void:
	printerr("FALHOU: os testes passaram de %d segundos" % int(LIMITE_SEGUNDOS))
	quit(1)


func roda_tudo() -> void:
	await process_frame

	var arquivos: Array[String] = []
	for arquivo in DirAccess.get_files_at(PASTA):
		if arquivo.begins_with("test_") and arquivo.ends_with(".gd"):
			arquivos.push_back(arquivo)

	for arquivo in arquivos:
		await roda_arquivo(arquivo)

	if total == 0:
		printerr("FALHOU: nenhum teste encontrado")
		falhas += 1

	print("\n%d testes, %d falhas" % [total, falhas])
	OS.remove_logger(captura)
	quit(1 if falhas > 0 else 0)


func roda_arquivo(arquivo: String) -> void:
	print("\n" + arquivo)
	var script: GDScript = load(PASTA + "/" + arquivo)
	if script == null or not script.can_instantiate():
		total += 1
		falhas += 1
		printerr("  FALHOU: não foi possível carregar o arquivo")
		return

	for metodo in script.get_script_method_list():
		if metodo.name.begins_with("test_"):
			await roda_teste(script, metodo.name)


# Cada teste começa com o jogo recém-aberto e a mesma semente aleatória.
func roda_teste(script: GDScript, nome: String) -> void:
	total += 1
	captura.erros.clear()
	seed(SEMENTE)

	var caso: RefCounted = script.new()
	var cena: PackedScene = load(CENA_PRINCIPAL)
	caso.arvore = self
	caso.raiz = cena.instantiate()
	root.add_child(caso.raiz)
	await process_frame

	await caso.call(nome)

	var problemas: Array[String] = []
	problemas.append_array(caso.falhas)
	problemas.append_array(captura.erros)
	if caso.checagens == 0:
		problemas.push_back("o teste não checou nada")

	# Um teste pode terminar dentro de um sinal da própria cena, e liberá-la
	# ali derruba o motor. No quadro seguinte o sinal já acabou.
	await process_frame
	caso.raiz.free()

	if problemas.is_empty():
		print("  ok      " + nome)
	else:
		falhas += 1
		printerr("  FALHOU  " + nome)
		for problema in problemas.slice(0, 5):
			printerr("            " + problema)
		if problemas.size() > 5:
			printerr("            ... e mais %d" % (problemas.size() - 5))
