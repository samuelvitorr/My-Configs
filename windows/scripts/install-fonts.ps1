# install-fonts.ps1
# Instala Nerd Fonts no novo PC
# Uso: .\windows\scripts\install-fonts.ps1

$ErrorActionPreference = "SilentlyContinue"
$FontsDir = Join-Path (Split-Path (Split-Path $PSScriptRoot -Parent) -Parent) "shared\configs\Fonts"

if (!(Test-Path $FontsDir)) {
    Write-Host "❌ Pasta shared/configs/Fonts não encontrada em $FontsDir" -ForegroundColor Red
    exit 1
}

$Fonts = Get-ChildItem "$FontsDir\*" -Include "*.ttf", "*.otf"
if ($Fonts.Count -eq 0) {
    Write-Host "❌ Nenhuma fonte encontrada em $FontsDir" -ForegroundColor Red
    exit 1
}

Write-Host "📥 Instalando $($Fonts.Count) fontes..." -ForegroundColor Cyan

# Windows Fonts folder via Shell
$ShellApp = New-Object -ComObject Shell.Application
$FontsFolder = $ShellApp.Namespace(0x14)

foreach ($Font in $Fonts) {
    $FontsFolder.CopyHere($Font.FullName, 0x10)
    Write-Host "  ✅ $($Font.Name)"
}

Write-Host "`n✅ Fonts instaladas com sucesso!" -ForegroundColor Green
Write-Host "⚠️  Reinicie apps para usar as novas fonts" -ForegroundColor Yellow
