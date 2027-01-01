# Sudoku

Jogo de sudoku criado pra aprender a usar o godot, algoritmo usado pra criar a matriz de números, copiado do https://www.geeksforgeeks.org/program-sudoku-generator/


## Como contribuir

Vai pegar uma tarefa? Crie a sua branch a partir da branch da próxima versão (exemplo `v0-15`), não da `main`. O passo a passo está no [CONTRIBUTING.md](CONTRIBUTING.md).


## Como subir o projeto web

```shell
cd web
python3 -m http.server 7777
```


## Testes

Os testes ficam em `projeto/tests/` e rodam no Godot 4.8, sem addon. Depois de clonar, importe o projeto uma vez:

```shell
godot --headless --path projeto --import
```

Pra rodar (sai com código 1 se algum falhar):

```shell
godot --headless --path projeto -s res://tests/run_tests.gd
```

Pra criar um teste, adicione uma função `test_*` num arquivo `tests/test_*.gd` que estenda `res://tests/caso_de_teste.gd`.


## Fontes

- Títulos, Jogo e interface: Feita à mão
- outros textos: [VT323](https://fonts.google.com/specimen/VT323)


## Tamanho da Tela

- 1086x792

![vida 1](/projeto/assets/sprites/ui/vida.png)![vida 2](/projeto/assets/sprites/ui/vida.png)![vida 3](/projeto/assets/sprites/ui/vida.png)
