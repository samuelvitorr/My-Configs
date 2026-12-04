# Neovim - Atalhos e Comandos

## Sistema

| Item | Configuracao |
|---|---|
| Base | LazyVim |
| Leader | `Espaco` |
| Shell | fish (`set -gx TERM tmux-256color`) |
| Tmux | prefix `C-s`, default-terminal `tmux-256color` |
| Terminal | kitty (truecolor, graphics protocol) |
| Tema | Catppuccin Mocha (auto theme) |
| Completion | `blink.cmp` (LSP/snippets/path/buffer) |
| AI inline | Supermaven (ativo); fallbacks desativados: Copilot nativo (nvim 0.12+) e minuet-ai |

## Atalhos Globais

| Atalho | Modo | Descricao |
|--------|------|-----------|
| `jj` | i | Sair do modo Insert |
| `<C-s>` | n,i | Salvar arquivo |
| `<C-q>` | n,i | Salvar e sair |
| `<C-h/j/k/l>` | n | Navegar entre splits |
| `+` / `-` | n | Incrementar/decrementar numero |

## Leader Shortcuts

### Arquivos e Buffers

| Atalho | Descricao |
|--------|-----------|
| `<leader>w` | Salvar arquivo |
| `<leader>h` | Limpar busca (nohlsearch) |
| `<leader>ba` | Fechar todos os buffers |
| `<leader>bd` | Fechar buffer atual |
| `<leader>bu` | Reabrir ultimo buffer |
| `<Tab>` | Proximo buffer |
| `<S-Tab>` | Buffer anterior |
| `<leader><tab>` | Alternar ultimo buffer |

### Busca (Snacks Picker)

| Atalho | Descricao |
|--------|-----------|
| `<leader>ff` | Find files |
| `<leader>fg` | Git files |
| `<leader>fb` | Buffers |
| `<leader>fc` | Find config file |
| `<leader>fp` | Projects |
| `<leader>fr` | Recent files |
| `<leader><space>` | Buffers |
| `<leader>,` | Smart find |
| `<leader>/` | Grep |
| `<leader>:` | Command history |
| `<leader>ht` | Colorschemes |

### Grep e Texto

| Atalho | Descricao |
|--------|-----------|
| `<leader>sg` | Grep (live) |
| `<leader>sb` | Buffer lines |
| `<leader>sB` | Grep open buffers |
| `<leader>sw` | Grep word under cursor |
| `<leader>fc` | Fuzzy current buffer (Telescope) |
| `<leader>fo` | Oldfiles (Telescope) |

### LSP e Diagnostics

| Atalho | Descricao |
|--------|-----------|
| `gd` | Ir para definicao |
| `gD` | Ir para declaracao |
| `gr` | Referencias |
| `gI` | Implementacoes |
| `gy` | Type definition |
| `K` | Hover |
| `<leader>rn` | Renomear |
| `<leader>ca` | Code action |
| `gl` | Diagnostic float |
| `<leader>dt` | Toggle diagnostics |
| `<leader>f` | Format file (conform) |

### Git

| Atalho | Descricao |
|--------|-----------|
| `<leader>gg` | LazyGit |
| `<leader>gb` | Git branches |
| `<leader>gl` | Git log |
| `<leader>gL` | Git log line |
| `<leader>gs` | Git status |
| `<leader>gS` | Git stash |
| `<leader>gd` | Git diff (hunks) |
| `<leader>gf` | Git log file |

### Visual / Wrap

| Atalho | Modo | Descricao |
|--------|------|-----------|
| `<leader>wp` | v | Wrap parenteses `( )` |
| `<leader>wq` | v | Wrap aspas simples `' '` |
| `<leader>wQ` | v | Wrap aspas duplas `" "` |
| `<leader>ws` | v | Wrap colchetes `[ ]` |
| `<leader>wc` | v | Wrap chaves `{ }` |
| `<leader>wb` | v | Wrap backtick `` ` `` |
| `<leader>wh` | v | Wrap HTML `< >` |
| `<leader>ww` | n | Toggle softwrap |
| `<leader>ss` | n | Toggle spell check |

## Plugins

### Neo-tree (Explorer)

| Atalho | Descricao |
|--------|-----------|
| `<leader>e` | Toggle Neo-tree |

### Telescope (fallback)

| Atalho | Descricao |
|--------|-----------|
| `<leader>ff` | Find files |
| `<leader>fg` | Live grep |
| `<leader>fb` | Buffers |
| `<leader>fh` | Help tags |
| `<leader>fo` | Oldfiles |
| `<leader>fc` | Fuzzy current buffer |
| `<leader>fr` | Resume |
| `<leader>fs` | Document symbols |

### LazyGit

| Atalho | Descricao |
|--------|-----------|
| `<leader>gg` | Abrir LazyGit |

### Neotest

| Atalho | Descricao |
|--------|-----------|
| `<leader>tt` | Rodar teste mais proximo |
| `<leader>tf` | Rodar testes do arquivo |
| `<leader>ts` | Toggle resumo de testes |

### Quick Todo

| Atalho | Descricao |
|--------|-----------|
| `<leader>qt` | Abrir lista de tarefas |
| `:QuickTodo` | Comando |

### Doing (task na statusline)

| Atalho | Descricao |
|--------|-----------|
| `<leader>da` | Adicionar tarefa |
| `<leader>de` | Editar tarefa |
| `<leader>dn` | Marcar como done |
| `<leader>dt` | Toggle conclusao |

### Dooing (task manager)

| Atalho | Descricao |
|--------|-----------|
| `<leader>td` | Abrir/fechar gerenciador |
| `:Dooing` | Comando |

### Timerly (Pomodoro)

| Atalho | Descricao |
|--------|-----------|
| `:Timer` | Abrir timer (esconde UI) |
| `:TimerlyToggle` | Comando direto |

### Todo Comments

| Atalho | Descricao |
|--------|-----------|
| `<leader>td` | Lista de todos (Telescope) |

### OpenCode (AI)

| Atalho | Modo | Descricao |
|--------|------|-----------|
| `<C-a>` | n,x | Perguntar ao opencode |
| `<C-x>` | n,x | Selecionar acao |
| `<C-.>` | n,t | Toggle painel |
| `go` | n,x | Adicionar range |
| `goo` | n | Adicionar linha |
| `<S-C-u>` | n | Scroll up |
| `<S-C-d>` | n | Scroll down |

### AI Completion (inline)

| Atalho | Modo | Descricao |
|--------|------|-----------|
| `<C-a>` | i | Supermaven: aceitar sugestao |
| `<C-q>` | i | Supermaven: aceitar palavra |
| `<C-x>` | i | Supermaven: limpar sugestao |

Fallbacks (desativados por padrao, configurar em `lua/plugins/completion.lua`):
- Copilot inline nativo (Neovim 0.12+ + `copilot-language-server`): setar `servers.copilot.enabled = true`; aceita com `<M-l>`.
- minuet-ai.nvim: setar `enabled = true`, escolher provider (Gemini/Ollama/OpenAI) e `api_key` env.

### KNAP (Markdown Preview)

| Atalho | Descricao |
|--------|-----------|
| `<leader>kp` | Toggle preview |
| `<leader>kj` | Pular para preview |

### DBee (Database)

| Atalho | Descricao |
|--------|-----------|
| `<leader>db` | Toggle DBee |
| `:DBeeToggle` | Comando |

### Oil (File manager)

| Atalho | Descricao |
|--------|-----------|
| `-` | Abrir diretorio pai |

### Which-key

| Atalho | Descricao |
|--------|-----------|
| `<leader>?` | Mostrar keymaps do buffer |

### Session

| Comando | Descricao |
|---------|-----------|
| `:SessionSave` | Salvar sessao |
| `:SessionRestore` | Restaurar sessao |
| `:SessionDelete` | Deletar sessao |

## Notificacoes

```
vim.notify() -> Noice (routes + UI) -> nvim-notify (renders)
LspProgress  -> fidget (spinner) + snacks.notifier (popup)
vim.ui.select / vim.ui.input -> Snacks
```

## Comandos uteis

| Comando | Descricao |
|---------|-----------|
| `:w` | Salvar |
| `:q` | Sair |
| `:wq` | Salvar e sair |
| `:qa` | Sair todos |
| `:bdelete` | Fechar buffer |
| `:CloseAllBuffers` | Fechar todos buffers |
| `:ReloadConfig` | Recarregar config |
| `:Notify <msg> [level] [timeout]` | Testar notificacao |
| `:CountWords` | Contar palavras no buffer |
| `:WrapIn <left> [right]` | Envolver selecao com caracteres |
| `:checkhealth` | Verificar status do sistema |
| `:Lazy` | Gerenciar plugins |
| `:Mason` | Gerenciar LSP/formatters |
| `:Telescope` | Buscas |
| `:Neotree` | Explorador de arquivos |
| `:LazyGit` | Git GUI |
| `:TodoTelescope` | Lista todos |
| `:QuickTodo` | Lista de tarefas |
| `:Dooing` | Gerenciador de tarefas |
| `:Timer` | Pomodoro |
| `:TimerlyToggle` | Alternar timer |
| `:DBeeToggle` | Database browser |

## Estrutura

```
~/.config/nvim/
|-- init.lua
|-- lazyvim.json
|-- lazy-lock.json
|-- stylua.toml
|-- README.md
|-- ATALHOS.md
|-- spell/              # Dicionarios (pt_BR, pt, en_US, en)
|-- config_files/       # Configs externas (stylua, prettier)
`-- lua/
    |-- config/
    |   |-- init.lua    # Bootstrap
    |   |-- lazy.lua    # Lazy.nvim setup
    |   |-- options.lua # Editor options
    |   |-- keymaps.lua # Keymaps custom
    |   |-- lsp.lua     # LSP config
    |   |-- theme.lua   # Theme overrides
    |   `-- utils.lua   # Utility functions
    `-- plugins/        # Plugin configs (one per file)
```

## Spell Check

Idiomas: `pt_br`, `pt`, `en_us`, `en`
Toggle: `<leader>ss`
