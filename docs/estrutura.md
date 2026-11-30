# Estrutura e convenções

## Princípio

- `windows/configs/`: configs que só fazem sentido no Windows.
- `windows/scripts/`: scripts `.ps1` executados no Windows.
- `linux/configs/`: configs de Linux/WSL.
- `linux/scripts/`: scripts `.sh` executados em Linux/WSL.
- `shared/configs/`: configs portáveis, usadas em mais de um sistema.
- `docs/`: documentação e imagens usadas no README.

Não crie arquivos de config soltos na raiz. Novos itens entram em `windows/`, `linux/` ou `shared/` conforme o escopo real de uso.

## Árvore

```text
.
├── README.md
├── .gitignore
├── windows/
│   ├── configs/
│   │   ├── PowerShell/
│   │   ├── WindowsTerminal/
│   │   └── winget-packages.json
│   └── scripts/
│       ├── backup-current-pc.ps1
│       ├── install-fonts.ps1
│       └── migrate-to-new-pc.ps1
├── linux/
│   ├── configs/
│   │   ├── Fish/
│   │   ├── Neofetch/
│   │   ├── Tmux/
│   │   └── zathura/
│   └── scripts/
│       └── install-jetbrains-plugins.sh
├── shared/
│   └── configs/
│       ├── Fonts/
│       ├── Git/
│       ├── IntelliJ/
│       ├── Kitty/
│       ├── Nvim/
│       ├── Opencode/
│       ├── Other-configs/
│       ├── PyCharm/
│       ├── SSH/
│       ├── VScode/
│       ├── fastfetch/
│       ├── spicetify/
│       └── starship/
└── docs/
    ├── assets/Images/
    ├── estrutura.md
    ├── linux.md
    └── windows.md
```

## Classificação

| Config | Escopo | Motivo |
| --- | --- | --- |
| PowerShell, Windows Terminal, winget | Windows | Caminhos e comandos exclusivos do Windows |
| Fish, Tmux, Neofetch, zathura | Linux/WSL | Shell e ferramentas Unix |
| Nvim, VSCode, JetBrains, OpenCode, Git, SSH, starship, Kitty, fonts | Compartilhado | Usados nos dois ambientes, com ajustes locais quando necessário |

## Scripts

Scripts usam caminhos relativos ao próprio arquivo. A raiz do repo é descoberta com `$PSScriptRoot` ou `BASH_SOURCE`, não com diretório atual. Isso permite executar de qualquer pasta.

## Convenções

- Nomes de pastas seguem o nome oficial da ferramenta.
- Cada ferramenta mantém sua estrutura original para facilitar backup/restauração.
- Secrets, `.env`, chaves privadas e `service.json` não devem ser versionados.
- Documentação nova entra em `docs/`; links no README devem ser relativos.
