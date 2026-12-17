# Publicação web

Esta pasta combina a página estática do site (`index.html` e `site.css`) com a exportação web do Godot. Não há backend: o VPS só precisa servir os arquivos por HTTP/HTTPS.

## Atualizar o jogo

1. Abra `projeto/project.godot` no Godot.
2. Em **Project > Export**, selecione o preset **Web** e exporte para esta pasta, usando o nome `ontqsu.exe.html`.
3. Mantenha `index.html` e `site.css`. Se o exportador perguntar se deve sobrescrever arquivos, permita a atualização dos artefatos da exportação do Godot, mas preserve esses dois arquivos do site.
4. Publique a pasta inteira. O `index.html` abre `ontqsu.exe.html` em um iframe; os arquivos `.js`, `.wasm`, `.pck`, worklets e imagens precisam permanecer ao lado dele.

Para testar localmente, sirva esta pasta por HTTP, por exemplo com `python3 -m http.server 8000`, e abra `http://localhost:8000/`. Não abra o HTML via `file://`.

O preset atual usa exportação sem threads (`GODOT_THREADS_ENABLED = false`), então não precisa de cabeçalhos COOP/COEP. Se ativar **Thread Support** no preset, configure no VPS os cabeçalhos de isolamento exigidos pelo Godot (COOP `same-origin` e COEP `require-corp`).

O invólucro usa o HTML padrão gerado pelo Godot, evitando manter uma cópia customizada do shell do motor. O tamanho da área do jogo acompanha a proporção de viewport definida no projeto (696 × 792).
