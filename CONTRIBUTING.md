# Como contribuir

## Parta da branch da próxima versão, não da `main`

A `main` tem só o que já foi publicado. O desenvolvimento acontece na branch da próxima versão, chamada `vX-Y` (atualmente **`v0-14`**, que vai virar a versão v0.14). Se houver mais de uma, use a de número mais alto.

1. Faça um fork do repositório, caso não tenha permissão de escrita. No fork, desmarque a opção "Copy the `main` branch only", senão a branch da versão não vem junto.
2. Clone e crie a sua branch a partir da branch da versão:

```shell
git fetch origin
git switch --no-track -c 29-botaodepause origin/v0-14
```

3. Ao abrir o pull request, troque a base de `main` para `v0-14`. O GitHub sugere `main` por padrão.

O nome da sua branch segue o padrão `número-da-issue` + descrição curta, como `29-botaodepause`.

Pra rodar o projeto e os testes, veja o [README](README.md).
