# Atualiza a skill de legislacao tributaria do Maranhao instalada em %USERPROFILE%\legislacao-ma-skill (uso fora do
# Claude Code). Baixa a versao mais nova do GitHub (arquivo publico, sem login) e troca so a pasta da skill.
# Quem usa o Claude Code nao precisa disto: o plugin se atualiza sozinho.
# (Texto sem acentos de proposito: o PowerShell 5 do Windows le scripts sem BOM como ANSI.)
$ErrorActionPreference = "Stop"
$ProgressPreference = "SilentlyContinue"  # no PowerShell 5 a barra de progresso deixa o download muito lento
$Url = "https://github.com/klaytoncampos-cmyk/legislacao-ma/archive/refs/heads/main.zip"
$Destino = Join-Path $env:USERPROFILE "legislacao-ma-skill"
$Tmp = Join-Path ([System.IO.Path]::GetTempPath()) ("legislacao-ma-" + [guid]::NewGuid())
New-Item -ItemType Directory -Force -Path $Tmp | Out-Null
try {
  Write-Host "Baixando a versao mais nova..."
  [Net.ServicePointManager]::SecurityProtocol = [Net.SecurityProtocolType]::Tls12
  [Net.WebRequest]::DefaultWebProxy.Credentials = [Net.CredentialCache]::DefaultNetworkCredentials  # proxy da rede, se houver
  Invoke-WebRequest -Uri $Url -OutFile (Join-Path $Tmp "kit.zip") -UseBasicParsing
  Expand-Archive -Path (Join-Path $Tmp "kit.zip") -DestinationPath $Tmp -Force
  $Raiz = (Get-ChildItem -Directory $Tmp | Select-Object -First 1).FullName
  $Skill = Join-Path $Raiz "plugins\legislacao-tributaria-ma\skills\legislacao-tributaria-ma"
  if (-not (Test-Path (Join-Path $Skill "SKILL.md"))) { Write-Host "ERRO: o arquivo baixado nao tem a skill; nada foi alterado."; exit 1 }
  $Nova = (Get-Content (Join-Path $Raiz "plugins\legislacao-tributaria-ma\.claude-plugin\plugin.json") -Raw | ConvertFrom-Json).version
  $vf = Join-Path $Destino "VERSAO.txt"
  $Atual = if (Test-Path $vf) { "$(Get-Content $vf -Raw)".Trim() } else { "nenhuma" }
  if ($Nova -eq $Atual) { Write-Host "Ja esta na versao mais nova ($Atual)."; exit 0 }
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
  foreach ($f in @("atualizar-windows.ps1", "atualizar-windows.cmd", "COMECE-AQUI.md")) {
    $o = Join-Path $Raiz "kit\$f"; if (Test-Path $o) { Copy-Item $o $Destino -Force }
  }
  Set-Content -Path $vf -Value $Nova
  Write-Host "Atualizada: $Atual -> $Nova. O que mudou: $final\ATUALIZACOES.md"
} finally {
  Remove-Item -Recurse -Force $Tmp -ErrorAction SilentlyContinue
}
