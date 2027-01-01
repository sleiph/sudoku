# Changelog

Formato baseado em [Keep a Changelog](https://keepachangelog.com/pt-BR/1.1.0/).

## [Não lançado]

### Adicionado
- Dá pra jogar só com o mouse: o teclado numérico do painel preenche a célula selecionada, o lápis liga o modo rascunho (que também vale pro teclado físico) e a borracha apaga os rascunhos da célula (#3).
- Um toque no Ctrl liga e desliga o modo rascunho, sem precisar segurar a tecla, e Delete ou Backspace apagam os rascunhos sozinhos. Segurar Ctrl junto do número continua anotando um rascunho.
- Desfazer (Ctrl+Z ou o botão do painel) e refazer (Ctrl+Shift+Z) as jogadas da partida, tanto números quanto rascunhos. Um erro não é desfeito: a vida perdida não volta (#7).

## [v0.14] - 2026-12-30

### Adicionado
- Painel de controle à direita do tabuleiro. Por enquanto só a ajuda funciona; desfazer, apagar, rascunho, teclado numérico, pausa e configurações aparecem apagados.
- Ajuda com as regras e os atalhos do teclado, aberta pelo botão do painel ou pela tecla H e fechada com H, Esc, X ou um clique fora. O tempo para enquanto ela está aberta (#12).
- Telas de vitória e derrota sobre o jogo terminado, com a dificuldade, o tempo, as vidas que sobraram (na vitória) e o aviso piscante "Enter pra voltar pro menu", que leva à tela inicial (#5).
- Cada vida perdida aparece como um coração partido no lugar do coração cheio (#24).
- A tela inicial mostra as três últimas partidas terminadas, com a dificuldade, as vidas que sobraram (três corações partidos na derrota) e o tempo. A mais recente fica à esquerda, embaixo do Q, e a lista continua salva depois de fechar o jogo (#20).

### Corrigido
- O destaque do mesmo número agora aparece também nas células fixas, e não sobra de uma partida para a outra.
- A célula clicada com o mouse volta a ficar em azul (antes a seleção só aparecia pelo teclado).
- Ao maximizar ou redimensionar a janela, o jogo cresce mantendo a proporção e fica centralizado, com as sobras na cor do fundo (#14).

## [v0.13] - 2026-12-27

### Adicionado
- Destaque de todas as células com o mesmo número do selecionado.
- Contador de tempo (MM:SS) no topo do jogo, usando os sprites de números; zera ao iniciar nova partida e para quando ela termina (#1).

### Alterado
- Cada número do tabuleiro agora tem uma cor própria, a mesma usada nos rascunhos (#2).
- Linhas divisórias entre células mais escuras, para separar melhor células vizinhas de mesma cor.
- Borda direita e inferior do tabuleiro, que não eram desenhadas.
- Mais contraste entre as cores das células: seleção em azul forte, mesmo número em âmbar, números fixos em rosa mais saturado e células vazias em creme mais claro.

### Corrigido
- A partir da segunda partida os números já apareciam como completos e não dava pra vencer (a contagem agora é zerada a cada partida).

### Interno
- Testes do jogo em `projeto/tests/` (geração do tabuleiro, menu, teclado, vidas, rascunhos, vitória e derrota), que ficam fora do jogo exportado (#16).
- Limpeza de scripts seguindo recomendações do Godot: texturas com `preload`, teclas lidas por `keycode` em `_unhandled_key_input`, tipos `bool` corretos, sem variável sombreada nem `_ready`/`_process` vazios, e `jogo.gd` navega as células por uma grade em vez de caminhos em texto.
- Corrigido: a lista de células do `jogo.gd` crescia a cada nova partida (agora é limpa antes de repopular).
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
