on open location addressText
    if addressText starts with "qlabshowlogger://note/" then
        my editSessionNote(addressText)
        return
    end if
    set resolver to my runtimePath("project.py")
    try
        set projectPath to do shell script "/usr/bin/python3 -B " & quoted form of resolver & " " & quoted form of addressText
    on error
        display alert "Projeto indisponível" message "Confira a pasta da workspace e o histórico local deste Mac."
        return
    end try
    activate
    display dialog "Abrir no QLab 5?" & return & projectPath & return & return & "A abertura pode disparar cues automaticamente." with title "QLab Show Logger" buttons {"Cancelar", "Abrir projeto"} default button "Abrir projeto" cancel button "Cancelar"
    tell application id "com.figure53.QLab.5"
        activate
        open (POSIX file projectPath)
    end tell
end open location

on editSessionNote(addressText)
    set editorPath to my runtimePath("session_notes.py")
    set commandText to "/usr/bin/python3 -B " & quoted form of editorPath & " " & quoted form of addressText
    try
        set resultText to do shell script commandText
        set splitAt to offset of "|" in resultText
        set revText to text 1 thru (splitAt - 1) of resultText
        set priorNote to ""
        if length of resultText > splitAt then set priorNote to text (splitAt + 1) thru -1 of resultText
        set sessionID to text -31 thru -1 of addressText
        activate
        set answerText to text returned of (display dialog "Session notes · " & sessionID & return & "Saved in the recording and its report. Clear and save to remove." default answer priorNote with title "QLab Show Logger" buttons {"Skip", "Save"} default button "Save" cancel button "Skip")
        considering case and diacriticals
            if answerText is priorNote then return
        end considering
        set messageText to do shell script "/usr/bin/printf %s " & quoted form of answerText & " | " & commandText & " " & quoted form of revText
        display notification messageText with title "QLab Show Logger"
    on error reasonText number n
        if n is not -128 then display alert "Session notes" message reasonText
    end try
end editSessionNote

on runtimePath(fileName)
    set rootDir to (POSIX path of (path to library folder from user domain))
    set managedDir to rootDir & "Script Libraries/Qlab/V5/Tools/Show Logger Runtime/"
    try
        do shell script "/usr/bin/test -d " & quoted form of managedDir
        return managedDir & fileName
    on error
        return rootDir & "Application Support/QLab Show Logger/" & fileName
    end try
end runtimePath
