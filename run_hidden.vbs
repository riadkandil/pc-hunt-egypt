' Starts daily_scrape.cmd with no window (style 0) and waits for it, so there is no console window that can be
' closed by accident (a closed window killed the scrape with 0xC000013A). Used by the task "PC Hunt daily scrape".
Set fso = CreateObject("Scripting.FileSystemObject")
here = fso.GetParentFolderName(WScript.ScriptFullName)
Set sh = CreateObject("WScript.Shell")
sh.CurrentDirectory = here
WScript.Quit sh.Run("cmd.exe /c """ & here & "\daily_scrape.cmd""", 0, True)
