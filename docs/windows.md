# Windows: backup e restauracao

Scripts ficam em `windows/scripts/`. Execute os comandos abaixo na raiz do repo.

## Backup do PC atual

```powershell
.\windows\scripts\backup-current-pc.ps1
```

O script salva:

- `shared/configs/`: Nvim, VSCode, PyCharm, IntelliJ, OpenCode, starship, Git, SSH, Fonts e Other-configs.
- `windows/configs/`: PowerShell, Windows Terminal e `winget-packages.json`.

Depois: `git add`, `git commit` e `git push`.

## Backup privado criptografado (chaves e credenciais)

O backup normal ignora segredos. Rode tambem:

```powershell
.\windows\scripts\backup-private.ps1
```

Ele junta `.ssh`, `.config/opencode` (incluindo `service.json`), `auth.json` do OpenCode, `.gitconfig`, GitHub CLI, Docker, Claude, Gemini e outros arquivos sensiveis quando existirem. Gera `%USERPROFILE%\Backups\My-Configs\My-Configs-private-<data>.tar.gz.enc` com AES-256 e senha.

Copie o `.enc` para pendrive/nuvem. Nao commite. A senha nao fica salva em lugar nenhum.

No PC novo, depois de clonar o repo:

```powershell
.\windows\scripts\restore-private.ps1 -Archive "D:\...\My-Configs-private-....tar.gz.enc"
.\windows\scripts\migrate-to-new-pc.ps1
```

O Windows Credential Manager nao exporta senha de forma confiavel. Reautentique manualmente: GitHub/GCM, `gh`, `ghcr.io`/Docker, Gemini API key, dominio MDGeo/dashboard, Google DriveFS, Microsoft/Lenovo SSO, Claude, JetBrains/VSCode e gerenciador de senhas/2FA.

## Restauracao em novo PC

```powershell
.\windows\scripts\migrate-to-new-pc.ps1
```

Use PowerShell como Administrador para winget e fonts. O script instala pacotes, restaura configs, instala extensoes do VSCode, modulos PowerShell, OpenCode, SSH e fonts, e prepara a pasta `C:\MigraVPS`.

## Instalar fonts separadamente

```powershell
.\windows\scripts\install-fonts.ps1
```

As fonts vem de `shared/configs/Fonts/`.

## Neovim (nota)

- Config: `shared/configs/Nvim` (LazyVim). Atalhos em `shared/configs/Nvim/ATALHOS.md`.
- AI inline: Supermaven ativo; fallbacks desativados (Copilot nativo nvim 0.12+ / minuet-ai) em `lua/plugins/completion.lua`.
- Completion: `blink.cmp`. Apos sync no novo PC: abrir nvim e rodar `:Lazy sync`.

## Atencao

O backup de SSH copia chaves privadas para o repo local por padrao. `.gitignore` impede versionar essas chaves, mas o ideal e remover chaves privadas do repo e guarda-las em cofre proprio. Antes de publicar, confirme que nao ha credenciais locais e rotacione qualquer segredo vazado em historico antigo.
