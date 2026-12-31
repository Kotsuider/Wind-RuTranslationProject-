#define WIN32_LEAN_AND_MEAN
#include <windows.h>
#include <stdint.h>
#include <stdio.h>
#include <string.h>
#include <stdlib.h>
#include "winmm_proxy_names.h"

extern void* g_winmm_procs[WINMM_EXPORT_COUNT];

static HMODULE g_real_winmm = NULL;
static HMODULE g_self_module = NULL;
static int g_patches_installed = 0;

static wchar_t g_font_face[LF_FACESIZE] = L"Segoe UI";
static wchar_t g_dialog_face[LF_FACESIZE];
static wchar_t g_window_title[128] = L"Ветер: Дыхание сердца";
static int g_font_scale = 85;       /* percent, applied to -abs(cHeight) */
static int g_font_weight = 0;       /* 0 = keep engine weight, or e.g. 500/600 */
static int g_force_face = 0;        /* 0 = allow in-game font selection, 1 = always g_font_face */
static int g_enable_log = 0;        /* 1 = write wind_hook.log for diagnostics */

typedef HFONT (WINAPI *PFN_CreateFontA)(
    int, int, int, int, int, DWORD, DWORD, DWORD,
    DWORD, DWORD, DWORD, DWORD, DWORD, LPCSTR);
typedef DWORD (WINAPI *PFN_GetGlyphOutlineA)(
    HDC, UINT, UINT, LPGLYPHMETRICS, DWORD, LPVOID, const MAT2*);
typedef HWND (WINAPI *PFN_CreateWindowExA)(
    DWORD, LPCSTR, LPCSTR, DWORD, int, int, int, int,
    HWND, HMENU, HINSTANCE, LPVOID);

static PFN_CreateFontA g_orig_CreateFontA = NULL;
static PFN_GetGlyphOutlineA g_orig_GetGlyphOutlineA = NULL;
static PFN_CreateWindowExA g_orig_CreateWindowExA = NULL;

/* Addresses in WindRP.exe (ImageBase 0x00400000) */
#define ADDR_UPX_JMP_OEP          0x004EEB04u
#define ADDR_OEP                  0x004817D7u

#define ADDR_IAT_GetGlyphOutlineA 0x00499030u
#define ADDR_IAT_CreateFontA      0x0049903Cu
#define ADDR_IAT_CreateWindowExA  0x0049928Cu
#define ADDR_IAT_AppendMenuA      0x004992C8u
#define ADDR_IAT_MessageBoxA      0x00499318u

#define ADDR_CALL_GetGlyphOutline 0x00451EA7u
#define ADDR_PATCH_ORIGIN_CHECK   0x00427796u
#define ADDR_PATCH_ADVANCE_CALC   0x004277F4u
#define ADDR_PATCH_AA_BLIT1       0x0042709Bu
#define ADDR_PATCH_AA_BLIT2       0x00427544u
#define ADDR_PATCH_AA_OR80        0x00427571u
#define ADDR_PATCH_DASH_MANUAL    0x00451ED8u
#define ADDR_PATCH_ENUM_CHARSET   0x0043E8F6u
#define ADDR_PATCH_ENUM_PITCH     0x0043E9A3u

static void log_msg(const char* fmt, ...) {
    if (!g_enable_log) return;
    FILE* f = fopen("wind_hook.log", "a");
    if (!f) return;
    va_list ap;
    va_start(ap, fmt);
    vfprintf(f, fmt, ap);
    va_end(ap);
    fputc('\n', f);
    fclose(f);
}

static int patch_bytes(uintptr_t addr, const void* bytes, size_t len) {
    DWORD old_prot = 0;
    if (!VirtualProtect((LPVOID)addr, len, PAGE_EXECUTE_READWRITE, &old_prot)) {
        return 0;
    }
    memcpy((void*)addr, bytes, len);
    FlushInstructionCache(GetCurrentProcess(), (LPCVOID)addr, len);
    VirtualProtect((LPVOID)addr, len, old_prot, &old_prot);
    return 1;
}

static int patch_iat(uintptr_t iat_addr, void* new_fn, void** out_orig) {
    DWORD old_prot = 0;
    if (!VirtualProtect((LPVOID)iat_addr, sizeof(void*), PAGE_READWRITE, &old_prot)) {
        return 0;
    }
    if (out_orig) {
        *out_orig = *(void**)iat_addr;
    }
    *(void**)iat_addr = new_fn;
    VirtualProtect((LPVOID)iat_addr, sizeof(void*), old_prot, &old_prot);
    return 1;
}

static void load_config_and_fonts(void) {
    wchar_t ini_path[MAX_PATH] = {0};
    wchar_t dir_path[MAX_PATH] = {0};
    GetModuleFileNameW(g_self_module, dir_path, MAX_PATH);
    wchar_t* slash = wcsrchr(dir_path, L'\\');
    if (slash) *(slash + 1) = L'\0';

    wcscpy(ini_path, dir_path);
    wcscat(ini_path, L"wind_ru.ini");

    wchar_t font_file[MAX_PATH] = {0};
    GetPrivateProfileStringW(L"Font", L"Face", L"Segoe UI", g_font_face, LF_FACESIZE, ini_path);
    GetPrivateProfileStringW(L"Font", L"File", L"", font_file, MAX_PATH, ini_path);
    g_font_scale  = (int)GetPrivateProfileIntW(L"Font", L"SizeScale", 85, ini_path);
    g_font_weight = (int)GetPrivateProfileIntW(L"Font", L"Weight", 0, ini_path);
    g_force_face  = (int)GetPrivateProfileIntW(L"Font", L"ForceFace", 0, ini_path);
    g_enable_log  = (int)GetPrivateProfileIntW(L"Debug", L"Log", 0, ini_path);
    GetPrivateProfileStringW(L"Window", L"Title", L"Ветер: Дыхание сердца", g_window_title, 128, ini_path);

    if (g_font_scale < 50 || g_font_scale > 200) g_font_scale = 85;

    // The first menu can precede any dialogue (e.g. skip prologue).
    wcscpy(g_dialog_face, g_font_face);
    if (!g_force_face) {
        wchar_t params[MAX_PATH];
        if (wcslen(dir_path) + 20 < MAX_PATH) {
            swprintf(params, MAX_PATH, L"%lssave\\sysparams.txt", dir_path);
            FILE *fp = _wfopen(params, L"r");
            if (fp) {
                char line[256];
                while (fgets(line, sizeof(line), fp)) {
                    if (strncmp(line, "fontname\t", 9)) continue;
                    line[strcspn(line, "\r\n")] = 0;
                    if (line[9] && (unsigned char)line[9] < 128)
                        MultiByteToWideChar(CP_ACP, 0, line + 9, -1, g_dialog_face, LF_FACESIZE);
                    break;
                }
                fclose(fp);
            }
        }
    }

    if (font_file[0] != L'\0') {
        wchar_t full_font[MAX_PATH] = {0};
        wcscpy(full_font, dir_path);
        wcscat(full_font, font_file);
        int added = AddFontResourceExW(full_font, FR_PRIVATE, 0);
        log_msg("[font] AddFontResourceExW(%ls) -> %d", full_font, added);
    }
    log_msg("[font] Default face='%ls', scale=%d%%, weight=%d, force=%d",
            g_font_face, g_font_scale, g_font_weight, g_force_face);
}

static int is_japanese_default_face(const char* name) {
    if (!name || name[0] == '\0') return 1;
    /* Any high byte (Shift-JIS Japanese font name like ＭＳ ゴシック) */
    for (const unsigned char* p = (const unsigned char*)name; *p; ++p) {
        if (*p >= 0x80) return 1;
    }
    if (_stricmp(name, "MS Gothic") == 0 ||
        _stricmp(name, "MS PGothic") == 0 ||
        _stricmp(name, "MS UI Gothic") == 0 ||
        _stricmp(name, "MS Mincho") == 0 ||
        _stricmp(name, "MS PMincho") == 0) {
        return 1;
    }
    return 0;
}

static HFONT WINAPI hook_CreateFontA(
    int cHeight,
    int cWidth,
    int cEscapement,
    int cOrientation,
    int cWeight,
    DWORD bItalic,
    DWORD bUnderline,
    DWORD bStrikeOut,
    DWORD iCharSet,
    DWORD iOutPrecision,
    DWORD iClipPrecision,
    DWORD iQuality,
    DWORD iPitchAndFamily,
    LPCSTR pszFaceName
) {
    (void)cWidth;
    (void)iCharSet;
    (void)iOutPrecision;
    (void)iQuality;
    (void)iPitchAndFamily;

    wchar_t face_w[LF_FACESIZE] = {0};
    if (g_force_face || is_japanese_default_face(pszFaceName)) {
        wcsncpy(face_w, g_font_face, LF_FACESIZE - 1);
    } else {
        if (MultiByteToWideChar(CP_ACP, 0, pszFaceName, -1, face_w, LF_FACESIZE) == 0) {
            wcsncpy(face_w, g_font_face, LF_FACESIZE - 1);
        }
        wcscpy(g_dialog_face, face_w);
    }

    /* Use negative height (character height without empty internal leading) + scale */
    int abs_h = abs(cHeight);
    if (abs_h == 0) abs_h = 18;
    int scaled_h = -((abs_h * g_font_scale + 50) / 100);
    int weight = (g_font_weight > 0) ? g_font_weight : cWeight;

    return CreateFontW(
        scaled_h,
        0,
        cEscapement,
        cOrientation,
        weight,
        bItalic,
        bUnderline,
        bStrikeOut,
        RUSSIAN_CHARSET,
        OUT_TT_PRECIS,
        iClipPrecision,
        ANTIALIASED_QUALITY,
        DEFAULT_PITCH | FF_DONTCARE,
        face_w
    );
}

static UINT sjis_to_unicode(UINT uChar) {
    if (uChar == 0x81E1u || uChar == 0x8173u) return 0x00ABu; /* « */
    if (uChar == 0x81E2u || uChar == 0x8174u) return 0x00BBu; /* » */
    if (uChar == 0x815Cu) return 0x2014u;                     /* — */

    if (uChar <= 0xFFu) {
        return uChar;
    }

    char mb[2];
    mb[0] = (char)((uChar >> 8) & 0xFFu);
    mb[1] = (char)(uChar & 0xFFu);

    wchar_t wc = 0;
    if (MultiByteToWideChar(932, 0, mb, 2, &wc, 1) == 1) {
        return (UINT)wc;
    }
    return uChar;
}

static DWORD WINAPI hook_GetGlyphOutlineA(
    HDC hdc,
    UINT uChar,
    UINT fuFormat,
    LPGLYPHMETRICS lpgm,
    DWORD cjBuffer,
    LPVOID pvBuffer,
    const MAT2* lpmat2
) {
    UINT wch = sjis_to_unicode(uChar);
    /* Upgrade GGO_BITMAP / GGO_GRAY2_BITMAP / GGO_GRAY4_BITMAP to 65-level GGO_GRAY8_BITMAP */
    UINT fmt = fuFormat;
    if (fmt == GGO_BITMAP || fmt == GGO_GRAY2_BITMAP || fmt == GGO_GRAY4_BITMAP) {
        fmt = GGO_GRAY8_BITMAP;
    }
    return GetGlyphOutlineW(hdc, wch, fmt, lpgm, cjBuffer, pvBuffer, lpmat2);
}

static HWND WINAPI hook_CreateWindowExA(
    DWORD dwExStyle,
    LPCSTR lpClassName,
    LPCSTR lpWindowName,
    DWORD dwStyle,
    int X, int Y, int nWidth, int nHeight,
    HWND hWndParent,
    HMENU hMenu,
    HINSTANCE hInstance,
    LPVOID lpParam
) {
    HWND hwnd = g_orig_CreateWindowExA(
        dwExStyle, lpClassName, lpWindowName, dwStyle,
        X, Y, nWidth, nHeight, hWndParent, hMenu, hInstance, lpParam
    );
    if (hwnd && !(dwStyle & WS_CHILD) && lpWindowName && lpWindowName[0] != '\0') {
        SetWindowTextW(hwnd, g_window_title);
    }
    return hwnd;
}

/* Only the game's imports are patched. Keep command IDs, submenus and mnemonics. */
static BOOL WINAPI hook_AppendMenuA(HMENU menu, UINT flags, UINT_PTR id, LPCSTR text) {
    static const struct { const char *en; LPCWSTR ru; } labels[] = {
        {"Hide message panel (&H)", L"Скрыть окно текста (&H)"},
        {"Show message panel (&H)", L"Показать окно текста (&H)"},
        {"Autoplay mode (&A)",      L"Авточтение (&A)"},
        {"Skip mode (&K)",          L"Пропуск текста (&K)"},
        {"Quicksave (&Q)",          L"Быстрое сохранение (&Q)"},
        {"Save (&S)",               L"Сохранить (&S)"},
        {"Load (&L)",               L"Загрузить (&L)"},
        {"Configuration (&C)",      L"Настройки (&C)"},
        {"Switch display (&F)",     L"Сменить режим экрана (&F)"},
        {"Help (&H)",               L"Справка (&H)"},
        {"About... (&A)",           L"Об игре… (&A)"},
        {"Wind project page (&P)",  L"Сайт проекта Wind (&P)"},
        {"Game (&G)",               L"Игра (&G)"},
        {"Main menu (&M)",          L"Главное меню (&M)"},
        {"Exit program (&X)",       L"Выйти из игры (&X)"},
        {"Restore application (&R)", L"Восстановить окно (&R)"}
    };
    if (text && !(flags & (MF_SEPARATOR | MF_BITMAP | MF_OWNERDRAW))) {
        /* The English patch pads some captions with spaces. */
        size_t len = strlen(text);
        while (len && text[len - 1] == ' ') --len;
        for (size_t i = 0; i < sizeof(labels) / sizeof(labels[0]); ++i) {
            if (strlen(labels[i].en) == len && !memcmp(text, labels[i].en, len))
                return AppendMenuW(menu, flags, id, labels[i].ru);
        }
    }
    return AppendMenuA(menu, flags, id, text);
}

static int WINAPI hook_MessageBoxA(HWND owner, LPCSTR text, LPCSTR title, UINT type) {
    if (text && !strcmp(text, "Are you sure you want to exit the game?"))
        return MessageBoxW(owner, L"Вы действительно хотите выйти из игры?", g_window_title, type);
    if (text && !strcmp(text, "Are you sure you want to return to the main menu?"))
        return MessageBoxW(owner, L"Вернуться в главное меню?", g_window_title, type);
    return MessageBoxA(owner, text, title, type);
}

#include "choice_text.h"

void __stdcall install_runtime_patches(void) {
    if (g_patches_installed) return;
    g_patches_installed = 1;

    log_msg("[hook] install_runtime_patches() start");

    const uint8_t* check = (const uint8_t*)ADDR_CALL_GetGlyphOutline;
    if (!(check[0] == 0xFF && check[1] == 0x15 &&
          check[2] == 0x30 && check[3] == 0x90 && check[4] == 0x49 && check[5] == 0x00)) {
        log_msg("[hook] WARNING: Expected signature at 0x%08X not found", ADDR_CALL_GetGlyphOutline);
        return;
    }

    load_config_and_fonts();
    install_choice_text();

    /* 1. Patch IAT entries */
    patch_iat(ADDR_IAT_CreateFontA, (void*)hook_CreateFontA, (void**)&g_orig_CreateFontA);
    patch_iat(ADDR_IAT_GetGlyphOutlineA, (void*)hook_GetGlyphOutlineA, (void**)&g_orig_GetGlyphOutlineA);
    patch_iat(ADDR_IAT_CreateWindowExA, (void*)hook_CreateWindowExA, (void**)&g_orig_CreateWindowExA);
    patch_iat(ADDR_IAT_AppendMenuA, (void*)hook_AppendMenuA, NULL);
    patch_iat(ADDR_IAT_MessageBoxA, (void*)hook_MessageBoxA, NULL);

    /* 2. TrueType proportional advance (gmptGlyphOrigin.x + gmCellIncX) */
    const uint8_t* p1 = (const uint8_t*)ADDR_PATCH_ORIGIN_CHECK;
    const uint8_t* p2 = (const uint8_t*)ADDR_PATCH_ADVANCE_CALC;
    if (p1[0] == 0x84 && p1[1] == 0xC9 && p1[2] == 0x74 && p1[3] == 0x16 &&
        p2[0] == 0x8A && p2[1] == 0x86 && p2[2] == 0xFD && p2[3] == 0x01) {
        static const uint8_t nop4[4] = { 0x90, 0x90, 0x90, 0x90 };
        patch_bytes(ADDR_PATCH_ORIGIN_CHECK, nop4, sizeof(nop4));

        static const uint8_t adv_patch[15] = {
            0x0F, 0xBF, 0x86, 0xC8, 0x00, 0x00, 0x00, /* movsx eax, word ptr [esi + 0xC8] */
            0x2B, 0x86, 0xC0, 0x00, 0x00, 0x00,       /* sub   eax, dword ptr [esi + 0xC0] */
            0xEB, 0x51                                 /* jmp   0x00427854 */
        };
        patch_bytes(ADDR_PATCH_ADVANCE_CALC, adv_patch, sizeof(adv_patch));
        log_msg("[hook] Proportional TrueType advance patch applied");
    }

    /* 3. Upgrade 5-level lookup tables to smooth 65-level GGO_GRAY8_BITMAP (0..64 -> 0..256) */
    const uint8_t* aa1 = (const uint8_t*)ADDR_PATCH_AA_BLIT1;
    const uint8_t* aa2 = (const uint8_t*)ADDR_PATCH_AA_BLIT2;
    const uint8_t* aa3 = (const uint8_t*)ADDR_PATCH_AA_OR80;
    if (aa1[0] == 0x8B && aa1[1] == 0x1C && aa1[2] == 0x8D &&
        aa2[0] == 0x8B && aa2[1] == 0x0C && aa2[2] == 0x8D) {
        static const uint8_t lea_ebx[7] = { 0x8D, 0x1C, 0x8D, 0x00, 0x00, 0x00, 0x00 };
        static const uint8_t lea_ecx[7] = { 0x8D, 0x0C, 0x8D, 0x00, 0x00, 0x00, 0x00 };
        patch_bytes(ADDR_PATCH_AA_BLIT1, lea_ebx, sizeof(lea_ebx));
        patch_bytes(ADDR_PATCH_AA_BLIT2, lea_ecx, sizeof(lea_ecx));
        if (aa3[0] == 0x83 && aa3[1] == 0xC9 && aa3[2] == 0x80) {
            static const uint8_t nop3[3] = { 0x90, 0x90, 0x90 };
            patch_bytes(ADDR_PATCH_AA_OR80, nop3, sizeof(nop3));
        }
        log_msg("[hook] 65-level antialiasing patch applied");
    }

    /* 4. Render em-dash (0x815C) through font glyph instead of 1px manual bar */
    const uint8_t* dash = (const uint8_t*)ADDR_PATCH_DASH_MANUAL;
    if (dash[0] == 0x74 && dash[1] == 0x21) {
        static const uint8_t nop2[2] = { 0x90, 0x90 };
        patch_bytes(ADDR_PATCH_DASH_MANUAL, nop2, sizeof(nop2));
    }

    /* 5. EnumFontFamiliesExA: switch SHIFTJIS_CHARSET (0x80) -> RUSSIAN_CHARSET (0xCC)
          and allow all Cyrillic TrueType fonts (both proportional and monospace) */
    const uint8_t* ecs = (const uint8_t*)ADDR_PATCH_ENUM_CHARSET;
    if (ecs[0] == 0x80) {
        static const uint8_t ru_cs = RUSSIAN_CHARSET;
        patch_bytes(ADDR_PATCH_ENUM_CHARSET, &ru_cs, 1);
        log_msg("[hook] Font list charset patched to RUSSIAN_CHARSET");
    }
    const uint8_t* epitch = (const uint8_t*)ADDR_PATCH_ENUM_PITCH;
    if (epitch[0] == 0x8A && epitch[1] == 0x11 && epitch[2] == 0x8A && epitch[3] == 0x40) {
        static const uint8_t jmp_allow[2] = { 0xEB, 0x18 }; /* jmp 0x0043E9BD */
        patch_bytes(ADDR_PATCH_ENUM_PITCH, jmp_allow, sizeof(jmp_allow));
        log_msg("[hook] Font list pitch filter disabled (all Cyrillic fonts visible)");
    }

    log_msg("[hook] install_runtime_patches() done");
}

__attribute__((naked)) static void upx_oep_trampoline(void) {
    __asm__ __volatile__(
        "pushal\n\t"
        "pushfl\n\t"
        "call _install_runtime_patches@0\n\t"
        "popfl\n\t"
        "popal\n\t"
        "pushl $0x004817D7\n\t"
        "ret\n\t"
    );
}

static void init_winmm_proxy(void) {
    wchar_t path[MAX_PATH] = {0};
    UINT len = GetSystemDirectoryW(path, MAX_PATH - 16);
    if (len == 0) return;
    if (path[len - 1] != L'\\') wcscat(path, L"\\");
    wcscat(path, L"winmm.dll");
    g_real_winmm = LoadLibraryW(path);
    if (!g_real_winmm) return;
    for (int i = 0; i < WINMM_EXPORT_COUNT; i++) {
        g_winmm_procs[i] = (void*)GetProcAddress(g_real_winmm, g_winmm_names[i]);
    }
}

static void install_early_hook(void) {
    const uint8_t* upx_jmp = (const uint8_t*)ADDR_UPX_JMP_OEP;
    MEMORY_BASIC_INFORMATION mbi;
    if (VirtualQuery(upx_jmp, &mbi, sizeof(mbi)) &&
        mbi.State == MEM_COMMIT &&
        upx_jmp[0] == 0xE9 && upx_jmp[1] == 0xCE && upx_jmp[2] == 0x2C &&
        upx_jmp[3] == 0xF9 && upx_jmp[4] == 0xFF) {

        uint8_t jmp_stub[5];
        jmp_stub[0] = 0xE9;
        int32_t rel = (int32_t)((uintptr_t)upx_oep_trampoline - (ADDR_UPX_JMP_OEP + 5));
        memcpy(&jmp_stub[1], &rel, 4);
        patch_bytes(ADDR_UPX_JMP_OEP, jmp_stub, 5);
        return;
    }

    const uint8_t* unpacked_check = (const uint8_t*)ADDR_CALL_GetGlyphOutline;
    if (VirtualQuery(unpacked_check, &mbi, sizeof(mbi)) &&
        mbi.State == MEM_COMMIT &&
        unpacked_check[0] == 0xFF && unpacked_check[1] == 0x15) {
        install_runtime_patches();
        return;
    }
}

BOOL WINAPI DllMain(HINSTANCE hinstDLL, DWORD fdwReason, LPVOID lpvReserved) {
    (void)lpvReserved;
    if (fdwReason == DLL_PROCESS_ATTACH) {
        g_self_module = hinstDLL;
        DisableThreadLibraryCalls(hinstDLL);
        init_winmm_proxy();
        install_early_hook();
    } else if (fdwReason == DLL_PROCESS_DETACH) {
        if (g_real_winmm) {
            FreeLibrary(g_real_winmm);
            g_real_winmm = NULL;
        }
    }
    return TRUE;
}
