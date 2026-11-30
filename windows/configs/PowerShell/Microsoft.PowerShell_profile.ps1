Import-Module PSReadLine
Import-Module Terminal-Icons
Import-Module CompletionPredictor

Set-PSReadLineOption -PredictionSource History
Set-PSReadLineOption -PredictionViewStyle ListView
Set-PsReadLineKeyHandler -Chord Ctrl+r `
    -ScriptBlock { Invoke-FzfPsReadlineHandlerProviderHistory }

Invoke-Expression (&starship init powershell)
Invoke-Expression (& { (zoxide init powershell | Out-String) })
