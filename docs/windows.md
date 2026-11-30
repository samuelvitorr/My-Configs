# Windows: backup e restauração

Scripts ficam em `windows/scripts/`. Execute os comandos abaixo na raiz do repo.

## Backup do PC atual

```powershell
.\windows\scripts\backup-current-pc.ps1
```

O script salva:

- `shared/configs/`: Nvim, VSCode, PyCharm, IntelliJ, OpenCode, starship, Git, SSH, Fonts e Other-configs.
- `windows/configs/`: PowerShell, Windows Terminal e `winget-packages.json`.

Depois: `git add`, `git commit` e `git push`.

## Restauração em novo PC

```powershell
.\windows\scripts\migrate-to-new-pc.ps1
```

Use PowerShell como Administrador para winget e fonts. O script instala pacotes, restaura configs, instala extensões do VSCode, módulos PowerShell, OpenCode, SSH e fonts, e prepara a pasta `C:\MigraVPS`.

## Instalar fonts separadamente

```powershell
.\windows\scripts\install-fonts.ps1
```

As fonts vêm de `shared/configs/Fonts/`.

## Atenção

O backup de SSH copia chaves privadas para o repo local por padrão. `.gitignore` impede versionar essas chaves, mas o ideal é remover chaves privadas do repo e guardá-las em cofre próprio. Antes de publicar, confirme que não há credenciais locais e rotacione qualquer segredo vazado em histórico antigo.
