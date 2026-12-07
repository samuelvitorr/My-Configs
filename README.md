# My Configs

Repositorio de configuracoes pessoais separado por plataforma. Configuracoes portaveis ficam em `shared/`; configs e scripts especificos de sistema ficam em `windows/` e `linux/`.

## Estrutura resumida

```text
.
|-- windows/
|   |-- configs/    # PowerShell, Windows Terminal, winget
|   `-- scripts/    # backup, migracao e instalacao de fonts
|-- linux/
|   |-- configs/    # Fish, Tmux, Neofetch, zathura
|   `-- scripts/    # instalador de plugins JetBrains
|-- shared/
|   `-- configs/    # Nvim, VSCode, JetBrains, Git, SSH, OpenCode, fonts, etc.
`-- docs/           # guias e imagens
```

## Neovim (destaque)

- Base: LazyVim. AI inline: **Supermaven** (ativo).
- Fallbacks (desativados, prontos em `lua/plugins/completion.lua`): Copilot inline nativo (Neovim 0.12+ + `copilot-language-server`, cota free limitada) e `minuet-ai.nvim` (Gemini/Ollama/OpenAI).
- Completion: `blink.cmp` (stack `nvim-cmp` desativado).
- Atalhos: `shared/configs/Nvim/ATALHOS.md`.

## Uso rapido

### Windows

```powershell
.\windows\scripts\backup-current-pc.ps1
.\windows\scripts\backup-private.ps1
.\windows\scripts\restore-private.ps1
.\windows\scripts\migrate-to-new-pc.ps1
.\windows\scripts\install-fonts.ps1
```

### Linux/WSL

Nao ha script de migracao automatica. Use symlinks ou copie os arquivos conforme [docs/linux.md](docs/linux.md).

```bash
./linux/scripts/install-jetbrains-plugins.sh pycharm
./linux/scripts/install-jetbrains-plugins.sh idea
```

## Documentacao

- [Estrutura e convencoes](docs/estrutura.md)
- [Windows: backup e restauracao](docs/windows.md)
- [Linux/WSL: aplicacao das configs](docs/linux.md)

## Seguranca

Nenhuma credencial deve ser versionada. `.gitignore` bloqueia `.env`, chaves privadas SSH e `service.json`. Se o repo ja foi publicado com credenciais, rotacione e limpe o historico.

Chaves, tokens e credenciais ficam em um pacote separado, criptografado com AES-256:

```powershell
.\windows\scripts\backup-private.ps1
.\windows\scripts\restore-private.ps1 -Archive "D:\...\My-Configs-private-....tar.gz.enc"
```

Guarde o `.enc` fora do repo, com copia em pendrive/nuvem. A senha nao e salva.

## Screenshots

Linux:

![Linux](docs/assets/Images/2025-10-17_18-45-07.png)

Windows:

![Windows](docs/assets/Images/2025-01-14_22-42.png)

WSL:

![WSL](docs/assets/Images/2025-01-14_22-57.png)
