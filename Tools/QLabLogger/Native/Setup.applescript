-- Install a separate list only in the explicitly chosen idle workspace.
set labels to {}
tell application id "com.figure53.QLab.5"
    repeat with w in workspaces
        set end of labels to (q number of w as text) & "  •  " & (unique id of w as text)
    end repeat
end tell
if labels is {} then error "Abra um workspace do QLab 5."
set chosen to choose from list labels with prompt "Criar seis Script Cues do Show Logger neste projeto?"
if chosen is false then return
set choice to item 1 of chosen
set wid to text -36 thru -1 of choice
set sources to {}
set ops to {"Start", "Stop", "Marker", "Status", "Report", "Create Marks"}
set base to (path to library folder from user domain as text) & "Script Libraries:Qlab:Recall Script:Show Logger - "
repeat with op in ops
    set src to read (file (base & op & ".applescript")) as «class utf8»
    set anchor to "set loggerWorkspaceID to " & quote & quote
    set pos to offset of anchor in src
    if pos = 0 then error "Recall incompatível."
    set end of sources to (text 1 thru (pos + (length of anchor) - 2) of src) & wid & (text (pos + (length of anchor) - 1) thru -1 of src)
end repeat
tell application id "com.figure53.QLab.5"
    set candidates to every workspace whose unique id is wid
    if (count candidates) is not 1 then error "Workspace indisponível."
    set dest to item 1 of candidates
    tell dest
        if show mode or (count active cues) > 0 then error "Use o modo Edit sem cues ativas."
        if exists (first cue list whose q name is "Show Logger") then error "A lista Show Logger já existe. Nada foi substituído."
        repeat with op in ops
            set num to "LOG." & (op as text)
            if num is "LOG.Create Marks" then set num to "LOG.CreateMarks"
            if exists cue num then error "Número já usado: " & num
        end repeat
        set priorID to uniqueID of current cue list
        set oldLists to uniqueID of every cue list
        make type "Cue List"
        set added to {}
        repeat with aList in (get every cue list)
            if (uniqueID of aList) is not in oldLists then set end of added to contents of aList
        end repeat
        if (count added) is not 1 then error "Confira a nova lista."
        set newList to item 1 of added
        set q name of newList to "Show Logger"
        set current cue list to newList
        try
            repeat with i from 1 to count ops
                if uniqueID of current cue list is not uniqueID of newList then error "Lista alterada."
                set opName to item i of ops
                make type "Script"
                set c to last item of (selected as list)
                if q type of c is not "Script" or (uniqueID of parent of c) is not (uniqueID of newList) then error "Destino inesperado."
                set cueNumber to "LOG." & opName
                if opName is "Create Marks" then set cueNumber to "LOG.CreateMarks"
                set properties of c to {q number:cueNumber, q name:("Show Logger - " & opName), continue mode:do_not_continue, script source:(item i of sources)}
            end repeat
        on error msg number n
            set current cue list to first cue list whose uniqueID is priorID
            error msg number n
        end try
        set current cue list to first cue list whose uniqueID is priorID
    end tell
end tell
display dialog "Em Workspace Settings → General, marque “When workspace opens, start cue number” e use LOG.Start. Salve o projeto. Se já houver uma cue de abertura, mantenha-a e inclua um Start direcionado a LOG.Start na rotina existente." buttons {"OK"} default button 1
