# My Configs

Repositório de configurações pessoais separado por plataforma. Configurações portáveis ficam em `shared/`; configs e scripts específicos de sistema ficam em `windows/` e `linux/`.

## Estrutura resumida

```text
.
├── windows/
│   ├── configs/    # PowerShell, Windows Terminal, winget
│   └── scripts/    # backup, migração e instalação de fonts
├── linux/
│   ├── configs/    # Fish, Tmux, Neofetch, zathura
│   └── scripts/    # instalador de plugins JetBrains
├── shared/
│   └── configs/    # Nvim, VSCode, JetBrains, Git, SSH, OpenCode, fonts, etc.
└── docs/           # guias e imagens
```

## Uso rápido

### Windows

```powershell
.\windows\scripts\backup-current-pc.ps1
.\windows\scripts\migrate-to-new-pc.ps1
.\windows\scripts\install-fonts.ps1
```

### Linux/WSL

Não há script de migração automática. Use symlinks ou copie os arquivos conforme [docs/linux.md](docs/linux.md).

```bash
./linux/scripts/install-jetbrains-plugins.sh pycharm
./linux/scripts/install-jetbrains-plugins.sh idea
```

## Documentação

- [Estrutura e convenções](docs/estrutura.md)
- [Windows: backup e restauração](docs/windows.md)
- [Linux/WSL: aplicação das configs](docs/linux.md)

## Segurança

Nenhuma credencial deve ser versionada. `.gitignore` bloqueia `.env`, chaves privadas SSH e `service.json`. Se o repo já foi publicado com credenciais, rotacione e limpe o histórico.

## Screenshots

Linux:

![Linux](docs/assets/Images/2025-10-17_18-45-07.png)

Windows:

![Windows](docs/assets/Images/2025-01-14_22-42.png)

WSL:

![WSL](docs/assets/Images/2025-01-14_22-57.png)
