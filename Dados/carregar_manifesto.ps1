# SIG-LogiTech | preenche o manifesto do terminal de triagem com dados ficticios
# Pega no banco as encomendas com status EM_TRIAGEM (Dados\dados_ficticios.sql) e digita cada uma
# no triagem.exe, opcao [1], como um operador faria. Os calculos e o arquivo manifesto_triagem.txt
# sao do proprio programa em C.
# Uso: powershell -ExecutionPolicy Bypass -File .\Dados\carregar_manifesto.ps1
# Nao faz nada se o manifesto ja tiver dados.

$ErrorActionPreference = "Stop"
$projeto   = Split-Path -Parent (Split-Path -Parent $MyInvocation.MyCommand.Path)
$pasta     = Join-Path $projeto "Executar codigo"
$exe       = Join-Path $pasta "triagem.exe"
$manifesto = Join-Path $pasta "manifesto_triagem.txt"
$psql      = Join-Path $env:USERPROFILE "PostgreSQL16\pgsql\bin\psql.exe"

if ((Test-Path $manifesto) -and (Get-Item $manifesto).Length -gt 0) {
    Write-Host "   manifesto ja tem dados, nada a fazer"
    return
}
if (-not (Test-Path $exe)) { throw "triagem.exe nao encontrado. Compile o Executar codigo\triagem.c primeiro (README, secao Compilar)." }

$linhas = & $psql -h localhost -U postgres -d sig_logitech -tA -F ";" -c @"
SELECT cod_rastreio, peso_real_kg, comprimento_cm, largura_cm, altura_cm, doca_alocada, valor_frete
FROM tb_encomenda WHERE status_atual = 'EM_TRIAGEM' ORDER BY id_encomenda;
"@
if ($LASTEXITCODE -ne 0) { throw "Nao foi possivel consultar o banco sig_logitech (o PostgreSQL esta ligado?)." }
$volumes = @($linhas | Where-Object { $_ } | ForEach-Object { , $_.Split(";") })
if ($volumes.Count -eq 0) { Write-Host "   nenhuma encomenda EM_TRIAGEM no banco"; return }

# Mesma sequencia que o operador digita: 1, codigo, peso, comprimento, largura, altura, doca ... e 0 (salvar e sair)
$entrada = New-Object System.Collections.Generic.List[string]
foreach ($v in $volumes) { $entrada.AddRange([string[]]@("1", $v[0], $v[1], $v[2], $v[3], $v[4], $v[5])) }
$entrada.Add("0")

# Executa o triagem.exe na pasta dele, escreve a entrada e fecha o fluxo para o programa terminar
$info = New-Object System.Diagnostics.ProcessStartInfo
$info.FileName = $exe
$info.WorkingDirectory = $pasta
$info.UseShellExecute = $false
$info.RedirectStandardInput = $true
$info.RedirectStandardOutput = $true
$info.CreateNoWindow = $true
$proc = [System.Diagnostics.Process]::Start($info)
$proc.StandardInput.Write(($entrada -join "`n") + "`n")
$proc.StandardInput.Close()
$saida = $proc.StandardOutput.ReadToEnd()
if (-not $proc.WaitForExit(15000)) { $proc.Kill(); throw "O triagem.exe nao terminou a tempo." }

# Confere o frete calculado pelo C com o valor gravado no banco
$fretes = @([regex]::Matches($saida, "Frete: R\$ ([\d.]+)") | ForEach-Object { $_.Groups[1].Value })
if ($fretes.Count -eq 0) { throw "O triagem.exe nao registrou nenhum volume. Saida: $($saida -join ' ')" }
$divergentes = 0
for ($i = 0; $i -lt $volumes.Count; $i++) {
    if ($i -ge $fretes.Count -or [decimal]$fretes[$i] -ne [decimal]$volumes[$i][6]) { $divergentes++ }
}
Write-Host ("   {0} volume(s) triados pelo triagem.exe e gravados no manifesto" -f $fretes.Count)
if ($divergentes) { Write-Warning "$divergentes frete(s) diferente(s) do banco" } else { Write-Host "   fretes iguais aos do banco" }
