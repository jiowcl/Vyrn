;--------------------------------------------------------------------------------------------
;  Copyright (c) Ji-Feng Tsai. All rights reserved.
;  Code released under the MIT license.
;--------------------------------------------------------------------------------------------

; Vyrn IDE - thin Git (plan C): workspace hooks, status job, project dirty marks.
; PureBasic 6.41

CompilerIf Defined(Ide_Git, #PB_Constant) = #False
  #Ide_Git = #True

  #Ide_GitDirtyMax = 256

  Declare Ide_GitPanel_Refresh()
  Declare Ide_Git_BuildChip()
  Declare Ide_Git_DiffDifftool(path.s)
  Declare Ide_Git_DiffOutput(path.s)
  Declare Ide_Git_DiffCode(path.s)

  Global Ide_GitRepoRoot.s = ""
  Global Ide_GitBranch.s = ""
  Global Ide_GitChip.s = ""
  Global Ide_GitStatusSb.s = ""
  Global Ide_GitPorcelain.s = ""
  Global Ide_GitOnPath.i = -1 ; -1 unknown, 0 no, 1 yes
  Global Ide_GitPending.i = #False
  Global Ide_GitJobShowOutput.i = #False

  Global Ide_GitDirtyCount.i = 0
  Global Dim Ide_GitDirtyPath.s(#Ide_GitDirtyMax - 1)
  Global Dim Ide_GitDirtyStat.s(#Ide_GitDirtyMax - 1)
  Global Ide_CodeOnPath.i = -1
  ; Published on UI thread after #Ide_Job_GitStatus (worker writes job* only).
  Global Ide_JobGitBranch.s = ""
  Global Ide_JobGitStatusSb.s = ""
  Global Ide_JobGitPorcelain.s = ""
  Global Ide_JobGitDirtyCount.i = 0
  Global Dim Ide_JobGitDirtyPath.s(#Ide_GitDirtyMax - 1)
  Global Dim Ide_JobGitDirtyStat.s(#Ide_GitDirtyMax - 1)

  ; <summary>
  ; #True when a git status refresh is queued but the job has not started yet.
  ; </summary>
  Procedure.i Ide_Git_IsPending()
    ProcedureReturn Ide_GitPending
  EndProcedure

  ; <summary>
  ; True when fullPath appears in the last porcelain refresh (case-insensitive).
  ; </summary>
  ; <param name="fullPath">string</param>
  ; <returns>integer</returns>
  Procedure.i Ide_Git_IsPathDirty(fullPath.s)
    Protected i.i
    If fullPath = "" Or Ide_GitDirtyCount < 1
      ProcedureReturn #False
    EndIf
    For i = 0 To Ide_GitDirtyCount - 1
      If Ide_Path_CompareKey(Ide_GitDirtyPath(i)) = Ide_Path_CompareKey(fullPath)
        ProcedureReturn #True
      EndIf
    Next
    ProcedureReturn #False
  EndProcedure

  ; <summary>
  ; Append absolute script path from porcelain (dedupe).
  ; </summary>
  ; <param name="absPath">string</param>
  Procedure Ide_Git_AddDirtyPath(absPath.s, st.s = "  ")
    Protected i.i, low.s = Ide_Path_CompareKey(absPath)
    If absPath = "" Or Ide_GitDirtyCount >= #Ide_GitDirtyMax
      ProcedureReturn
    EndIf
    For i = 0 To Ide_GitDirtyCount - 1
      If Ide_Path_CompareKey(Ide_GitDirtyPath(i)) = low
        ProcedureReturn
      EndIf
    Next
    Ide_GitDirtyPath(Ide_GitDirtyCount) = absPath
    Ide_GitDirtyStat(Ide_GitDirtyCount) = st
    Ide_GitDirtyCount + 1
  EndProcedure

  ; <summary>
  ; Ide_Git_ClearDirty
  ; </summary>
  Procedure Ide_Git_ClearDirty()
    Ide_GitDirtyCount = 0
  EndProcedure

  ; <summary>
  ; Ide_Git_ClearJobDirty
  ; </summary>
  Procedure Ide_Git_ClearJobDirty()
    Ide_JobGitDirtyCount = 0
  EndProcedure

  ; <summary>
  ; Ide_Git_AddJobDirtyPath
  ; </summary>
  ; <param name="absPath">string</param>
  ; <param name="st">string</param>
  Procedure Ide_Git_AddJobDirtyPath(absPath.s, st.s = "  ")
    Protected i.i, low.s = Ide_Path_CompareKey(absPath)
    If absPath = "" Or Ide_JobGitDirtyCount >= #Ide_GitDirtyMax
      ProcedureReturn
    EndIf
    For i = 0 To Ide_JobGitDirtyCount - 1
      If Ide_Path_CompareKey(Ide_JobGitDirtyPath(i)) = low
        ProcedureReturn
      EndIf
    Next
    Ide_JobGitDirtyPath(Ide_JobGitDirtyCount) = absPath
    Ide_JobGitDirtyStat(Ide_JobGitDirtyCount) = st
    Ide_JobGitDirtyCount + 1
  EndProcedure

  ; <summary>
  ; Copy worker git snapshot into UI-visible globals (Ide_Git_OnJobFinish only).
  ; </summary>
  Procedure Ide_Git_ApplyJobSnapshot()
    Protected i.i
    Ide_GitBranch = Ide_JobGitBranch
    Ide_GitStatusSb = Ide_JobGitStatusSb
    Ide_GitPorcelain = Ide_JobGitPorcelain
    Ide_Git_ClearDirty()
    For i = 0 To Ide_JobGitDirtyCount - 1
      Ide_Git_AddDirtyPath(Ide_JobGitDirtyPath(i), Ide_JobGitDirtyStat(i))
    Next
    Ide_Git_BuildChip()
  EndProcedure

  ; <summary>
  ; Parse git status --porcelain=v1 -z (NUL-separated records).
  ; </summary>
  ; <param name="raw">string</param>
  Procedure Ide_Git_ParsePorcelainZ(raw.s)
    Protected pos.i = 1, n.i = Len(raw), rec.s, path.s, arrow.i, st.s
    Protected repo.s = Ide_GitRepoRoot
    Ide_Git_ClearDirty()
    If raw = "" Or repo = ""
      ProcedureReturn
    EndIf
    If Right(repo, 1) <> "\" And Right(repo, 1) <> "/"
      repo = repo + "/"
    EndIf
    While pos <= n
      rec = ""
      While pos <= n
        If Asc(Mid(raw, pos, 1)) = 0
          pos + 1
          Break
        EndIf
        rec + Mid(raw, pos, 1)
        pos + 1
      Wend
      If Len(rec) < 4
        Continue
      EndIf
      st = Left(rec, 2)
      path = Trim(Mid(rec, 4))
      arrow = FindString(path, " -> ", 1)
      If arrow > 0
        path = Trim(Mid(path, arrow + 4))
      EndIf
      CompilerIf #PB_Compiler_OS = #PB_OS_Windows
        path = ReplaceString(path, "/", "\")
      CompilerElse
        path = ReplaceString(path, "\", "/")
      CompilerEndIf
      If Len(path) > 1 And Mid(path, 2, 1) <> ":"
        path = repo + path
      EndIf
      Ide_Git_AddDirtyPath(path, st)
    Wend
  EndProcedure

  ; <summary>
  ; Parse git status --porcelain=v1 (newline-separated; safe with ReadProgramString).
  ; </summary>
  ; <param name="raw">string</param>
  Procedure Ide_Git_ParsePorcelainLines(raw.s)
    Protected i.i, n.i, line.s, path.s, arrow.i, st.s, repo.s
    repo = Ide_GitRepoRoot
    Ide_Git_ClearDirty()
    If raw = "" Or repo = ""
      ProcedureReturn
    EndIf
    If Right(repo, 1) <> "\" And Right(repo, 1) <> "/"
      repo = repo + "/"
    EndIf
    raw = ReplaceString(raw, Chr(13), "")
    n = CountString(raw, Chr(10)) + 1
    For i = 1 To n
      line = Trim(StringField(raw, i, Chr(10)))
      If Len(line) < 3
        Continue
      EndIf
      st = Left(line, 2)
      path = Trim(Mid(line, 3))
      arrow = FindString(path, " -> ", 1)
      If arrow > 0
        path = Trim(Mid(path, arrow + 4))
      EndIf
      CompilerIf #PB_Compiler_OS = #PB_OS_Windows
        path = ReplaceString(path, "/", "\")
      CompilerElse
        path = ReplaceString(path, "\", "/")
      CompilerEndIf
      If Len(path) > 1 And Mid(path, 2, 1) <> ":"
        path = repo + path
      EndIf
      Ide_Git_AddDirtyPath(path, st)
    Next
  EndProcedure

  ; <summary>
  ; Job-thread parse into Ide_JobGitDirty* (no UI reads until ApplyJobSnapshot).
  ; </summary>
  ; <param name="raw">string</param>
  Procedure Ide_Git_ParsePorcelainLinesJob(raw.s)
    Protected i.i, n.i, line.s, path.s, arrow.i, st.s, repo.s
    repo = Ide_GitRepoRoot
    Ide_Git_ClearJobDirty()
    If raw = "" Or repo = ""
      ProcedureReturn
    EndIf
    If Right(repo, 1) <> "\" And Right(repo, 1) <> "/"
      repo = repo + "/"
    EndIf
    raw = ReplaceString(raw, Chr(13), "")
    n = CountString(raw, Chr(10)) + 1
    For i = 1 To n
      line = Trim(StringField(raw, i, Chr(10)))
      If Len(line) < 3
        Continue
      EndIf
      st = Left(line, 2)
      path = Trim(Mid(line, 3))
      arrow = FindString(path, " -> ", 1)
      If arrow > 0
        path = Trim(Mid(path, arrow + 4))
      EndIf
      CompilerIf #PB_Compiler_OS = #PB_OS_Windows
        path = ReplaceString(path, "/", "\")
      CompilerElse
        path = ReplaceString(path, "\", "/")
      CompilerEndIf
      If Len(path) > 1 And Mid(path, 2, 1) <> ":"
        path = repo + path
      EndIf
      Ide_Git_AddJobDirtyPath(path, st)
    Next
  EndProcedure

  ; <summary>
  ; Ide_Git_ParseStatusShortJob
  ; </summary>
  ; <param name="sb">string</param>
  Procedure Ide_Git_ParseStatusShortJob(sb.s)
    Protected i.i, n.i, line.s, path.s, arrow.i, st.s, repo.s
    repo = Ide_GitRepoRoot
    If sb = "" Or repo = ""
      ProcedureReturn
    EndIf
    If Ide_JobGitDirtyCount > 0
      ProcedureReturn
    EndIf
    If Right(repo, 1) <> "\" And Right(repo, 1) <> "/"
      repo = repo + "/"
    EndIf
    sb = ReplaceString(sb, Chr(13), "")
    n = CountString(sb, Chr(10)) + 1
    For i = 1 To n
      line = StringField(sb, i, Chr(10))
      line = Trim(line)
      If line = "" Or Left(line, 3) = "## "
        Continue
      EndIf
      If Len(line) < 3
        Continue
      EndIf
      st = Left(line, 2)
      path = Trim(Mid(line, 3))
      arrow = FindString(path, " -> ", 1)
      If arrow > 0
        path = Trim(Mid(path, arrow + 4))
      EndIf
      CompilerIf #PB_Compiler_OS = #PB_OS_Windows
        path = ReplaceString(path, "/", "\")
      CompilerElse
        path = ReplaceString(path, "\", "/")
      CompilerEndIf
      If Len(path) > 1 And Mid(path, 2, 1) <> ":"
        path = repo + path
      EndIf
      Ide_Git_AddJobDirtyPath(path, st)
    Next
  EndProcedure

  ; <summary>
  ; Fallback: file lines from `git status -sb` when porcelain cache is empty.
  ; </summary>
  ; <param name="sb">string</param>
  Procedure Ide_Git_ParseStatusShort(sb.s)
    Protected i.i, n.i, line.s, path.s, arrow.i, st.s, repo.s
    repo = Ide_GitRepoRoot
    If sb = "" Or repo = ""
      ProcedureReturn
    EndIf
    If Ide_GitDirtyCount > 0
      ProcedureReturn
    EndIf
    If Right(repo, 1) <> "\" And Right(repo, 1) <> "/"
      repo = repo + "/"
    EndIf
    sb = ReplaceString(sb, Chr(13), "")
    n = CountString(sb, Chr(10)) + 1
    For i = 1 To n
      line = StringField(sb, i, Chr(10))
      line = Trim(line)
      If line = "" Or Left(line, 3) = "## "
        Continue
      EndIf
      If Len(line) < 3
        Continue
      EndIf
      st = Left(line, 2)
      path = Trim(Mid(line, 3))
      arrow = FindString(path, " -> ", 1)
      If arrow > 0
        path = Trim(Mid(path, arrow + 4))
      EndIf
      CompilerIf #PB_Compiler_OS = #PB_OS_Windows
        path = ReplaceString(path, "/", "\")
      CompilerElse
        path = ReplaceString(path, "\", "/")
      CompilerEndIf
      If Len(path) > 1 And Mid(path, 2, 1) <> ":"
        path = repo + path
      EndIf
      Ide_Git_AddDirtyPath(path, st)
    Next
  EndProcedure

  ; <summary>
  ; Walk parents for .git (directory or gitdir file).
  ; </summary>
  ; <param name="workspace">string</param>
  ; <returns>string</returns>
  Procedure.s Ide_Git_ResolveRepoFromWorkspace(workspace.s)
    Protected dir.s = Trim(workspace), i.i, found.i = #False
    If dir = ""
      ProcedureReturn ""
    EndIf
    If Right(dir, 1) = "\" Or Right(dir, 1) = "/"
      dir = Left(dir, Len(dir) - 1)
    EndIf
    For i = 0 To 32
      If FileSize(dir + "/.git") >= 0
        found = #True
        Break
      EndIf
      If ExamineDirectory(0, dir + "/.git", "*")
        found = #True
        FinishDirectory(0)
        Break
      EndIf
      If Len(dir) < 4
        Break
      EndIf
      dir = GetPathPart(dir)
      If dir = "" Or dir = Left(dir, 2) + "\" Or dir = "/" Or dir = Left(dir, 2) + "/"
        Break
      EndIf
    Next
    If found = #False
      ProcedureReturn ""
    EndIf
    If Right(dir, 1) <> "\" And Right(dir, 1) <> "/"
      dir + "/"
    EndIf
    ProcedureReturn dir
  EndProcedure

  ; <summary>
  ; Ide_Git_Invalidate
  ; </summary>
  Procedure Ide_Git_Invalidate()
    Ide_GitBranch = ""
    Ide_GitChip = ""
    Ide_GitStatusSb = ""
    Ide_GitPorcelain = ""
    Ide_Git_ClearDirty()
  EndProcedure

  ; <summary>
  ; Ide_Git_BuildChip
  ; </summary>
  Procedure Ide_Git_BuildChip()
    Protected n.i = Ide_GitDirtyCount, extra.s = ""
    If Ide_GitBranch = ""
      Ide_GitBranch = "?"
    EndIf
    If n > 0
      extra = " +" + Str(n)
    EndIf
    Ide_GitChip = " | [git] " + Ide_GitBranch + extra
  EndProcedure

  ; <summary>
  ; Status bar suffix (plan C: default on status bar, not Project list).
  ; </summary>
  ; <returns>string</returns>
  Procedure.s Ide_Git_StatusSuffix()
    If Ide_GitEnable = 0
      ProcedureReturn ""
    EndIf
    If Ide_ProjectRoot = ""
      ProcedureReturn ""
    EndIf
    If Ide_GitRepoRoot = ""
      ProcedureReturn " | [git] " + Ide_I18n_Pick("(no repo)", "git.no_repo")
    EndIf
    If Ide_GitOnPath = 0
      ProcedureReturn " | [git] " + Ide_I18n_Pick("not on PATH", "git.no_path")
    EndIf
    If Ide_GitChip <> ""
      ProcedureReturn Ide_GitChip
    EndIf
    If Ide_GitBranch <> ""
      ProcedureReturn " | [git] " + Ide_GitBranch
    EndIf
    ProcedureReturn " | [git] …"
  EndProcedure

  ; <summary>
  ; Ide_Git_GitExe
  ; </summary>
  ; <returns>string</returns>
  Procedure.s Ide_Git_GitExe()
    If Ide_GitExe <> ""
      ProcedureReturn Ide_GitExe
    EndIf
    ProcedureReturn "git"
  EndProcedure

  ; <summary>
  ; Ide_Git_ProbePath
  ; </summary>
  ; <returns>integer</returns>
  Procedure.i Ide_Git_ProbePath()
    Protected prog.i, code.i
    If Ide_GitOnPath >= 0
      ProcedureReturn Ide_GitOnPath
    EndIf
    prog = RunProgram(Ide_Git_GitExe(), "--version", "", #PB_Program_Wait | #PB_Program_Open | #PB_Program_Hide)
    If prog
      code = ProgramExitCode(prog)
      CloseProgram(prog)
      If code = 0
        Ide_GitOnPath = 1
      Else
        Ide_GitOnPath = 0
      EndIf
    Else
      Ide_GitOnPath = 0
    EndIf
    ProcedureReturn Ide_GitOnPath
  EndProcedure

  ; <summary>
  ; Ide_Git_ResolveRepo
  ; </summary>
  ; <param name="workspace">string</param>
  Procedure Ide_Git_ResolveRepo(workspace.s)
    Ide_GitRepoRoot = Ide_Git_ResolveRepoFromWorkspace(workspace)
    If Ide_GitRepoRoot = ""
      Ide_Git_Invalidate()
    EndIf
  EndProcedure

  ; <summary>
  ; Ide_Git_RequestRefresh
  ; </summary>
  ; <param name="showOutput">integer</param>
  Procedure Ide_Git_RequestRefresh(showOutput.i)
    If Ide_GitEnable = 0 Or Ide_GitRepoRoot = ""
      Ide_Ui_RefreshRuntimeStatus()
      ProcedureReturn
    EndIf
    If Ide_Git_ProbePath() = 0
      If showOutput
        Ide_Ui_OutputAppend("[warn] " + Ide_I18n_Pick("git not on PATH", "git.no_path"))
      EndIf
      Ide_Ui_RefreshRuntimeStatus()
      ProcedureReturn
    EndIf
    If Ide_Runner_IsBusy()
      Ide_GitPending = #True
      Ide_GitJobShowOutput = Bool(showOutput Or Ide_GitJobShowOutput)
      ProcedureReturn
    EndIf
    Ide_GitJobShowOutput = showOutput
    Ide_JobKind = #Ide_Job_GitStatus
    If Ide_Runner_StartJob() = #False
      Ide_GitPending = #True
    EndIf
  EndProcedure

  ; <summary>
  ; Called when Ide_ProjectRoot changes (Open Folder / MRU).
  ; </summary>
  Procedure Ide_Git_OnWorkspaceChanged()
    If Ide_GitEnable = 0
      Ide_GitRepoRoot = ""
      Ide_Git_Invalidate()
      Ide_GitPanel_Refresh()
      Ide_Ui_RefreshRuntimeStatus()
      ProcedureReturn
    EndIf
    Ide_Git_ResolveRepo(Ide_ProjectRoot)
    If Ide_ProjectRoot <> ""
      Ide_Git_RequestRefresh(#False)
    Else
      Ide_Git_Invalidate()
      Ide_GitPanel_Refresh()
      Ide_Ui_RefreshRuntimeStatus()
    EndIf
  EndProcedure

  ; <summary>
  ; Ide_Git_CaptureCommand
  ; </summary>
  ; <param name="args">string</param>
  ; <returns>string</returns>
  Procedure.s Ide_Git_CaptureCommand(args.s)
    Protected prog.i, chunk.s, all.s = "", repo.s = Ide_GitRepoRoot
    Protected q.s = Ide_Runner_QuoteCmdArg(repo)
    If repo = ""
      ProcedureReturn ""
    EndIf
    prog = RunProgram(Ide_Git_GitExe(), "-C " + q + " " + args, repo, #PB_Program_Open | #PB_Program_Read | #PB_Program_Hide)
    If prog = 0
      ProcedureReturn ""
    EndIf
    While AvailableProgramOutput(prog)
      chunk = ReadProgramString(prog)
      If chunk = ""
        Break
      EndIf
      all + chunk
    Wend
    While ProgramRunning(prog)
      Delay(5)
      While AvailableProgramOutput(prog)
        chunk = ReadProgramString(prog)
        If chunk = ""
          Break
        EndIf
        all + chunk
      Wend
    Wend
    CloseProgram(prog)
    ProcedureReturn all
  EndProcedure

  ; <summary>
  ; Background job body (#Ide_Job_GitStatus).
  ; </summary>
  Procedure Ide_Git_RunJob()
    Protected sb.s, porc.s, line.s, branch.s = ""
    Ide_JobGitBranch = ""
    Ide_JobGitStatusSb = ""
    Ide_JobGitPorcelain = ""
    Ide_Git_ClearJobDirty()
    If Ide_GitRepoRoot = "" Or Ide_Git_ProbePath() = 0
      Ide_JobOk = #False
      ProcedureReturn
    EndIf
    sb = Ide_Git_CaptureCommand("status -sb")
    porc = Ide_Git_CaptureCommand("status --porcelain=v1")
    If sb = ""
      Ide_JobOk = #False
      ProcedureReturn
    EndIf
    Ide_JobGitStatusSb = sb
    Ide_JobGitPorcelain = porc
    line = StringField(sb, 1, Chr(10))
    line = StringField(line, 1, Chr(13))
    If Left(line, 3) = "## "
      branch = Trim(Mid(line, 4))
      If FindString(branch, "...", 1)
        branch = StringField(branch, 1, "...")
      EndIf
      If FindString(branch, " ", 1)
        branch = StringField(branch, 1, " ")
      EndIf
    EndIf
    If branch = ""
      branch = "HEAD"
    EndIf
    Ide_JobGitBranch = branch
    If porc <> ""
      Ide_Git_ParsePorcelainLinesJob(porc)
    EndIf
    If Ide_JobGitDirtyCount = 0
      Ide_Git_ParseStatusShortJob(sb)
    EndIf
    Ide_JobOk = #True
  EndProcedure

  ; <summary>
  ; Ide_Git_OnJobFinish
  ; </summary>
  Procedure Ide_Git_OnJobFinish()
    Protected i.i, lines.s, path.s, clip.s
    If Ide_JobOk = #False
      If Ide_GitJobShowOutput
        Ide_Ui_OutputAppend("[warn] " + Ide_I18n_Pick("git status failed", "git.status_fail"))
      EndIf
      Ide_GitPanel_Refresh()
    Else
      Ide_Git_ApplyJobSnapshot()
      If Ide_GitJobShowOutput
        Ide_Ui_OutputAppend(">>> git status -sb (" + Ide_GitRepoRoot + ")")
        lines = ReplaceString(Ide_GitStatusSb, Chr(13), "")
        For i = 1 To CountString(lines, Chr(10)) + 1
          path = StringField(lines, i, Chr(10))
          If path <> ""
            Ide_Ui_OutputAppend(path)
          EndIf
        Next
      EndIf
      If Ide_ProjectRoot <> "" And IsGadget(#GAD_PROJECT)
        Ide_Project_Refresh()
      EndIf
      Ide_GitPanel_Refresh()
      Ide_Editor_RefreshAllTabs()
    EndIf
    Ide_GitJobShowOutput = #False
    Ide_Ui_RefreshRuntimeStatus()
    If Ide_GitPending
      Ide_GitPending = #False
      Ide_Git_RequestRefresh(#False)
    EndIf
  EndProcedure

  ; <summary>
  ; Ide_Git_MenuStatus
  ; </summary>
  Procedure Ide_Git_MenuStatus()
    If Ide_GitEnable = 0
      MessageRequester(Ide_I18n_AppTitle(), Ide_I18n_Pick("Git is disabled (see [git] in vyrnide.ini).", "git.disabled"), #PB_MessageRequester_Info)
      ProcedureReturn
    EndIf
    If Ide_ProjectRoot = ""
      MessageRequester(Ide_I18n_AppTitle(), Ide_I18n_Pick("Open a project folder first.", "git.need_project"), #PB_MessageRequester_Info)
      ProcedureReturn
    EndIf
    If Ide_GitRepoRoot = ""
      Ide_Ui_OutputAppend("[info] " + Ide_I18n_Pick("No git repository for this workspace.", "git.no_repo"))
      ProcedureReturn
    EndIf
    Ide_Git_RequestRefresh(#True)
  EndProcedure

  ; <summary>
  ; Ide_Git_OpenRepoRoot
  ; </summary>
  Procedure Ide_Git_OpenRepoRoot()
    If Ide_GitRepoRoot = ""
      MessageRequester(Ide_I18n_AppTitle(), Ide_I18n_Pick("No git repository for this workspace.", "git.no_repo"), #PB_MessageRequester_Info)
      ProcedureReturn
    EndIf
    CompilerIf #PB_Compiler_OS = #PB_OS_Windows
    RunProgram("explorer.exe", Ide_GitRepoRoot, GetPathPart(ProgramFilename()))
    CompilerElse
    RunProgram("xdg-open", Ide_GitRepoRoot, GetPathPart(ProgramFilename()))
    CompilerEndIf
    Ide_Ui_SetStatus(Ide_I18n_Fmt1("Opened {dir}", "status.opened_dir", "{dir}", Ide_GitRepoRoot))
  EndProcedure

  ; <summary>
  ; Ide_Git_CopyDirtyVyrn
  ; </summary>
  Procedure Ide_Git_CopyDirtyVyrn()
    Protected i.i, path.s, clip.s = ""
    If Ide_GitDirtyCount < 1
      MessageRequester(Ide_I18n_AppTitle(), Ide_I18n_Pick("No changed script paths in cache (run Git Status).", "git.no_dirty"), #PB_MessageRequester_Info)
      ProcedureReturn
    EndIf
    For i = 0 To Ide_GitDirtyCount - 1
      path = Ide_GitDirtyPath(i)
      If LCase(Right(path, 5)) = ".vyrn" Or LCase(Right(path, 4)) = ".lua"
        If clip <> ""
          clip + Chr(10)
        EndIf
        clip + path
      EndIf
    Next
    If clip = ""
      MessageRequester(Ide_I18n_AppTitle(), Ide_I18n_Pick("No changed .vyrn / .lua in status.", "git.no_dirty_scripts"), #PB_MessageRequester_Info)
      ProcedureReturn
    EndIf
    SetClipboardText(clip)
    Ide_Ui_SetStatus(Ide_I18n_Pick("Copied changed script paths", "git.copied_scripts"))
  EndProcedure

  ; <summary>
  ; Ide_Git_IsScriptPath
  ; </summary>
  ; <param name="path">string</param>
  ; <returns>integer</returns>
  Procedure.i Ide_Git_IsScriptPath(path.s)
    Protected low.s = LCase(path)
    If Right(low, 5) = ".vyrn" Or Right(low, 4) = ".lua" Or Right(low, 4) = ".pbi"
      ProcedureReturn #True
    EndIf
    ProcedureReturn #False
  EndProcedure

  ; <summary>
  ; Ide_Git_RelPathFromRepo
  ; </summary>
  ; <param name="absPath">string</param>
  ; <returns>string</returns>
  Procedure.s Ide_Git_RelPathFromRepo(absPath.s)
    Protected repo.s = Ide_GitRepoRoot, rel.s
    If repo = "" Or absPath = ""
      ProcedureReturn absPath
    EndIf
    If Right(repo, 1) <> "\" And Right(repo, 1) <> "/"
      repo + "/"
    EndIf
    If Len(absPath) >= Len(repo) And Ide_Path_CompareKey(Left(absPath, Len(repo))) = Ide_Path_CompareKey(repo)
      rel = Mid(absPath, Len(repo) + 1)
      CompilerIf #PB_Compiler_OS = #PB_OS_Windows
        rel = ReplaceString(rel, "/", "\")
      CompilerElse
        rel = ReplaceString(rel, "\", "/")
      CompilerEndIf
      ProcedureReturn rel
    EndIf
    ProcedureReturn absPath
  EndProcedure

  ; <summary>
  ; Stage the active editor file (git add) when it lives inside the repo.
  ; </summary>
  Procedure Ide_Git_AddCurrentFile()
    Protected path.s, rel.s, q.s, prog.i, code.i, err.s
    If Ide_GitEnable = 0
      MessageRequester(Ide_I18n_AppTitle(), Ide_I18n_Pick("Git is disabled (see [git] in vyrnide.ini).", "git.disabled"), #PB_MessageRequester_Info)
      ProcedureReturn
    EndIf
    If Ide_GitRepoRoot = "" Or Ide_Git_ProbePath() = 0
      MessageRequester(Ide_I18n_AppTitle(), Ide_I18n_Pick("No git repository for this workspace.", "git.no_repo"), #PB_MessageRequester_Info)
      ProcedureReturn
    EndIf
    path = Ide_FilePath
    If path = "" Or FileSize(path) < 0
      MessageRequester(Ide_I18n_AppTitle(), Ide_I18n_Pick("Save the file to disk first.", "git.add_need_save"), #PB_MessageRequester_Info)
      ProcedureReturn
    EndIf
    rel = Ide_Git_RelPathFromRepo(path)
    If rel = path And Ide_Path_CompareKey(Left(path, Len(Ide_GitRepoRoot))) <> Ide_Path_CompareKey(Ide_GitRepoRoot)
      MessageRequester(Ide_I18n_AppTitle(), Ide_I18n_Pick("File is outside the git repository.", "git.add_outside_repo"), #PB_MessageRequester_Info)
      ProcedureReturn
    EndIf
    q = Ide_Runner_QuoteCmdArg(rel)
    prog = RunProgram(Ide_Git_GitExe(), "-C " + Ide_Runner_QuoteCmdArg(Ide_GitRepoRoot) + " add -- " + q, Ide_GitRepoRoot, #PB_Program_Open | #PB_Program_Read | #PB_Program_Error | #PB_Program_Wait | #PB_Program_Hide)
    If prog = 0
      Ide_Ui_OutputAppend("[error] " + Ide_I18n_Pick("git add failed to start", "git.add_fail"))
      ProcedureReturn
    EndIf
    While AvailableProgramOutput(prog)
      err = ReadProgramString(prog)
      If Trim(err) <> ""
        Ide_Ui_OutputAppend(Trim(err))
      EndIf
    Wend
    code = ProgramExitCode(prog)
    CloseProgram(prog)
    If code <> 0
      Ide_Ui_OutputAppend("[error] " + Ide_I18n_Fmt1("git add exit {code}", "git.add_exit", "{code}", Str(code)))
      ProcedureReturn
    EndIf
    Ide_Ui_OutputAppend("[ok] git add " + rel)
    Ide_Ui_SetStatus(Ide_I18n_Fmt1("Staged {path}", "status.git_add_ok", "{path}", GetFilePart(path)))
    Ide_Git_RequestRefresh(#False)
  EndProcedure

  ; <summary>
  ; Ide_Git_RepoHasDirtyWorktree
  ; </summary>
  ; <param name="repo">string</param>
  ; <returns>integer</returns>
  Procedure.i Ide_Git_RepoHasDirtyWorktree(repo.s)
    Protected saved.s = Ide_GitRepoRoot, porc.s
    If repo = "" Or Ide_Git_ProbePath() = 0
      ProcedureReturn #False
    EndIf
    Ide_GitRepoRoot = repo
    porc = Ide_Git_CaptureCommand("status --porcelain=v1")
    Ide_GitRepoRoot = saved
    If Trim(ReplaceString(porc, Chr(10), "")) = ""
      ProcedureReturn #False
    EndIf
    ProcedureReturn #True
  EndProcedure

  ; <summary>
  ; Ship guard: prompt when worktree has uncommitted changes.
  ; </summary>
  ; <param name="shipPath">string</param>
  ; <returns>integer</returns>
  Procedure.i Ide_Git_ConfirmShipOk(shipPath.s)
    Protected repo.s
    If Ide_GitShipDirtyWarn = 0 Or Ide_GitEnable = 0
      ProcedureReturn #True
    EndIf
    repo = Ide_GitRepoRoot
    If repo = "" And shipPath <> ""
      repo = Ide_Git_ResolveRepoFromWorkspace(GetPathPart(shipPath))
    EndIf
    If repo = ""
      ProcedureReturn #True
    EndIf
    If Ide_Git_RepoHasDirtyWorktree(repo) = #False
      ProcedureReturn #True
    EndIf
    If MessageRequester(Ide_I18n_AppTitle(), Ide_I18n_Pick("Git worktree has uncommitted changes. Continue Ship anyway?", "git.ship_dirty"), #PB_MessageRequester_YesNo | #PB_MessageRequester_Warning) = #PB_MessageRequester_No
      ProcedureReturn #False
    EndIf
    ProcedureReturn #True
  EndProcedure

  ; <summary>
  ; Ide_GitPanel_Refresh
  ; </summary>
  Procedure Ide_GitPanel_Refresh()
    Protected i.i, idx.i, path.s, st.s, cap.s, shown.i = 0, hidden.i = 0
    If IsGadget(#GAD_GITCHANGES) = #False
      ProcedureReturn
    EndIf
    ClearGadgetItems(#GAD_GITCHANGES)
    If Ide_GitEnable = 0 Or Ide_GitRepoRoot = ""
      ProcedureReturn
    EndIf
    If Ide_GitBranch <> ""
      cap = "[" + Ide_GitBranch + "]"
      If Ide_GitDirtyCount > 0
        cap = cap + " (" + Str(Ide_GitDirtyCount) + ")"
      EndIf
      AddGadgetItem(#GAD_GITCHANGES, -1, cap)
      SetGadgetItemText(#GAD_GITCHANGES, 0, "", 1)
    EndIf
    For i = 0 To Ide_GitDirtyCount - 1
      path = Ide_GitDirtyPath(i)
      If Ide_GitPanelScriptsOnly And Ide_Git_IsScriptPath(path) = #False
        hidden + 1
        Continue
      EndIf
      st = Ide_GitDirtyStat(i)
      cap = Trim(st) + " " + GetFilePart(path)
      AddGadgetItem(#GAD_GITCHANGES, -1, cap)
      idx = CountGadgetItems(#GAD_GITCHANGES) - 1
      SetGadgetItemText(#GAD_GITCHANGES, idx, path, 1)
      shown + 1
    Next
    If shown = 0 And hidden > 0
      cap = Ide_I18n_Fmt1(">> {n} filtered", "git.panel_filtered", "{n}", Str(hidden))
      AddGadgetItem(#GAD_GITCHANGES, -1, cap)
      idx = CountGadgetItems(#GAD_GITCHANGES) - 1
      SetGadgetItemText(#GAD_GITCHANGES, idx, Ide_I18n_Pick("Turn off View: Git panel scripts only", "git.panel_filter_hint"), 1)
    ElseIf shown = 0 And Ide_GitDirtyCount = 0 And Ide_GitBranch <> "" And CountGadgetItems(#GAD_GITCHANGES) = 1
      AddGadgetItem(#GAD_GITCHANGES, -1, Ide_I18n_Pick("(clean)", "git.panel_clean"))
      SetGadgetItemText(#GAD_GITCHANGES, 1, "", 1)
    EndIf
  EndProcedure

  ; <summary>
  ; Show or hide the Git changes dock; single-paint relayout when the shell is visible.
  ; </summary>
  Procedure Ide_Git_TogglePanel()
    Ide_GitPanelVisible = Bool(Ide_GitPanelVisible = 0)
    SetMenuItemState(#MENU_MAIN, #MNU_GIT_CHANGES_PANEL, Ide_GitPanelVisible)
    Ide_Ui_RelayoutShell()
    Ide_Editor_SavePrefs()
    If Ide_GitPanelVisible
      Ide_GitPanel_Refresh()
      If Ide_GitRepoRoot <> "" And Ide_GitDirtyCount = 0 And Ide_GitOnPath <> 0
        Ide_Git_RequestRefresh(#False)
      EndIf
      Ide_Ui_SetStatus(Ide_I18n_Pick("Git changes panel on", "status.git_panel_on"))
    Else
      Ide_Ui_SetStatus(Ide_I18n_Pick("Git changes panel off", "status.git_panel_off"))
    EndIf
  EndProcedure

  ; <summary>
  ; Ide_Git_TogglePanelScriptFilter
  ; </summary>
  Procedure Ide_Git_TogglePanelScriptFilter()
    Ide_GitPanelScriptsOnly = Bool(Ide_GitPanelScriptsOnly = 0)
    SetMenuItemState(#MENU_MAIN, #MNU_GIT_PANEL_SCRIPTS, Ide_GitPanelScriptsOnly)
    Ide_GitPanel_Refresh()
    Ide_Editor_SavePrefs()
  EndProcedure

  ; <summary>
  ; Ide_Git_SelectedPanelPath
  ; </summary>
  ; <returns>string</returns>
  Procedure.s Ide_Git_SelectedPanelPath()
    Protected idx.i, path.s, cap.s
    If IsGadget(#GAD_GITCHANGES) = #False
      ProcedureReturn ""
    EndIf
    idx = Ide_GitPopupRow
    If idx < 0
      idx = GetGadgetState(#GAD_GITCHANGES)
    EndIf
    If idx < 0
      ProcedureReturn ""
    EndIf
    path = GetGadgetItemText(#GAD_GITCHANGES, idx, 1)
    If path = "" Or Left(path, 1) = "("
      ProcedureReturn ""
    EndIf
    cap = GetGadgetItemText(#GAD_GITCHANGES, idx, 0)
    If Left(cap, 1) = "[" Or Left(cap, 2) = ">>" Or Left(cap, 1) = "("
      ProcedureReturn ""
    EndIf
    ProcedureReturn path
  EndProcedure

  ; <summary>
  ; Ide_Git_ProbeCodeCli
  ; </summary>
  ; <returns>integer</returns>
  Procedure.i Ide_Git_ProbeCodeCli()
    Protected prog.i
    If Ide_CodeOnPath >= 0
      ProcedureReturn Ide_CodeOnPath
    EndIf
    prog = RunProgram("code", "--version", "", #PB_Program_Wait | #PB_Program_Open | #PB_Program_Hide)
    If prog And ProgramExitCode(prog) = 0
      Ide_CodeOnPath = 1
    Else
      Ide_CodeOnPath = 0
    EndIf
    If prog
      CloseProgram(prog)
    EndIf
    ProcedureReturn Ide_CodeOnPath
  EndProcedure

  ; <summary>
  ; Ide_Git_DiffPath
  ; </summary>
  ; <param name="path">string</param>
  Procedure Ide_Git_DiffPath(path.s)
    Protected mode.s = LCase(Trim(Ide_GitDiffMode))
    If path = "" Or FileSize(path) < 0
      ProcedureReturn
    EndIf
    If mode = "difftool"
      Ide_Git_DiffDifftool(path)
    ElseIf mode = "output"
      Ide_Git_DiffOutput(path)
    Else
      If Ide_Git_ProbeCodeCli()
        Ide_Git_DiffCode(path)
      Else
        Ide_Git_DiffDifftool(path)
      EndIf
    EndIf
  EndProcedure

  ; <summary>
  ; Ide_Git_DiffOutput
  ; </summary>
  ; <param name="path">string</param>
  Procedure Ide_Git_DiffOutput(path.s)
    Protected rel.s, q.s, out.s
    If Ide_GitRepoRoot = "" Or Ide_Git_ProbePath() = 0
      ProcedureReturn
    EndIf
    rel = Ide_Git_RelPathFromRepo(path)
    q = Ide_Runner_QuoteCmdArg(rel)
    out = Ide_Git_CaptureCommand("diff -- " + q)
    If out = ""
      out = Ide_Git_CaptureCommand("diff --no-index -- " + q)
    EndIf
    Ide_Ui_OutputAppend(">>> git diff " + rel)
    Ide_Ui_OutputAppend(ReplaceString(out, Chr(13), ""))
  EndProcedure

  ; <summary>
  ; Ide_Git_DiffDifftool
  ; </summary>
  ; <param name="path">string</param>
  Procedure Ide_Git_DiffDifftool(path.s)
    Protected rel.s, q.s, repo.s = Ide_GitRepoRoot
    If repo = "" Or Ide_Git_ProbePath() = 0
      ProcedureReturn
    EndIf
    rel = Ide_Git_RelPathFromRepo(path)
    q = Ide_Runner_QuoteCmdArg(rel)
    RunProgram(Ide_Git_GitExe(), "-C " + Ide_Runner_QuoteCmdArg(repo) + " difftool --no-prompt -- " + q, repo, #PB_Program_Open | #PB_Program_Hide)
    Ide_Ui_SetStatus(Ide_I18n_Fmt1("Diff {path}", "status.git_diff", "{path}", GetFilePart(path)))
  EndProcedure

  ; <summary>
  ; Ide_Git_DiffCode
  ; </summary>
  ; <param name="path">string</param>
  Procedure Ide_Git_DiffCode(path.s)
    Protected rel.s, q.s, repo.s = Ide_GitRepoRoot, old.s, fn.i, left.s, right.s
    If repo = "" Or FileSize(path) < 0
      ProcedureReturn
    EndIf
    rel = Ide_Git_RelPathFromRepo(path)
    q = Ide_Runner_QuoteCmdArg(rel)
    old = GetTemporaryDirectory() + "vyrn_git_head_" + Str(ElapsedMilliseconds()) + "_" + GetFilePart(path)
    left = Ide_Git_CaptureCommand("show HEAD:" + q)
    fn = CreateFile(#PB_Any, old)
    If fn
      If left <> ""
        WriteString(fn, left, #PB_UTF8)
      EndIf
      CloseFile(fn)
    EndIf
    right = path
    RunProgram("code", "--diff " + Ide_Runner_QuoteCmdArg(old) + " " + Ide_Runner_QuoteCmdArg(right), repo, #PB_Program_Open | #PB_Program_Hide)
    Ide_Ui_SetStatus(Ide_I18n_Fmt1("Diff {path}", "status.git_diff", "{path}", GetFilePart(path)))
  EndProcedure

  ; <summary>
  ; Ide_Git_PanelOpenPath
  ; </summary>
  Procedure Ide_Git_PanelOpenPath()
    Protected path.s = Ide_Git_SelectedPanelPath()
    If path <> "" And Ide_Editor_LoadFile(path)
      Ide_Ui_SetStatus(Ide_I18n_Fmt1("Opened {path}", "status.opened", "{path}", path))
    EndIf
  EndProcedure

  ; <summary>
  ; Ide_Git_HandlePopup
  ; </summary>
  ; <param name="menuId">integer</param>
  Procedure Ide_Git_HandlePopup(menuId.i)
    Protected path.s = Ide_Git_SelectedPanelPath()
    Select menuId
      Case #POP_GIT_OPEN
        If path <> ""
          Ide_Git_PanelOpenPath()
        Else
          MessageRequester(Ide_I18n_AppTitle(), Ide_I18n_Pick("Select a changed file row (not the branch header).", "git.pick_file_row"), #PB_MessageRequester_Info)
        EndIf
      Case #POP_GIT_DIFF_CODE
        If path <> ""
          If Ide_Git_ProbeCodeCli()
            Ide_Git_DiffCode(path)
          Else
            Ide_Git_DiffDifftool(path)
          EndIf
        Else
          MessageRequester(Ide_I18n_AppTitle(), Ide_I18n_Pick("Select a changed file row (not the branch header).", "git.pick_file_row"), #PB_MessageRequester_Info)
        EndIf
      Case #POP_GIT_DIFF_TOOL
        If path <> ""
          Ide_Git_DiffDifftool(path)
        Else
          MessageRequester(Ide_I18n_AppTitle(), Ide_I18n_Pick("Select a changed file row (not the branch header).", "git.pick_file_row"), #PB_MessageRequester_Info)
        EndIf
      Case #POP_GIT_DIFF_OUT
        If path <> ""
          Ide_Git_DiffOutput(path)
        Else
          MessageRequester(Ide_I18n_AppTitle(), Ide_I18n_Pick("Select a changed file row (not the branch header).", "git.pick_file_row"), #PB_MessageRequester_Info)
        EndIf
      Case #POP_GIT_REFRESH
        Ide_Git_RequestRefresh(#True)
        Ide_Ui_SetStatus(Ide_I18n_Pick("Refreshing git status...", "status.git_refresh"))
      Case #POP_GIT_COPY
        If path <> ""
          SetClipboardText(path)
          Ide_Ui_SetStatus(Ide_I18n_Pick("Copied path", "project.copied"))
        Else
          MessageRequester(Ide_I18n_AppTitle(), Ide_I18n_Pick("Select a changed file row (not the branch header).", "git.pick_file_row"), #PB_MessageRequester_Info)
        EndIf
    EndSelect
    Ide_GitPopupRow = -1
  EndProcedure

CompilerEndIf