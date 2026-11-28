# SIG-LogiTech

Projeto Integrado Multidisciplinar (PIM II, ADS): sistema de triagem e cubagem da LogiTech Express Logística e Distribuição.

| Pasta / arquivo | O que é |
| --- | --- |
| `Executar codigo/triagem.c` | Módulo de triagem em C (Apêndice A do trabalho), sem alterações |
| `Executar codigo/banco_sig_logitech.sql` | Script do banco PostgreSQL (Apêndice B), sem alterações |
| `Frontend/` | Painel web: usa o `triagem.exe` para os cálculos e consulta o banco |
| `Aplicativo/SIG-LogiTech.cpp` | Aplicativo que abre o painel numa janela própria, sem navegador |
| `instalar.ps1` | Prepara um computador novo (Node.js + PostgreSQL + banco) |

O repositório guarda apenas o código. Os executáveis (`triagem.exe` e `SIG-LogiTech.exe`) são gerados na compilação.

## Usar em outro computador

Requisitos: Windows 10 ou 11, internet na primeira vez e um compilador C/C++
(Visual Studio Build Tools com "Desenvolvimento para desktop com C++").

1. Baixe o projeto:

   ```powershell
   git clone https://github.com/MAGGZS/Sit-LogiTech.git
   ```

2. Compile os executáveis (veja [Compilar](#compilar)). O `triagem.exe` é obrigatório, porque o painel usa ele para os cálculos.

3. Na pasta do projeto, rode o instalador uma vez:

   ```powershell
   powershell -ExecutionPolicy Bypass -File .\instalar.ps1
   ```

   Ele instala o Node.js (se faltar), baixa o PostgreSQL 16 oficial para `%USERPROFILE%\PostgreSQL16`
   e cria o banco `sig_logitech` com o script do Apêndice B.

4. Abra o **`SIG-LogiTech.exe`**. Ele liga o banco e o servidor sozinho e desliga os dois quando a janela é fechada.

## Outras formas de rodar

Painel no navegador:

```powershell
node Frontend/server.js
```

Depois abra http://localhost:3210. O banco precisa estar ligado:

```powershell
& "$env:USERPROFILE\PostgreSQL16\pgsql\bin\pg_ctl.exe" -D "$env:USERPROFILE\PostgreSQL16\data" -l "$env:USERPROFILE\PostgreSQL16\server.log" start
```

Só o programa em C, no terminal:

```powershell
cd "Executar codigo"; .\triagem.exe
```

Caso de teste do trabalho (Tabela 10): código `LT908172635BR`, 18,5 kg, 60 × 50 × 40 cm, doca 2.
Resultado esperado: peso cubado 36,00 kg, frete R$ 137,00, doca 2, baia 1.

## Compilar

No "x64 Native Tools Command Prompt for VS", dentro da pasta do projeto:

```bat
cl /nologo /W3 "Executar codigo\triagem.c" /Fe:"Executar codigo\triagem.exe"
```

O `SIG-LogiTech.exe` usa também o WebView2 SDK. Baixe o pacote NuGet `Microsoft.Web.WebView2`
(https://www.nuget.org/packages/Microsoft.Web.WebView2), extraia o `.nupkg` como `.zip` e use a pasta extraída no lugar de `<sdk>`:

```bat
cl /nologo /utf-8 /EHsc /O2 /MT /std:c++17 /DUNICODE /D_UNICODE /I<sdk>\build\native\include Aplicativo\SIG-LogiTech.cpp /Fe:SIG-LogiTech.exe /link /SUBSYSTEM:WINDOWS /LIBPATH:<sdk>\build\native\x64
```
