# restore-private.ps1
# Restaura o pacote criado por backup-private.ps1 na maquina nova.
# Uso: .\windows\scripts\restore-private.ps1 -Archive "C:\...\My-Configs-private-....tar.gz.enc"
# Sem -Archive, usa o .enc mais recente em %USERPROFILE%\Backups\My-Configs.

param(
    [string]$Archive = ""
)

$ErrorActionPreference = "Stop"

function Get-ToolPath {
    param([string]$Name, [string]$Fallback)
    $cmd = Get-Command $Name -ErrorAction SilentlyContinue
    if ($cmd) { return $cmd.Source }
    if (Test-Path -LiteralPath $Fallback) { return $Fallback }
    throw "Ferramenta nao encontrada: $Name"
}

function Read-Passphrase {
    param([string]$Prompt)
    $secure = Read-Host -Prompt $Prompt -AsSecureString
    $bstr = [Runtime.InteropServices.Marshal]::SecureStringToBSTR($secure)
    try {
        return [Runtime.InteropServices.Marshal]::PtrToStringBSTR($bstr)
    } finally {
        [Runtime.InteropServices.Marshal]::ZeroFreeBSTR($bstr)
    }
}

$Tar = Get-ToolPath -Name "tar" -Fallback "$env:SystemRoot\System32\tar.exe"
$OpenSSL = Get-ToolPath -Name "openssl" -Fallback "C:\Program Files\Git\usr\bin\openssl.exe"

if (-not $Archive) {
    $dir = Join-Path $env:USERPROFILE "Backups\My-Configs"
    $latest = Get-ChildItem -LiteralPath $dir -Filter "My-Configs-private-*.tar.gz.enc" -File -ErrorAction SilentlyContinue |
        Sort-Object LastWriteTime -Descending |
        Select-Object -First 1
    if (-not $latest) {
        throw "Informe -Archive. Nenhum pacote encontrado em $dir"
    }
    $Archive = $latest.FullName
}

if (-not (Test-Path -LiteralPath $Archive)) { throw "Arquivo nao encontrado: $Archive" }

$temp = Join-Path $env:TEMP ("my-configs-restore-" + [guid]::NewGuid().ToString("N"))
$tarPath = Join-Path $temp "backup.tar.gz"
$extract = Join-Path $temp "extract"
$pass = $null

try {
    New-Item -ItemType Directory -Path $extract -Force | Out-Null

    Write-Host "Pacote: $Archive" -ForegroundColor Cyan
    Write-Host "AVISO: arquivos existentes nos destinos serao sobrescritos." -ForegroundColor Yellow
    $pass = Read-Passphrase "Senha do backup"

    $pass | & $OpenSSL enc -d -aes-256-cbc -pbkdf2 -iter 200000 -md sha256 -pass stdin -in $Archive -out $tarPath
    if ($LASTEXITCODE -ne 0) { throw "Falha ao descriptografar. Senha errada ou arquivo corrompido." }

    & $Tar -tzf $tarPath | Out-Null
    if ($LASTEXITCODE -ne 0) { throw "Arquivo tar.gz invalido." }

    & $Tar -xzf $tarPath -C $extract
    if ($LASTEXITCODE -ne 0) { throw "Falha ao extrair o pacote." }

    $manifestPath = Join-Path $extract "manifest.json"
    if (-not (Test-Path -LiteralPath $manifestPath)) { throw "manifest.json nao encontrado no pacote." }
    $manifest = Get-Content -LiteralPath $manifestPath -Raw | ConvertFrom-Json

    $extractRoot = [IO.Path]::GetFullPath($extract).TrimEnd('\') + '\'
    $allowedRoots = @($env:USERPROFILE, $env:APPDATA)

    foreach ($s in $manifest.Sources) {
        $target = [Environment]::ExpandEnvironmentVariables($s.Target)
        $targetFull = [IO.Path]::GetFullPath($target)

        $allowed = $false
        foreach ($root in $allowedRoots) {
            $rootFull = [IO.Path]::GetFullPath($root).TrimEnd('\') + '\'
            if ($targetFull.StartsWith($rootFull, [StringComparison]::OrdinalIgnoreCase)) {
                $allowed = $true
                break
            }
        }
        if (-not $allowed) { throw "Destino fora dos paths permitidos: $target" }

        $payloadRel = ($s.Payload -replace '/', '\')
        $payloadPath = [IO.Path]::GetFullPath((Join-Path $extract $payloadRel))
        if (-not $payloadPath.StartsWith($extractRoot, [StringComparison]::OrdinalIgnoreCase)) {
            throw "Payload suspeito no manifesto: $($s.Payload)"
        }
        if (-not (Test-Path -LiteralPath $payloadPath)) {
            Write-Host "  ! ausente no pacote: $($s.Name)" -ForegroundColor Yellow
            continue
        }

        if ($s.Type -eq "dir") {
            New-Item -ItemType Directory -Path $targetFull -Force | Out-Null
            & robocopy $payloadPath $targetFull /E /NFL /NDL /NJH /NJS /NC /NS /NP | Out-Null
            if ($LASTEXITCODE -ge 8) { throw "Robocopy falhou ao restaurar $($s.Name)" }
        } else {
            $parent = Split-Path $targetFull -Parent
            New-Item -ItemType Directory -Path $parent -Force | Out-Null
            Copy-Item -LiteralPath $payloadPath -Destination $targetFull -Force
        }

        Write-Host "  + restaurado: $($s.Name) -> $targetFull" -ForegroundColor Green
    }

    $sshDir = Join-Path $env:USERPROFILE ".ssh"
    if ((Test-Path -LiteralPath $sshDir) -and (Get-Command icacls -ErrorAction SilentlyContinue)) {
        icacls $sshDir /inheritance:r /grant:r "$($env:USERNAME):(F)" /T 2>$null | Out-Null
    }

    Write-Host ""
    Write-Host "Restore concluido." -ForegroundColor Green
    Write-Host "Agora rode: .\windows\scripts\migrate-to-new-pc.ps1" -ForegroundColor Cyan
    Write-Host "Depois reautentique GitHub/gh, ghcr/Docker, Gemini, MDGeo, DriveFS, Claude, JetBrains/VSCode." -ForegroundColor Yellow
} finally {
    $pass = $null
    if (Test-Path -LiteralPath $temp) {
        Remove-Item -LiteralPath $temp -Recurse -Force -ErrorAction SilentlyContinue
    }
}
