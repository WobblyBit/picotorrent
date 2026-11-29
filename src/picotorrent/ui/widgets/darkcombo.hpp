#pragma once

#include <windows.h>
#include <commctrl.h>
#include <uxtheme.h>
#include <wx/wx.h>
#include <wx/notebook.h>

#pragma comment(lib, "comctl32.lib")
#pragma comment(lib, "uxtheme.lib")

namespace pt::UI::Widgets
{
    // In dark mode the themed native list (the drop-down of a wxChoice / wxComboBox, and wxListBox)
    // paints its highlighted row white with white text. Switch the list to classic drawing, which
    // uses the system highlight colours, and colour its other rows dark through WM_CTLCOLORLISTBOX.
    namespace detail
    {
        constexpr COLORREF kBack = RGB(32, 32, 32);
        constexpr COLORREF kText = RGB(255, 255, 255);

        inline LRESULT CALLBACK ParentProc(HWND hwnd, UINT msg, WPARAM wp, LPARAM lp, UINT_PTR, DWORD_PTR)
        {
            if (msg == WM_CTLCOLORLISTBOX)
            {
                static HBRUSH brush = CreateSolidBrush(kBack);
                HDC dc = reinterpret_cast<HDC>(wp);
                SetTextColor(dc, kText);
                SetBkColor(dc, kBack);
                return reinterpret_cast<LRESULT>(brush);
            }

            return DefSubclassProc(hwnd, msg, wp, lp);
        }

        // Controls with a native sunken border (text fields, spin boxes, list views, property grid)
        // get a bright 2 px white frame in dark mode; repaint it after the default border drawing.
        inline LRESULT CALLBACK BorderProc(HWND hwnd, UINT msg, WPARAM wp, LPARAM lp, UINT_PTR, DWORD_PTR)
        {
            LRESULT const result = DefSubclassProc(hwnd, msg, wp, lp);

            if (msg == WM_NCPAINT)
            {
                RECT rc;
                GetWindowRect(hwnd, &rc);
                OffsetRect(&rc, -rc.left, -rc.top);

                if (HDC dc = GetWindowDC(hwnd))
                {
                    HBRUSH outer = CreateSolidBrush(RGB(80, 80, 80));
                    HBRUSH inner = CreateSolidBrush(RGB(32, 32, 32));
                    FrameRect(dc, &rc, outer);
                    InflateRect(&rc, -1, -1);
                    FrameRect(dc, &rc, inner);
                    DeleteObject(outer);
                    DeleteObject(inner);
                    ReleaseDC(hwnd, dc);
                }
            }

            return result;
        }

    // The native tab control has no dark visual style, so in dark mode its strip is painted by hand:
        // flat dark background, grey labels, the selected tab white with an accent underline.
        inline LRESULT CALLBACK DarkTabProc(HWND hwnd, UINT msg, WPARAM wp, LPARAM lp, UINT_PTR, DWORD_PTR)
        {
            if (msg == WM_ERASEBKGND) { return 1; }

            if (msg == WM_PAINT)
            {
                PAINTSTRUCT ps;
                HDC dc = BeginPaint(hwnd, &ps);
                RECT rc;
                GetClientRect(hwnd, &rc);

                HBRUSH back = CreateSolidBrush(RGB(32, 32, 32));
                FillRect(dc, &rc, back);
                DeleteObject(back);

                HFONT font = reinterpret_cast<HFONT>(SendMessage(hwnd, WM_GETFONT, 0, 0));
                HGDIOBJ oldFont = SelectObject(dc, font);
                SetBkMode(dc, TRANSPARENT);

                int const count = TabCtrl_GetItemCount(hwnd);
                int const sel = TabCtrl_GetCurSel(hwnd);
                int stripBottom = 0;

                for (int i = 0; i < count; i++)
                {
                    RECT r;
                    TabCtrl_GetItemRect(hwnd, i, &r);
                    stripBottom = r.bottom > stripBottom ? r.bottom : stripBottom;

                    wchar_t text[128] = {};
                    TCITEMW item{};
                    item.mask = TCIF_TEXT;
                    item.pszText = text;
                    item.cchTextMax = 127;
                    SendMessage(hwnd, TCM_GETITEMW, i, reinterpret_cast<LPARAM>(&item));

                    SetTextColor(dc, i == sel ? RGB(255, 255, 255) : RGB(160, 160, 160));
                    DrawTextW(dc, text, -1, &r, DT_CENTER | DT_VCENTER | DT_SINGLELINE | DT_NOPREFIX);

                    if (i == sel)
                    {
                        HBRUSH accent = CreateSolidBrush(RGB(0, 150, 200));
                        RECT line{ r.left + 4, r.bottom - 2, r.right - 4, r.bottom };
                        FillRect(dc, &line, accent);
                        DeleteObject(accent);
                    }
                }

                // thin separator under the strip
                HBRUSH sep = CreateSolidBrush(RGB(58, 58, 58));
                RECT line{ rc.left, stripBottom, rc.right, stripBottom + 1 };
                FillRect(dc, &line, sep);
                DeleteObject(sep);

                SelectObject(dc, oldFont);
                EndPaint(hwnd, &ps);
                return 0;
            }

            return DefSubclassProc(hwnd, msg, wp, lp);
        }

        inline void Fix(HWND list, HWND parent)
        {
            if (!list || !parent) { return; }
            SetWindowTheme(list, L"", L"");
            SetWindowSubclass(parent, ParentProc, 1, 0);
        }
    }

    // Borderless in dark mode (the native sunken border is a bright white frame there), the default
    // border otherwise, so light mode is left exactly as it was.
    inline long ListBorder()
    {
        return wxSystemSettings::GetAppearance().IsDark() ? wxBORDER_NONE : wxBORDER_DEFAULT;
    }

    // Paints the tab strip of a wxNotebook in the dark palette (the native tab control has no dark style).
    inline void DarkenNotebook(wxNotebook* nb)
    {
        if (!wxSystemSettings::GetAppearance().IsDark()) { return; }
        SetWindowSubclass(reinterpret_cast<HWND>(nb->GetHWND()), detail::DarkTabProc, 1, 0);
    }

    // Applies the fix to every choice, combo box and list box below (and including) root.
    inline void FixDarkLists(wxWindow* root)
    {
        if (!wxSystemSettings::GetAppearance().IsDark()) { return; }

        for (wxWindow* w : root->GetChildren())
        {
            FixDarkLists(w);

            if (auto* nb = wxDynamicCast(w, wxNotebook)) { DarkenNotebook(nb); }

            if (HWND h = reinterpret_cast<HWND>(w->GetHWND()))
            {
                if (GetWindowLongPtr(h, GWL_EXSTYLE) & WS_EX_CLIENTEDGE)
                {
                    SetWindowSubclass(h, detail::BorderProc, 2, 0);
                    SetWindowPos(h, nullptr, 0, 0, 0, 0, SWP_NOMOVE | SWP_NOSIZE | SWP_NOZORDER | SWP_FRAMECHANGED);
                }
            }

            if (wxDynamicCast(w, wxChoice) || wxDynamicCast(w, wxComboBox))
            {
                COMBOBOXINFO info{ sizeof(info) };
                if (GetComboBoxInfo(reinterpret_cast<HWND>(w->GetHWND()), &info))
                {
                    detail::Fix(info.hwndList, reinterpret_cast<HWND>(w->GetParent()->GetHWND()));
                }
            }
            else if (wxDynamicCast(w, wxListBox))
            {
                detail::Fix(reinterpret_cast<HWND>(w->GetHWND()), reinterpret_cast<HWND>(w->GetParent()->GetHWND()));
            }
        }
    }
}
