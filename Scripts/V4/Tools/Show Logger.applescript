property SHOW_LOG_GROUP_NUMBER : "LOG.History"
property SCRIPT_FILES_LIST_NAME : "Script Files"
global EDIT_ONLY, LOG_ACTION, LOG_LABEL, QS_CONTEXT, QS_WORKSPACE, QS_LIBRARY
set QS_LIBRARY to my loadQLabUtilities()
try
    set op to LOG_ACTION
on error number -2753
    set op to "status"
end try
if op is not in {"start", "stop", "marker", "status", "report", "create_marks"} then error "Unknown Show Logger action"
set QS_CONTEXT to QS_LIBRARY's beginAction(4, true, false, "Tools:Show Logger.scpt")
if QS_CONTEXT is missing value then return
set QS_WORKSPACE to item 3 of QS_CONTEXT
set wid to item 2 of QS_CONTEXT
set stateDir to (POSIX path of (path to library folder from user domain)) & "Application Support/QLab Show Logger/"
set runtimeDir to my resolveLoggerRuntime(stateDir)
if op is "marker" then
    return my sendMarker(runtimeDir, stateDir, wid, LOG_LABEL as text, QS_WORKSPACE)
end if
tell application id "com.figure53.QLab.4" to set silentMode to show mode of QS_WORKSPACE
set markerText to ""
if op is "stop" and not silentMode then set markerText to "prompt"
set controlPath to runtimeDir & "control.py"
try
    if op is "create_marks" then return my createMarks(QS_WORKSPACE, wid)
    set responseText to do shell script "/usr/bin/python3 -B " & quoted form of controlPath & " " & quoted form of wid & " " & quoted form of op & " -- " & quoted form of markerText
    if op is "status" then
        display notification responseText with title "Show Logger"
        if not silentMode then
            try
                my syncHistory(QS_WORKSPACE, controlPath, wid)
            on error syncError
                display notification syncError with title "Show Logger · Histórico"
            end try
        end if
    end if
    if (op is "stop" and responseText is not "Gravador desligado") or (op is "report" and responseText starts with "/") then
        try
            set cmdPrefix to "/usr/bin/python3 -B " & quoted form of controlPath & " " & quoted form of wid
            set requestKind to op
            repeat
                set memoBody to do shell script cmdPrefix & " memo " & requestKind
                if memoBody is "" then exit repeat
                if not my archiveMemo(QS_WORKSPACE, memoBody) then exit repeat
                set memoID to text 14 thru -2 of (last paragraph of memoBody)
                do shell script cmdPrefix & " archived " & quoted form of memoID
                set requestKind to "pending"
            end repeat
        on error memoError
            display notification memoError with title "Show Logger · Memo"
        end try
    end if
    if not silentMode then
        if op is "report" then
            if responseText starts with "/" then
                do shell script "/usr/bin/open -R " & quoted form of responseText
            else
                display notification responseText with title "Show Logger"
            end if
        end if
    end if
    if op is "stop" and responseText starts with "qlabshowlogger://note/" then
        set launcherPath to runtimeDir & "Show Logger Launcher.app"
        do shell script "/usr/bin/open -a " & quoted form of launcherPath & " " & quoted form of responseText
        return "Encerramento solicitado"
    end if
    return responseText
on error errText number errNum
    if errNum is -128 then return
    if op is "status" then display notification "MISSING · Confira a instalação" with title "Show Logger"
    log "[Show Logger] " & errText
    if not silentMode then display notification errText with title "Show Logger"
end try

on resolveLoggerRuntime(stateDir)
    set libRoot to (POSIX path of (path to library folder from user domain)) & "Script Libraries/Qlab/V4/Tools/Show Logger Runtime/"
    try
        do shell script "/usr/bin/test -d " & quoted form of libRoot
        return libRoot
    on error
        error "Install Show Logger Runtime for QLab 4 using Manager."
    end try
end resolveLoggerRuntime

on loadQLabUtilities()
	global QS_LINK_LIBRARY
	set linkedLib to missing value
	try
		set linkedLib to QS_LINK_LIBRARY
	end try
	if linkedLib is not missing value then
		linkedLib's requireLibraryVersion("1.13.0")
		return linkedLib
	end if
	set rel to "Script Libraries:Qlab:Applescript Utilities.scpt"
	try
		set p to ((path to library folder from user domain as text) & rel) as alias
	on error
		set p to ((path to library folder from local domain as text) & rel) as alias
	end try
	set lib to load script p
	if not (lib's requireLibraryVersion("1.13.0")) then error "Utilities 1.13.0 required"
	return lib
end loadQLabUtilities

property SCRIPT_ID : "qlab.show-logger"
property SCRIPT_VERSION : "1.0.1"
property SCRIPT_DESCRIPTION : "Controls the recorder for one QLab 4.7 workspace."
property SEPARATE_PROCESS : true
property SCRIPT_AUTHOR : "Antonio Nunes"
property URL : "https://github.com/antoniondc/Qlab-Scripts"
property QLAB_COMPATIBILITY : "4.7+"
property REQUIRES_PERMISSIONS : "Automation (QLab), Documents folder"
property DEPENDENCIES : "Applescript Utilities.scpt 1.13.0+, Show Logger runtime"




on promptLogger(promptText, defaultText)
    tell application id "com.figure53.QLab.4"
        return text returned of (display dialog promptText default answer defaultText buttons {"Cancelar", "OK"} default button "OK" cancel button "Cancelar" with title "Show Logger · Criar MARKs")
    end tell
end promptLogger

on literalString(valueText)
    set escaped to ""
    repeat with ch in characters of valueText
        if (contents of ch) is quote or (contents of ch) is "\\" then set escaped to escaped & "\\"
        set escaped to escaped & (contents of ch)
    end repeat
    return quote & escaped & quote
end literalString

on planMarks(baseNames, prefixText, suffixText, firstIndex, amount, pairMode)
    if firstIndex < 1 or firstIndex > 99999 or amount < 1 or amount > 200 then error "Use início de 1 a 99999 e quantidade de 1 a 200."
    set plan to {}
    repeat with idx from 1 to amount
        set seqText to (firstIndex + idx - 1) as text
        if length of seqText < 2 then set seqText to "0" & seqText
        if (count baseNames) is 1 then
            set part to item 1 of baseNames
        else
            set part to item idx of baseNames
        end if
        set markName to prefixText & part & suffixText
        if markName contains "{n}" then
            set markName to my substitute(markName, "{n}", seqText)
        else if (count baseNames) is 1 and amount > 1 then
            set markName to markName & " " & seqText
        end if
        if markName is "" then error "Informe um nome."
        set markNumber to "MARK." & seqText
        if pairMode then
            set end of plan to {markNumber & "S", markName & " START"}
            set end of plan to {markNumber & "E", markName & " END"}
        else
            set end of plan to {markNumber, markName}
        end if
    end repeat
    return plan
end planMarks

on substitute(t, needle, replacement)
    set oldDelims to AppleScript's text item delimiters
    try
        set AppleScript's text item delimiters to needle
        set parts to text items of t
        set AppleScript's text item delimiters to replacement
        set t to parts as text
    on error msg number n
        set AppleScript's text item delimiters to oldDelims
        error msg number n
    end try
    set AppleScript's text item delimiters to oldDelims
    return t
end substitute

on createMarks(ws, wid)
    tell application id "com.figure53.QLab.4" to tell ws
        if show mode or (count active cues) > 0 then error "Use Edit sem cues ativas."
        set listID to uniqueID of current cue list
        set listName to q name of current cue list
    end tell
    set baseNames to paragraphs of (my promptLogger("Um nome por linha, ou um nome com {n} para numerar a série." & return & "Use SHOW START e SHOW END para delimitar o espetáculo.", "Cena {n}"))
    set amount to count baseNames
    if amount is 1 then set amount to (my promptLogger("Quantidade de MARKs", "1")) as integer
    set prefixText to my promptLogger("Prefixo opcional", "")
    set suffixText to my promptLogger("Sufixo opcional", "")
    set firstIndex to (my promptLogger("Número inicial", "1")) as integer
    tell application id "com.figure53.QLab.4" to set pairMode to (button returned of (display dialog "Criar MARKs simples ou pares por cena?" buttons {"Cancelar", "START + END", "Simples"} default button "Simples" cancel button "Cancelar")) is "START + END"
    set plan to my planMarks(baseNames, prefixText, suffixText, firstIndex, amount, pairMode)
    set templateFile to (path to library folder from user domain as text) & "Script Libraries:Qlab:Recall Script:Show Logger - Marker.applescript"
    set src to read (file templateFile) as «class utf8»
    set anchor to "set loggerWorkspaceID to " & quote & quote
    set labelAnchor to "set LOG_LABEL to " & quote & "Marcador" & quote
    if src does not contain anchor or src does not contain labelAnchor then error "Modelo de Marker incompatível."
    set src to my substitute(src, anchor, "set loggerWorkspaceID to " & my literalString(wid))
    tell application id "com.figure53.QLab.4"
        display dialog "Criar " & (count plan) & " Script Cues em " & listName & " após a seleção?" & return & (item 2 of first item of plan) & " … " & (item 2 of last item of plan) buttons {"Cancelar", "Criar"} default button "Criar" cancel button "Cancelar"
        tell ws
            if show mode or (count active cues) > 0 or uniqueID of current cue list is not listID then error "Workspace ou lista mudou."
            repeat with rowSpec in plan
                set num to item 1 of rowSpec
                if exists cue num then error "Número já usado: " & num
            end repeat
            repeat with rowSpec in plan
                set num to item 1 of rowSpec
                set labelText to item 2 of rowSpec
                set sourceText to my substitute(src, labelAnchor, "set LOG_LABEL to " & my literalString(labelText))
                if uniqueID of current cue list is not listID or show mode then error "Lista ou modo mudou."
                make type "Script"
                set c to last item of (selected as list)
                if q type of c is not "Script" then error "Cue inválida."
                set properties of c to {q number:num, q name:labelText, continue mode:do_not_continue, script source:sourceText}
            end repeat
        end tell
    end tell
end createMarks

on archiveMemo(ws, bodyText)
    set groupOnly to (bodyText is "")
    if not groupOnly then
    set memoTitle to paragraph 1 of bodyText
    set memoKey to last paragraph of bodyText
    set memoNotes to text ((length of memoTitle) + 2) thru -1 of bodyText
    end if
    tell application id "com.figure53.QLab.4"
        tell ws
            if show mode then
                display notification "Em Edit, execute LOG.Report para criar o Memo." with title "Show Logger"
                return false
            end if
            set priorList to current cue list
            set priorSelection to selected as list
            try
                set groupNum to my SHOW_LOG_GROUP_NUMBER
                set listName to my SCRIPT_FILES_LIST_NAME
                set logGroup to my numberedFolder(ws, groupNum, "Show Log")
                if logGroup is missing value then
                    set listsFound to every cue list whose q name is listName
                    if (count listsFound) is 0 then
                        set oldIDs to uniqueID of every cue list
                        make type "Cue List"
                        repeat with aList in (get every cue list)
                            if uniqueID of aList is not in oldIDs then set end of listsFound to contents of aList
                        end repeat
                        if (count listsFound) is 1 then set q name of item 1 of listsFound to listName
                    end if
                    if (count listsFound) is not 1 then error "Confira a lista Script Files."
                    set dest to item 1 of listsFound
                else
                    if q number of logGroup is not groupNum then set q number of logGroup to groupNum
                    set dest to my containingList(logGroup)
                end if
                if logGroup is not missing value then
                    if groupOnly then return true
                    set existingMemos to every cue of logGroup whose q type is "Memo" and notes contains memoKey
                    if (count existingMemos) > 0 then
                        set oldMemo to item 1 of existingMemos
                        set oldNotes to notes of oldMemo as text
                        if (q name of oldMemo is not memoTitle) or (paragraphs of oldNotes is not paragraphs of memoNotes) then
                            set properties of oldMemo to {q name:memoTitle, notes:memoNotes}
                        end if
                        return true
                    end if
                end if
                set current cue list to dest
                if logGroup is missing value then
                    set selected to {}
                    if (count (selected as list)) > 0 then error "Clear the selection before creating Show Log."
                    set priorGroupIDs to uniqueID of every cue
                    make type "Group"
                    set logGroup to last item of (selected as list)
                    if (uniqueID of logGroup) is in priorGroupIDs or q type of logGroup is not "Group" then error "Grupo indisponível."
                    set properties of logGroup to {q name:"Show Log", q number:groupNum, continue mode:do_not_continue}
                end if
                if not groupOnly then
                set selected to {logGroup}
                make type "Memo"
                set newMemo to last item of (selected as list)
                if q type of newMemo is not "Memo" then error "Memo indisponível."
                set properties of newMemo to {q name:memoTitle, notes:memoNotes, q number:"", continue mode:do_not_continue}
                move cue id (uniqueID of newMemo) of parent of newMemo to end of logGroup
                end if
            on error msg number n
                set current cue list to priorList
                set selected to priorSelection
                error msg number n
            end try
            set current cue list to priorList
            set selected to priorSelection
        end tell
    end tell
    return true
end archiveMemo

on syncHistory(ws, controlPath, wid)
    set snapshot to do shell script "/usr/bin/python3 -B " & quoted form of controlPath & " " & quoted form of wid & " history"
    if snapshot is "" then return my archiveMemo(ws, "")
    set blockText to ""
    repeat with ln in paragraphs of snapshot
        if (contents of ln) is "" then
            if blockText is not "" then my archiveMemo(ws, blockText)
            set blockText to ""
        else
            if blockText is not "" then set blockText to blockText & return
            set blockText to blockText & (contents of ln)
        end if
    end repeat
    if blockText is not "" then my archiveMemo(ws, blockText)
end syncHistory

on numberedFolder(ws, folderNumber, legacyName)
    if folderNumber is "" then error "Informe um número de grupo."
    tell application id "com.figure53.QLab.4"
        set hits to every cue of ws whose q number is folderNumber
        if (count hits) is 0 then
            set hits to every cue of ws whose q name is legacyName
            if (count hits) is 0 then return missing value
            if (count hits) > 1 then error "Defina manualmente o número " & folderNumber & " no grupo desejado."
        end if
        if (count hits) is not 1 then error "Número duplicado: " & folderNumber
        set found to item 1 of hits
        if q type of found is not "Group" then error "O destino deve ser um grupo: " & folderNumber
        set oldNumber to q number of found
        if oldNumber is not missing value and oldNumber is not "" and oldNumber is not folderNumber then error "Grupo já numerado: " & oldNumber & ". Confira a configuração."
        return found
    end tell
end numberedFolder

on containingList(groupRef)
    tell application id "com.figure53.QLab.4"
        set containerRef to parent of groupRef
        repeat while q type of containerRef is "Group"
            set containerRef to parent of containerRef
        end repeat
        return containerRef
    end tell
end containingList

on sendMarker(runtimeDir, stateDir, wid, markerLabel, markerWorkspace)
    set inboxPath to stateDir & "Sessions/" & wid & "/Markers/"
    try
        set markerFolder to (POSIX file inboxPath) as alias
    on error
        return my markerNotice(markerWorkspace, "OFF · Logger is off. Marker ignored.")
    end try
    try
        set delivery to do shell script quoted form of (runtimeDir & "marker-send") & " " & quoted form of inboxPath & " " & quoted form of markerLabel
        if delivery is "OFF" then return my markerNotice(markerWorkspace, "OFF · Logger is off. Marker ignored.")
    on error
        return my markerNotice(markerWorkspace, "Marker could not be delivered.")
    end try
    return ""
end sendMarker

on markerNotice(markerWorkspace, noticeText)
    try
        tell application id "com.figure53.QLab.4" to set inShow to show mode of markerWorkspace
        if not inShow then display notification noticeText with title "Show Logger"
    end try
    return ""
end markerNotice
