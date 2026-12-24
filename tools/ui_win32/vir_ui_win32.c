/*
 * tools/ui_win32/vir_ui_win32.c — Thin Windows Win32 Shell for vir.ui
 * ====================================================================
 * Provides ONLY OS-owned capabilities on Windows (window lifecycle, dark
 * titlebar via DWM, HiDPI scale factor, event loop with 8ms idle wait,
 * mouse/keyboard/scroll input, OS IME via imm32, clipboard, native file
 * dialogs, and RGBA->BGRA GDI StretchDIBits presentation).
 * Zero external dependencies: uses only standard Windows system DLLs
 * (user32, gdi32, imm32, comdlg32, dwmapi).
 */

#define UNICODE
#define _UNICODE
#define WIN32_LEAN_AND_MEAN

#include <windows.h>
#include <windowsx.h>
#include <commdlg.h>
#include <imm.h>
#include <dwmapi.h>
#include <stdint.h>
#include <stdlib.h>
#include <string.h>

#ifdef _MSC_VER
#pragma comment(lib, "user32.lib")
#pragma comment(lib, "gdi32.lib")
#pragma comment(lib, "imm32.lib")
#pragma comment(lib, "comdlg32.lib")
#pragma comment(lib, "dwmapi.lib")
#define VIR_API __declspec(dllexport)
#else
#define VIR_API __declspec(dllexport)
#endif

#ifndef DWMWA_USE_IMMERSIVE_DARK_MODE
#define DWMWA_USE_IMMERSIVE_DARK_MODE 20
#endif

typedef struct VirRawEvent {
    int64_t kind;
    double a;
    double b;
    int64_t c;
    char text[256];
} VirRawEvent;

typedef struct VirWin32Window {
    HWND hwnd;
    VirRawEvent *queue;
    size_t queueCount;
    size_t queueCapacity;
    double minWidth;
    double minHeight;
    double scaleFactor;
    int64_t cursorKind;
    int imeX;
    int imeY;
    uint8_t *bgraBuffer;
    int64_t bgraWidth;
    int64_t bgraHeight;
    size_t bgraCapacity;
} VirWin32Window;

static void push_event(VirWin32Window *win, VirRawEvent ev) {
    if (!win) return;
    if (win->queueCount >= win->queueCapacity) {
        size_t newCap = win->queueCapacity ? win->queueCapacity * 2 : 64;
        VirRawEvent *next = (VirRawEvent *)realloc(win->queue, newCap * sizeof(VirRawEvent));
        if (!next) return;
        win->queue = next;
        win->queueCapacity = newCap;
    }
    win->queue[win->queueCount++] = ev;
}

static int pop_event(VirWin32Window *win, VirRawEvent *outEv) {
    if (!win || win->queueCount == 0) return 0;
    *outEv = win->queue[0];
    if (win->queueCount > 1) {
        memmove(&win->queue[0], &win->queue[1], (win->queueCount - 1) * sizeof(VirRawEvent));
    }
    win->queueCount--;
    return 1;
}

static wchar_t *utf8_to_wide(const char *utf8) {
    if (!utf8) return NULL;
    int needed = MultiByteToWideChar(CP_UTF8, 0, utf8, -1, NULL, 0);
    if (needed <= 0) return NULL;
    wchar_t *wide = (wchar_t *)calloc((size_t)needed, sizeof(wchar_t));
    if (!wide) return NULL;
    MultiByteToWideChar(CP_UTF8, 0, utf8, -1, wide, needed);
    return wide;
}

static double query_window_scale(HWND hwnd) {
    UINT dpi = 96;
    HMODULE user32 = GetModuleHandleW(L"user32.dll");
    if (user32) {
        typedef UINT (WINAPI *GetDpiForWindowFn)(HWND);
        GetDpiForWindowFn fn = (GetDpiForWindowFn)GetProcAddress(user32, "GetDpiForWindow");
        if (fn && hwnd) {
            dpi = fn(hwnd);
        }
    }
    if (dpi == 0) dpi = 96;
    return (double)dpi / 96.0;
}

static int64_t map_vk_to_keycode(WPARAM vk) {
    switch (vk) {
        case VK_RETURN: return 1;
        case VK_ESCAPE: return 2;
        case VK_BACK:   return 3;
        case VK_DELETE: return 4;
        case VK_TAB:    return 5;
        case VK_SPACE:  return 6;
        case VK_UP:     return 7;
        case VK_DOWN:   return 8;
        case VK_LEFT:   return 9;
        case VK_RIGHT:  return 10;
        default:        return 0;
    }
}

static HCURSOR resolve_cursor(int64_t cursorKind) {
    if (cursorKind == 1) return LoadCursorW(NULL, IDC_HAND);
    if (cursorKind == 2) return LoadCursorW(NULL, IDC_IBEAM);
    if (cursorKind == 3) return LoadCursorW(NULL, IDC_SIZEWE);
    if (cursorKind == 4) return LoadCursorW(NULL, IDC_SIZENS);
    return LoadCursorW(NULL, IDC_ARROW);
}

static LRESULT CALLBACK vir_wnd_proc(HWND hwnd, UINT msg, WPARAM wParam, LPARAM lParam) {
    VirWin32Window *win = (VirWin32Window *)GetWindowLongPtrW(hwnd, GWLP_USERDATA);

    switch (msg) {
        case WM_NCCREATE: {
            CREATESTRUCTW *cs = (CREATESTRUCTW *)lParam;
            SetWindowLongPtrW(hwnd, GWLP_USERDATA, (LONG_PTR)cs->lpCreateParams);
            return DefWindowProcW(hwnd, msg, wParam, lParam);
        }
        case WM_SETCURSOR: {
            if (win && LOWORD(lParam) == HTCLIENT) {
                SetCursor(resolve_cursor(win->cursorKind));
                return TRUE;
            }
            break;
        }
        case WM_GETMINMAXINFO: {
            if (win && win->minWidth > 0 && win->minHeight > 0) {
                MINMAXINFO *mmi = (MINMAXINFO *)lParam;
                mmi->ptMinTrackSize.x = (LONG)(win->minWidth * win->scaleFactor);
                mmi->ptMinTrackSize.y = (LONG)(win->minHeight * win->scaleFactor);
                return 0;
            }
            break;
        }
        case WM_SIZE: {
            if (win) {
                double scale = win->scaleFactor > 0 ? win->scaleFactor : 1.0;
                VirRawEvent ev;
                memset(&ev, 0, sizeof(ev));
                ev.kind = 1; /* WindowResized */
                ev.a = (double)LOWORD(lParam) / scale;
                ev.b = (double)HIWORD(lParam) / scale;
                push_event(win, ev);
            }
            return 0;
        }
        case WM_DPICHANGED: {
            if (win) {
                UINT newDpi = HIWORD(wParam);
                win->scaleFactor = newDpi > 0 ? (double)newDpi / 96.0 : 1.0;
                RECT *suggested = (RECT *)lParam;
                if (suggested) {
                    SetWindowPos(hwnd, NULL, suggested->left, suggested->top,
                                 suggested->right - suggested->left,
                                 suggested->bottom - suggested->top,
                                 SWP_NOZORDER | SWP_NOACTIVATE);
                }
                VirRawEvent ev;
                memset(&ev, 0, sizeof(ev));
                ev.kind = 2; /* ScaleFactorChanged */
                ev.a = win->scaleFactor;
                push_event(win, ev);
            }
            return 0;
        }
        case WM_MOUSEMOVE: {
            if (win) {
                double scale = win->scaleFactor > 0 ? win->scaleFactor : 1.0;
                VirRawEvent ev;
                memset(&ev, 0, sizeof(ev));
                ev.kind = 3; /* PointerMoved */
                ev.a = (double)GET_X_LPARAM(lParam) / scale;
                ev.b = (double)GET_Y_LPARAM(lParam) / scale;
                push_event(win, ev);
            }
            return 0;
        }
        case WM_LBUTTONDOWN: {
            if (win) {
                SetCapture(hwnd);
                double scale = win->scaleFactor > 0 ? win->scaleFactor : 1.0;
                VirRawEvent ev;
                memset(&ev, 0, sizeof(ev));
                ev.kind = 4; /* PointerDown */
                ev.a = (double)GET_X_LPARAM(lParam) / scale;
                ev.b = (double)GET_Y_LPARAM(lParam) / scale;
                ev.c = 1;
                push_event(win, ev);
            }
            return 0;
        }
        case WM_LBUTTONUP: {
            if (win) {
                ReleaseCapture();
                double scale = win->scaleFactor > 0 ? win->scaleFactor : 1.0;
                VirRawEvent ev;
                memset(&ev, 0, sizeof(ev));
                ev.kind = 5; /* PointerUp */
                ev.a = (double)GET_X_LPARAM(lParam) / scale;
                ev.b = (double)GET_Y_LPARAM(lParam) / scale;
                ev.c = 1;
                push_event(win, ev);
            }
            return 0;
        }
        case WM_MOUSEWHEEL: {
            if (win) {
                VirRawEvent ev;
                memset(&ev, 0, sizeof(ev));
                ev.kind = 6; /* ScrollWheel */
                ev.a = 0.0;
                ev.b = (double)GET_WHEEL_DELTA_WPARAM(wParam) / (double)WHEEL_DELTA * 40.0;
                push_event(win, ev);
            }
            return 0;
        }
        case WM_KEYDOWN: {
            if (win) {
                int64_t mapped = map_vk_to_keycode(wParam);
                if (mapped != 0) {
                    VirRawEvent ev;
                    memset(&ev, 0, sizeof(ev));
                    ev.kind = 7; /* KeyDown */
                    ev.c = mapped;
                    push_event(win, ev);
                }
            }
            return 0;
        }
        case WM_CHAR: {
            if (win && wParam >= 32) {
                wchar_t wch[2] = { (wchar_t)wParam, 0 };
                VirRawEvent ev;
                memset(&ev, 0, sizeof(ev));
                ev.kind = 9; /* TextInput */
                WideCharToMultiByte(CP_UTF8, 0, wch, 1, ev.text, (int)sizeof(ev.text) - 1, NULL, NULL);
                push_event(win, ev);
            }
            return 0;
        }
        case WM_IME_COMPOSITION: {
            if (win && (lParam & GCS_COMPSTR)) {
                HIMC himc = ImmGetContext(hwnd);
                if (himc) {
                    LONG byteLen = ImmGetCompositionStringW(himc, GCS_COMPSTR, NULL, 0);
                    if (byteLen > 0) {
                        wchar_t *wbuf = (wchar_t *)calloc((size_t)(byteLen / 2 + 2), sizeof(wchar_t));
                        if (wbuf) {
                            ImmGetCompositionStringW(himc, GCS_COMPSTR, wbuf, (DWORD)byteLen);
                            VirRawEvent ev;
                            memset(&ev, 0, sizeof(ev));
                            ev.kind = 10; /* ImeUpdate */
                            WideCharToMultiByte(CP_UTF8, 0, wbuf, -1, ev.text, (int)sizeof(ev.text) - 1, NULL, NULL);
                            push_event(win, ev);
                            free(wbuf);
                        }
                    }
                    ImmReleaseContext(hwnd, himc);
                }
            }
            break;
        }
        case WM_PAINT: {
            PAINTSTRUCT ps;
            HDC hdc = BeginPaint(hwnd, &ps);
            if (win && win->bgraBuffer && win->bgraWidth > 0 && win->bgraHeight > 0) {
                BITMAPINFO bmi;
                memset(&bmi, 0, sizeof(bmi));
                bmi.bmiHeader.biSize = sizeof(BITMAPINFOHEADER);
                bmi.bmiHeader.biWidth = (LONG)win->bgraWidth;
                bmi.bmiHeader.biHeight = -(LONG)win->bgraHeight; /* top-down */
                bmi.bmiHeader.biPlanes = 1;
                bmi.bmiHeader.biBitCount = 32;
                bmi.bmiHeader.biCompression = BI_RGB;
                RECT rc;
                GetClientRect(hwnd, &rc);
                StretchDIBits(
                    hdc, 0, 0, rc.right - rc.left, rc.bottom - rc.top,
                    0, 0, (int)win->bgraWidth, (int)win->bgraHeight,
                    win->bgraBuffer, &bmi, DIB_RGB_COLORS, SRCCOPY
                );
            }
            EndPaint(hwnd, &ps);
            return 0;
        }
        case WM_CLOSE: {
            if (win) {
                VirRawEvent ev;
                memset(&ev, 0, sizeof(ev));
                ev.kind = 12; /* CloseRequested */
                push_event(win, ev);
            }
            return 0;
        }
        default:
            break;
    }
    return DefWindowProcW(hwnd, msg, wParam, lParam);
}

VIR_API int64_t vir_ui_win32_is_available(void) {
    return 1;
}

VIR_API void *vir_ui_win32_app_create(void) {
    HMODULE user32 = GetModuleHandleW(L"user32.dll");
    if (user32) {
        typedef BOOL (WINAPI *SetProcessDpiAwarenessContextFn)(HANDLE);
        SetProcessDpiAwarenessContextFn fn =
            (SetProcessDpiAwarenessContextFn)GetProcAddress(user32, "SetProcessDpiAwarenessContext");
        if (fn) {
            fn((HANDLE)-4); /* DPI_AWARENESS_CONTEXT_PER_MONITOR_AWARE_V2 */
        }
    }
    WNDCLASSEXW wc;
    memset(&wc, 0, sizeof(wc));
    wc.cbSize = sizeof(wc);
    wc.style = CS_HREDRAW | CS_VREDRAW;
    wc.lpfnWndProc = vir_wnd_proc;
    wc.hInstance = GetModuleHandleW(NULL);
    wc.hCursor = LoadCursorW(NULL, IDC_ARROW);
    wc.lpszClassName = L"VirUiWin32WindowClass";
    RegisterClassExW(&wc);
    return (void *)(uintptr_t)1;
}

VIR_API void *vir_ui_win32_window_open(
    void *appPtr,
    const char *titleUtf8,
    double width,
    double height,
    double minWidth,
    double minHeight,
    int64_t isResizable
) {
    (void)appPtr;
    VirWin32Window *win = (VirWin32Window *)calloc(1, sizeof(VirWin32Window));
    if (!win) return NULL;
    win->queueCapacity = 64;
    win->queue = (VirRawEvent *)calloc(win->queueCapacity, sizeof(VirRawEvent));
    win->minWidth = minWidth;
    win->minHeight = minHeight;
    win->scaleFactor = 1.0;

    DWORD style = WS_OVERLAPPED | WS_CAPTION | WS_SYSMENU | WS_MINIMIZEBOX;
    if (isResizable) {
        style |= WS_THICKFRAME | WS_MAXIMIZEBOX;
    }

    RECT rc = { 0, 0, (LONG)(width > 0 ? width : 800), (LONG)(height > 0 ? height : 600) };
    AdjustWindowRect(&rc, style, FALSE);

    wchar_t *wTitle = utf8_to_wide(titleUtf8 ? titleUtf8 : "Vir UI");
    HWND hwnd = CreateWindowExW(
        0,
        L"VirUiWin32WindowClass",
        wTitle ? wTitle : L"Vir UI",
        style,
        CW_USEDEFAULT, CW_USEDEFAULT,
        rc.right - rc.left, rc.bottom - rc.top,
        NULL, NULL, GetModuleHandleW(NULL), win
    );
    free(wTitle);
    if (!hwnd) {
        free(win->queue);
        free(win);
        return NULL;
    }

    win->hwnd = hwnd;
    win->scaleFactor = query_window_scale(hwnd);
    if (win->scaleFactor > 1.01) {
        RECT scaledRc = {
            0, 0,
            (LONG)((width > 0 ? width : 800) * win->scaleFactor + 0.5),
            (LONG)((height > 0 ? height : 600) * win->scaleFactor + 0.5)
        };
        AdjustWindowRect(&scaledRc, style, FALSE);
        SetWindowPos(hwnd, NULL, 0, 0,
                     scaledRc.right - scaledRc.left,
                     scaledRc.bottom - scaledRc.top,
                     SWP_NOMOVE | SWP_NOZORDER);
    }

    BOOL useDark = TRUE;
    DwmSetWindowAttribute(hwnd, DWMWA_USE_IMMERSIVE_DARK_MODE, &useDark, sizeof(useDark));

    ShowWindow(hwnd, SW_SHOW);
    UpdateWindow(hwnd);
    return (void *)win;
}

VIR_API void vir_ui_win32_window_set_title(void *winPtr, const char *titleUtf8) {
    if (!winPtr || !titleUtf8) return;
    VirWin32Window *win = (VirWin32Window *)winPtr;
    wchar_t *wTitle = utf8_to_wide(titleUtf8);
    if (wTitle) {
        SetWindowTextW(win->hwnd, wTitle);
        free(wTitle);
    }
}

VIR_API void vir_ui_win32_window_set_cursor(void *winPtr, int64_t cursorKind) {
    if (!winPtr) return;
    VirWin32Window *win = (VirWin32Window *)winPtr;
    win->cursorKind = cursorKind;
    SetCursor(resolve_cursor(cursorKind));
}

VIR_API double vir_ui_win32_window_scale_factor(void *winPtr) {
    if (!winPtr) return 1.0;
    VirWin32Window *win = (VirWin32Window *)winPtr;
    win->scaleFactor = query_window_scale(win->hwnd);
    return win->scaleFactor;
}

VIR_API int64_t vir_ui_win32_window_width(void *winPtr) {
    if (!winPtr) return 0;
    VirWin32Window *win = (VirWin32Window *)winPtr;
    RECT rc;
    if (!GetClientRect(win->hwnd, &rc)) return 0;
    double scale = win->scaleFactor > 0 ? win->scaleFactor : 1.0;
    return (int64_t)((double)(rc.right - rc.left) / scale + 0.5);
}

VIR_API int64_t vir_ui_win32_window_height(void *winPtr) {
    if (!winPtr) return 0;
    VirWin32Window *win = (VirWin32Window *)winPtr;
    RECT rc;
    if (!GetClientRect(win->hwnd, &rc)) return 0;
    double scale = win->scaleFactor > 0 ? win->scaleFactor : 1.0;
    return (int64_t)((double)(rc.bottom - rc.top) / scale + 0.5);
}

VIR_API void vir_ui_win32_window_set_ime_rect(void *winPtr, double x, double y, double width, double height) {
    (void)width; (void)height;
    if (!winPtr) return;
    VirWin32Window *win = (VirWin32Window *)winPtr;
    win->imeX = (int)(x * win->scaleFactor);
    win->imeY = (int)(y * win->scaleFactor);
    HIMC himc = ImmGetContext(win->hwnd);
    if (himc) {
        COMPOSITIONFORM cf;
        memset(&cf, 0, sizeof(cf));
        cf.dwStyle = CFS_POINT;
        cf.ptCurrentPos.x = win->imeX;
        cf.ptCurrentPos.y = win->imeY;
        ImmSetCompositionWindow(himc, &cf);
        ImmReleaseContext(win->hwnd, himc);
    }
}

VIR_API int64_t vir_ui_win32_window_present_rgba(
    void *winPtr,
    const void *rgbaPixels,
    int64_t pixelWidth,
    int64_t pixelHeight,
    int64_t stride
) {
    if (!winPtr || !rgbaPixels || pixelWidth <= 0 || pixelHeight <= 0 || stride <= 0) return 0;
    VirWin32Window *win = (VirWin32Window *)winPtr;
    size_t needed = (size_t)pixelWidth * (size_t)pixelHeight * 4;
    if (needed > win->bgraCapacity) {
        uint8_t *next = (uint8_t *)realloc(win->bgraBuffer, needed);
        if (!next) return 0;
        win->bgraBuffer = next;
        win->bgraCapacity = needed;
    }
    const uint8_t *src = (const uint8_t *)rgbaPixels;
    uint8_t *dst = win->bgraBuffer;
    for (int64_t y = 0; y < pixelHeight; y++) {
        const uint8_t *rowSrc = src + y * stride;
        uint8_t *rowDst = dst + y * pixelWidth * 4;
        for (int64_t x = 0; x < pixelWidth; x++) {
            rowDst[x * 4 + 0] = rowSrc[x * 4 + 2]; /* B */
            rowDst[x * 4 + 1] = rowSrc[x * 4 + 1]; /* G */
            rowDst[x * 4 + 2] = rowSrc[x * 4 + 0]; /* R */
            rowDst[x * 4 + 3] = rowSrc[x * 4 + 3]; /* A */
        }
    }
    win->bgraWidth = pixelWidth;
    win->bgraHeight = pixelHeight;

    HDC hdc = GetDC(win->hwnd);
    if (hdc) {
        BITMAPINFO bmi;
        memset(&bmi, 0, sizeof(bmi));
        bmi.bmiHeader.biSize = sizeof(BITMAPINFOHEADER);
        bmi.bmiHeader.biWidth = (LONG)pixelWidth;
        bmi.bmiHeader.biHeight = -(LONG)pixelHeight;
        bmi.bmiHeader.biPlanes = 1;
        bmi.bmiHeader.biBitCount = 32;
        bmi.bmiHeader.biCompression = BI_RGB;
        RECT rc;
        GetClientRect(win->hwnd, &rc);
        StretchDIBits(
            hdc, 0, 0, rc.right - rc.left, rc.bottom - rc.top,
            0, 0, (int)pixelWidth, (int)pixelHeight,
            win->bgraBuffer, &bmi, DIB_RGB_COLORS, SRCCOPY
        );
        ReleaseDC(win->hwnd, hdc);
    }
    return 1;
}

VIR_API int64_t vir_ui_win32_poll_event(
    void *winPtr,
    int64_t *outKind,
    int64_t *outAMilli,
    int64_t *outBMilli,
    int64_t *outC,
    char *outTextBuf,
    int64_t maxTextLen
) {
    if (!winPtr) return 0;
    VirWin32Window *win = (VirWin32Window *)winPtr;
    MSG msg;
    if (win->queueCount == 0 && !PeekMessageW(&msg, NULL, 0, 0, PM_NOREMOVE)) {
        MsgWaitForMultipleObjects(0, NULL, FALSE, 8, QS_ALLINPUT);
    }
    while (PeekMessageW(&msg, NULL, 0, 0, PM_REMOVE)) {
        TranslateMessage(&msg);
        DispatchMessageW(&msg);
    }
    VirRawEvent ev;
    if (!pop_event(win, &ev)) return 0;
    if (outKind) *outKind = ev.kind;
    if (outAMilli) *outAMilli = (int64_t)(ev.a * 1000.0);
    if (outBMilli) *outBMilli = (int64_t)(ev.b * 1000.0);
    if (outC) *outC = ev.c;
    if (outTextBuf && maxTextLen > 0) {
        strncpy(outTextBuf, ev.text, (size_t)maxTextLen - 1);
        outTextBuf[maxTextLen - 1] = '\0';
    }
    return 1;
}

VIR_API int64_t vir_ui_win32_clipboard_read(char *outBuf, int64_t maxLen) {
    if (!outBuf || maxLen <= 0) return 0;
    outBuf[0] = '\0';
    if (!OpenClipboard(NULL)) return 0;
    HANDLE hData = GetClipboardData(CF_UNICODETEXT);
    int64_t written = 0;
    if (hData) {
        const wchar_t *wText = (const wchar_t *)GlobalLock(hData);
        if (wText) {
            int n = WideCharToMultiByte(CP_UTF8, 0, wText, -1, outBuf, (int)maxLen, NULL, NULL);
            if (n > 1) written = n - 1;
            GlobalUnlock(hData);
        }
    }
    CloseClipboard();
    return written;
}

VIR_API int64_t vir_ui_win32_clipboard_write(const char *textUtf8) {
    if (!textUtf8) return 0;
    wchar_t *wText = utf8_to_wide(textUtf8);
    if (!wText) return 0;
    size_t bytes = (wcslen(wText) + 1) * sizeof(wchar_t);
    HGLOBAL hMem = GlobalAlloc(GMEM_MOVEABLE, bytes);
    if (!hMem) { free(wText); return 0; }
    void *dst = GlobalLock(hMem);
    if (dst) {
        memcpy(dst, wText, bytes);
        GlobalUnlock(hMem);
    }
    free(wText);
    if (!OpenClipboard(NULL)) { GlobalFree(hMem); return 0; }
    EmptyClipboard();
    SetClipboardData(CF_UNICODETEXT, hMem);
    CloseClipboard();
    return 1;
}

VIR_API int64_t vir_ui_win32_open_file_dialog(const char *titleUtf8, char *outPathBuf, int64_t maxLen) {
    if (!outPathBuf || maxLen <= 0) return 0;
    wchar_t fileBuf[MAX_PATH] = {0};
    wchar_t *wTitle = utf8_to_wide(titleUtf8 ? titleUtf8 : "Open File");
    OPENFILENAMEW ofn;
    memset(&ofn, 0, sizeof(ofn));
    ofn.lStructSize = sizeof(ofn);
    ofn.lpstrFile = fileBuf;
    ofn.nMaxFile = MAX_PATH;
    ofn.lpstrTitle = wTitle;
    ofn.Flags = OFN_PATHMUSTEXIST | OFN_FILEMUSTEXIST;
    int64_t result = 0;
    if (GetOpenFileNameW(&ofn)) {
        int n = WideCharToMultiByte(CP_UTF8, 0, fileBuf, -1, outPathBuf, (int)maxLen, NULL, NULL);
        if (n > 1) result = n - 1;
    }
    free(wTitle);
    return result;
}

VIR_API int64_t vir_ui_win32_save_file_dialog(const char *titleUtf8, const char *defaultNameUtf8, char *outPathBuf, int64_t maxLen) {
    if (!outPathBuf || maxLen <= 0) return 0;
    wchar_t fileBuf[MAX_PATH] = {0};
    if (defaultNameUtf8) {
        wchar_t *wDef = utf8_to_wide(defaultNameUtf8);
        if (wDef) {
            wcsncpy(fileBuf, wDef, MAX_PATH - 1);
            free(wDef);
        }
    }
    wchar_t *wTitle = utf8_to_wide(titleUtf8 ? titleUtf8 : "Save File");
    OPENFILENAMEW ofn;
    memset(&ofn, 0, sizeof(ofn));
    ofn.lStructSize = sizeof(ofn);
    ofn.lpstrFile = fileBuf;
    ofn.nMaxFile = MAX_PATH;
    ofn.lpstrTitle = wTitle;
    ofn.Flags = OFN_OVERWRITEPROMPT;
    int64_t result = 0;
    if (GetSaveFileNameW(&ofn)) {
        int n = WideCharToMultiByte(CP_UTF8, 0, fileBuf, -1, outPathBuf, (int)maxLen, NULL, NULL);
        if (n > 1) result = n - 1;
    }
    free(wTitle);
    return result;
}

VIR_API void vir_ui_win32_window_close(void *winPtr) {
    if (!winPtr) return;
    VirWin32Window *win = (VirWin32Window *)winPtr;
    if (win->hwnd) {
        DestroyWindow(win->hwnd);
        win->hwnd = NULL;
    }
    free(win->queue);
    free(win->bgraBuffer);
    free(win);
}

VIR_API void vir_ui_win32_app_quit(void *appPtr) {
    (void)appPtr;
    PostQuitMessage(0);
}
