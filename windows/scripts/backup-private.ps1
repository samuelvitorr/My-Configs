# backup-private.ps1
# Cria um pacote criptografado com chaves, credenciais e configs que NAO vao para o Git.
# Uso: .\windows\scripts\backup-private.ps1
# Saida padrao: %USERPROFILE%\Backups\My-Configs\My-Configs-private-<data>.tar.gz.enc

param(
    [string]$OutputDir = (Join-Path $env:USERPROFILE "Backups\My-Configs")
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

# Cada item: origem local -> destino na maquina nova.
# Adicione/remova itens conforme necessario. O manifesto fica dentro do pacote.
$Sources = @(
    @{ Name = "ssh"; Source = "$env:USERPROFILE\.ssh"; Target = "%USERPROFILE%\.ssh"; ExcludeDirs = @(); ExcludeFiles = @() },
    @{ Name = "opencode-config"; Source = "$env:USERPROFILE\.config\opencode"; Target = "%USERPROFILE%\.config\opencode"; ExcludeDirs = @("node_modules", ".git"); ExcludeFiles = @() },
    @{ Name = "opencode-auth"; Source = "$env:USERPROFILE\.local\share\opencode\auth.json"; Target = "%USERPROFILE%\.local\share\opencode\auth.json"; ExcludeDirs = @(); ExcludeFiles = @() },
    @{ Name = "gitconfig"; Source = "$env:USERPROFILE\.gitconfig"; Target = "%USERPROFILE%\.gitconfig"; ExcludeDirs = @(); ExcludeFiles = @() },
    @{ Name = "git-credentials"; Source = "$env:USERPROFILE\.git-credentials"; Target = "%USERPROFILE%\.git-credentials"; ExcludeDirs = @(); ExcludeFiles = @() },
    @{ Name = "git-config"; Source = "$env:USERPROFILE\.config\git"; Target = "%USERPROFILE%\.config\git"; ExcludeDirs = @(); ExcludeFiles = @() },
    @{ Name = "gh-cli"; Source = "$env:APPDATA\GitHub CLI"; Target = "%APPDATA%\GitHub CLI"; ExcludeDirs = @(); ExcludeFiles = @() },
    @{ Name = "docker-config"; Source = "$env:USERPROFILE\.docker\config.json"; Target = "%USERPROFILE%\.docker\config.json"; ExcludeDirs = @(); ExcludeFiles = @() },
    @{ Name = "claude-creds"; Source = "$env:USERPROFILE\.claude\.credentials.json"; Target = "%USERPROFILE%\.claude\.credentials.json"; ExcludeDirs = @(); ExcludeFiles = @() },
    @{ Name = "claude-settings"; Source = "$env:USERPROFILE\.claude\settings.json"; Target = "%USERPROFILE%\.claude\settings.json"; ExcludeDirs = @(); ExcludeFiles = @() },
    @{ Name = "claude-json"; Source = "$env:USERPROFILE\.claude.json"; Target = "%USERPROFILE%\.claude.json"; ExcludeDirs = @(); ExcludeFiles = @() },
    @{ Name = "gemini-settings"; Source = "$env:USERPROFILE\.gemini\settings.json"; Target = "%USERPROFILE%\.gemini\settings.json"; ExcludeDirs = @(); ExcludeFiles = @() },
    @{ Name = "gemini-accounts"; Source = "$env:USERPROFILE\.gemini\google_accounts.json"; Target = "%USERPROFILE%\.gemini\google_accounts.json"; ExcludeDirs = @(); ExcludeFiles = @() },
    @{ Name = "npmrc"; Source = "$env:USERPROFILE\.npmrc"; Target = "%USERPROFILE%\.npmrc"; ExcludeDirs = @(); ExcludeFiles = @() },
    @{ Name = "pypirc"; Source = "$env:USERPROFILE\.pypirc"; Target = "%USERPROFILE%\.pypirc"; ExcludeDirs = @(); ExcludeFiles = @() },
    @{ Name = "condarc"; Source = "$env:USERPROFILE\.condarc"; Target = "%USERPROFILE%\.condarc"; ExcludeDirs = @(); ExcludeFiles = @() },
    @{ Name = "aws"; Source = "$env:USERPROFILE\.aws"; Target = "%USERPROFILE%\.aws"; ExcludeDirs = @(); ExcludeFiles = @() },
    @{ Name = "kube"; Source = "$env:USERPROFILE\.kube"; Target = "%USERPROFILE%\.kube"; ExcludeDirs = @(); ExcludeFiles = @() },
    @{ Name = "azure"; Source = "$env:USERPROFILE\.azure"; Target = "%USERPROFILE%\.azure"; ExcludeDirs = @(); ExcludeFiles = @() },
    @{ Name = "terraform"; Source = "$env:USERPROFILE\.terraform.d"; Target = "%USERPROFILE%\.terraform.d"; ExcludeDirs = @(); ExcludeFiles = @() }
)

$stamp = Get-Date -Format "yyyyMMdd-HHmmss"
$temp = Join-Path $env:TEMP ("my-configs-private-" + [guid]::NewGuid().ToString("N"))
$stage = Join-Path $temp "stage"
$payload = Join-Path $stage "payload"
$tarPath = Join-Path $temp "My-Configs-private-$stamp.tar.gz"
$encPath = Join-Path $OutputDir "My-Configs-private-$stamp.tar.gz.enc"
$pass1 = $null
$pass2 = $null

try {
    New-Item -ItemType Directory -Path $payload -Force | Out-Null

    $manifest = @()
    $included = 0

    Write-Host "Coletando chaves, credenciais e configs privadas..." -ForegroundColor Cyan
    foreach ($s in $Sources) {
        if (-not (Test-Path -LiteralPath $s.Source)) { continue }

        $item = Get-Item -LiteralPath $s.Source -Force
        $dest = Join-Path $payload $s.Name
        New-Item -ItemType Directory -Path $dest -Force | Out-Null

        if ($item.PSIsContainer) {
            $type = "dir"
            $rcArgs = @($s.Source, $dest, "/E", "/NFL", "/NDL", "/NJH", "/NJS", "/NC", "/NS", "/NP")
            foreach ($d in $s.ExcludeDirs) {
                $rcArgs += "/XD"
                $rcArgs += (Join-Path $s.Source $d)
            }
            foreach ($f in $s.ExcludeFiles) {
                $rcArgs += "/XF"
                $rcArgs += (Join-Path $s.Source $f)
            }
            & robocopy @rcArgs | Out-Null
            if ($LASTEXITCODE -ge 8) { throw "Robocopy falhou para $($s.Name) (codigo $LASTEXITCODE)" }
            $payloadRel = "payload/$($s.Name)"
        } else {
            $type = "file"
            $leaf = Split-Path $s.Source -Leaf
            Copy-Item -LiteralPath $s.Source -Destination (Join-Path $dest $leaf) -Force
            $payloadRel = "payload/$($s.Name)/$leaf"
        }

        $files = @(Get-ChildItem -LiteralPath $dest -Recurse -File -Force -ErrorAction SilentlyContinue)
        $bytes = ($files | Measure-Object -Property Length -Sum).Sum
        if ($null -eq $bytes) { $bytes = 0 }

        $manifest += [pscustomobject]@{
            Name    = $s.Name
            Type    = $type
            Source  = $s.Source
            Target  = $s.Target
            Payload = $payloadRel
            Files   = $files.Count
            Bytes   = [int64]$bytes
        }
        $included++
        Write-Host ("  + {0} ({1} arquivos)" -f $s.Name, $files.Count) -ForegroundColor Green
    }

    if ($included -eq 0) { throw "Nenhuma origem encontrada. Nada para backup." }

    $manifestObj = [pscustomobject]@{
        Created  = (Get-Date).ToString("o")
        Computer = $env:COMPUTERNAME
        User     = $env:USERNAME
        Sources  = $manifest
    }
    $manifestObj | ConvertTo-Json -Depth 6 | Set-Content -LiteralPath (Join-Path $stage "manifest.json") -Encoding UTF8

    @"
My-Configs private backup
Criado: $($manifestObj.Created)
Maquina: $($manifestObj.Computer)

Restaurar em maquina nova:
  .\windows\scripts\restore-private.ps1 -Archive "<este arquivo .enc>"

Depois:
  .\windows\scripts\migrate-to-new-pc.ps1

Reautentique manualmente (Windows Credential Manager):
  - GitHub / Git Credential Manager / gh
  - ghcr.io / Docker
  - Gemini API key
  - dominio MDGeo / dashboard
  - Google DriveFS
  - Microsoft / Lenovo SSO
  - JetBrains / VSCode / gerenciador de senhas / 2FA
"@ | Set-Content -LiteralPath (Join-Path $stage "RESTORE.txt") -Encoding UTF8

    & $Tar -czf $tarPath -C $stage .
    if ($LASTEXITCODE -ne 0) { throw "Falha ao criar tar.gz." }
    & $Tar -tzf $tarPath | Out-Null
    if ($LASTEXITCODE -ne 0) { throw "Tar.gz gerado invalido." }

    Write-Host "Defina uma senha forte (minimo 12 caracteres). Ela nao fica salva." -ForegroundColor Yellow
    $pass1 = Read-Passphrase "Senha do pacote"
    if ($pass1.Length -lt 12) { throw "Senha curta. Use pelo menos 12 caracteres." }
    $pass2 = Read-Passphrase "Confirme a senha"
    if ($pass1 -ne $pass2) { throw "Senhas diferentes." }

    New-Item -ItemType Directory -Path $OutputDir -Force | Out-Null
    $pass1 | & $OpenSSL enc -aes-256-cbc -pbkdf2 -iter 200000 -salt -md sha256 -pass stdin -in $tarPath -out $encPath
    if ($LASTEXITCODE -ne 0) { throw "Falha ao criptografar com openssl." }

    $enc = Get-Item -LiteralPath $encPath -Force
    if ($enc.Length -le 0) { throw "Arquivo criptografado vazio." }

    Write-Host ""
    Write-Host "Backup privado criado:" -ForegroundColor Green
    Write-Host "  $($enc.FullName)" -ForegroundColor Cyan
    Write-Host "  $($enc.Length) bytes" -ForegroundColor DarkGray
    Write-Host "Copie esse arquivo para pendrive/nuvem. Nao commite no Git." -ForegroundColor Yellow
} finally {
    $pass1 = $null
    $pass2 = $null
    if (Test-Path -LiteralPath $temp) {
        Remove-Item -LiteralPath $temp -Recurse -Force -ErrorAction SilentlyContinue
    }
}
