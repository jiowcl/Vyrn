;--------------------------------------------------------------------------------------------
;  Copyright (c) Ji-Feng Tsai. All rights reserved.
;  Code released under the MIT license.
;--------------------------------------------------------------------------------------------

; Vyrn IDE - Scintilla editor (tabs, find/replace, zoom, theme)
; PureBasic 6.41

CompilerIf Defined(Ide_Editor, #PB_Constant) = #False
  #Ide_Editor = #True

  CompilerIf Defined(SC_CP_UTF8, #PB_Constant) = #False
    #SC_CP_UTF8 = 65001
  CompilerEndIf
  CompilerIf Defined(SC_MARGIN_NUMBER, #PB_Constant) = #False
    #SC_MARGIN_NUMBER = 1
  CompilerEndIf
  CompilerIf Defined(SC_MOD_INSERTTEXT, #PB_Constant) = #False
    #SC_MOD_INSERTTEXT = $1
  CompilerEndIf
  CompilerIf Defined(SC_MOD_DELETETEXT, #PB_Constant) = #False
    #SC_MOD_DELETETEXT = $2
  CompilerEndIf
  CompilerIf Defined(SCN_MODIFIED, #PB_Constant) = #False
    #SCN_MODIFIED = 2012
  CompilerEndIf
  CompilerIf Defined(SCN_UPDATEUI, #PB_Constant) = #False
    #SCN_UPDATEUI = 2007
  CompilerEndIf
  CompilerIf Defined(SCI_SETMODEVENTMASK, #PB_Constant) = #False
    #SCI_SETMODEVENTMASK = 2351
  CompilerEndIf
  CompilerIf Defined(SCI_SETSCROLLWIDTHTRACKING, #PB_Constant) = #False
    #SCI_SETSCROLLWIDTHTRACKING = 2516
  CompilerEndIf
  CompilerIf Defined(SCI_EMPTYUNDOBUFFER, #PB_Constant) = #False
    #SCI_EMPTYUNDOBUFFER = 2175
  CompilerEndIf
  CompilerIf Defined(SC_EOL_LF, #PB_Constant) = #False
    #SC_EOL_LF = 2
  CompilerEndIf
  CompilerIf Defined(SC_MARGIN_SYMBOL, #PB_Constant) = #False
    #SC_MARGIN_SYMBOL = 0
  CompilerEndIf
  CompilerIf Defined(SC_MARK_SHORTARROW, #PB_Constant) = #False
    #SC_MARK_SHORTARROW = 4
  CompilerEndIf
  CompilerIf Defined(SC_MARK_BACKGROUND, #PB_Constant) = #False
    #SC_MARK_BACKGROUND = 22
  CompilerEndIf
  CompilerIf Defined(SCI_MARKERDELETEALL, #PB_Constant) = #False
    #SCI_MARKERDELETEALL = 2045
  CompilerEndIf
  CompilerIf Defined(SCI_MARKERDEFINE, #PB_Constant) = #False
    #SCI_MARKERDEFINE = 2040
  CompilerEndIf
  CompilerIf Defined(SCI_MARKERADD, #PB_Constant) = #False
    #SCI_MARKERADD = 2043
  CompilerEndIf
  CompilerIf Defined(SCI_SETMARGINMASKN, #PB_Constant) = #False
    #SCI_SETMARGINMASKN = 2243
  CompilerEndIf
  CompilerIf Defined(SCI_GOTOLINE, #PB_Constant) = #False
    #SCI_GOTOLINE = 2024
  CompilerEndIf
  CompilerIf Defined(SCI_ENSUREVISIBLEENFORCEPOLICY, #PB_Constant) = #False
    #SCI_ENSUREVISIBLEENFORCEPOLICY = 2234
  CompilerEndIf
  CompilerIf Defined(SCI_POSITIONFROMLINE, #PB_Constant) = #False
    #SCI_POSITIONFROMLINE = 2167
  CompilerEndIf
  CompilerIf Defined(SCI_GETLINEENDPOSITION, #PB_Constant) = #False
    #SCI_GETLINEENDPOSITION = 2136
  CompilerEndIf
  CompilerIf Defined(SCI_SETSEL, #PB_Constant) = #False
    #SCI_SETSEL = 2160
  CompilerEndIf
  CompilerIf Defined(SCI_SCROLLCARET, #PB_Constant) = #False
    #SCI_SCROLLCARET = 2169
  CompilerEndIf
  CompilerIf Defined(SCI_GETLINECOUNT, #PB_Constant) = #False
    #SCI_GETLINECOUNT = 2154
  CompilerEndIf
  CompilerIf Defined(SCI_SETCODEPAGE, #PB_Constant) = #False
    #SCI_SETCODEPAGE = 2037
  CompilerEndIf
  CompilerIf Defined(SCI_SETTABWIDTH, #PB_Constant) = #False
    #SCI_SETTABWIDTH = 2036
  CompilerEndIf
  CompilerIf Defined(SCI_SETUSETABS, #PB_Constant) = #False
    #SCI_SETUSETABS = 2124
  CompilerEndIf
  CompilerIf Defined(SCI_SETMARGINWIDTHN, #PB_Constant) = #False
    #SCI_SETMARGINWIDTHN = 2242
  CompilerEndIf
  CompilerIf Defined(SCI_SETMARGINTYPEN, #PB_Constant) = #False
    #SCI_SETMARGINTYPEN = 2240
  CompilerEndIf
  CompilerIf Defined(SCI_SETZOOM, #PB_Constant) = #False
    #SCI_SETZOOM = 2373
  CompilerEndIf
  CompilerIf Defined(SCI_ZOOMIN, #PB_Constant) = #False
    #SCI_ZOOMIN = 2333
  CompilerEndIf
  CompilerIf Defined(SCI_ZOOMOUT, #PB_Constant) = #False
    #SCI_ZOOMOUT = 2334
  CompilerEndIf
  CompilerIf Defined(SCI_GETZOOM, #PB_Constant) = #False
    #SCI_GETZOOM = 2374
  CompilerEndIf
  CompilerIf Defined(SCI_GETCURRENTPOS, #PB_Constant) = #False
    #SCI_GETCURRENTPOS = 2008
  CompilerEndIf
  CompilerIf Defined(SCI_SETTARGETSTART, #PB_Constant) = #False
    #SCI_SETTARGETSTART = 2190
  CompilerEndIf
  CompilerIf Defined(SCI_SETTARGETEND, #PB_Constant) = #False
    #SCI_SETTARGETEND = 2192
  CompilerEndIf
  CompilerIf Defined(SCI_SEARCHINTARGET, #PB_Constant) = #False
    #SCI_SEARCHINTARGET = 2197
  CompilerEndIf
  CompilerIf Defined(SCI_REPLACETARGET, #PB_Constant) = #False
    #SCI_REPLACETARGET = 2194
  CompilerEndIf
  CompilerIf Defined(SCI_SETSEARCHFLAGS, #PB_Constant) = #False
    #SCI_SETSEARCHFLAGS = 2198
  CompilerEndIf
  CompilerIf Defined(SCFIND_MATCHCASE, #PB_Constant) = #False
    #SCFIND_MATCHCASE = 4
  CompilerEndIf
  CompilerIf Defined(SCI_GETTARGETEND, #PB_Constant) = #False
    #SCI_GETTARGETEND = 2193
  CompilerEndIf
  CompilerIf Defined(SCI_GETSELTEXT, #PB_Constant) = #False
    #SCI_GETSELTEXT = 2161
  CompilerEndIf
  CompilerIf Defined(SCI_REPLACESEL, #PB_Constant) = #False
    #SCI_REPLACESEL = 2170
  CompilerEndIf
  CompilerIf Defined(SCI_SETFOCUS, #PB_Constant) = #False
    #SCI_SETFOCUS = 2380
  CompilerEndIf
  CompilerIf Defined(SCI_STYLESETFONT, #PB_Constant) = #False
    #SCI_STYLESETFONT = 2056
  CompilerEndIf
  CompilerIf Defined(SCI_STYLESETSIZE, #PB_Constant) = #False
    #SCI_STYLESETSIZE = 2050
  CompilerEndIf
  CompilerIf Defined(SCI_SETEOLMODE, #PB_Constant) = #False
    #SCI_SETEOLMODE = 2031
  CompilerEndIf
  CompilerIf Defined(SCI_UNDO, #PB_Constant) = #False
    #SCI_UNDO = 2176
  CompilerEndIf
  CompilerIf Defined(SCI_REDO, #PB_Constant) = #False
    #SCI_REDO = 2011
  CompilerEndIf
  CompilerIf Defined(SCI_CUT, #PB_Constant) = #False
    #SCI_CUT = 2177
  CompilerEndIf
  CompilerIf Defined(SCI_COPY, #PB_Constant) = #False
    #SCI_COPY = 2178
  CompilerEndIf
  CompilerIf Defined(SCI_PASTE, #PB_Constant) = #False
    #SCI_PASTE = 2179
  CompilerEndIf
  CompilerIf Defined(SCI_SELECTALL, #PB_Constant) = #False
    #SCI_SELECTALL = 2013
  CompilerEndIf
  CompilerIf Defined(SCI_USEPOPUP, #PB_Constant) = #False
    #SCI_USEPOPUP = 2322
  CompilerEndIf
  CompilerIf Defined(SCI_GETMODIFY, #PB_Constant) = #False
    #SCI_GETMODIFY = 2159
  CompilerEndIf
  CompilerIf Defined(SCI_SETSAVEPOINT, #PB_Constant) = #False
    #SCI_SETSAVEPOINT = 2014
  CompilerEndIf
  CompilerIf Defined(SCI_SETTEXT, #PB_Constant) = #False
    #SCI_SETTEXT = 2181
  CompilerEndIf
  CompilerIf Defined(SCI_SETREADONLY, #PB_Constant) = #False
    #SCI_SETREADONLY = 2145
  CompilerEndIf
  CompilerIf Defined(SCI_GETREADONLY, #PB_Constant) = #False
    #SCI_GETREADONLY = 2146
  CompilerEndIf
  CompilerIf Defined(SCI_GETTEXT, #PB_Constant) = #False
    #SCI_GETTEXT = 2182
  CompilerEndIf
  CompilerIf Defined(SCI_GETLENGTH, #PB_Constant) = #False
    #SCI_GETLENGTH = 2006
  CompilerEndIf
  CompilerIf Defined(SCI_CLEARALL, #PB_Constant) = #False
    #SCI_CLEARALL = 2004
  CompilerEndIf
  CompilerIf Defined(SCI_GETCOLUMN, #PB_Constant) = #False
    #SCI_GETCOLUMN = 2129
  CompilerEndIf
  CompilerIf Defined(SCI_LINEFROMPOSITION, #PB_Constant) = #False
    #SCI_LINEFROMPOSITION = 2166
  CompilerEndIf
  CompilerIf Defined(TCM_HITTEST, #PB_Constant) = #False
    #TCM_HITTEST = $130D
  CompilerEndIf

  Structure Ide_Tab
    gadget.i
    path.s
    untitled.i
  EndStructure

  Structure Ide_TcHitTest
    x.l
    y.l
    flags.l
  EndStructure

  Global Dim Ide_Tabs.Ide_Tab(31)
  Global Ide_TabCount.i = 0
  Global Ide_UntitledSeq.i = 0
  Global Ide_FilePath.s = ""
  Global Ide_NeedRestyle.i = #False
  Global Ide_NeedRestyleGadget.i = 0
  Global Ide_Editor_ContextGadget.i = 0
  Global Ide_TitleBase.s = "Vyrn IDE"

  Declare Ide_Editor_Callback(g.i, *scinotify.SCNotification)
  Declare Ide_Editor_ApplyThemeAll()
  Declare Ide_Editor_ResizeEditors()
  Declare Ide_Editor_SyncActive()
  Declare Ide_Editor_UpdateTitle()
  Declare Ide_Editor_RefreshAllTabs()
  Declare Ide_Editor_UpdateCaretStatus()
  Declare.i Ide_Git_IsPathDirty(fullPath.s)
  Declare Ide_Extensions_OnSave(path.s)
  Declare Ide_Git_RequestRefresh(showOutput.i)
  Declare Ide_Welcome_ApplyToActiveIfEmpty()
  Declare Ide_Nav_OutlineRefresh()
  Declare Ide_AutoSave_Touch()
  Declare.i Ide_Runner_IsBusy()
  Declare Ide_Editor_New()
  Declare.i Ide_Editor_LoadFile(path.s)
  Declare.i Ide_Editor_SaveTo(path.s)
  Declare Ide_Editor_LoadIntoTab(idx.i, path.s)
  Declare.i Ide_Editor_CurrentGadget()
  Declare Ide_Editor_GotoDiagnostic(lineNo.i, isWarn.i = #False)
  Declare Ide_EditorAssist_ApplyTabWidth(g.i)
  Declare Ide_EditorAssist_BraceHighlight(g.i)
  Declare Ide_LiveCheck_Schedule(path.s)
  Declare Ide_Git_OnWorkspaceChanged()
  Declare Ide_GitPanel_Refresh()
  Declare Ide_Runner_Run()
  Declare Ide_Runner_CheckSyntax()
  Declare Ide_Editor_ToggleComment()

  ; <summary>
  ; Index of the selected tab in #GAD_TABS.
  ; </summary>
  ; <returns>Tab index, 0 if selection invalid, or -1 when no tabs.</returns>
  Procedure.i Ide_Editor_ActiveIndex()
    Protected idx.i
    
    If Ide_TabCount < 1
      ProcedureReturn -1
    EndIf
    
    idx = GetGadgetState(#GAD_TABS)
    
    If idx < 0 Or idx >= Ide_TabCount
      ProcedureReturn 0
    EndIf
    
    ProcedureReturn idx
  EndProcedure

  ; <summary>
  ; Scintilla gadget id for the active tab.
  ; </summary>
  ; <returns>Gadget id, or 0 if none.</returns>
  Procedure.i Ide_Editor_CurrentGadget()
    Protected idx.i = Ide_Editor_ActiveIndex()
    If idx < 0
      ProcedureReturn 0
    EndIf
    
    ProcedureReturn Ide_Tabs(idx)\gadget
  EndProcedure

  ; <summary>
  ; Configure Scintilla chrome: UTF-8, tabs, margins, markers, font, zoom, and highlight styles.
  ; </summary>
  ; <param name="g">Scintilla gadget id.</param>
  Procedure Ide_Editor_ApplyGadgetChrome(g.i)
    Protected *font
    
    If g = 0 Or IsGadget(g) = 0
      ProcedureReturn
    EndIf
    
    ScintillaSendMessage(g, #SCI_SETCODEPAGE, #SC_CP_UTF8, 0)
    Ide_EditorAssist_ApplyTabWidth(g)
    ScintillaSendMessage(g, #SCI_SETSCROLLWIDTHTRACKING, 1, 0)
    ScintillaSendMessage(g, #SCI_SETEOLMODE, #SC_EOL_LF, 0)
    ScintillaSendMessage(g, #SCI_SETMODEVENTMASK, #SC_MOD_INSERTTEXT | #SC_MOD_DELETETEXT, 0)
    ScintillaSendMessage(g, #SCI_SETMARGINTYPEN, 0, #SC_MARGIN_NUMBER)
    ScintillaSendMessage(g, #SCI_SETMARGINWIDTHN, 0, 48)
    ScintillaSendMessage(g, #SCI_SETMARGINTYPEN, #Ide_MarginSymbol, #SC_MARGIN_SYMBOL)
    ScintillaSendMessage(g, #SCI_SETMARGINWIDTHN, #Ide_MarginSymbol, 16)
    ScintillaSendMessage(g, #SCI_SETMARGINMASKN, #Ide_MarginSymbol, (1 << #Ide_MarkError) | (1 << #Ide_MarkWarn))
    ScintillaSendMessage(g, #SCI_MARKERDEFINE, #Ide_MarkError, #SC_MARK_SHORTARROW)
    ScintillaSendMessage(g, #SCI_MARKERDEFINE, #Ide_MarkWarn, #SC_MARK_SHORTARROW)
    ScintillaSendMessage(g, #SCI_MARKERDEFINE, #Ide_MarkErrorBack, #SC_MARK_BACKGROUND)
    ScintillaSendMessage(g, #SCI_MARKERDEFINE, #Ide_MarkWarnBack, #SC_MARK_BACKGROUND)
    *font = UTF8(Ide_FontName)
    
    If *font
      ScintillaSendMessage(g, #SCI_STYLESETFONT, #STYLE_DEFAULT, *font)
      FreeMemory(*font)
    EndIf
    
    ScintillaSendMessage(g, #SCI_STYLESETSIZE, #STYLE_DEFAULT, Ide_FontSize)
    ScintillaSendMessage(g, #SCI_SETZOOM, Ide_Zoom, 0)
    ; Route editor context menu through IDE popups (not Scintilla default).
    ScintillaSendMessage(g, #SCI_USEPOPUP, 0, 0)
    Ide_Highlight_ApplyStyles(g)
    Ide_Highlight_Restyle(g)
  EndProcedure

  ; <summary>
  ; Tab caption for index: file name or untitled-N.vyrn, with * when modified.
  ; </summary>
  ; <param name="idx">Tab index.</param>
  ; <returns>Caption string, or empty if idx is out of range.</returns>
  Procedure.s Ide_Editor_TabCaption(idx.i)
    Protected name.s
    If idx < 0 Or idx >= Ide_TabCount
      ProcedureReturn ""
    EndIf
    
    If Ide_Tabs(idx)\untitled Or Ide_Tabs(idx)\path = ""
      name = "untitled-" + Str(Ide_Tabs(idx)\untitled) + ".vyrn"
    Else
      name = GetFilePart(Ide_Tabs(idx)\path)
    EndIf
    
    If ScintillaSendMessage(Ide_Tabs(idx)\gadget, #SCI_GETMODIFY)
      name = "*" + name
    ElseIf Ide_GitTabMark And Ide_GitEnable And Ide_Tabs(idx)\path <> ""
      If Ide_Git_IsPathDirty(Ide_Tabs(idx)\path)
        name = "*" + name
      EndIf
    EndIf
    
    ProcedureReturn name
  EndProcedure

  ; <summary>
  ; Refresh the panel item text for one tab from Ide_Editor_TabCaption.
  ; </summary>
  ; <param name="idx">Tab index.</param>
  Procedure Ide_Editor_RefreshTab(idx.i)
    If idx < 0 Or idx >= Ide_TabCount
      ProcedureReturn
    EndIf
    
    SetGadgetItemText(#GAD_TABS, idx, Ide_Editor_TabCaption(idx))
  EndProcedure

  ; <summary>
  ; Refresh every tab caption (e.g. after git porcelain refresh).
  ; </summary>
  Procedure Ide_Editor_RefreshAllTabs()
    Protected i.i
    For i = 0 To Ide_TabCount - 1
      Ide_Editor_RefreshTab(i)
    Next
    Ide_Editor_UpdateTitle()
  EndProcedure

  ; <summary>
  ; Update the window title to "file - Vyrn IDE" (with dirty marker when modified).
  ; </summary>
  Procedure Ide_Editor_UpdateTitle()
    Protected idx.i = Ide_Editor_ActiveIndex()
    Protected title.s = Ide_TitleBase
    Protected name.s
    
    If idx >= 0
      If Ide_Tabs(idx)\path <> ""
        name = GetFilePart(Ide_Tabs(idx)\path)
      Else
        name = Ide_Editor_TabCaption(idx)
        
        If Left(name, 1) = "*"
          name = Mid(name, 2)
        EndIf
      EndIf
      title = name + " - " + Ide_TitleBase
      
      If ScintillaSendMessage(Ide_Tabs(idx)\gadget, #SCI_GETMODIFY)
        title = "* " + title
      ElseIf Ide_GitTabMark And Ide_GitEnable And Ide_Tabs(idx)\path <> ""
        If Ide_Git_IsPathDirty(Ide_Tabs(idx)\path)
          title = "* " + title
        EndIf
      EndIf
    EndIf
    
    SetWindowTitle(#WIN_IDE, title)
  EndProcedure

  ; <summary>
  ; Show caret line/column and active path in the status bar.
  ; </summary>
  Procedure Ide_Editor_UpdateCaretStatus()
    Protected g.i = Ide_Editor_CurrentGadget()
    Protected pos.i, line.i, col.i, pathHint.s, caret.s
    
    If g = 0
      Ide_Ui_SetStatus(Ide_I18n_Pick("Ready", "status.ready"))
      ProcedureReturn
    EndIf
    
    pos = ScintillaSendMessage(g, #SCI_GETCURRENTPOS)
    line = ScintillaSendMessage(g, #SCI_LINEFROMPOSITION, pos) + 1
    col = ScintillaSendMessage(g, #SCI_GETCOLUMN, pos) + 1
    
    If Ide_FilePath <> ""
      pathHint = Ide_FilePath
    Else
      pathHint = Ide_Editor_TabCaption(Ide_Editor_ActiveIndex())
      
      If Left(pathHint, 1) = "*"
        pathHint = Mid(pathHint, 2)
      EndIf
    EndIf
    
    caret = Ide_I18n_Fmt2("Ln {ln} Col {col} | {path}", "status.caret", "{ln}", Str(line), "{col}", Str(col))
    caret = ReplaceString(caret, "{path}", pathHint)
    Ide_Ui_SetStatus(caret)
  EndProcedure

  ; <summary>
  ; Sync Ide_FilePath and UI chrome after the active tab changes.
  ; </summary>
  Procedure Ide_Editor_SyncActive()
    Protected idx.i = Ide_Editor_ActiveIndex()
    
    If idx < 0
      Ide_FilePath = ""
      ProcedureReturn
    EndIf
    
    Ide_FilePath = Ide_Tabs(idx)\path
    Ide_Editor_RefreshTab(idx)
    Ide_Editor_UpdateTitle()
    Ide_Editor_UpdateCaretStatus()
    If Ide_OutlineVisible
      Ide_Nav_OutlineRefresh()
    EndIf
  EndProcedure

  ; <summary>
  ; Resize every Scintilla to the current panel item client area.
  ; </summary>
  Procedure Ide_Editor_ResizeEditors()
    Protected i.i, innerW.i, innerH.i
    
    If IsGadget(#GAD_TABS) = 0
      ProcedureReturn
    EndIf

    If Ide_Ui_HorizSplitDragging()
      innerW = GadgetWidth(#GAD_TABS) - 4
      innerH = Ide_LayoutEditorH - #Ide_PanelTabH
      If innerH < 40
        innerH = Ide_EditorH - #Ide_PanelTabH
      EndIf
    Else
      innerW = GetGadgetAttribute(#GAD_TABS, #PB_Panel_ItemWidth)
      innerH = GetGadgetAttribute(#GAD_TABS, #PB_Panel_ItemHeight)
      If innerW < 40
        innerW = Ide_EditorW
      EndIf
      If innerH < 40
        innerH = Ide_EditorH - #Ide_PanelTabH
      EndIf
    EndIf
    
    If innerW < 40 : innerW = 40 : EndIf
    If innerH < 40 : innerH = 40 : EndIf
    
    If Ide_Ui_HorizSplitDragging()
      OpenGadgetList(#GAD_TABS)
    EndIf
    For i = 0 To Ide_TabCount - 1
      If IsGadget(Ide_Tabs(i)\gadget)
        If Ide_Ui_HorizSplitDragging() Or Ide_Project_WidthDragging()
          Ide_Ui_ResizeGadgetNoCopy(Ide_Tabs(i)\gadget, 0, 0, innerW, innerH)
        Else
          ResizeGadget(Ide_Tabs(i)\gadget, 0, 0, innerW, innerH)
        EndIf
      EndIf
    Next
    If Ide_Ui_HorizSplitDragging()
      CloseGadgetList()
    EndIf
  EndProcedure

  ; <summary>
  ; Add a tab (optional path) with a new Scintilla; selects it and applies chrome.
  ; </summary>
  ; <param name="path">File path, or empty for untitled.</param>
  ; <returns>New tab index, or -1 if the 32-tab limit is reached.</returns>
  Procedure.i Ide_Editor_AddTab(path.s)
    Protected idx.i, g.i, caption.s
    
    If Ide_TabCount >= 32
      MessageRequester(Ide_I18n_AppTitle(), Ide_I18n_Pick("Maximum 32 tabs.", "dlg.max_tabs"), #PB_MessageRequester_Warning)
      ProcedureReturn -1
    EndIf
    
    idx = Ide_TabCount
    
    If path = ""
      Ide_UntitledSeq = Ide_UntitledSeq + 1
      caption = "untitled-" + Str(Ide_UntitledSeq) + ".vyrn"
    Else
      caption = GetFilePart(path)
    EndIf
    
    ; PB 6.41 PanelGadget: call OpenGadgetList() without Item before each AddGadgetItem (-1 = append).
    OpenGadgetList(#GAD_TABS)
    AddGadgetItem(#GAD_TABS, -1, caption)
    g = ScintillaGadget(#PB_Any, 0, 0, Ide_EditorW, 200, @Ide_Editor_Callback())
    CloseGadgetList()
    ; File drop: window + tab panel (Scintilla EnableGadgetDrop can crash on some PB builds).
    Ide_Tabs(idx)\gadget = g
    Ide_Tabs(idx)\path = path
    
    If path = ""
      Ide_Tabs(idx)\untitled = Ide_UntitledSeq
    Else
      Ide_Tabs(idx)\untitled = 0
    EndIf
    
    Ide_TabCount = Ide_TabCount + 1
    SetGadgetState(#GAD_TABS, idx)
    Ide_Editor_ApplyGadgetChrome(g)
    Ide_Editor_ResizeEditors()
    Ide_Editor_SyncActive()
    ProcedureReturn idx
  EndProcedure

  ; <summary>
  ; Path comparison key: '\' and '/' are the same separator; case-insensitive on Windows, case-sensitive elsewhere.
  ; </summary>
  ; <param name="path">string</param>
  ; <returns>string</returns>
  Procedure.s Ide_Path_CompareKey(path.s)
    Protected k.s = ReplaceString(path, "\", "/")
    CompilerIf #PB_Compiler_OS = #PB_OS_Windows
      k = LCase(k)
    CompilerEndIf
    ProcedureReturn k
  EndProcedure

  ; <summary>
  ; Find a tab whose path matches (case-insensitive).
  ; </summary>
  ; <param name="path">Absolute or relative file path.</param>
  ; <returns>Tab index, or -1 if not open.</returns>
  Procedure.i Ide_Editor_FindPath(path.s)
    Protected i.i
    
    If path = ""
      ProcedureReturn -1
    EndIf
    
    For i = 0 To Ide_TabCount - 1
      If Ide_Path_CompareKey(Ide_Tabs(i)\path) = Ide_Path_CompareKey(path)
        ProcedureReturn i
      EndIf
    Next
    
    ProcedureReturn -1
  EndProcedure

  ; <summary>
  ; Editor subsystem init: prefs chrome, project list; defer Git refresh until after first paint.
  ; </summary>
  Procedure Ide_Editor_Create()
    Ide_Highlight_InitMaps()
    Ide_Editor_RefreshMruMenu()
    If IsGadget(#GAD_TABS)
      EnableGadgetDrop(#GAD_TABS, #PB_Drop_Files, #PB_Drag_Copy)
    EndIf
    If IsGadget(#GAD_PROJECT)
      HideGadget(#GAD_PROJECT, Bool(Ide_ProjectVisible = 0 Or Ide_ProjectRoot = ""))
      If Ide_ProjectRoot <> ""
        Ide_Project_Refresh()
      EndIf
      SetMenuItemState(#MENU_MAIN, #MNU_PROJECT_PANEL, Ide_ProjectVisible)
    EndIf
    SetMenuItemState(#MENU_MAIN, #MNU_LIVE_CHECK, Ide_LiveCheckEnabled)
    If IsGadget(#GAD_REPL_INPUT)
      HideGadget(#GAD_REPL_INPUT, Bool(Ide_ReplVisible = 0))
      HideGadget(#GAD_REPL_RUN, Bool(Ide_ReplVisible = 0))
      SetMenuItemState(#MENU_MAIN, #MNU_REPL_PANEL, Ide_ReplVisible)
    EndIf
    Ide_Ui_ApplyMenuLabels()
    Ide_Ui_ApplyToolbarLabels()
    Ide_Ui_ApplyChrome()
    Ide_Project_MruRefreshMenu()
    SetMenuItemState(#MENU_MAIN, #MNU_AUTOSAVE, Ide_AutoSaveEnabled)
    SetMenuItemState(#MENU_MAIN, #MNU_OUTLINE_PANEL, Ide_OutlineVisible)
    SetMenuItemState(#MENU_MAIN, #MNU_ERRORS_PANEL, Ide_ErrorsVisible)
    If Ide_FindBarPinned
      Ide_FindVisible = #True
      Ide_Ui_Layout()
      Ide_Ui_SetStatus(Ide_I18n_Pick("Find bar  -  Ctrl+F, F3 next, Ctrl+H replace", "status.find_bar_on"))
    EndIf
    SetMenuItemState(#MENU_MAIN, #MNU_FIND_PANEL, Ide_FindVisible)
    SetMenuItemState(#MENU_MAIN, #MNU_PROJECT_VYRN_ONLY, Ide_ProjectVyrnOnly)
    SetMenuItemState(#MENU_MAIN, #MNU_PROJECT_GIT_CHANGED, Ide_ProjectGitChangedOnly)
    SetMenuItemState(#MENU_MAIN, #MNU_GIT_CHANGES_PANEL, Ide_GitPanelVisible)
    SetMenuItemState(#MENU_MAIN, #MNU_GIT_PANEL_SCRIPTS, Ide_GitPanelScriptsOnly)
    ; Defer git status / panel fill until Ide_Ui_PollDeferredStartup (after EndStartupPaint).
    If Ide_ProjectRoot <> "" Or Ide_GitPanelVisible
      Ide_DeferWorkspaceGit = #True
    EndIf
  EndProcedure

  ; <summary>
  ; Open each path from a Chr(10)-separated EventDropFiles() payload.
  ; </summary>
  ; <param name="files">Newline-separated file paths.</param>
  Procedure Ide_Editor_OpenDroppedFiles(files.s)
    Protected i.i, n.i, path.s
    If files = ""
      ProcedureReturn
    EndIf
    If Ide_Runner_IsBusy()
      Ide_Ui_SetStatus(Ide_I18n_Pick("Busy  -  drop files when idle", "drop.busy"))
      ProcedureReturn
    EndIf
    n = CountString(files, Chr(10)) + 1
    For i = 1 To n
      path = Trim(StringField(files, i, Chr(10)))
      If path = ""
        Continue
      EndIf
      If ExamineDirectory(2, path, "*")
        FinishDirectory(2)
        Ide_Project_SetRoot(path)
      Else
        Ide_Editor_OpenPathIfScript(path)
      EndIf
    Next
    If Ide_OutlineVisible
      Ide_Nav_OutlineRefresh()
    EndIf
  EndProcedure

  ; <summary>
  ; IDE: Editor SaveAll.
  ; </summary>
  Procedure Ide_Editor_SaveAll()
    Protected i.i, saved.i = 0
    For i = 0 To Ide_TabCount - 1
      If ScintillaSendMessage(Ide_Tabs(i)\gadget, #SCI_GETMODIFY) = 0
        Continue
      EndIf
      If Ide_Tabs(i)\path = ""
        MessageRequester(Ide_I18n_AppTitle(), Ide_I18n_Pick("Save untitled tabs individually (Save As).", "saveall.untitled"), #PB_MessageRequester_Info)
        ProcedureReturn
      EndIf
      If Ide_Editor_SaveTo(Ide_Tabs(i)\path)
        saved + 1
        Ide_Editor_RefreshTab(i)
      EndIf
    Next
    Ide_Editor_UpdateTitle()
    Ide_Ui_SetStatus(Ide_I18n_Pick("Saved ", "saveall.done") + Str(saved) + Ide_I18n_Pick(" tab(s)", "saveall.tabs"))
  EndProcedure

  ; <summary>
  ; IDE: Editor RevertActive.
  ; </summary>
  Procedure Ide_Editor_RevertActive()
    Protected idx.i = Ide_Editor_ActiveIndex(), path.s
    If idx < 0
      ProcedureReturn
    EndIf
    path = Ide_Tabs(idx)\path
    If path = "" Or FileSize(path) < 0
      MessageRequester(Ide_I18n_AppTitle(), Ide_I18n_Pick("Nothing to revert (unsaved / new file).", "revert.none"), #PB_MessageRequester_Info)
      ProcedureReturn
    EndIf
    If MessageRequester(Ide_I18n_AppTitle(), Ide_I18n_Pick("Discard changes and reload from disk?", "revert.confirm"), #PB_MessageRequester_YesNo) = #PB_MessageRequester_No
      ProcedureReturn
    EndIf
    Ide_Editor_LoadIntoTab(idx, path)
    Ide_Ui_SetStatus(Ide_I18n_Pick("Reverted ", "revert.done") + path)
  EndProcedure

  ; <summary>
  ; IDE: Editor RevealInExplorer.
  ; </summary>
  ; <param name="paths">see signature</param>
  Procedure Ide_Editor_RevealInExplorer(path.s)
    Protected p.s = path
    If p = ""
      p = Ide_FilePath
    EndIf
    If p = "" Or FileSize(p) < 0
      MessageRequester(Ide_I18n_AppTitle(), Ide_I18n_Pick("No file on disk.", "reveal.none"), #PB_MessageRequester_Info)
      ProcedureReturn
    EndIf
    CompilerIf #PB_Compiler_OS = #PB_OS_Windows
    RunProgram("explorer.exe", "/select," + Chr(34) + p + Chr(34), GetPathPart(p), #PB_Program_Hide | #PB_Program_Wait)
    CompilerElse
    RunProgram("xdg-open", GetPathPart(p), GetPathPart(p))
    CompilerEndIf
  EndProcedure

  ; <summary>
  ; Re-apply theme/chrome to UI and every open Scintilla (single paint when shown).
  ; </summary>
  Procedure Ide_Editor_ApplyThemeAll()
    Protected i.i
    Protected freeze.i = Ide_ShellShown
    If freeze
      Ide_Ui_SetMainRedraw(#False)
    EndIf
    Ide_Ui_ApplyChrome()
    For i = 0 To Ide_TabCount - 1
      Ide_Editor_ApplyGadgetChrome(Ide_Tabs(i)\gadget)
    Next
    If freeze
      Ide_Ui_SetMainRedraw(#True)
    EndIf
    Ide_Editor_SavePrefs()
  EndProcedure

  ; <summary>
  ; Read full UTF-8 text from a Scintilla gadget.
  ; </summary>
  ; <param name="g">Scintilla gadget id.</param>
  ; <returns>Document text, or empty on failure.</returns>
  Procedure.s Ide_Editor_GetTextFrom(g.i)
    Protected len.i, *buf, result.s
    
    If g = 0 Or IsGadget(g) = 0
      ProcedureReturn ""
    EndIf
    
    len = ScintillaSendMessage(g, #SCI_GETLENGTH)
    
    If len <= 0
      ProcedureReturn ""
    EndIf
    
    *buf = AllocateMemory(len + 4)
    
    If *buf = 0
      ProcedureReturn ""
    EndIf
    
    FillMemory(*buf, len + 4, 0)
    ScintillaSendMessage(g, #SCI_GETTEXT, len + 1, *buf)
    result = PeekS(*buf, -1, #PB_UTF8)
    FreeMemory(*buf)
    
    ProcedureReturn result
  EndProcedure

  ; <summary>
  ; Replace active buffer text, clear undo, mark clean, and restyle.
  ; </summary>
  ; <param name="g">integer</param>
  ; <param name="text">UTF-8 source to load into the active Scintilla.</param>
  Procedure Ide_Editor_SetTextOn(g.i, text.s)
    Protected *utf
    If g = 0
      ProcedureReturn
    EndIf
    *utf = UTF8(text)
    If *utf
      ScintillaSendMessage(g, #SCI_SETTEXT, 0, *utf)
      FreeMemory(*utf)
    Else
      ScintillaSendMessage(g, #SCI_CLEARALL)
    EndIf
    ScintillaSendMessage(g, #SCI_EMPTYUNDOBUFFER)
    ScintillaSendMessage(g, #SCI_SETSAVEPOINT)
    Ide_Highlight_Restyle(g)
  EndProcedure

  ; <summary>
  ; IDE: Editor SetText.
  ; </summary>
  ; <param name="texts">see signature</param>
  Procedure Ide_Editor_SetText(text.s)
    Protected g.i = Ide_Editor_CurrentGadget()
    Protected *utf
    
    If g = 0
      ProcedureReturn
    EndIf
    
    *utf = UTF8(text)
    
    If *utf
      ScintillaSendMessage(g, #SCI_SETTEXT, 0, *utf)
      FreeMemory(*utf)
    Else
      ScintillaSendMessage(g, #SCI_CLEARALL)
    EndIf
    
    ScintillaSendMessage(g, #SCI_EMPTYUNDOBUFFER)
    ScintillaSendMessage(g, #SCI_SETSAVEPOINT)
    Ide_Highlight_Restyle(g)
    Ide_NeedRestyle = #False
    Ide_Editor_SyncActive()
  EndProcedure

  ; <summary>
  ; Get UTF-8 text of the active tab.
  ; </summary>
  ; <returns>Active document text.</returns>
  Procedure.s Ide_Editor_GetText()
    ProcedureReturn Ide_Editor_GetTextFrom(Ide_Editor_CurrentGadget())
  EndProcedure

  ; <summary>
  ; Whether the active buffer has unsaved changes.
  ; </summary>
  ; <returns>#True if modified.</returns>
  Procedure.i Ide_Editor_IsModified()
    Protected g.i = Ide_Editor_CurrentGadget()
    
    If g = 0
      ProcedureReturn #False
    EndIf
    
    ProcedureReturn Bool(ScintillaSendMessage(g, #SCI_GETMODIFY) <> 0)
  EndProcedure

  ; <summary>
  ; Remove error/warning markers from the active Scintilla.
  ; </summary>
  Procedure Ide_Editor_ClearDiagnostics()
    Protected g.i = Ide_Editor_CurrentGadget()
    
    If g = 0
      ProcedureReturn
    EndIf
    
    ScintillaSendMessage(g, #SCI_MARKERDELETEALL, #Ide_MarkError)
    ScintillaSendMessage(g, #SCI_MARKERDELETEALL, #Ide_MarkWarn)
    ScintillaSendMessage(g, #SCI_MARKERDELETEALL, #Ide_MarkErrorBack)
    ScintillaSendMessage(g, #SCI_MARKERDELETEALL, #Ide_MarkWarnBack)
  EndProcedure

  ; <summary>
  ; Jump to a 1-based line, place error/warn markers, and select the line.
  ; </summary>
  ; <param name="path">string</param>
  ; <param name="lineNo">1-based source line.</param>
  ; <param name="isWarn">#True for warning markers; #False for error.</param>
  Procedure Ide_Editor_GotoDiagnosticPath(path.s, lineNo.i, isWarn.i = #False)
    Protected idx.i
    If path <> "" And FileSize(path) >= 0
      idx = Ide_Editor_FindPath(path)
      If idx < 0
        If Ide_Editor_LoadFile(path) = #False
          ProcedureReturn
        EndIf
      Else
        SetGadgetState(#GAD_TABS, idx)
        Ide_Editor_SyncActive()
      EndIf
    EndIf
    Ide_Editor_GotoDiagnostic(lineNo, isWarn)
  EndProcedure

  ; <summary>
  ; IDE: Editor GotoDiagnostic.
  ; </summary>
  ; <param name="lineNoi">see signature</param>
  ; <param name="isWarni">see signature</param>
  Procedure Ide_Editor_GotoDiagnostic(lineNo.i, isWarn.i = #False)
    Protected g.i = Ide_Editor_CurrentGadget()
    Protected lineCount.i, line0.i, pos.i, endPos.i
    
    If g = 0 Or lineNo < 1
      ProcedureReturn
    EndIf
    
    lineCount = ScintillaSendMessage(g, #SCI_GETLINECOUNT)
    
    If lineNo > lineCount
      lineNo = lineCount
    EndIf
    
    line0 = lineNo - 1
    Ide_Editor_ClearDiagnostics()
    
    If isWarn
      ScintillaSendMessage(g, #SCI_MARKERADD, line0, #Ide_MarkWarn)
      ScintillaSendMessage(g, #SCI_MARKERADD, line0, #Ide_MarkWarnBack)
    Else
      ScintillaSendMessage(g, #SCI_MARKERADD, line0, #Ide_MarkError)
      ScintillaSendMessage(g, #SCI_MARKERADD, line0, #Ide_MarkErrorBack)
    EndIf
    
    ScintillaSendMessage(g, #SCI_ENSUREVISIBLEENFORCEPOLICY, line0)
    ScintillaSendMessage(g, #SCI_GOTOLINE, line0)
    
    pos = ScintillaSendMessage(g, #SCI_POSITIONFROMLINE, line0)
    endPos = ScintillaSendMessage(g, #SCI_GETLINEENDPOSITION, line0)
    
    ScintillaSendMessage(g, #SCI_SETSEL, pos, endPos)
    ScintillaSendMessage(g, #SCI_SCROLLCARET)
    Ide_Editor_UpdateCaretStatus()
  EndProcedure

  ; <summary>
  ; Jump to a 1-based line using error markers (wrapper for GotoDiagnostic).
  ; </summary>
  ; <param name="line">1-based source line.</param>
  Procedure Ide_Editor_GotoLine(line.i)
    Ide_Editor_GotoDiagnostic(line, #False)
  EndProcedure

  ; <summary>
  ; Move caret To 1-based column on the current line.
  ; </summary>
  ; <param name="col1">integer</param>
  Procedure Ide_Editor_GotoColumn(col1.i)
    Protected g.i = Ide_Editor_CurrentGadget()
    Protected pos.i, line0.i
    If g = 0 Or col1 < 1
      ProcedureReturn
    EndIf
    line0 = ScintillaSendMessage(g, #SCI_LINEFROMPOSITION, ScintillaSendMessage(g, #SCI_GETCURRENTPOS))
    pos = ScintillaSendMessage(g, #SCI_POSITIONFROMLINE, line0) + col1 - 1
    ScintillaSendMessage(g, #SCI_GOTOPOS, pos)
    ScintillaSendMessage(g, #SCI_SCROLLCARET)
  EndProcedure

  ; <summary>
  ; Return 1-based line of `def tok` IN a script file, Or 0.
  ; </summary>
  ; <param name="path">string</param>
  ; <param name="tok">string</param>
  ; <returns>integer</returns>
  Procedure.i Ide_EditorAssist_FindDefLineInFile(path.s, tok.s)
    Protected fh.i, text.s, n.i, i.i, line.s, low.s
    If path = "" Or tok = "" Or FileSize(path) < 0
      ProcedureReturn 0
    EndIf
    fh = ReadFile(#PB_Any, path)
    If fh = 0
      ProcedureReturn 0
    EndIf
    text = ReadString(fh, FileSize(path), #PB_UTF8)
    CloseFile(fh)
    n = CountString(text, Chr(10)) + 1
    For i = 1 To n
      line = Trim(StringField(text, i, Chr(10)))
      low = LCase(line)
      If FindString(low, "def " + LCase(tok), 1) Or FindString(low, "def\t" + LCase(tok), 1)
        ProcedureReturn i
      EndIf
      If FindString(low, "function " + LCase(tok), 1)
        ProcedureReturn i
      EndIf
      If FindString(low, "struct " + LCase(tok), 1) Or FindString(low, "enum " + LCase(tok), 1)
        ProcedureReturn i
      EndIf
    Next
    ProcedureReturn 0
  EndProcedure

  ; <summary>
  ; Scan project panel scripts (cap 80) For `def tok`.
  ; </summary>
  ; <param name="tok">string</param>
  Procedure Ide_EditorAssist_GotoTokenInProject(tok.s)
    Protected i.i, n.i, path.s, ln.i, scanned.i = 0
    If tok = "" Or Ide_ProjectRoot = ""
      ProcedureReturn
    EndIf
    If IsGadget(#GAD_PROJECT) = #False
      ProcedureReturn
    EndIf
    n = CountGadgetItems(#GAD_PROJECT)
    For i = 0 To n - 1
      path = GetGadgetItemText(#GAD_PROJECT, i, 1)
      If path = "" Or Left(path, 1) = "("
        Continue
      EndIf
      ln = Ide_EditorAssist_FindDefLineInFile(path, tok)
      If ln > 0
        If Ide_Editor_LoadFile(path)
          Ide_Editor_GotoDiagnostic(ln, #False)
          Ide_Ui_SetStatus(Ide_I18n_Fmt2("Project def: {tok} in {file}", "status.proj_def", "{tok}", tok, "{file}", GetFilePart(path)))
        EndIf
        ProcedureReturn
      EndIf
      scanned + 1
      If scanned >= 80
        Break
      EndIf
    Next
    Ide_Ui_SetStatus(Ide_I18n_Fmt2("No project def for '{tok}' (scanned {n} files)", "status.no_proj_def", "{tok}", tok, "{n}", Str(scanned)))
  EndProcedure

  ; <summary>
  ; Light go-To: `def name` IN file, Or warn on bare Status.X tokens.
  ; </summary>
  Procedure Ide_EditorAssist_GotoTokenLight()
    Protected g.i = Ide_Editor_CurrentGadget()
    Protected pos.i, line0.i, line1.i, col1.i, startCol.i, endCol.i, ch.i, tok.s, text.s, i.i, n.i, line.s, low.s, lineText.s
    If g = 0
      ProcedureReturn
    EndIf
    pos = ScintillaSendMessage(g, #SCI_GETCURRENTPOS)
    line0 = ScintillaSendMessage(g, #SCI_LINEFROMPOSITION, pos)
    line1 = line0 + 1
    col1 = pos - ScintillaSendMessage(g, #SCI_POSITIONFROMLINE, line0) + 1
    text = Ide_Editor_GetTextFrom(g)
    lineText = StringField(text, line1, Chr(10))
    If lineText = "" Or col1 < 1
      ProcedureReturn
    EndIf
    startCol = col1
    While startCol > 1
      ch = Asc(Mid(lineText, startCol - 1, 1))
      If (ch >= Asc("a") And ch <= Asc("z")) Or (ch >= Asc("A") And ch <= Asc("Z")) Or (ch >= Asc("0") And ch <= Asc("9")) Or ch = Asc("_") Or ch = Asc(".")
        startCol - 1
      Else
        Break
      EndIf
    Wend
    endCol = col1
    While endCol <= Len(lineText)
      ch = Asc(Mid(lineText, endCol, 1))
      If (ch >= Asc("a") And ch <= Asc("z")) Or (ch >= Asc("A") And ch <= Asc("Z")) Or (ch >= Asc("0") And ch <= Asc("9")) Or ch = Asc("_") Or ch = Asc(".")
        endCol + 1
      Else
        Break
      EndIf
    Wend
    If endCol <= startCol
      ProcedureReturn
    EndIf
    tok = Mid(lineText, startCol, endCol - startCol)
    If tok = ""
      ProcedureReturn
    EndIf
    If Left(tok, 7) = "Status."
      Ide_Ui_SetStatus(Ide_I18n_Pick("Status.* is a type tag  -  use if/elif or quoted match literals", "status.status_token"))
      ProcedureReturn
    EndIf
    text = Ide_Editor_GetTextFrom(g)
    n = CountString(text, Chr(10)) + 1
    For i = 1 To n
      line = Trim(StringField(text, i, Chr(10)))
      low = LCase(line)
      If FindString(low, "def " + LCase(tok), 1) Or FindString(low, "def\t" + LCase(tok), 1)
        Ide_Editor_GotoDiagnostic(i, #False)
        ProcedureReturn
      EndIf
      If FindString(low, "function " + LCase(tok), 1)
        Ide_Editor_GotoDiagnostic(i, #False)
        ProcedureReturn
      EndIf
      If FindString(low, "struct " + LCase(tok), 1) Or FindString(low, "enum " + LCase(tok), 1)
        Ide_Editor_GotoDiagnostic(i, #False)
        ProcedureReturn
      EndIf
    Next
    If Ide_ProjectRoot <> ""
      Ide_EditorAssist_GotoTokenInProject(tok)
      ProcedureReturn
    EndIf
    Ide_Ui_SetStatus(Ide_I18n_Fmt1("No local def for '{tok}'", "status.no_def", "{tok}", tok))
  EndProcedure

  ; <summary>
  ; Scintilla notification handler: schedule restyle on edit; update caret status on UI change.
  ; </summary>
  ; <param name="g">Scintilla gadget that raised the notification.</param>
  ; <param name="*scinotify">SCNotification pointer.</param>
  Procedure Ide_Editor_Callback(g.i, *scinotify.SCNotification)
    Protected idx.i, code.i, modType.i
    
    If *scinotify = 0
      ProcedureReturn
    EndIf
    
    code = *scinotify\nmhdr\code
    
    If code = #SCN_MODIFIED
      modType = *scinotify\modificationType
      If modType & (#SC_MOD_INSERTTEXT | #SC_MOD_DELETETEXT)
        Ide_NeedRestyle = #True
        Ide_NeedRestyleGadget = g
        
        For idx = 0 To Ide_TabCount - 1
          If Ide_Tabs(idx)\gadget = g
            Ide_Editor_RefreshTab(idx)
            
            If idx = Ide_Editor_ActiveIndex()
              Ide_Editor_UpdateTitle()
              Ide_AutoSave_Touch()
            EndIf
            Break
          EndIf
        Next
        If g = Ide_Editor_CurrentGadget() And Ide_FilePath <> ""
          Ide_LiveCheck_Schedule(Ide_FilePath)
        EndIf
      EndIf
    ElseIf code = #SCN_UPDATEUI
      If g = Ide_Editor_CurrentGadget()
        Ide_Editor_UpdateCaretStatus()
        Ide_EditorAssist_BraceHighlight(g)
      EndIf
    EndIf
  EndProcedure

  ; <summary>
  ; Write tab contents to path as UTF-8, update tab path, and mark save point.
  ; </summary>
  ; <param name="idx">Tab index.</param>
  ; <param name="path">Destination file path.</param>
  ; <returns>#True on success.</returns>
  Procedure.i Ide_Editor_SaveTabTo(idx.i, path.s)
    Protected fn.i, text.s
    
    If idx < 0 Or idx >= Ide_TabCount Or path = ""
      ProcedureReturn #False
    EndIf
    
    text = Ide_Editor_GetTextFrom(Ide_Tabs(idx)\gadget)
    fn = CreateFile(#PB_Any, path)
    
    If fn = 0
      ProcedureReturn #False
    EndIf
    
    WriteString(fn, text, #PB_UTF8)
    CloseFile(fn)
    Ide_Tabs(idx)\path = path
    Ide_Tabs(idx)\untitled = 0
    ScintillaSendMessage(Ide_Tabs(idx)\gadget, #SCI_SETSAVEPOINT)
    SetGadgetState(#GAD_TABS, idx)
    Ide_Editor_SyncActive()
    Ide_Editor_MruPush(path)
    Ide_Editor_RefreshTab(idx)
    Ide_Editor_UpdateTitle()
    Ide_Extensions_OnSave(path)
    If Ide_GitEnable
      Ide_Git_RequestRefresh(#False)
    EndIf
    
    ProcedureReturn #True
  EndProcedure

  ; <summary>
  ; Save the active tab to path.
  ; </summary>
  ; <param name="path">Destination file path.</param>
  ; <returns>#True on success.</returns>
  Procedure.i Ide_Editor_SaveTo(path.s)
    ProcedureReturn Ide_Editor_SaveTabTo(Ide_Editor_ActiveIndex(), path)
  EndProcedure

  ; <summary>
  ; If tab is dirty, prompt Yes/No/Cancel; save when Yes (with Save As if untitled).
  ; </summary>
  ; <param name="idx">Tab index.</param>
  ; <returns>#True to continue; #False if user cancelled.</returns>
  Procedure.i Ide_Editor_ConfirmSaveTab(idx.i)
    Protected r.i, name.s, path.s
    
    If idx < 0 Or idx >= Ide_TabCount
      ProcedureReturn #True
    EndIf
    
    If ScintillaSendMessage(Ide_Tabs(idx)\gadget, #SCI_GETMODIFY) = 0
      ProcedureReturn #True
    EndIf
    
    SetGadgetState(#GAD_TABS, idx)
    Ide_Editor_SyncActive()
    name = Ide_Editor_TabCaption(idx)
    
    If Left(name, 1) = "*"
      name = Mid(name, 2)
    EndIf
    
    r = MessageRequester(Ide_I18n_AppTitle(), ReplaceString(Ide_I18n_Pick("Save changes to {name}?", "dlg.save_dirty"), "{name}", name), #PB_MessageRequester_YesNoCancel)
    
    If r = #PB_MessageRequester_Cancel
      ProcedureReturn #False
    EndIf
    
    If r = #PB_MessageRequester_No
      ProcedureReturn #True
    EndIf
    
    path = Ide_Tabs(idx)\path
    
    If path = ""
      path = SaveFileRequester("Save Vyrn File", "untitled.vyrn", "Vyrn (*.vyrn)|*.vyrn|All (*.*)|*.*", 0)
      
      If path = ""
        ProcedureReturn #False
      EndIf
      
      If GetExtensionPart(path) = ""
        path = path + ".vyrn"
      EndIf
    EndIf
    
    ProcedureReturn Ide_Editor_SaveTabTo(idx, path)
  EndProcedure

  ; <summary>
  ; Prompt to save every dirty tab; abort if any dialog is cancelled.
  ; </summary>
  ; <returns>#True if all tabs are resolved; #False on cancel.</returns>
  Procedure.i Ide_Editor_ConfirmSaveAll()
    Protected i.i
    For i = 0 To Ide_TabCount - 1
      If Ide_Editor_ConfirmSaveTab(i) = #False
        ProcedureReturn #False
      EndIf
    Next
    
    ProcedureReturn #True
  EndProcedure

  ; <summary>
  ; Alias for ConfirmSaveAll (used by exit / close-window flows).
  ; </summary>
  ; <returns>#True if all tabs are resolved; #False on cancel.</returns>
  Procedure.i Ide_Editor_ConfirmSaveIfNeeded()
    ProcedureReturn Ide_Editor_ConfirmSaveAll()
  EndProcedure

  ; <summary>
  ; Close tab at index after save confirm; opens untitled if none remain.
  ; </summary>
  ; <param name="idx">Tab index.</param>
  ; <returns>#True if closed; #False if cancelled or invalid.</returns>
  Procedure.i Ide_Editor_CloseTabIndex(idx.i)
    Protected i.i
    If idx < 0 Or idx >= Ide_TabCount
      ProcedureReturn #False
    EndIf
    If Ide_Editor_ConfirmSaveTab(idx) = #False
      ProcedureReturn #False
    EndIf
    RemoveGadgetItem(#GAD_TABS, idx)
    For i = idx To Ide_TabCount - 2
      Ide_Tabs(i) = Ide_Tabs(i + 1)
    Next
    Ide_TabCount = Ide_TabCount - 1
    If Ide_TabCount < 1
      Ide_Editor_New()
    Else
      If idx >= Ide_TabCount
        idx = Ide_TabCount - 1
      EndIf
      SetGadgetState(#GAD_TABS, idx)
      Ide_Editor_ResizeEditors()
      Ide_Editor_SyncActive()
    EndIf
    ProcedureReturn #True
  EndProcedure

  ; <summary>
  ; Close the active tab after save confirm; opens a new untitled if none remain.
  ; </summary>
  Procedure Ide_Editor_CloseTab()
    Ide_Editor_CloseTabIndex(Ide_Editor_ActiveIndex())
  EndProcedure

  ; <summary>
  ; Close every tab except the active one (save prompts per tab).
  ; </summary>
  Procedure Ide_Editor_CloseOtherTabs()
    Protected keep.i, i.i
    keep = Ide_Editor_ActiveIndex()
    If keep < 0 Or Ide_TabCount < 2
      ProcedureReturn
    EndIf
    For i = Ide_TabCount - 1 To 0 Step -1
      If i = keep
        Continue
      EndIf
      If Ide_Editor_CloseTabIndex(i) = #False
        ProcedureReturn
      EndIf
      If i < keep
        keep - 1
      EndIf
    Next
  EndProcedure

  ; <summary>
  ; Close tabs with index greater than keepIdx (tabs to the right).
  ; </summary>
  ; <param name="keepIdx">Tab that stays open; indices keepIdx+1..end are closed.</param>
  Procedure Ide_Editor_CloseTabsToRight(keepIdx.i)
    Protected i.i
    If keepIdx < 0 Or keepIdx >= Ide_TabCount - 1
      ProcedureReturn
    EndIf
    For i = Ide_TabCount - 1 To keepIdx + 1 Step -1
      If Ide_Editor_CloseTabIndex(i) = #False
        ProcedureReturn
      EndIf
    Next
  EndProcedure

  ; <summary>
  ; Tab index under window-client coords via TCM_HITTEST (-1 if none).
  ; PanelGadget never emits RightClick; hit-test is required for the tab strip.
  ; </summary>
  Procedure.i Ide_Editor_TabHitTest(mx.i, my.i)
    Protected hwnd.i, gx.i, gy.i, idx.i
    Protected info.Ide_TcHitTest
    If IsGadget(#GAD_TABS) = 0
      ProcedureReturn -1
    EndIf
    hwnd = GadgetID(#GAD_TABS)
    If hwnd = 0
      ProcedureReturn -1
    EndIf
    gx = GadgetX(#GAD_TABS, #PB_Gadget_WindowCoordinate)
    gy = GadgetY(#GAD_TABS, #PB_Gadget_WindowCoordinate)
    info\x = mx - gx
    info\y = my - gy
    info\flags = 0
    idx = SendMessage_(hwnd, #TCM_HITTEST, 0, @info)
    If idx < 0 Or idx >= Ide_TabCount
      ProcedureReturn -1
    EndIf
    ProcedureReturn idx
  EndProcedure

  ; <summary>
  ; Show tab-strip context menu (optional hit index; else active tab).
  ; </summary>
  ; <param name="hitIdx">Tab index from hit-test, or -1 for GetGadgetState.</param>
  Procedure Ide_Editor_TabPopupShow(hitIdx.i = -1)
    Protected idx.i, onDisk.i, path.s
    If IsMenu(#POP_TAB) = 0
      ProcedureReturn
    EndIf
    idx = hitIdx
    If idx < 0 Or idx >= Ide_TabCount
      idx = GetGadgetState(#GAD_TABS)
    EndIf
    If idx < 0 Or idx >= Ide_TabCount
      ProcedureReturn
    EndIf
    Ide_TabPopupIdx = idx
    SetGadgetState(#GAD_TABS, idx)
    Ide_Editor_SyncActive()
    path = Ide_Tabs(idx)\path
    onDisk = Bool(path <> "" And FileSize(path) >= 0)
    DisableMenuItem(#POP_TAB, #POP_TAB_COPY_PATH, Bool(onDisk = 0))
    DisableMenuItem(#POP_TAB, #POP_TAB_REVEAL, Bool(onDisk = 0))
    DisableMenuItem(#POP_TAB, #POP_TAB_CLOSE_OTHERS, Bool(Ide_TabCount < 2))
    DisableMenuItem(#POP_TAB, #POP_TAB_CLOSE_RIGHT, Bool(idx >= Ide_TabCount - 1))
    DisplayPopupMenu(#POP_TAB, WindowID(#WIN_IDE))
  EndProcedure

  ; <summary>
  ; #True when window-client (mx,my) lies on the PanelGadget tab header band.
  ; </summary>
  ; <param name="mx">Window client X.</param>
  ; <param name="my">Window client Y.</param>
  ; <returns>integer</returns>
  Procedure.i Ide_Editor_PointerOnTabStrip(mx.i, my.i)
    Protected gx.i, gy.i, gw.i, th.i
    If IsGadget(#GAD_TABS) = 0
      ProcedureReturn #False
    EndIf
    gx = GadgetX(#GAD_TABS, #PB_Gadget_WindowCoordinate)
    gy = GadgetY(#GAD_TABS, #PB_Gadget_WindowCoordinate)
    gw = GadgetWidth(#GAD_TABS)
    th = GetGadgetAttribute(#GAD_TABS, #PB_Panel_TabHeight)
    If th < 8
      th = 28
    EndIf
    If mx >= gx And mx < gx + gw And my >= gy And my < gy + th
      ProcedureReturn #True
    EndIf
    ProcedureReturn #False
  EndProcedure

  ; <summary>
  ; Poll RMB (context menu) and MMB (close tab) on the Panel tab header.
  ; PanelGadget emits neither RightClick nor middle-click gadget events.
  ; </summary>
  Procedure Ide_Editor_PollTabStripMenu()
    Static wasRmb.i
    Static wasMmb.i
    Protected rmb.i, mmb.i, mx.i, my.i, hit.i
    If IsGadget(#GAD_TABS) = 0 Or IsWindow(#WIN_IDE) = 0
      wasRmb = 0
      wasMmb = 0
      ProcedureReturn
    EndIf
    mx = WindowMouseX(#WIN_IDE)
    my = WindowMouseY(#WIN_IDE)
    rmb = Ide_Ui_RmbDown()
    mmb = Ide_Ui_MmbDown()
    If rmb And wasRmb = 0 And Ide_Editor_PointerOnTabStrip(mx, my)
      hit = Ide_Editor_TabHitTest(mx, my)
      Ide_Editor_TabPopupShow(hit)
    EndIf
    If mmb And wasMmb = 0 And Ide_Editor_PointerOnTabStrip(mx, my)
      hit = Ide_Editor_TabHitTest(mx, my)
      If hit < 0
        hit = Ide_Editor_ActiveIndex()
      EndIf
      If hit >= 0
        If Ide_Runner_IsBusy()
          Ide_Ui_SetStatus(Ide_I18n_Pick("Busy | wait for compile / check / git / ship", "status.run_block_job"))
        Else
          Ide_Editor_CloseTabIndex(hit)
        EndIf
      EndIf
    EndIf
    wasRmb = rmb
    wasMmb = mmb
  EndProcedure

  ; <summary>
  ; Dispatch #POP_TAB_* items from the tab-strip context menu.
  ; </summary>
  ; <param name="menuId">Popup menu item id.</param>
  Procedure Ide_Editor_HandleTabPopup(menuId.i)
    Protected idx.i = Ide_TabPopupIdx
    Protected path.s
    Ide_TabPopupIdx = -1
    If idx < 0 Or idx >= Ide_TabCount
      idx = Ide_Editor_ActiveIndex()
    EndIf
    If idx < 0
      ProcedureReturn
    EndIf
    SetGadgetState(#GAD_TABS, idx)
    Ide_Editor_SyncActive()
    path = Ide_Tabs(idx)\path
    Select menuId
      Case #POP_TAB_CLOSE
        If Ide_Runner_IsBusy()
          MessageRequester(Ide_I18n_AppTitle(), Ide_I18n_Pick("Stop the running script before closing a tab.", "dlg.stop_before_close"), #PB_MessageRequester_Info)
        Else
          Ide_Editor_CloseTabIndex(idx)
        EndIf
      Case #POP_TAB_CLOSE_OTHERS
        If Ide_Runner_IsBusy()
          MessageRequester(Ide_I18n_AppTitle(), Ide_I18n_Pick("Stop the running script before closing a tab.", "dlg.stop_before_close"), #PB_MessageRequester_Info)
        Else
          Ide_Editor_CloseOtherTabs()
        EndIf
      Case #POP_TAB_CLOSE_RIGHT
        If Ide_Runner_IsBusy()
          MessageRequester(Ide_I18n_AppTitle(), Ide_I18n_Pick("Stop the running script before closing a tab.", "dlg.stop_before_close"), #PB_MessageRequester_Info)
        Else
          Ide_Editor_CloseTabsToRight(idx)
        EndIf
      Case #POP_TAB_COPY_PATH
        If path <> ""
          SetClipboardText(path)
          Ide_Ui_SetStatus(Ide_I18n_Pick("Copied path", "project.copied"))
        EndIf
      Case #POP_TAB_REVEAL
        Ide_Editor_RevealInExplorer(path)
    EndSelect
  EndProcedure

  ; <summary>
  ; Create an untitled tab (welcome hints or a short Hello sample).
  ; </summary>
  Procedure Ide_Editor_New()
    Ide_Editor_AddTab("")
    If Ide_ShowWelcome
      Ide_Welcome_ApplyToActiveIfEmpty()
      Ide_Ui_SetStatus(Ide_I18n_Pick("Welcome  -  drag files onto the window; F5 Run, F8 syntax", "welcome.hint"))
    Else
      Ide_Editor_SetText("-- vyrn: 12" + Chr(10) + Chr(10) + "local name = " + Chr(34) + "Vyrn" + Chr(34) + Chr(10) + "print(" + Chr(34) + "Hello, {name}!" + Chr(34) + ")" + Chr(10))
    EndIf
  EndProcedure

  ; <summary>
  ; Open path in a new tab, or activate an existing tab for that path.
  ; </summary>
  ; <param name="idx">integer</param>
  ; <param name="path">File to load.</param>
  ; <returns>#True on success.</returns>
  Procedure Ide_Editor_LoadIntoTab(idx.i, path.s)
    Protected src.s = "", f.i, line.s
    If idx < 0 Or idx >= Ide_TabCount Or path = "" Or FileSize(path) < 0
      ProcedureReturn
    EndIf
    f = ReadFile(#PB_Any, path)
    If f = 0
      ProcedureReturn
    EndIf
    While Eof(f) = #False
      line = ReadString(f)
      src = src + line
      If Eof(f) = #False
        src = src + Chr(10)
      EndIf
    Wend
    CloseFile(f)
    If Len(src) >= 3 And Asc(Mid(src, 1, 1)) = 239 And Asc(Mid(src, 2, 1)) = 187 And Asc(Mid(src, 3, 1)) = 191
      src = Mid(src, 4)
    EndIf
    Ide_Editor_SetTextOn(Ide_Tabs(idx)\gadget, src)
    Ide_Tabs(idx)\path = path
    Ide_Tabs(idx)\untitled = 0
    Ide_Editor_RefreshTab(idx)
    If idx = Ide_Editor_ActiveIndex()
      Ide_Editor_SyncActive()
    EndIf
    Ide_Highlight_Restyle(Ide_Tabs(idx)\gadget)
  EndProcedure

  ; <summary>
  ; IDE: Editor LoadFile.
  ; </summary>
  ; <param name="paths">see signature</param>
  ; <returns>integer</returns>
  Procedure.i Ide_Editor_LoadFile(path.s)
    Protected src.s = ""
    Protected f.i, line.s, idx.i
    
    If path = "" Or FileSize(path) < 0
      ProcedureReturn #False
    EndIf
    
    idx = Ide_Editor_FindPath(path)
    
    If idx >= 0
      SetGadgetState(#GAD_TABS, idx)
      Ide_Editor_SyncActive()
      ProcedureReturn #True
    EndIf
    
    f = ReadFile(#PB_Any, path)
    
    If f = 0
      ProcedureReturn #False
    EndIf
    
    While Eof(f) = #False
      line = ReadString(f)
      src = src + line
      If Eof(f) = #False
        src = src + Chr(10)
      EndIf
    Wend
    
    CloseFile(f)
    
    If Len(src) >= 3 And Asc(Mid(src, 1, 1)) = 239 And Asc(Mid(src, 2, 1)) = 187 And Asc(Mid(src, 3, 1)) = 191
      src = Mid(src, 4)
    EndIf
    
    If Ide_Editor_AddTab(path) < 0
      ProcedureReturn #False
    EndIf
    
    Ide_Editor_SetText(src)
    Ide_Editor_MruPush(path)
    
    ProcedureReturn #True
  EndProcedure

  ; <summary>
  ; Undo in the active Scintilla.
  ; </summary>
  Procedure Ide_Editor_Undo()
    Protected g.i = Ide_Editor_CurrentGadget()
    
    If g : ScintillaSendMessage(g, #SCI_UNDO) : EndIf
  EndProcedure

  ; <summary>
  ; Redo in the active Scintilla.
  ; </summary>
  Procedure Ide_Editor_Redo()
    Protected g.i = Ide_Editor_CurrentGadget()
    
    If g : ScintillaSendMessage(g, #SCI_REDO) : EndIf
  EndProcedure

  ; <summary>
  ; Cut selection in the active Scintilla.
  ; </summary>
  Procedure Ide_Editor_Cut()
    Protected g.i = Ide_Editor_CurrentGadget()
    
    If g : ScintillaSendMessage(g, #SCI_CUT) : EndIf
  EndProcedure

  ; <summary>
  ; Copy selection in the active Scintilla.
  ; </summary>
  Procedure Ide_Editor_Copy()
    Protected g.i = Ide_Editor_CurrentGadget()
    
    If g : ScintillaSendMessage(g, #SCI_COPY) : EndIf
  EndProcedure

  ; <summary>
  ; Paste clipboard into the active Scintilla.
  ; </summary>
  Procedure Ide_Editor_Paste()
    Protected g.i = Ide_Editor_CurrentGadget()
    
    If g : ScintillaSendMessage(g, #SCI_PASTE) : EndIf
  EndProcedure

  ; <summary>
  ; Select entire buffer in the active Scintilla.
  ; </summary>
  Procedure Ide_Editor_SelectAll()
    Protected g.i = Ide_Editor_CurrentGadget()
    If g : ScintillaSendMessage(g, #SCI_SELECTALL) : EndIf
  EndProcedure

  ; <summary>
  ; Tab index for a Scintilla gadget id, or -1.
  ; </summary>
  ; <param name="g">integer</param>
  Procedure.i Ide_Editor_FindTabByGadget(g.i)
    Protected i.i
    If g < 1
      ProcedureReturn -1
    EndIf
    For i = 0 To Ide_TabCount - 1
      If Ide_Tabs(i)\gadget = g
        ProcedureReturn i
      EndIf
    Next
    ProcedureReturn -1
  EndProcedure

  ; <summary>
  ; Show editor context menu; sync tab if right-clicked on a background tab.
  ; </summary>
  ; <param name="g">integer</param>
  Procedure Ide_Editor_PopupAtGadget(g.i)
    Protected idx.i, onDisk.i
    If g < 1 Or IsMenu(#POP_EDITOR) = 0
      ProcedureReturn
    EndIf
    idx = Ide_Editor_FindTabByGadget(g)
    If idx >= 0
      SetGadgetState(#GAD_TABS, idx)
      Ide_Editor_SyncActive()
    EndIf
    onDisk = Bool(Ide_FilePath <> "" And FileSize(Ide_FilePath) >= 0)
    DisableMenuItem(#POP_EDITOR, #POP_EDIT_COPY_PATH, Bool(onDisk = 0))
    DisableMenuItem(#POP_EDITOR, #POP_EDIT_REVEAL, Bool(onDisk = 0))
    DisableMenuItem(#POP_EDITOR, #POP_EDIT_CUT, #False)
    DisableMenuItem(#POP_EDITOR, #POP_EDIT_COPY, #False)
    DisableMenuItem(#POP_EDITOR, #POP_EDIT_PASTE, #False)
    Ide_Editor_ContextGadget = g
    ; Child Scintilla: parent must be #WIN_IDE or #PB_Event_Menu may not reach the main loop.
    DisplayPopupMenu(#POP_EDITOR, WindowID(#WIN_IDE))
  EndProcedure

  ; <summary>
  ; Return context-menu Scintilla or the active tab editor.
  ; </summary>
  ; <returns>integer</returns>
  Procedure.i Ide_Editor_PopupTargetGadget()
    If Ide_Editor_ContextGadget > 0 And IsGadget(Ide_Editor_ContextGadget)
      ProcedureReturn Ide_Editor_ContextGadget
    EndIf
    ProcedureReturn Ide_Editor_CurrentGadget()
  EndProcedure

  ; <summary>
  ; Dispatch #POP_EDIT_* from the editor context menu.
  ; </summary>
  ; <param name="menuId">integer</param>
  Procedure Ide_Editor_HandlePopup(menuId.i)
    Protected g.i = Ide_Editor_PopupTargetGadget()
    Ide_Editor_ContextGadget = 0
    If g > 0
      SetActiveGadget(g)
    EndIf
    Select menuId
      Case #POP_EDIT_CUT
        If g : ScintillaSendMessage(g, #SCI_CUT) : EndIf
      Case #POP_EDIT_COPY
        If g : ScintillaSendMessage(g, #SCI_COPY) : EndIf
      Case #POP_EDIT_PASTE
        If g : ScintillaSendMessage(g, #SCI_PASTE) : EndIf
      Case #POP_EDIT_SELECT_ALL
        If g : ScintillaSendMessage(g, #SCI_SELECTALL) : EndIf
      Case #POP_EDIT_RUN
        Ide_Runner_Run()
      Case #POP_EDIT_CHECK
        Ide_Runner_CheckSyntax()
      Case #POP_EDIT_TOGGLE_COMMENT
        If g
          Ide_Editor_ToggleComment()
        EndIf
      Case #POP_EDIT_COPY_PATH
        If Ide_FilePath <> ""
          SetClipboardText(Ide_FilePath)
          Ide_Ui_SetStatus(Ide_I18n_Pick("Copied path", "project.copied"))
        EndIf
      Case #POP_EDIT_REVEAL
        Ide_Editor_RevealInExplorer("")
    EndSelect
  EndProcedure

  ; <summary>
  ; Main-loop poll: apply deferred syntax restyle after edits.
  ; </summary>
  Procedure Ide_Editor_PollRestyle()
    If Ide_NeedRestyle
      If Ide_NeedRestyleGadget And IsGadget(Ide_NeedRestyleGadget)
        Ide_Highlight_Restyle(Ide_NeedRestyleGadget)
      Else
        Ide_Highlight_Restyle(Ide_Editor_CurrentGadget())
      EndIf
      
      Ide_NeedRestyle = #False
    EndIf
  EndProcedure

  ; <summary>
  ; Apply Ide_Zoom to every open Scintilla and persist prefs.
  ; </summary>
  Procedure Ide_Editor_ApplyZoomAll()
    Protected i.i
    
    For i = 0 To Ide_TabCount - 1
      If IsGadget(Ide_Tabs(i)\gadget)
        ScintillaSendMessage(Ide_Tabs(i)\gadget, #SCI_SETZOOM, Ide_Zoom, 0)
      EndIf
    Next
    
    Ide_Editor_SavePrefs()
  EndProcedure

  ; <summary>
  ; Zoom in on the active editor and sync zoom across all tabs.
  ; </summary>
  Procedure Ide_Editor_ZoomIn()
    Protected g.i = Ide_Editor_CurrentGadget()
    
    If g
      ScintillaSendMessage(g, #SCI_ZOOMIN)
      Ide_Zoom = ScintillaSendMessage(g, #SCI_GETZOOM)
      Ide_Editor_ApplyZoomAll()
    EndIf
  EndProcedure

  ; <summary>
  ; Zoom out on the active editor and sync zoom across all tabs.
  ; </summary>
  Procedure Ide_Editor_ZoomOut()
    Protected g.i = Ide_Editor_CurrentGadget()
    
    If g
      ScintillaSendMessage(g, #SCI_ZOOMOUT)
      Ide_Zoom = ScintillaSendMessage(g, #SCI_GETZOOM)
      Ide_Editor_ApplyZoomAll()
    EndIf
  EndProcedure

  ; <summary>
  ; Reset zoom to 0 on all tabs.
  ; </summary>
  Procedure Ide_Editor_ZoomReset()
    Ide_Zoom = 0
    Ide_Editor_ApplyZoomAll()
  EndProcedure

  ; <summary>
  ; Toggle light/dark theme and refresh all editors.
  ; </summary>
  Procedure Ide_Editor_ToggleTheme()
    Ide_Theme_Dark = Bool(Ide_Theme_Dark = 0)
    Ide_Editor_ApplyThemeAll()
    If Ide_Theme_Dark
      Ide_Ui_SetStatus(Ide_I18n_Pick("Dark theme", "status.theme_dark"))
    Else
      Ide_Ui_SetStatus(Ide_I18n_Pick("Light theme", "status.theme_light"))
    EndIf
  EndProcedure

CompilerEndIf

; IDE Options = PureBasic 6.41 (Windows - x64)
; CursorPosition = 692
; FirstLine = 628
; Folding = --------------------
; Optimizer
; EnableAsm
; EnableXP
; DPIAware
; DllProtection
; EnableOnError
; DisableDebugger
; CompileSourceDirectory
; Compiler = PureBasic 6.41 - C Backend (Windows - x64)