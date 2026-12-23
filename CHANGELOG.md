# Changelog

Formato baseado em [Keep a Changelog](https://keepachangelog.com/pt-BR/1.1.0/).

## [Não lançado]

Mudanças posteriores à v0.12.

### Adicionado
- Destaque de todas as células com o mesmo número do selecionado.
- Contador de tempo (MM:SS) no topo do jogo, usando os sprites de números; zera ao iniciar nova partida e para quando ela termina (#1).

### Alterado
- Cada número do tabuleiro agora tem uma cor própria, a mesma usada nos rascunhos (#2).
- Linhas divisórias entre células mais escuras, para separar melhor células vizinhas de mesma cor.
- Borda direita e inferior do tabuleiro, que não eram desenhadas.
- Mais contraste entre as cores das células: seleção em azul forte, mesmo número em âmbar, números fixos em rosa mais saturado e células vazias em creme mais claro.

### Interno
- Pastas reorganizadas em `projeto/` (jogo Godot) e `web/` (build web).
- Assets agrupados em `projeto/assets/` (`fontes/` e `sprites/` separados em `numeros`, `titulo`, `botoes`, `nodo` e `ui`) e nomes em snake_case (`sprite_nodo.gd`, `fundo_nodo_a.png`, `botao_1.png`...).

## [v0.12] - 2024-12-21

Versão publicada nas [releases](https://github.com/sleiph/sudoku/releases/tag/v0.12).

### Adicionado
- Checagem de término de jogo.
- Menu inicial.
- Escolha de dificuldade.
- Primeira versão jogável de sudoku em Godot, com vidas e notas.

### Corrigido
- Erro no modo fácil.
