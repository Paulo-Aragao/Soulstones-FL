# Soulstones (protótipo em Godot 4.8)

**Jogar no navegador:** https://paulo-aragao.github.io/Soulstones-FL/

**Jogar com um amigo:** no navegador, DUELO COM AMIGO. Um cria a sala, o outro digita o código de 5 letras. Sem cadastro, e o duelo roda direto entre os dois.

**Documentos:** [o jogo (GDD)](docs/GDD.md) | [guia das artes](docs/ARTES.md) | [guia para agents](AGENTS.md)

**Jogar:** dois cliques em `JOGAR.bat`. F11 liga a tela cheia.
**Editar:** abra o `project.godot` no Godot 4.8.

- Balancear heróis e cartas: `scripts/data.gd` (todos os números ficam lá)
- Regras: `scripts/rules.gd` | Inimigo: `scripts/ai.gd` | Luta na tela: `scripts/battle.gd` | Efeitos: `scripts/fx.gd`
- Testar regras e equilíbrio: `Godot --headless --path . -s tools/testes.gd -- 200`
- Teste visual com capturas: `bash tools/rodar.sh C:/pasta --rapido`  (`--menus` testa só os menus)

As artes em pixel são geradas por `tools/pixel.py` e ficam fora do repositório. Para trocar um desenho: [guia das artes](docs/ARTES.md). Heróis: `EDITAR_HEROIS.bat`. Cartas de uso: `ATUALIZAR_ARTES.bat`. Os efeitos sonoros vêm de um pacote da Asset Store. Não rode `tools/gerar_sons.py`: ele põe os sons antigos no lugar.
Fonte: Jersey 15 (OFL).

## Versão web
- Exportar: `Godot --headless --path . --export-release "Web" build/web/index.html` (precisa de `modelo_web/web_nothreads_release.zip`, do pacote oficial de modelos de exportação do Godot 4.8)
- O jogo pronto fica no ramo `gh-pages`, publicado pelo GitHub Pages.
