---
name: github
description: Git e GitHub. Branch, commit, PR e checks.
---

# Git e GitHub

## Fluxo

```bash
git status --short
git diff
git add <arquivos>
git commit -m "<tipo>: <resumo>"
git push
```

- Nao faca `git reset --hard` nem force push sem o OK do Heitor.
- Commit so do que foi pedido. Nao misture assunto.
- PR: titulo curto, corpo com o que muda e como testar.
- `gh pr checks <numero>` para os checks.

## Regras

- Nunca commite segredo.
- Mostre o diff antes de commit em mudanca de infraestrutura.
