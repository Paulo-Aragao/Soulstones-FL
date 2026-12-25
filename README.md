# Soulstones (protótipo em Godot 4.8)

**Jogar no navegador:** https://paulo-aragao.github.io/Soulstones-FL/

**Documentos:** [o jogo (GDD)](docs/GDD.md) | [guia para agents](AGENTS.md)

**Jogar:** dois cliques em `JOGAR.bat`. F11 liga a tela cheia.
**Editar:** abra o `project.godot` no Godot 4.8.

- Balancear heróis e cartas: `scripts/data.gd` (todos os números ficam lá)
- Regras: `scripts/rules.gd` | Inimigo: `scripts/ai.gd` | Luta na tela: `scripts/battle.gd` | Efeitos: `scripts/fx.gd`
- Testar regras e equilíbrio: `Godot --headless --path . -s tools/testes.gd -- 200`
- Teste visual com capturas: `bash tools/rodar.sh C:/pasta --rapido`  (`--menus` testa só os menus)

As artes são cópias reduzidas das suas (`tools/preparar_assets.py`). Os sons foram criados por código (`tools/gerar_sons.py`).
Bordas: Kenney (CC0). Fonte: Cinzel (OFL).

## Versão web
- Exportar: `Godot --headless --path . --export-release "Web" build/web/index.html` (precisa de `modelo_web/web_nothreads_release.zip`, do pacote oficial de modelos de exportação do Godot 4.8)
- O jogo pronto fica no ramo `gh-pages`, publicado pelo GitHub Pages.
