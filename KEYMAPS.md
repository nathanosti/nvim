# Keymaps

Referência dos atalhos desta config (LazyVim + customizações em `lua/config/keymaps.lua`
e nas specs de `lua/plugins/`).

- `<leader>` = **espaço**
- `<leader>sk` abre um picker buscável com **todos** os keymaps ativos no momento —
  use ele quando este arquivo estiver desatualizado.

---

## Terminal

| Tecla | Ação |
| --- | --- |
| `<leader>th` | Terminal horizontal no rodapé (15 linhas) |
| `<leader>tv` | Terminal vertical à direita |
| `<leader>tf` | Terminal flutuante na raiz do projeto |
| `<C-/>` | Terminal flutuante (padrão LazyVim) |
| `<Esc><Esc>` | Sai do modo terminal para o modo normal |

## Splits e janelas

| Tecla | Ação |
| --- | --- |
| `sv` | Split **vertical** |
| `ss` | Split horizontal |
| `sh` `sj` `sk` `sl` | Navegar entre splits (esquerda / baixo / cima / direita) |
| `sq` | Fechar o split atual |
| `so` | Fechar todos os outros splits |
| `s=` | Equalizar o tamanho dos splits |
| `<C-S-h>` / `<C-S-l>` | Diminuir / aumentar largura |
| `<C-S-k>` / `<C-S-j>` | Aumentar / diminuir altura |
| `<C-h>` `<C-k>` `<C-l>` | Navegar janelas (padrão LazyVim) |

> `<C-j>` **não** navega janelas nesta config — está mapeado para "próximo diagnóstico".

## Buscar

| Tecla | Ação |
| --- | --- |
| `<leader>sS` | **Nome de função/símbolo em todo o repositório** (LSP workspace symbols) |
| `<leader>ss` | Símbolos do arquivo atual (LSP) |
| `;s` | Funções/variáveis do arquivo atual via Treesitter |
| `<leader>sg` / `;r` | **Grep: palavra em qualquer arquivo do projeto** |
| `<leader>sG` | Grep a partir do cwd (ignora a raiz do projeto) |
| `<leader>sb` | Buscar linha dentro do buffer atual |
| `<leader>sB` | Grep nos buffers abertos |
| `<leader>sw` | Grep da palavra sob o cursor (ou da seleção, em modo visual) |
| `<leader>ff` / `;f` | Buscar arquivo por nome |
| `<leader>fF` | Buscar arquivo a partir do cwd |
| `<leader>fr` | Arquivos recentes |
| `<leader>fc` | Abrir um arquivo desta config do Neovim |
| `<leader>,` / `\\` | Buffers abertos |
| `<leader>/` | Grep rápido na raiz do projeto |
| `<leader><space>` | Find files rápido |
| `;;` | Reabrir o último picker do Telescope |
| `<leader>sR` | Reabrir o último picker do Snacks |
| `<leader>sr` | Search & replace no projeto (grug-far) |
| `<leader>st` | Buscar TODO / FIXME |

## LSP e código

| Tecla | Ação |
| --- | --- |
| `gd` | Ir para a definição |
| `gD` | Ir para a definição de origem (TS: pula o `.d.ts`) |
| `gr` | Referências |
| `gI` | Implementação |
| `gy` | Definição do tipo |
| `K` | Documentação (hover) |
| `<leader>ca` | Code action |
| `<leader>cr` | Rename |
| `<leader>cd` | Diagnóstico da linha (mostra a origem: `vtsls`, `eslint`…) |
| `<leader>cf` | Formatar |
| `<leader>ch` | Alternar header/source (C/C++) |
| `<leader>uh` | Ligar/desligar inlay hints |
| `]d` / `[d` | Próximo / anterior diagnóstico |
| `<C-j>` | Próximo diagnóstico |
| `]e` / `[e` | Próximo / anterior **erro** |
| `<leader>xx` | Lista de diagnósticos (Trouble) |
| `;e` | Diagnósticos via Telescope |

### TypeScript

| Comando | Ação |
| --- | --- |
| `:TsCheck` | Diagnostica por que um alias (`@components/...`) não resolve — ver [Troubleshooting](#troubleshooting-typescript) |
| `:LspRestart vtsls` | Reinicia o servidor TS (necessário após editar o `tsconfig.json`) |

## Arquivos e explorer

| Tecla | Ação |
| --- | --- |
| `<leader>e` | Explorer: abrir/fechar (NvimTree) |
| `<leader>E` | Explorer: revelar o arquivo atual na árvore |
| `sf` | File browser do Telescope na pasta do buffer atual |
| `t` | (dentro do NvimTree) abrir o arquivo em uma nova aba |

## Git

| Tecla | Ação |
| --- | --- |
| `<leader>gg` / `;c` | LazyGit |
| `<leader>gb` | Blame da linha |
| `<leader>gs` | Git status |
| `<leader>gd` | Git diff (hunks) |
| `<leader>gf` | Histórico do arquivo atual |
| `<leader>gl` | Git log |

## Abas e buffers

| Tecla | Ação |
| --- | --- |
| `<Tab>` / `<S-Tab>` | Próxima / anterior aba (bufferline) |
| `te` | Abrir arquivo em nova aba (espera o caminho) |
| `tw` | Fechar a aba |
| `<S-h>` / `<S-l>` | Buffer anterior / próximo |
| `<leader>bd` | Fechar o buffer |

## Edição e geral

| Tecla | Ação |
| --- | --- |
| `x` | Apagar caractere sem sujar o registrador |
| `+` / `-` | Incrementar / decrementar número |
| `<C-a>` | Selecionar tudo |
| `<leader>w` | Salvar |
| `<leader>q` | Fechar a janela |
| `<leader>Q` | Sair de tudo |
| `<leader>d` | DBUI (cliente de banco de dados) |
| `<leader>l` | Abrir o Lazy (gerenciador de plugins) |
| `gcc` / `gc` | Comentar linha / seleção |
| `S` | Salto via Treesitter (flash.nvim) |

> O `s` sozinho do flash.nvim foi desativado nesta config porque `s` é o prefixo
> dos atalhos de janela (`ss`, `sv`, `sh`…).

---

## Troubleshooting TypeScript

Quando o LSP acusa `Cannot find module '@components/Foo'`:

1. Abra o arquivo com o erro e rode `:TsCheck`.
2. Leia a saída:

| Saída | Causa | Correção |
| --- | --- | --- |
| `paths = <nenhum>` | O alias existe só no bundler (`vite.config.ts`, webpack, `babel-plugin-module-resolver`) — o TS não enxerga | Declarar `baseUrl` + `paths` no `tsconfig.json` do projeto |
| `tsconfig: NAO ENCONTRADO` | O nvim foi aberto fora/acima da raiz do projeto | Abrir o nvim de dentro da pasta do projeto |
| `root=` apontando para o diretório errado | Em monorepo, o vtsls ancorou no lockfile ou `.git` de cima | Abrir o nvim direto no pacote, ou garantir um `tsconfig.json` no pacote |

Exemplo de correção no `tsconfig.json` do projeto:

```jsonc
{
  "compilerOptions": {
    "baseUrl": ".",
    "paths": { "@components/*": ["src/components/*"] }
  }
}
```

Depois rode `:LspRestart vtsls`.

3. Confira **quem** está reclamando: com o cursor no import, `<leader>cd` mostra a
   origem do diagnóstico. Se for `eslint` (`import/no-unresolved`) e não `vtsls`,
   o `tsconfig` está correto e falta o `eslint-import-resolver-typescript` no
   projeto — a config do Neovim não tem nada a ver.
