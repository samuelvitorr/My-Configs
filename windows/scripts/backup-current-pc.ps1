# backup-current-pc.ps1
# Salva configs atuais no repo (rode no notebook ANTIGO/ATUAL)
# Uso: .\windows\scripts\backup-current-pc.ps1

$ErrorActionPreference = "Continue"
$Backup = Split-Path (Split-Path $PSScriptRoot -Parent) -Parent
$Shared = Join-Path $Backup "shared\configs"
$Windows = Join-Path $Backup "windows\configs"

Write-Host "💾 Iniciando backup de configs..." -ForegroundColor Cyan

# ============================================================
# NEOVIM
# ============================================================
Write-Host "`n📝 Backup Neovim..." -ForegroundColor Yellow
$NvimSrc = "$env:LOCALAPPDATA\nvim"
$NvimDest = Join-Path $Shared "Nvim"

if (Test-Path $NvimSrc) {
    New-Item -ItemType Directory -Path $NvimDest -Force | Out-Null

    # Arquivos principais
    @("init.lua", "lazyvim.json", "lazy-lock.json", "ATALHOS.md", "stylua.toml", ".neoconf.json") | ForEach-Object {
        $srcFile = Join-Path $NvimSrc $_
        if (Test-Path $srcFile) { Copy-Item $srcFile $NvimDest -Force }
    }

    # Pastas
    @("lua", "spell", "config_files") | ForEach-Object {
        $srcDir = Join-Path $NvimSrc $_
        if (Test-Path $srcDir) { Copy-Item $srcDir $NvimDest -Recurse -Force }
    }
    Write-Host "  ✅ Neovim" -ForegroundColor Green
} else {
    Write-Host "  ⏭️  Neovim não encontrado (mantendo configs existentes)" -ForegroundColor DarkGray
}

# ============================================================
# VSCODE
# ============================================================
Write-Host "`n💻 Backup VSCode..." -ForegroundColor Yellow
$VSCodeSrc = "$env:APPDATA\Code\User"
$VSCodeDest = Join-Path $Shared "VScode"

if (Test-Path $VSCodeSrc) {
    New-Item -ItemType Directory -Path $VSCodeDest -Force | Out-Null

    if (Test-Path "$VSCodeSrc\settings.json") {
        Copy-Item "$VSCodeSrc\settings.json" $VSCodeDest -Force
    }
    if (Test-Path "$VSCodeSrc\keybindings.json") {
        Copy-Item "$VSCodeSrc\keybindings.json" $VSCodeDest -Force
    }
    if (Test-Path "$VSCodeSrc\snippets") {
        Copy-Item "$VSCodeSrc\snippets" $VSCodeDest -Recurse -Force
    }

    if (Get-Command code -ErrorAction SilentlyContinue) {
        code --list-extensions | Out-File -FilePath "$VSCodeDest\extensions.txt" -Encoding utf8
    }
    Write-Host "  ✅ VSCode (settings, snippets, keybindings, extensions)" -ForegroundColor Green
} else {
    Write-Host "  ⏭️  VSCode não encontrado" -ForegroundColor DarkGray
}

# ============================================================
# JETBRAINS (PYCHARM & INTELLIJ)
# ============================================================
Write-Host "`n🐍 Backup JetBrains..." -ForegroundColor Yellow
$JetBrainsDir = "$env:APPDATA\JetBrains"

# PyCharm (Detecção dinâmica)
$PyCharmDir = Get-ChildItem $JetBrainsDir -Directory -ErrorAction SilentlyContinue |
    Where-Object { $_.Name -like "PyCharm*" } |
    Sort-Object LastWriteTime -Descending |
    Select-Object -First 1

if ($PyCharmDir) {
    $PyCharmDest = Join-Path $Shared "PyCharm"
    New-Item -ItemType Directory -Path "$PyCharmDest\options" -Force | Out-Null
    Remove-Item "$PyCharmDest\options\*" -Recurse -Force -ErrorAction SilentlyContinue

    if (Test-Path "$($PyCharmDir.FullName)\options") {
        Copy-Item "$($PyCharmDir.FullName)\options\*" "$PyCharmDest\options\" -Recurse -Force
    }
    if (Test-Path "$($PyCharmDir.FullName)\plugins.txt") {
        Copy-Item "$($PyCharmDir.FullName)\plugins.txt" $PyCharmDest -Force
    }
    Write-Host "  ✅ PyCharm detectado: $($PyCharmDir.Name)" -ForegroundColor Green
} else {
    Write-Host "  ⏭️  PyCharm não encontrado nesta máquina (mantendo repo intacto)" -ForegroundColor DarkGray
}

# IntelliJ (Detecção dinâmica)
$IdeaDir = Get-ChildItem $JetBrainsDir -Directory -ErrorAction SilentlyContinue |
    Where-Object { $_.Name -like "Idea*" -or $_.Name -like "IntelliJ*" } |
    Sort-Object LastWriteTime -Descending |
    Select-Object -First 1

if ($IdeaDir) {
    $IdeaDest = Join-Path $Shared "IntelliJ"
    New-Item -ItemType Directory -Path "$IdeaDest\options" -Force | Out-Null
    Remove-Item "$IdeaDest\options\*" -Recurse -Force -ErrorAction SilentlyContinue

    if (Test-Path "$($IdeaDir.FullName)\options") {
        Copy-Item "$($IdeaDir.FullName)\options\*" "$IdeaDest\options\" -Recurse -Force
    }
    if (Test-Path "$($IdeaDir.FullName)\plugins.txt") {
        Copy-Item "$($IdeaDir.FullName)\plugins.txt" $IdeaDest -Force
    }
    Write-Host "  ✅ IntelliJ detectado: $($IdeaDir.Name)" -ForegroundColor Green
} else {
    Write-Host "  ⏭️  IntelliJ não encontrado nesta máquina (mantendo repo intacto)" -ForegroundColor DarkGray
}

# ============================================================
# OPENCODE
# ============================================================
Write-Host "`n🤖 Backup OpenCode..." -ForegroundColor Yellow
$OpenCodeSrc = "$env:USERPROFILE\.config\opencode"
$OpenCodeDest = Join-Path $Shared "Opencode"

if (Test-Path $OpenCodeSrc) {
    New-Item -ItemType Directory -Path $OpenCodeDest -Force | Out-Null
    Robocopy $OpenCodeSrc $OpenCodeDest /E /XD node_modules .git /XF service.json .env .env.* /NFL /NDL /NJH /NJS /NC /NS /NP | Out-Null
    Write-Host "  ✅ OpenCode" -ForegroundColor Green
}

# ============================================================
# WINDOWS TERMINAL
# ============================================================
Write-Host "`n🖥️  Backup Windows Terminal..." -ForegroundColor Yellow
$WTSrc = "$env:LOCALAPPDATA\Packages\Microsoft.WindowsTerminal_8wekyb3d8bbwe\LocalState"
$WTDest = Join-Path $Windows "WindowsTerminal"

if (Test-Path "$WTSrc\settings.json") {
    New-Item -ItemType Directory -Path $WTDest -Force | Out-Null
    Copy-Item "$WTSrc\settings.json" $WTDest -Force
    Write-Host "  ✅ Windows Terminal" -ForegroundColor Green
}

# ============================================================
# POWERSHELL
# ============================================================
Write-Host "`n⚡ Backup PowerShell..." -ForegroundColor Yellow
$PSSrc = "$env:USERPROFILE\Documents\PowerShell"
$PSDest = Join-Path $Windows "PowerShell"

if (Test-Path $PSSrc) {
    New-Item -ItemType Directory -Path $PSDest -Force | Out-Null
    if (Test-Path "$PSSrc\Microsoft.PowerShell_profile.ps1") {
        Copy-Item "$PSSrc\Microsoft.PowerShell_profile.ps1" $PSDest -Force
    }
    if (Test-Path "$PSSrc\powershell.config.json") {
        Copy-Item "$PSSrc\powershell.config.json" $PSDest -Force
    }
    Write-Host "  ✅ PowerShell" -ForegroundColor Green
}

# ============================================================
# STARSHIP
# ============================================================
Write-Host "`n⭐ Backup Starship..." -ForegroundColor Yellow
$StarshipSrc = "$env:USERPROFILE\.config\starship.toml"
$StarshipDest = Join-Path $Shared "starship"

if (Test-Path $StarshipSrc) {
    New-Item -ItemType Directory -Path $StarshipDest -Force | Out-Null
    Copy-Item $StarshipSrc $StarshipDest -Force
    Write-Host "  ✅ Starship" -ForegroundColor Green
}

# ============================================================
# GIT CONFIG
# ============================================================
Write-Host "`n🔧 Backup Git..." -ForegroundColor Yellow
$GitConfigSrc = "$env:USERPROFILE\.gitconfig"
$GitDest = Join-Path $Shared "Git"

if (Test-Path $GitConfigSrc) {
    New-Item -ItemType Directory -Path $GitDest -Force | Out-Null
    Copy-Item $GitConfigSrc (Join-Path $GitDest ".gitconfig") -Force
    Write-Host "  ✅ Git (.gitconfig)" -ForegroundColor Green
}

# ============================================================
# SSH
# ============================================================
Write-Host "`n🔑 Backup SSH (config, known_hosts, chaves públicas e privadas)..." -ForegroundColor Yellow
$SSHSrc = "$env:USERPROFILE\.ssh"
$SSHDest = Join-Path $Shared "SSH"

if (Test-Path $SSHSrc) {
    New-Item -ItemType Directory -Path $SSHDest -Force | Out-Null

    if (Test-Path "$SSHSrc\config") {
        Copy-Item "$SSHSrc\config" $SSHDest -Force
    }
    if (Test-Path "$SSHSrc\known_hosts") {
        Copy-Item "$SSHSrc\known_hosts" $SSHDest -Force
    }
    if (Test-Path "$SSHSrc\known_hosts.old") {
        Copy-Item "$SSHSrc\known_hosts.old" $SSHDest -Force
    }

    Get-ChildItem "$SSHSrc\*.pub" -ErrorAction SilentlyContinue | ForEach-Object {
        Copy-Item $_.FullName $SSHDest -Force
    }

    # Copiar chaves privadas (sem extensão .pub). Incluir id_ed25519, id_rsa, etc.
    Get-ChildItem $SSHSrc -File -ErrorAction SilentlyContinue | Where-Object {
        $_.Name -notmatch '\.pub$' -and $_.Name -ne 'config' -and $_.Name -ne 'known_hosts' -and $_.Name -ne 'known_hosts.old' -and $_.Name -ne 'authorized_keys'
    } | ForEach-Object {
        Copy-Item $_.FullName $SSHDest -Force
    }

    Write-Host "  ✅ SSH (config, known_hosts, chaves *.pub e privadas)" -ForegroundColor Green
}

# ============================================================
# WINGET
# ============================================================
Write-Host "`n📦 Exportando pacotes winget..." -ForegroundColor Yellow
if (Get-Command winget -ErrorAction SilentlyContinue) {
    winget export -o (Join-Path $Windows "winget-packages.json") --accept-source-agreements | Out-Null
    Write-Host "  ✅ Winget packages" -ForegroundColor Green
}

# ============================================================
# OTHER CONFIGS
# ============================================================
Write-Host "`n📋 Backup configs adicionais..." -ForegroundColor Yellow
$OtherDest = Join-Path $Shared "Other-configs"

@("cagent", "mole", "winmole") | ForEach-Object {
    $src = "$env:USERPROFILE\.config\$_"
    if (Test-Path $src) {
        $dest = Join-Path $OtherDest $_
        New-Item -ItemType Directory -Path $dest -Force | Out-Null
        Robocopy $src $dest /E /NFL /NDL /NJH /NJS /NC /NS /NP | Out-Null
    }
}
Write-Host "  ✅ Other configs" -ForegroundColor Green

# ============================================================
# FONTS (lista)
# ============================================================
Write-Host "`n🔤 Listando fonts instaladas..." -ForegroundColor Yellow
$FontsSrc = "$env:LOCALAPPDATA\Microsoft\Windows\Fonts"
$FontsDest = Join-Path $Shared "Fonts"

if (Test-Path $FontsSrc) {
    New-Item -ItemType Directory -Path $FontsDest -Force | Out-Null
    Copy-Item "$FontsSrc\JetBrainsMonoNerdFont-*.ttf" $FontsDest -Force -ErrorAction SilentlyContinue
    Copy-Item "$FontsSrc\FiraMonoNerdFont-*.otf" $FontsDest -Force -ErrorAction SilentlyContinue
    Write-Host "  ✅ Fonts copiadas" -ForegroundColor Green
}

# ============================================================
# RESUMO
# ============================================================
Write-Host "`n═══════════════════════════════════════════════" -ForegroundColor Cyan
Write-Host "✅ BACKUP CONCLUÍDO!" -ForegroundColor Green
Write-Host "═══════════════════════════════════════════════" -ForegroundColor Cyan
Write-Host ""
Write-Host "📋 Próximos passos:" -ForegroundColor Yellow
Write-Host "  0. Rode .\windows\scripts\backup-private.ps1 (chaves e credenciais)"
Write-Host "  1. Git add + commit + push no repo"
Write-Host "  2. No novo notebook: clonar repo"
Write-Host "  3. Rodar .\windows\scripts\migrate-to-new-pc.ps1"
Write-Host ""
