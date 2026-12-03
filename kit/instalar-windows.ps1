# Instala a skill de legislacao tributaria do Maranhao (ICMS) no Windows.
#  - Com o Claude Code instalado: instala o plugin pelo marketplace (atualizacao automatica). Caminho recomendado.
#  - Sem o Claude Code (ou com -SemClaude): copia a skill para %USERPROFILE%\legislacao-ma-skill, para uso no
#    VS Code (Copilot), Cursor, Antigravity ou outro assistente. Depois, cole o COMECE-AQUI.md no assistente.
# Uso: clique duas vezes em instalar-windows.cmd (ou: powershell -ExecutionPolicy Bypass -File instalar-windows.ps1)
# (Texto sem acentos de proposito: o PowerShell 5 do Windows le scripts sem BOM como ANSI.)
param([switch]$SemClaude)
$ErrorActionPreference = "Stop"
$Repo = "klaytoncampos-cmyk/legislacao-ma"
$Destino = Join-Path $env:USERPROFILE "legislacao-ma-skill"
$Kit = $PSScriptRoot
$Raiz = Split-Path $Kit -Parent
$Skill = Join-Path $Raiz "plugins\legislacao-tributaria-ma\skills\legislacao-tributaria-ma"

$py = $null
foreach ($c in @("python3", "python", "py")) {
  if (Get-Command $c -ErrorAction SilentlyContinue) {
    try { $v = & $c -c "import sys; print(sys.version_info[0])" 2>$null; if ($v -eq "3") { $py = $c; break } } catch {}
  }
}
if (-not $py) {
  Write-Host "AVISO: Python 3 nao encontrado. A busca da skill precisa dele."
  Write-Host "  Instale o 'Python 3' pela Microsoft Store (ou em python.org, marcando 'Add python.exe to PATH')."
}

$claude = (Get-Command claude -ErrorAction SilentlyContinue).Source
$nativo = Join-Path $env:USERPROFILE ".local\bin\claude.exe"
if (-not $claude -and (Test-Path $nativo)) { $claude = $nativo }
if ($claude -and -not $SemClaude) {
  Write-Host "Claude Code encontrado: instalando o plugin pelo marketplace (atualizacao automatica)."
  & $claude plugin marketplace add $Repo
  & $claude plugin marketplace update legislacao-ma
  if ($LASTEXITCODE -ne 0) { Write-Host "ERRO ao atualizar o marketplace legislacao-ma (veja a mensagem acima)."; exit 1 }
  & $claude plugin install legislacao-tributaria-ma@legislacao-ma
  if ($LASTEXITCODE -ne 0) { Write-Host "ERRO ao instalar o plugin (veja a mensagem acima)."; exit 1 }
  Write-Host ""
  Write-Host "Pronto. Falta um passo que so voce faz:"
  Write-Host "  no Claude Code, digite /plugin, abra Marketplaces, escolha legislacao-ma e ative 'Enable auto-update'."
  Write-Host "Depois feche e abra o Claude Code."
  exit 0
}

if (-not (Test-Path (Join-Path $Skill "SKILL.md"))) {
  Write-Host "ERRO: nao achei a skill em $Skill. Rode este script de dentro da pasta descompactada do kit."
  exit 1
}
Write-Host "Copiando a skill para $Destino ..."
New-Item -ItemType Directory -Force -Path $Destino | Out-Null
$novo = Join-Path $Destino "legislacao-tributaria-ma.novo"
$final = Join-Path $Destino "legislacao-tributaria-ma"
$antigo = Join-Path $Destino "legislacao-tributaria-ma.antigo"
if (Test-Path $novo) { Remove-Item -Recurse -Force $novo }
if (Test-Path $antigo) { Remove-Item -Recurse -Force $antigo -ErrorAction SilentlyContinue }
Copy-Item -Recurse $Skill $novo
if (Test-Path $final) { Rename-Item $final "legislacao-tributaria-ma.antigo" }
Rename-Item $novo "legislacao-tributaria-ma"
if (Test-Path $antigo) { Remove-Item -Recurse -Force $antigo -ErrorAction SilentlyContinue }
foreach ($f in @("atualizar-windows.ps1", "atualizar-windows.cmd", "COMECE-AQUI.md")) { Copy-Item (Join-Path $Kit $f) $Destino -Force }
$pj = Get-Content (Join-Path $Raiz "plugins\legislacao-tributaria-ma\.claude-plugin\plugin.json") -Raw | ConvertFrom-Json
Set-Content -Path (Join-Path $Destino "VERSAO.txt") -Value $pj.version
Write-Host ""
Write-Host "Pronto: skill em $final (versao $($pj.version))."
Write-Host "Agora abra o seu assistente (Copilot no VS Code, Cursor, Antigravity...) e cole nele o conteudo de"
Write-Host "  $Destino\COMECE-AQUI.md"
Write-Host "Para atualizar a base depois: clique duas vezes em $Destino\atualizar-windows.cmd"
