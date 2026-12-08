;--------------------------------------------------------------------------------------------
;  Copyright (c) Ji-Feng Tsai. All rights reserved.
;  Code released under the MIT license.
;--------------------------------------------------------------------------------------------

; Vyrn IDE - product version string (repo VERSION file)
; PureBasic 6.41

CompilerIf Defined(Ide_Version, #PB_Constant) = #False
  #Ide_Version = #True

  ; <summary>
  ; Read first non-empty line of a VERSION file.
  ; </summary>
  ; <param name="path">string</param>
  ; <returns>string</returns>
  Procedure.s Ide_App_ReadVersionFile(path.s)
    Protected fn.i, line.s
    If path = "" Or FileSize(path) < 0
      ProcedureReturn ""
    EndIf
    fn = ReadFile(#PB_Any, path)
    If fn = 0
      ProcedureReturn ""
    EndIf
    line = Trim(ReadString(fn))
    CloseFile(fn)
    ProcedureReturn line
  EndProcedure

  ; <summary>
  ; Read product VERSION next to the IDE or repo root.
  ; </summary>
  ; <returns>string</returns>
  Procedure.s Ide_App_ReadVersion()
    Protected dir.s = GetPathPart(ProgramFilename())
    Protected root.s, path.s, line.s
    Protected i.i
    For i = 1 To 4
      line = Ide_App_ReadVersionFile(dir + "VERSION")
      If line <> ""
        ProcedureReturn line
      EndIf
      dir = GetPathPart(Left(dir, Len(dir) - 1))
      If Len(dir) < 3
        Break
      EndIf
    Next
    root = Ide_Runner_FindRepoRoot()
    If root <> ""
      line = Ide_App_ReadVersionFile(root + "VERSION")
      If line <> ""
        ProcedureReturn line
      EndIf
    EndIf
    ProcedureReturn "IDE"
  EndProcedure

  ; <summary>
  ; Read IDE shell version from ide/VERSION (parent of Output, or repo ide\VERSION).
  ; </summary>
  ; <returns>string</returns>
  Procedure.s Ide_App_ReadShellVersion()
    Protected dir.s = GetPathPart(ProgramFilename())
    Protected parent.s, root.s, line.s
    line = Ide_App_ReadVersionFile(dir + "ide.VERSION")
    If line <> ""
      ProcedureReturn line
    EndIf
    parent = GetPathPart(Left(dir, Len(dir) - 1))
    line = Ide_App_ReadVersionFile(parent + "VERSION")
    If line <> ""
      ProcedureReturn line
    EndIf
    root = Ide_Runner_FindRepoRoot()
    If root <> ""
      line = Ide_App_ReadVersionFile(root + "ide\VERSION")
      If line <> ""
        ProcedureReturn line
      EndIf
    EndIf
    ProcedureReturn Ide_App_ReadVersion()
  EndProcedure

CompilerEndIf
; IDE Options = PureBasic 6.41 (Windows - x64)
; CursorPosition = 14
; Folding = -
; Optimizer
; EnableThread
; EnableOnError
; CompileSourceDirectory
; Compiler = PureBasic 6.40 - C Backend (Windows - x64)