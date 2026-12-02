<#
  Publica mudanças no GitHub sem erro de "rejected (fetch first)".

  Uso (no PowerShell, dentro de C:\Scripts\AzerothOriginal):
    .\tools\publicar.ps1 "mensagem do commit"             # só envia o código
    .\tools\publicar.ps1 "mensagem" -Versao 1.2.1         # envia e publica a versão no CurseForge
#>
param(
    [Parameter(Mandatory = $true)][string]$Mensagem,
    [string]$Versao
)
$ErrorActionPreference = "Stop"
Set-Location (Split-Path $PSScriptRoot -Parent)

# Caminho do git.exe de verdade (não pode chamar "git" direto aqui dentro:
# o PowerShell não diferencia maiúsculas e chamaria a própria função).
$GitExe = (Get-Command git -CommandType Application | Select-Object -First 1).Source

function Invoke-Git {
    Write-Host ("> git " + ($args -join " ")) -ForegroundColor Cyan
    & $GitExe @args
    if ($LASTEXITCODE -ne 0) { throw ("falhou: git " + ($args -join " ")) }
}

# 1) sempre puxa antes (traz o que foi feito pelo site, como os merges do Dependabot)
Invoke-Git pull --rebase --autostash

# 2) commit, se houver mudanças
& $GitExe add -A
& $GitExe diff --cached --quiet
if ($LASTEXITCODE -ne 0) { Invoke-Git commit -m $Mensagem } else { Write-Host "Nada novo para commitar." }

# 3) envia
Invoke-Git push

# 4) opcional: publica a versão (o GitHub empacota e envia ao CurseForge sozinho)
if ($Versao) {
    $tag = "v" + $Versao.TrimStart("v")
    Invoke-Git tag $tag
    Invoke-Git push origin $tag
    Write-Host "Versão $tag enviada. Acompanhe na aba Actions do GitHub." -ForegroundColor Green
}
