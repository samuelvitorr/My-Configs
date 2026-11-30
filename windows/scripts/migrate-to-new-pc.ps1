# migrate-to-new-pc.ps1
# Restaura todas as configs no novo PC
# Uso: .\windows\scripts\migrate-to-new-pc.ps1
#
# PRÉ-REQUISITOS:
# 1. Clonar repo My-Configs-main
# 2. Preferencialmente rodar como Admin (para instalar fonts e pacotes winget do sistema)

$ErrorActionPreference = "Continue"
$Backup = Split-Path (Split-Path $PSScriptRoot -Parent) -Parent
$Shared = Join-Path $Backup "shared\configs"
$Windows = Join-Path $Backup "windows\configs"
$Scripts = Join-Path $Backup "windows\scripts"

Write-Host "🚀 Iniciando migração de configs..." -ForegroundColor Cyan
Write-Host "📁 Repo: $Backup" -ForegroundColor DarkGray

# Checagem de elevação
$isAdmin = ([Security.Principal.WindowsPrincipal][Security.Principal.WindowsIdentity]::GetCurrent()).IsInRole([Security.Principal.WindowsBuiltInRole]::Administrator)
if (-not $isAdmin) {
    Write-Host "⚠️  Aviso: Não está rodando como Administrador. Algumas fontes e pacotes winget podem requerer permissão elevada." -ForegroundColor Yellow
}

# ============================================================
# 1. WINGET PACKAGES
# ============================================================
Write-Host "`n📦 [1/11] Instalando pacotes winget..." -ForegroundColor Yellow
$WingetFile = Join-Path $Windows "winget-packages.json"
if (Test-Path $WingetFile) {
    if (Get-Command winget -ErrorAction SilentlyContinue) {
        winget import -i $WingetFile --accept-package-agreements --accept-source-agreements
        Write-Host "  ✅ Pacotes winget instalados" -ForegroundColor Green
    } else {
        Write-Host "  ⚠️  winget não disponível no PATH" -ForegroundColor Yellow
    }
} else {
    Write-Host "  ⚠️  winget-packages.json não encontrado" -ForegroundColor Yellow
}

# Atualizar PATH da sessão atual pós-winget
$env:PATH = [System.Environment]::GetEnvironmentVariable("Path", "Machine") + ";" + [System.Environment]::GetEnvironmentVariable("Path", "User")

# ============================================================
# 2. NEOVIM
# ============================================================
Write-Host "`n📝 [2/11] Configurando Neovim..." -ForegroundColor Yellow
$NvimDest = "$env:LOCALAPPDATA\nvim"
$NvimBackup = Join-Path $Shared "Nvim"

if (Test-Path $NvimBackup) {
    New-Item -ItemType Directory -Path $NvimDest -Force | Out-Null
    Copy-Item "$NvimBackup\*" $NvimDest -Recurse -Force
    Write-Host "  ✅ Neovim configs copiadas" -ForegroundColor Green
    Write-Host "  ⚠️  Execute :Lazy sync no Neovim para instalar plugins" -ForegroundColor Yellow
}

# ============================================================
# 3. VSCODE
# ============================================================
Write-Host "`n💻 [3/11] Configurando VSCode..." -ForegroundColor Yellow
$VSCodeDest = "$env:APPDATA\Code\User"
$VSCodeBackup = Join-Path $Shared "VScode"

if (Test-Path $VSCodeBackup) {
    New-Item -ItemType Directory -Path $VSCodeDest -Force | Out-Null

    if (Test-Path "$VSCodeBackup\settings.json") {
        Copy-Item "$VSCodeBackup\settings.json" $VSCodeDest -Force
    }
    if (Test-Path "$VSCodeBackup\keybindings.json") {
        Copy-Item "$VSCodeBackup\keybindings.json" $VSCodeDest -Force
    }
    if (Test-Path "$VSCodeBackup\snippets") {
        Copy-Item "$VSCodeBackup\snippets" $VSCodeDest -Recurse -Force
    }

    # Resolver comando code
    $CodeCmd = Get-Command code -ErrorAction SilentlyContinue | Select-Object -ExpandProperty Source
    if (-not $CodeCmd) {
        $PossiblePaths = @(
            "$env:LOCALAPPDATA\Programs\Microsoft VS Code\bin\code.cmd",
            "$env:ProgramFiles\Microsoft VS Code\bin\code.cmd"
        )
        foreach ($p in $PossiblePaths) {
            if (Test-Path $p) {
                $CodeCmd = $p
                break
            }
        }
    }

    $ExtensionsFile = Join-Path $VSCodeBackup "extensions.txt"
    if (Test-Path $ExtensionsFile) {
        if ($CodeCmd) {
            Get-Content $ExtensionsFile | ForEach-Object {
                $ext = $_.Trim()
                if ($ext -and -not $ext.StartsWith("#")) {
                    Write-Host "  📦 Instalando extensão: $ext"
                    & $CodeCmd --install-extension $ext 2>$null
                }
            }
        } else {
            Write-Host "  ⚠️  VSCode CLI ('code') não encontrado para instalar extensões automaticamente" -ForegroundColor Yellow
        }
    }
    Write-Host "  ✅ VSCode configurado" -ForegroundColor Green
}

# ============================================================
# 4. JETBRAINS (PYCHARM & INTELLIJ)
# ============================================================
Write-Host "`n🐍 [4/11] Configurando JetBrains..." -ForegroundColor Yellow
$JetBrainsDir = "$env:APPDATA\JetBrains"
New-Item -ItemType Directory -Path $JetBrainsDir -Force | Out-Null

# PyCharm
$PyCharmBackup = Join-Path $Shared "PyCharm"
if (Test-Path $PyCharmBackup) {
    $ExistingPyCharm = Get-ChildItem $JetBrainsDir -Directory -ErrorAction SilentlyContinue |
        Where-Object { $_.Name -like "PyCharm*" } |
        Sort-Object LastWriteTime -Descending |
        Select-Object -First 1

    $PyCharmDest = if ($ExistingPyCharm) { $ExistingPyCharm.FullName } else { "$JetBrainsDir\PyCharm2026.2" }
    New-Item -ItemType Directory -Path "$PyCharmDest\options" -Force | Out-Null

    if (Test-Path "$PyCharmBackup\options") {
        Copy-Item "$PyCharmBackup\options\*" "$PyCharmDest\options\" -Recurse -Force
    }
    if (Test-Path "$PyCharmBackup\plugins.txt") {
        Copy-Item "$PyCharmBackup\plugins.txt" $PyCharmDest -Force
    }
    Write-Host "  ✅ PyCharm configs copiadas ($([System.IO.Path]::GetFileName($PyCharmDest)))" -ForegroundColor Green
}

# IntelliJ (Modular: só restaura se instalado ou solicitado)
$IdeaBackup = Join-Path $Shared "IntelliJ"
if (Test-Path $IdeaBackup) {
    $ExistingIdea = Get-ChildItem $JetBrainsDir -Directory -ErrorAction SilentlyContinue |
        Where-Object { $_.Name -like "Idea*" -or $_.Name -like "IntelliJ*" } |
        Sort-Object LastWriteTime -Descending |
        Select-Object -First 1

    if ($ExistingIdea) {
        $IdeaDest = $ExistingIdea.FullName
        New-Item -ItemType Directory -Path "$IdeaDest\options" -Force | Out-Null

        if (Test-Path "$IdeaBackup\options") {
            Copy-Item "$IdeaBackup\options\*" "$IdeaDest\options\" -Recurse -Force
        }
        if (Test-Path "$IdeaBackup\plugins.txt") {
            Copy-Item "$IdeaBackup\plugins.txt" $IdeaDest -Force
        }
        Write-Host "  ✅ IntelliJ configs copiadas ($($ExistingIdea.Name))" -ForegroundColor Green
    } else {
        Write-Host "  ⏭️  IntelliJ não instalado nesta máquina (pulando restauração)" -ForegroundColor DarkGray
    }
}

# ============================================================
# 5. OPENCODE
# ============================================================
Write-Host "`n🤖 [5/11] Configurando OpenCode..." -ForegroundColor Yellow
$OpenCodeDest = "$env:USERPROFILE\.config\opencode"
$OpenCodeBackup = Join-Path $Shared "Opencode"

if (Test-Path $OpenCodeBackup) {
    New-Item -ItemType Directory -Path $OpenCodeDest -Force | Out-Null
    Robocopy $OpenCodeBackup $OpenCodeDest /E /XD node_modules .git /NFL /NDL /NJH /NJS /NC /NS /NP | Out-Null

    if (Test-Path "$OpenCodeDest\package.json") {
        if (Get-Command npm -ErrorAction SilentlyContinue) {
            Write-Host "  📦 Instalando plugins OpenCode (npm install)..."
            Push-Location $OpenCodeDest
            npm install --silent 2>$null
            Pop-Location
        }
    }
    Write-Host "  ✅ OpenCode configs copiadas e plugins instalados" -ForegroundColor Green
}

# ============================================================
# 6. WINDOWS TERMINAL
# ============================================================
Write-Host "`n🖥️  [6/11] Configurando Windows Terminal..." -ForegroundColor Yellow
$WTDest = "$env:LOCALAPPDATA\Packages\Microsoft.WindowsTerminal_8wekyb3d8bbwe\LocalState"
$WTBackup = Join-Path $Windows "WindowsTerminal\settings.json"

if (Test-Path $WTBackup) {
    New-Item -ItemType Directory -Path $WTDest -Force | Out-Null
    Copy-Item $WTBackup $WTDest -Force
    Write-Host "  ✅ Windows Terminal configurado" -ForegroundColor Green
}

# ============================================================
# 7. POWERSHELL
# ============================================================
Write-Host "`n⚡ [7/11] Configurando PowerShell..." -ForegroundColor Yellow
$PSDest = "$env:USERPROFILE\Documents\PowerShell"
New-Item -ItemType Directory -Path $PSDest -Force | Out-Null

$PSProfileSrc = Join-Path $Windows "PowerShell\Microsoft.PowerShell_profile.ps1"
if (Test-Path $PSProfileSrc) { Copy-Item $PSProfileSrc $PSDest -Force }

$PSConfigSrc = Join-Path $Windows "PowerShell\powershell.config.json"
if (Test-Path $PSConfigSrc) { Copy-Item $PSConfigSrc $PSDest -Force }

# Instalar módulos PowerShell
Write-Host "  📦 Instalando módulos PowerShell (Terminal-Icons, CompletionPredictor, PSFzf)..."
@("Terminal-Icons", "CompletionPredictor", "PSFzf") | ForEach-Object {
    Install-Module -Name $_ -Force -Scope CurrentUser -AllowClobber -ErrorAction SilentlyContinue
}
Write-Host "  ✅ PowerShell configurado" -ForegroundColor Green

# ============================================================
# 8. STARSHIP
# ============================================================
Write-Host "`n⭐ [8/11] Configurando Starship..." -ForegroundColor Yellow
$StarshipDest = "$env:USERPROFILE\.config"
$StarshipBackup = Join-Path $Shared "starship\starship.toml"

if (Test-Path $StarshipBackup) {
    New-Item -ItemType Directory -Path $StarshipDest -Force | Out-Null
    Copy-Item $StarshipBackup $StarshipDest -Force
    Write-Host "  ✅ Starship configurado" -ForegroundColor Green
}

# ============================================================
# 9. GIT CONFIG
# ============================================================
Write-Host "`n🔧 [9/11] Configurando Git..." -ForegroundColor Yellow
$GitBackup = Join-Path $Shared "Git\.gitconfig"

if (Test-Path $GitBackup) {
    Copy-Item $GitBackup "$env:USERPROFILE\.gitconfig" -Force
    Write-Host "  ✅ Git configurado (.gitconfig)" -ForegroundColor Green
}

# ============================================================
# 10. SSH
# ============================================================
Write-Host "`n🔑 [10/11] Configurando SSH..." -ForegroundColor Yellow
$SSHDest = "$env:USERPROFILE\.ssh"
$SSHBackup = Join-Path $Shared "SSH"

if (Test-Path $SSHBackup) {
    New-Item -ItemType Directory -Path $SSHDest -Force | Out-Null

    if (Test-Path "$SSHBackup\config") { Copy-Item "$SSHBackup\config" $SSHDest -Force }
    if (Test-Path "$SSHBackup\known_hosts") { Copy-Item "$SSHBackup\known_hosts" $SSHDest -Force }
    if (Test-Path "$SSHBackup\known_hosts.old") { Copy-Item "$SSHBackup\known_hosts.old" $SSHDest -Force }
    Get-ChildItem "$SSHBackup\*.pub" -ErrorAction SilentlyContinue | ForEach-Object {
        Copy-Item $_.FullName $SSHDest -Force
    }
    Get-ChildItem $SSHBackup -File -ErrorAction SilentlyContinue | Where-Object {
        $_.Name -notmatch '\.pub$' -and $_.Name -ne 'config' -and $_.Name -ne 'known_hosts' -and $_.Name -ne 'known_hosts.old'
    } | ForEach-Object {
        Copy-Item $_.FullName $SSHDest -Force
    }

    # Ajustar permissões/perfis e agent
    if (Get-Command icacls -ErrorAction SilentlyContinue) {
        icacls $SSHDest /inheritance:r /grant:r "$($env:USERNAME):(F)" /T 2>$null | Out-Null
    }
    Get-ChildItem $SSHDest -File -ErrorAction SilentlyContinue | ForEach-Object {
        if (Get-Command icacls -ErrorAction SilentlyContinue) {
            if ($_.Name -match '\.pub$') {
                icacls $_.FullName /inheritance:r /grant:r "$($env:USERNAME):(R)" 2>$null | Out-Null
            } else {
                icacls $_.FullName /inheritance:r /grant:r "$($env:USERNAME):(F)" 2>$null | Out-Null
            }
        }
    }

    if (Get-Command ssh-add -ErrorAction SilentlyContinue) {
        Get-ChildItem $SSHDest -File -ErrorAction SilentlyContinue | Where-Object {
            $_.Name -notmatch '\.pub$' -and $_.Name -ne 'config' -and $_.Name -ne 'known_hosts' -and $_.Name -ne 'known_hosts.old' -and $_.Name -ne 'authorized_keys'
        } | ForEach-Object {
            ssh-add $_.FullName 2>$null | Out-Null
        }
    }

    Write-Host "  ✅ SSH configurado (config, known_hosts, *.pub e chaves privadas)" -ForegroundColor Green
}

# ============================================================
# 11. FONTS & OUTROS
# ============================================================
Write-Host "`n🔤 [11/12] Instalando Fonts e configs extras..." -ForegroundColor Yellow
$InstallFonts = Join-Path $Scripts "install-fonts.ps1"
if (Test-Path $InstallFonts) {
    & $InstallFonts
}

# Other configs
$OtherBackup = Join-Path $Shared "Other-configs"
if (Test-Path $OtherBackup) {
    $OtherDest = "$env:USERPROFILE\.config"
    @("cagent", "mole", "winmole") | ForEach-Object {
        $src = Join-Path $OtherBackup $_
        if (Test-Path $src) {
            Robocopy $src "$OtherDest\$_" /E /NFL /NDL /NJH /NJS /NC /NS /NP | Out-Null
        }
    }
    Write-Host "  ✅ Other configs copiadas" -ForegroundColor Green
}

# ============================================================
# 12. MIGRAÇÃO DA VPS DE PRODUÇÃO (192.168.1.118)
# ============================================================
Write-Host "`n🚚 [12/12] Preparando pull da VPS de produção..." -ForegroundColor Yellow
$VpsProd = "192.168.1.118"
$VpsUser = "guilherme"
$VpsKey  = Join-Path $SSHDest "id_ed25519_vps_mdgeo"
if (-not (Test-Path $VpsKey)) { $VpsKey = Join-Path $SSHDest "id_ed25519" }

# Garantir config SSH
$SshConfigPath = Join-Path $SSHDest "config"
if (-not (Test-Path $SshConfigPath)) { New-Item $SshConfigPath -ItemType File -Force | Out-Null }
$cfg = Get-Content $SshConfigPath -Raw
if ($cfg -notmatch "Host\s+mdgeo-vps") {
    $add = @"

Host mdgeo-vps
    HostName $VpsProd
    User $VpsUser
    IdentityFile ~/.ssh/id_ed25519_vps_mdgeo
    IdentitiesOnly yes
    ServerAliveInterval 30
    ServerAliveCountMax 3
"@
    Add-Content -Path $SshConfigPath -Value $add
    Write-Host "  ✅ SSH config atualizado (Host mdgeo-vps -> $VpsProd)" -ForegroundColor Green
} else {
    Write-Host "  ℹ️  Host mdgeo-vps já existe em ~/.ssh/config (verifique HostName se necessário)" -ForegroundColor DarkGray
}

# Testar conexão
if (Get-Command ssh -ErrorAction SilentlyContinue) {
    Write-Host "  🔍 Testando conexão com $VpsUser@$VpsProd..."
    ssh -i $VpsKey -o BatchMode=yes -o ConnectTimeout=10 "$VpsUser@$VpsProd" "echo OK" 2>$null | Out-Null
    if ($LASTEXITCODE -eq 0) {
        Write-Host "  ✅ Conexão com VPS OK (chave restaurada)" -ForegroundColor Green
        $ProdOk = $true
    } else {
        Write-Host "  ⚠️  Falha com chave restaurada. Configure a chave no host remoto e tente novamente." -ForegroundColor Yellow
        $ProdOk = $false
    }
}

# Preparar pastas locais para receber
$MigraRoot = "C:\MigraVPS"
New-Item -ItemType Directory -Path $MigraRoot -Force | Out-Null
New-Item -ItemType Directory -Path (Join-Path $MigraRoot "volumes") -Force | Out-Null
New-Item -ItemType Directory -Path (Join-Path $MigraRoot "projetos") -Force | Out-Null
New-Item -ItemType Directory -Path (Join-Path $MigraRoot "gateway") -Force | Out-Null
New-Item -ItemType Directory -Path (Join-Path $MigraRoot "envs") -Force | Out-Null

Write-Host "  📁 Pasta preparada: $MigraRoot" -ForegroundColor Green

# Instruções para rodar NA VPS antiga (192.168.1.118)
$VpsScript = Join-Path $MigraRoot "backup-vps-producao.ps1"
@'
# RODAR ESTE ARQUIVO NA VPS 192.168.1.118 (PowerShell)
# C:\Users\Guilherme\Documents\Projetos
$ErrorActionPreference="Continue"
$Base="C:\Users\Guilherme\Documents\Projetos"
$Dest="C:\MigraVPS"
New-Item -ItemType Directory -Path $Dest -Force | Out-Null
New-Item -ItemType Directory -Path "$Dest\volumes" -Force | Out-Null
New-Item -ItemType Directory -Path "$Dest\envs" -Force | Out-Null
Write-Host "Parando stacks SEM -v..." -ForegroundColor Yellow
docker stop $(docker ps -q) 2>$null
$cols = 'portal_pgdata','promptstore_pgdata','dashboardcronograma_pgdata','mdgeosistema_pgdata','hidropad_pgdata','n8n_postgres_data','n8n_n8n_data','n8n_n8n_2_data','n8n_n8n_3_data','n8n_n8n_4_data'
foreach($v in $cols){ docker run --rm -v ${v}:/data -v ${Dest}\volumes:/backup alpine tar czf /backup/$v.tgz -C /data . }
Get-ChildItem $Base -Directory | ForEach-Object {
  $e = Join-Path $_.FullName ".env"
  if(Test-Path $e){ Copy-Item $e (Join-Path "$Dest\envs" ("$($_.Name).env")) -Force }
}
if(Test-Path "$Base\gateway\.env"){ Copy-Item "$Base\gateway\.env" "$Dest\gateway.env" -Force }
if(Test-Path "$Base\gateway\dynamic.yml"){ Copy-Item "$Base\gateway\dynamic.yml" "$Dest\gateway-dynamic.yml" -Force }
Write-Host "Volumes + .env copiados para $Dest" -ForegroundColor Green
Write-Host "Agora copie $Dest inteiro para o novo PC via scp/robocopy pela LAN" -ForegroundColor Cyan
'@ | Out-File -FilePath $VpsScript -Encoding UTF8

Write-Host "  📝 Script gerado: $VpsScript" -ForegroundColor Green
Write-Host "     Rode esse arquivo NA VPS 192.168.1.118 (C:\MigraVPS)" -ForegroundColor Cyan

# ============================================================
# RESUMO
# ============================================================
Write-Host "`n═══════════════════════════════════════════════" -ForegroundColor Cyan
Write-Host "✅ MIGRAÇÃO DE CONFIGS CONCLUÍDA!" -ForegroundColor Green
Write-Host "═══════════════════════════════════════════════" -ForegroundColor Cyan
Write-Host ""
Write-Host "📋 PENDENTE (APENAS ISSO):" -ForegroundColor Yellow
Write-Host "  1. Rodar backup-vps-producao.ps1 NA VPS 192.168.1.118"
Write-Host "     (backup dos VOLUMES + .env + gateway vem DA VPS, NÃO desta máquina)"
Write-Host "  2. Copiar C:\MigraVPS da VPS 192.168.1.118 para este novo PC"
Write-Host "  3. Restaurar volumes em Docker (untar tgz) na nova VPS"
Write-Host "  4. Clonar os 7 repos do GitHub (ou copiar se quiser)"
Write-Host "  5. Enviar/copiar gateway/ e .env de cada projeto para seus repos"
Write-Host "  6. Subir stacks (deploy_projetos.ps1) e validar"
Write-Host ""
Write-Host "ℹ️  Projetos/bancos NÃO foram copiados daqui. Tudo vem de guilherme@192.168.1.118" -ForegroundColor Cyan
Write-Host "ℹ️  Reinicie o terminal. Abra Neovim :Lazy sync. Verifique ssh -T git@github.com" -ForegroundColor DarkGray
Write-Host ""
