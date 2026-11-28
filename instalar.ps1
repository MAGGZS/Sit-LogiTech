# SIG-LogiTech | instalação em um computador novo (Windows 10/11)
# Uso: clique com o botão direito > "Executar com o PowerShell", ou no terminal:
#   powershell -ExecutionPolicy Bypass -File .\instalar.ps1
#
# O que faz (sem precisar de administrador):
#   1. confere se o Node.js está instalado (e instala pelo winget, se faltar);
#   2. baixa o PostgreSQL 16 oficial (binários .zip da EnterpriseDB) para %USERPROFILE%\PostgreSQL16;
#   3. cria o banco local sig_logitech, executa o script do Apêndice B (Executar codigo\banco_sig_logitech.sql)
#      e carrega os dados fictícios de demonstração (Dados\dados_ficticios.sql);
#   4. preenche o manifesto do terminal de triagem com as encomendas EM_TRIAGEM, usando o triagem.exe.
# Pode rodar de novo sem problema: o que já estiver pronto é pulado.

$ErrorActionPreference = "Stop"
$ProgressPreference = "SilentlyContinue"

$projeto = Split-Path -Parent $MyInvocation.MyCommand.Path
$pg      = Join-Path $env:USERPROFILE "PostgreSQL16"
$bin     = Join-Path $pg "pgsql\bin"
$dados   = Join-Path $pg "data"
$log     = Join-Path $pg "server.log"
$zipUrl  = "https://get.enterprisedb.com/postgresql/postgresql-16.16-2-windows-x64-binaries.zip"
$sql     = Join-Path $projeto "Executar codigo\banco_sig_logitech.sql"
$ficticios = Join-Path $projeto "Dados\dados_ficticios.sql"

function Passo($texto) { Write-Host ""; Write-Host "== $texto" -ForegroundColor Cyan }
function Ok($texto)    { Write-Host "   $texto" -ForegroundColor Green }

# ---------- 1. Node.js ----------
Passo "Node.js"
if (Get-Command node -ErrorAction SilentlyContinue) {
    Ok ("encontrado: " + (node --version))
} else {
    Write-Host "   Node.js nao encontrado. Instalando pelo winget..."
    winget install --id OpenJS.NodeJS.LTS --exact --accept-package-agreements --accept-source-agreements
    $env:Path = [Environment]::GetEnvironmentVariable("Path", "Machine") + ";" + [Environment]::GetEnvironmentVariable("Path", "User")
    if (-not (Get-Command node -ErrorAction SilentlyContinue)) {
        throw "Instale o Node.js LTS em https://nodejs.org e rode este script de novo."
    }
    Ok ("instalado: " + (node --version))
}

# ---------- 2. PostgreSQL 16 ----------
Passo "PostgreSQL 16"
if (Test-Path (Join-Path $bin "psql.exe")) {
    Ok "ja instalado em $pg"
} else {
    $zip = Join-Path $env:TEMP "postgresql16-binaries.zip"
    Write-Host "   Baixando os binarios oficiais (~380 MB)..."
    curl.exe -L --fail -o $zip $zipUrl
    if ($LASTEXITCODE -ne 0) { throw "Falha no download do PostgreSQL." }
    Write-Host "   Extraindo..."
    New-Item -ItemType Directory -Force $pg | Out-Null
    tar.exe -xf $zip -C $pg
    if ($LASTEXITCODE -ne 0) { throw "Falha ao extrair o PostgreSQL." }
    Remove-Item $zip -Force
    Ok "instalado em $pg"
}

if (-not (Test-Path (Join-Path $dados "PG_VERSION"))) {
    Write-Host "   Criando o cluster local (somente localhost, sem senha)..."
    & (Join-Path $bin "initdb.exe") -D $dados -U postgres -A trust -E UTF8 --locale=C | Out-Null
    if ($LASTEXITCODE -ne 0) { throw "Falha no initdb." }
    Ok "cluster criado"
}

# ---------- 3. Banco sig_logitech ----------
Passo "Banco sig_logitech"
& (Join-Path $bin "pg_ctl.exe") -D $dados status | Out-Null
$ligouAgora = $LASTEXITCODE -ne 0
if ($ligouAgora) {
    & (Join-Path $bin "pg_ctl.exe") -D $dados -l $log -o "-c listen_addresses=localhost -p 5432" -w start | Out-Null
    if ($LASTEXITCODE -ne 0) { throw "O PostgreSQL nao iniciou. Veja $log (a porta 5432 pode estar ocupada)." }
}

$psql = Join-Path $bin "psql.exe"
$existe = & $psql -h localhost -U postgres -tAc "SELECT 1 FROM pg_database WHERE datname = 'sig_logitech'"
if ($existe -ne "1") {
    & (Join-Path $bin "createdb.exe") -h localhost -U postgres sig_logitech
    & $psql -h localhost -U postgres -d sig_logitech -v ON_ERROR_STOP=1 -q -f $sql | Out-Null
    if ($LASTEXITCODE -ne 0) { throw "Falha ao executar o script SQL." }
    Ok "banco criado e script do Apendice B executado"
    if (Test-Path $ficticios) {
        & $psql -h localhost -U postgres -d sig_logitech -v ON_ERROR_STOP=1 -q -f $ficticios | Out-Null
        if ($LASTEXITCODE -ne 0) { throw "Falha ao carregar os dados ficticios." }
        Ok "dados ficticios carregados"
    }
} else {
    Ok "banco ja existe"
}

# ---------- 4. Manifesto do terminal de triagem ----------
Passo "Manifesto do terminal de triagem"
if (Test-Path (Join-Path $projeto "Executar codigo\triagem.exe")) {
    & (Join-Path $projeto "Dados\carregar_manifesto.ps1")
} else {
    Write-Host "   triagem.exe ainda nao compilado. Depois de compilar, rode: .\Dados\carregar_manifesto.ps1"
}

if ($ligouAgora) { & (Join-Path $bin "pg_ctl.exe") -D $dados -m fast stop | Out-Null }

Passo "Pronto"
Write-Host "   Abra o SIG-LogiTech.exe nesta pasta. Ele liga o banco e o servidor sozinho."
Write-Host ""
