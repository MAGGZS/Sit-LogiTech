// SIG-LogiTech | aplicativo de janela
// Abre o painel numa janela própria (WebView2 do Windows), sem navegador.
// Ao abrir: liga o PostgreSQL (se estiver desligado) e o servidor Frontend/server.js.
// Ao fechar: desliga o servidor e, se foi este programa que ligou, o PostgreSQL.
// Não altera nada do código existente; só aciona o que já está na pasta.

#define WIN32_LEAN_AND_MEAN
#include <winsock2.h>
#include <ws2tcpip.h>
#include <windows.h>
#include <shlobj.h>
#include <wrl.h>
#include <string>
#include "WebView2.h"

#pragma comment(lib, "ws2_32.lib")
#pragma comment(lib, "user32.lib")
#pragma comment(lib, "gdi32.lib")
#pragma comment(lib, "ole32.lib")
#pragma comment(lib, "shell32.lib")
#pragma comment(lib, "shlwapi.lib")
#pragma comment(lib, "advapi32.lib")
#pragma comment(lib, "version.lib")
#pragma comment(lib, "WebView2LoaderStatic.lib")

using Microsoft::WRL::Callback;
using Microsoft::WRL::ComPtr;

static const int PORTA = 3210;
static const wchar_t* URL = L"http://localhost:3210/";
static const wchar_t* TITULO = L"SIG-LogiTech";

static ComPtr<ICoreWebView2Controller> g_controle;
static ComPtr<ICoreWebView2> g_web;
static HANDLE g_job = nullptr;          // o servidor Node morre junto com esta janela
static bool g_ligouBanco = false;
static std::wstring g_base, g_pgCtl, g_pgData, g_pgLog;

static bool existe(const std::wstring& caminho) {
    return GetFileAttributesW(caminho.c_str()) != INVALID_FILE_ATTRIBUTES;
}

static void erro(const std::wstring& texto) {
    MessageBoxW(nullptr, texto.c_str(), TITULO, MB_ICONERROR | MB_OK);
}

static bool portaAberta() {
    SOCKET s = socket(AF_INET, SOCK_STREAM, IPPROTO_TCP);
    if (s == INVALID_SOCKET) return false;
    sockaddr_in a{};
    a.sin_family = AF_INET;
    a.sin_port = htons(PORTA);
    inet_pton(AF_INET, "127.0.0.1", &a.sin_addr);
    bool ok = connect(s, reinterpret_cast<sockaddr*>(&a), sizeof a) == 0;
    closesocket(s);
    return ok;
}

// Executa um comando sem abrir janela de console. Devolve o código de saída quando espera.
static DWORD executar(std::wstring comando, bool esperar, bool noJob) {
    STARTUPINFOW si{ sizeof si };
    PROCESS_INFORMATION pi{};
    DWORD flags = CREATE_NO_WINDOW | (noJob ? CREATE_SUSPENDED : 0);
    if (!CreateProcessW(nullptr, &comando[0], nullptr, nullptr, FALSE, flags, nullptr,
                        g_base.c_str(), &si, &pi))
        return static_cast<DWORD>(-1);
    if (noJob) {
        AssignProcessToJobObject(g_job, pi.hProcess);
        ResumeThread(pi.hThread);
    }
    DWORD codigo = 0;
    if (esperar) {
        WaitForSingleObject(pi.hProcess, 60000);
        GetExitCodeProcess(pi.hProcess, &codigo);
    }
    CloseHandle(pi.hThread);
    CloseHandle(pi.hProcess);
    return codigo;
}

static std::wstring aspas(const std::wstring& s) { return L"\"" + s + L"\""; }

static bool ligarServicos() {
    if (portaAberta()) return true;   // servidor já está no ar (por exemplo, aberto pelo terminal)

    // PostgreSQL: pg_ctl status devolve 0 quando o servidor está ligado
    if (existe(g_pgCtl) && existe(g_pgData)) {
        DWORD st = executar(aspas(g_pgCtl) + L" -D " + aspas(g_pgData) + L" status", true, false);
        if (st != 0) {
            DWORD r = executar(aspas(g_pgCtl) + L" -D " + aspas(g_pgData) + L" -l " + aspas(g_pgLog) +
                               L" -o \"-c listen_addresses=localhost -p 5432\" -w start", true, false);
            g_ligouBanco = (r == 0);
        }
    }

    // Servidor do frontend
    std::wstring servidor = g_base + L"\\Frontend\\server.js";
    if (executar(L"node " + aspas(servidor), false, true) == static_cast<DWORD>(-1)) {
        erro(L"Não foi possível iniciar o Node.js.\nVerifique se o Node está instalado.");
        return false;
    }
    for (int i = 0; i < 150; i++) {          // até 15 segundos
        if (portaAberta()) return true;
        Sleep(100);
    }
    erro(L"O servidor do SIG-LogiTech não respondeu na porta 3210.");
    return false;
}

static void desligarServicos() {
    if (g_job) { CloseHandle(g_job); g_job = nullptr; }   // encerra o node
    if (g_ligouBanco)
        executar(aspas(g_pgCtl) + L" -D " + aspas(g_pgData) + L" -m fast stop", true, false);
}

static LRESULT CALLBACK Janela(HWND hwnd, UINT msg, WPARAM wp, LPARAM lp) {
    switch (msg) {
    case WM_SIZE:
        if (g_controle) {
            RECT r;
            GetClientRect(hwnd, &r);
            g_controle->put_Bounds(r);
        }
        return 0;
    case WM_DESTROY:
        PostQuitMessage(0);
        return 0;
    }
    return DefWindowProcW(hwnd, msg, wp, lp);
}

static void criarWebView(HWND hwnd) {
    wchar_t local[MAX_PATH];
    SHGetFolderPathW(nullptr, CSIDL_LOCAL_APPDATA, nullptr, 0, local);
    std::wstring dados = std::wstring(local) + L"\\SIG-LogiTech";

    HRESULT hr = CreateCoreWebView2EnvironmentWithOptions(nullptr, dados.c_str(), nullptr,
        Callback<ICoreWebView2CreateCoreWebView2EnvironmentCompletedHandler>(
            [hwnd](HRESULT r, ICoreWebView2Environment* env) -> HRESULT {
                if (FAILED(r) || !env) {
                    erro(L"Não foi possível iniciar o WebView2 do Windows.");
                    DestroyWindow(hwnd);
                    return S_OK;
                }
                env->CreateCoreWebView2Controller(hwnd,
                    Callback<ICoreWebView2CreateCoreWebView2ControllerCompletedHandler>(
                        [hwnd](HRESULT r2, ICoreWebView2Controller* ctrl) -> HRESULT {
                            if (FAILED(r2) || !ctrl) {
                                erro(L"Não foi possível criar a janela do painel.");
                                DestroyWindow(hwnd);
                                return S_OK;
                            }
                            g_controle = ctrl;
                            g_controle->get_CoreWebView2(&g_web);
                            ComPtr<ICoreWebView2Settings> cfg;
                            g_web->get_Settings(&cfg);
                            cfg->put_IsStatusBarEnabled(FALSE);
                            cfg->put_AreDevToolsEnabled(FALSE);
                            RECT rc;
                            GetClientRect(hwnd, &rc);
                            g_controle->put_Bounds(rc);
                            g_web->Navigate(URL);
                            return S_OK;
                        }).Get());
                return S_OK;
            }).Get());
    if (FAILED(hr)) {
        erro(L"O WebView2 Runtime não está instalado neste computador.");
        DestroyWindow(hwnd);
    }
}

int WINAPI wWinMain(HINSTANCE inst, HINSTANCE, PWSTR, int mostrar) {
    SetProcessDpiAwarenessContext(DPI_AWARENESS_CONTEXT_PER_MONITOR_AWARE_V2);

    // Uma janela por vez
    HANDLE unico = CreateMutexW(nullptr, TRUE, L"SIG-LogiTech-Aplicativo");
    if (GetLastError() == ERROR_ALREADY_EXISTS) {
        HWND outra = FindWindowW(L"SIGLogiTechJanela", nullptr);
        if (outra) { ShowWindow(outra, SW_RESTORE); SetForegroundWindow(outra); }
        return 0;
    }

    // Pasta do executável = pasta do projeto (onde ficam Frontend\ e Executar codigo\)
    wchar_t exe[MAX_PATH];
    GetModuleFileNameW(nullptr, exe, MAX_PATH);
    g_base = exe;
    g_base = g_base.substr(0, g_base.find_last_of(L'\\'));
    if (!existe(g_base + L"\\Frontend\\server.js")) {
        erro(L"Coloque o SIG-LogiTech.exe na pasta do projeto, ao lado da pasta Frontend.");
        return 1;
    }

    wchar_t perfil[MAX_PATH];
    SHGetFolderPathW(nullptr, CSIDL_PROFILE, nullptr, 0, perfil);
    std::wstring pg = std::wstring(perfil) + L"\\PostgreSQL16";
    g_pgCtl = pg + L"\\pgsql\\bin\\pg_ctl.exe";
    g_pgData = pg + L"\\data";
    g_pgLog = pg + L"\\server.log";

    g_job = CreateJobObjectW(nullptr, nullptr);
    JOBOBJECT_EXTENDED_LIMIT_INFORMATION lim{};
    lim.BasicLimitInformation.LimitFlags = JOB_OBJECT_LIMIT_KILL_ON_JOB_CLOSE;
    SetInformationJobObject(g_job, JobObjectExtendedLimitInformation, &lim, sizeof lim);

    WSADATA wsa;
    WSAStartup(MAKEWORD(2, 2), &wsa);
    CoInitializeEx(nullptr, COINIT_APARTMENTTHREADED);

    WNDCLASSEXW wc{ sizeof wc };
    wc.lpfnWndProc = Janela;
    wc.hInstance = inst;
    wc.hCursor = LoadCursor(nullptr, IDC_ARROW);
    wc.hbrBackground = CreateSolidBrush(RGB(250, 250, 250));
    wc.lpszClassName = L"SIGLogiTechJanela";
    wc.hIcon = LoadIconW(inst, MAKEINTRESOURCEW(1));
    wc.hIconSm = wc.hIcon;
    RegisterClassExW(&wc);

    // Janela de 1360x880 (ajustada à escala da tela), centralizada
    HDC tela = GetDC(nullptr);
    int dpi = GetDeviceCaps(tela, LOGPIXELSX);
    ReleaseDC(nullptr, tela);
    int w = MulDiv(1360, dpi, 96), h = MulDiv(880, dpi, 96);
    RECT area;
    SystemParametersInfoW(SPI_GETWORKAREA, 0, &area, 0);
    w = min(w, (int)(area.right - area.left));
    h = min(h, (int)(area.bottom - area.top));
    int x = area.left + ((area.right - area.left) - w) / 2;
    int y = area.top + ((area.bottom - area.top) - h) / 2;

    HWND hwnd = CreateWindowExW(0, wc.lpszClassName, TITULO, WS_OVERLAPPEDWINDOW,
                                x, y, w, h, nullptr, nullptr, inst, nullptr);
    ShowWindow(hwnd, mostrar);
    UpdateWindow(hwnd);

    SetCursor(LoadCursor(nullptr, IDC_WAIT));
    if (!ligarServicos()) {
        desligarServicos();
        return 1;
    }
    criarWebView(hwnd);

    MSG m;
    while (GetMessageW(&m, nullptr, 0, 0) > 0) {
        TranslateMessage(&m);
        DispatchMessageW(&m);
    }

    if (g_controle) g_controle->Close();
    g_web.Reset();
    g_controle.Reset();
    desligarServicos();
    CoUninitialize();
    WSACleanup();
    if (unico) CloseHandle(unico);
    return 0;
}
