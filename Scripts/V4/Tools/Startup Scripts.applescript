use scripting additions
global STARTUP_MODE, STARTUP_QNUMBER, STARTUP_CONFIG_NUMBER, TARGET_LIST_NAME, STARTUP_LIST_NAME, STARTUP_INTERVAL, STARTUP_SHOW_ERRORS
property LIBRARY_FOLDER : "Library/Script Libraries/Qlab/"
property startupMajor : 4

on run
	set lib to my loadQLabUtilities()
	set ctx to lib's beginExecution(startupMajor, true, false)
	if ctx is missing value then return
	lib's initStartupConfig()
	set workspaceID to item 2 of ctx
	if STARTUP_MODE is "CONFIG" then return my recallConfig(workspaceID)
	if STARTUP_MODE is not "RUN" then error "Expected RUN or CONFIG."
	if STARTUP_INTERVAL < 0 then error "Negative startup interval."
	try
		using terms from application "QLab"
			tell application id (item 1 of ctx)
				set ws to first workspace whose unique id is workspaceID
				tell ws
					if exists cue (my STARTUP_CONFIG_NUMBER) then
						if q type of cue (my STARTUP_CONFIG_NUMBER) is not "Memo" then error "Expected configuration Memo."
						set startupNotes to notes of cue (my STARTUP_CONFIG_NUMBER)
					else
						set startupNotes to notes of cue (my STARTUP_QNUMBER)
					end if
				end tell
			end tell
		end using terms from
		set processedCues to {}
		set processedFiles to {}
		set errorList to {}
		-- Dispatch each enabled instruction independently.
		repeat with rawLine in paragraphs of startupNotes
			set currentLine to my trimText(contents of rawLine)
			if currentLine is not "" and currentLine does not start with "--" then
				try
					if currentLine starts with "START::" then
						set targetNumber to my extractValue(currentLine, "START::")
						if targetNumber is "" then error "Empty Q Number."
						if targetNumber is STARTUP_QNUMBER then error "Recursive startup is not allowed."
						if targetNumber is not in processedCues then
							my startScriptCue(workspaceID, targetNumber)
							set end of processedCues to targetNumber
							delay STARTUP_INTERVAL
						end if
					else if currentLine starts with "FILE::" then
						set relativePath to my extractValue(currentLine, "FILE::")
						set scriptPath to my resolveLibraryPath(relativePath)
						if scriptPath is not in processedFiles then
							if lib's multipleWorkspaces(ctx) then error "Use START:: with multiple workspaces."
							my startLibraryScript(scriptPath)
							set end of processedFiles to scriptPath
							delay STARTUP_INTERVAL
						end if
					end if
				on error errMsg number errNum
					set end of errorList to currentLine & return & errMsg & " (" & errNum & ")"
				end try
			end if
		end repeat
		if STARTUP_SHOW_ERRORS and errorList is not {} then display alert "Startup Scripts" message (my joinText(errorList, return & return)) as warning
	on error errMsg number errNum
		if STARTUP_SHOW_ERRORS then display alert "Error in Startup Scripts" message (errMsg & " (" & errNum & ")") as warning
	end try
end run

-- Start only valid, inactive Script Cues.
on startScriptCue(workspaceID, targetNumber)
	using terms from application "QLab"
    tell application id ("com.figure53.QLab." & startupMajor)
		set targetWorkspace to first workspace whose unique id is workspaceID
		tell targetWorkspace
			if not (exists cue targetNumber) then error "Cue not found: " & targetNumber
			set targetID to uniqueID of cue targetNumber
			tell cue id targetID
				if q type is not "Script" then error "Target is not a Script Cue: " & targetNumber
				if not armed then error "Script Cue is disarmed: " & targetNumber
				if broken then error "Script Cue is broken: " & targetNumber
				if running or paused then return
			end tell
			start cue id targetID
		end tell
	end tell
    end using terms from
end startScriptCue

-- Resolve a relative path within the script library.
on resolveLibraryPath(relativePath)
	if relativePath is "" then error "Empty library file path."
	if relativePath starts with "/" or relativePath starts with "~" then error "Only relative library paths are allowed."
	if relativePath is ".." or relativePath starts with "../" or relativePath contains "/../" or relativePath ends with "/.." then error "Invalid library path."
	set rootPath to (POSIX path of (path to home folder)) & LIBRARY_FOLDER
	if relativePath starts with "V4/" or relativePath starts with "V5/" then
		if relativePath does not start with ("V" & startupMajor & "/") then error "Wrong QLab version."
	else if relativePath does not start with "Recall Script/" then
		set rootPath to rootPath & "V" & startupMajor & "/"
	end if
	set candidatePath to rootPath & relativePath
	if relativePath ends with ".scpt" or relativePath ends with ".applescript" or relativePath ends with ".scptd" then
		if my fileExists(candidatePath) then return my checkedFile(candidatePath)
	else
		repeat with fileExtension in {".scpt", ".applescript", ".scptd"}
			set resolvedPath to candidatePath & (contents of fileExtension)
			if my fileExists(resolvedPath) then return my checkedFile(resolvedPath)
		end repeat
	end if
	error "Library script not found: " & relativePath
end resolveLibraryPath

-- Launch external scripts without waiting for completion.
on startLibraryScript(scriptPath)
	set runningProcesses to paragraphs of (do shell script "/bin/ps -axww -o command=")
	set expectedCommand to "/usr/bin/osascript " & scriptPath
	repeat with processLine in runningProcesses
		if my trimText(contents of processLine) is expectedCommand then return
	end repeat
	set logDirectory to (POSIX path of (path to home folder)) & "Library/Logs/QLab/"
	set logPath to logDirectory & "Startup Scripts V4.log"
	do shell script "/bin/mkdir -p " & quoted form of logDirectory
	do shell script "/usr/bin/nohup /usr/bin/osascript " & quoted form of scriptPath & " >> " & quoted form of logPath & " 2>&1 < /dev/null &"
end startLibraryScript

on fileExists(filePath)
	try
		do shell script "/bin/test -e " & quoted form of filePath
		return true
	on error
		return false
	end try
end fileExists

on extractValue(sourceText, prefixText)
	set prefixLength to length of prefixText
	if (length of sourceText) is less than or equal to prefixLength then return ""
	return my trimText(text (prefixLength + 1) thru -1 of sourceText)
end extractValue

on trimText(sourceText)
	set sourceText to sourceText as text
	set whitespaceCharacters to {space, tab, return, linefeed}
	repeat while sourceText is not ""
		if character 1 of sourceText is not in whitespaceCharacters then exit repeat
		if (length of sourceText) is 1 then return ""
		set sourceText to text 2 thru -1 of sourceText
	end repeat
	repeat while sourceText is not ""
		if character -1 of sourceText is not in whitespaceCharacters then exit repeat
		if (length of sourceText) is 1 then return ""
		set sourceText to text 1 thru -2 of sourceText
	end repeat
	return sourceText
end trimText

on joinText(textList, delimiterText)
	set previousDelimiters to AppleScript's text item delimiters
	try
		set AppleScript's text item delimiters to delimiterText
		set joinedText to textList as text
		set AppleScript's text item delimiters to previousDelimiters
		return joinedText
	on error errMsg number errNum
		set AppleScript's text item delimiters to previousDelimiters
		error errMsg number errNum
	end try
end joinText

on recallConfig(workspaceID)
    using terms from application "QLab"
    tell application id ("com.figure53.QLab." & startupMajor)
        set targetWorkspace to first workspace whose unique id is workspaceID
        tell targetWorkspace
            -- Recall existing configuration without changing its notes or location.
            if exists cue (my STARTUP_CONFIG_NUMBER) then
                set configID to uniqueID of cue (my STARTUP_CONFIG_NUMBER)
                if q type of cue id configID is not "Memo" then error "Configuration Q Number belongs to a non-Memo cue."
            else
                -- Validate the destination before creating anything.
                if show mode then error "Enter Edit Mode to create the configuration Memo."
                set matchingLists to every cue list whose q name is (my STARTUP_LIST_NAME)
                if (count of matchingLists) is not 1 then error "Expected exactly one Cue List named " & (my STARTUP_LIST_NAME)
                set destinationList to item 1 of matchingLists
                set initialNotes to my defaultNotes()
                -- Preserve enabled instructions from the previous version, if present.
                if exists cue (my STARTUP_QNUMBER) then
                    set oldNotes to notes of cue (my STARTUP_QNUMBER)
                    set initialNotes to my migrateNotes(oldNotes, initialNotes)
                end if
                set previousList to current cue list
                set previousSelection to selected
                set configID to missing value
                try
                    set current cue list to destinationList
                    set priorIDs to uniqueID of every cue of targetWorkspace
                    make type "Memo"
                    set configID to uniqueID of (item 1 of (selected as list))
                    if configID is in priorIDs or q type of cue id configID is not "Memo" then
                        set configID to missing value
                        error "Could not identify the new Memo."
                    end if
                    set q name of cue id configID to "Startup Scripts Configuration"
                    set q number of cue id configID to my STARTUP_CONFIG_NUMBER
                    set notes of cue id configID to initialNotes
                on error errMsg number errNum
                    if configID is not missing value then
                        try
                            delete cue id configID
                        end try
                    end if
                    try
                        set current cue list to previousList
                        set selected to previousSelection
                    end try
                    error errMsg number errNum
                end try
            end if
            -- Reveal the Memo in its actual parent list.
            set current cue list to my containingCueList(cue id configID)
            set selected to {cue id configID}
        end tell
    end tell
    end using terms from
end recallConfig

on defaultNotes()
    return "-- Startup Scripts Configuration" & return & return & "-- START:: LOG" & return & "-- START:: EXP" & return & "-- START:: Show Select" & return & return & "-- FILE:: Recall Script/Show Selection.applescript"
end defaultNotes

on migrateNotes(oldNotes, fallbackNotes)
    set migratedLines to {}
    repeat with rawLine in paragraphs of oldNotes
        set lineText to contents of rawLine
        repeat while lineText is not ""
            if character 1 of lineText is not in {space, tab} then exit repeat
            if length of lineText is 1 then
                set lineText to ""
            else
                set lineText to text 2 thru -1 of lineText
            end if
        end repeat
        if lineText starts with "START::" or lineText starts with "FILE::" or lineText starts with "-- START::" or lineText starts with "-- FILE::" then set end of migratedLines to lineText
    end repeat
    if migratedLines is {} then return fallbackNotes
    set resultText to "-- Startup Scripts Configuration" & return & return
    repeat with lineText in migratedLines
        set resultText to resultText & (contents of lineText) & return
    end repeat
    return resultText
end migrateNotes

on loadQLabUtilities()
	set rel to "Script Libraries:Qlab:Applescript Utilities.scpt"
	try
		set p to ((path to library folder from user domain as text) & rel) as alias
	on error
		set p to ((path to library folder from local domain as text) & rel) as alias
	end try
	set lib to load script p
	if not (lib's requireLibraryVersion("1.15.1")) then error "Utilities 1.15.1 required"
	return lib
end loadQLabUtilities

property SCRIPT_ID : "qlab.tools.startup-scripts"
property SCRIPT_VERSION : "1.0.2"
property SCRIPT_DESCRIPTION : "Starts configured scripts or reveals their configuration Memo."
property SEPARATE_PROCESS : true
property SCRIPT_AUTHOR : "Antonio Nunes"
property URL : "https://github.com/antoniondc/Qlab-Scripts"
property QLAB_COMPATIBILITY : "4"
property REQUIRES_PERMISSIONS : "Automation (QLab)"
property DEPENDENCIES : "Applescript Utilities.scpt 1.15.1+"

on checkedFile(p)
	set rootPath to (POSIX path of (path to home folder)) & LIBRARY_FOLDER
	set realFile to do shell script "/usr/bin/perl -MCwd=realpath -e 'print realpath($ARGV[0])' " & quoted form of p
	if realFile does not start with rootPath then error "Outside QLab library."
	if realFile contains "/Startup Scripts." then error "Recursive startup is not allowed."
	return realFile
end checkedFile

-- QLab 4 dictionaries may lack the parent list property.
on containingCueList(sourceCue)
	tell application id "com.figure53.QLab.4"
		set containerCue to sourceCue
		repeat while (q type of containerCue) is not in {"Cue List", "Cart", "Cue Cart"}
			set containerCue to parent of containerCue
		end repeat
		return containerCue
	end tell
end containingCueList
