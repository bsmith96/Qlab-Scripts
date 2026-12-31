use framework "Foundation"
use scripting additions
property SCRIPT_VERSION : "0.2.1"
on run argv
	if (count argv) is not 4 then return "Use Update Cue Expiration."
	set {wsKey, baseDir, token, engineMode} to argv
	try
		my observe(wsKey, baseDir, token, engineMode)
	on error why number n
		set msg to "PARADA · " & n & " " & why
		my reportState(baseDir, token, msg)
		display notification msg with title "Cue Expiration"
	end try
end run

on isCurrent(baseDir, token)
	set generation to current application's NSString's stringWithContentsOfFile:(baseDir & "/current") encoding:4 |error|:(missing value)
	return (generation as text) is token
end isCurrent

on reportState(baseDir, token, msg)
	set stateString to current application's NSString's stringWithString:msg
	stateString's writeToFile:(baseDir & "/" & token & ".state") atomically:true encoding:4 |error|:(missing value)
end reportState

on loadIndex(ws, wsKey)
	tell application id "com.figure53.QLab.4"
		set found to every cue of ws whose q number is "EXP.CONFIG" or q name is "EXP.CONFIG"
		if (count found) is not 1 then error "Expected one EXP.CONFIG."
		set configRef to item 1 of found
		if q type of configRef is not "Memo" then error "EXP.CONFIG must be a Memo."
		set rawText to notes of configRef
	end tell
	set jsonData to (current application's NSString's stringWithString:rawText)'s dataUsingEncoding:4
	set config to current application's NSJSONSerialization's JSONObjectWithData:jsonData options:0 |error|:(missing value)
	if config is missing value then error "Invalid EXP.CONFIG JSON."
	if ((config's objectForKey:"workspaceID") as text) is not wsKey then error "Workspace mismatch."
	if ((config's objectForKey:"version") as text) is not "1.0" then error "Unknown config version."
	if ((config's objectForKey:"enabled") as boolean) is not true then error "Disabled."
	set deps to config's objectForKey:"dependencies"
	set lookup to current application's NSMutableDictionary's dictionary()
	repeat with dep in deps
		set sourceKey to (dep's objectForKey:"cueID") as text
		if (lookup's objectForKey:sourceKey) is not missing value then error "Duplicate cue ID."
		lookup's setObject:dep forKey:sourceKey
	end repeat
	return {lookup, configRef, rawText}
end loadIndex

on sequenceDestination(ws, sourceKey)
	tell application id "com.figure53.QLab.4"
		set src to cue id sourceKey of ws
		set containerRef to parent of src
		set siblings to uniqueID of every cue of containerRef
		set scanning to false
		set ready to false
		repeat with k in siblings
			set keyText to contents of k
			if keyText is sourceKey then set scanning to true
			if scanning then
				set memberRef to cue id keyText of ws
				if ready then return {keyText, q number of memberRef as text}
				if (continue mode of memberRef) is do_not_continue then set ready to true
			end if
		end repeat
	end tell
	return {"", "fim do grupo ou lista"}
end sequenceDestination

-- Only an observed running-to-stopped transition is a candidate.
on transition(wasRunning, isPlaying, isPaused, changedCue)
	if changedCue then set wasRunning to false
	if isPaused then return {false, false}
	if isPlaying then return {true, false}
	return {false, wasRunning}
end transition

on observe(wsKey, baseDir, token, engineMode)
	tell application id "com.figure53.QLab.4"
		if (count (every workspace whose unique id is wsKey)) is not 1 then error "Workspace unavailable."
		set ws to first workspace whose unique id is wsKey
	end tell
	set {lookup, configRef, originalConfig} to my loadIndex(ws, wsKey)
	set total to (lookup's |count|()) as integer
	set activeKey to ""
	set observed to false
	set nearEnd to false
	set msg to "ATIVA · " & engineMode & " · " & total & " cues"
	my reportState(baseDir, token, msg)
	repeat while my isCurrent(baseDir, token)
		delay 0.25
		if not (application id "com.figure53.QLab.4" is running) then exit repeat
		with timeout of 3 seconds
			tell application id "com.figure53.QLab.4"
				set listRef to current cue list of ws
				set posRef to playhead of listRef
				set posKey to ""
				if posRef is not missing value then set posKey to uniqueID of posRef
				set changedCue to (posKey is not activeKey)
				if changedCue then
					set activeKey to posKey
					set nearEnd to false
					set observed to false
					set dep to lookup's objectForKey:posKey
					if dep is not missing value then
						set listKey to (dep's objectForKey:"cueListID") as text
						set targetKey to (dep's objectForKey:"targetID") as text
						set targetRef to cue target of posRef
						if (uniqueID of listRef) is not listKey or (uniqueID of targetRef) is not targetKey then error "Update EXP.CONFIG."
						set labelText to q number of posRef as text
					end if
				end if
				if activeKey is not "" then
					if dep is not missing value then
						set {observed, candidateStop} to my transition(observed, running of targetRef, paused of targetRef, changedCue)
						if observed and engineMode is "move" then
							set spanSeconds to duration of targetRef
							set remainingTime to spanSeconds - (action elapsed of targetRef)
							set nearEnd to (spanSeconds > 0 and remainingTime ≥ 0 and remainingTime < 0.45)
						end if
						if candidateStop then
							if (notes of configRef) is not originalConfig then error "EXP.CONFIG changed. Update again."
							set {nextKey, nextLabel} to my sequenceDestination(ws, activeKey)
							if (uniqueID of current cue list of ws) is listKey and (uniqueID of playhead of listRef) is activeKey and not (running of targetRef) and not (paused of targetRef) then
								set outcome to "Parada · candidato " & nextLabel
								if engineMode is "move" and nearEnd and nextKey is not "" then
									set destRef to cue id nextKey of ws
									if (uniqueID of cue target of posRef) is targetKey and (uniqueID of my containingCueList(destRef)) is listKey and not (running of posRef) and not (running of targetRef) and not (paused of targetRef) and my isCurrent(baseDir, token) and (uniqueID of playhead of listRef) is activeKey then
										set playhead of listRef to destRef
										set outcome to "Playhead → " & nextLabel
									end if
								end if
								my reportState(baseDir, token, msg & " · " & outcome)
								display notification outcome with title "EXP • " & labelText
							end if
						end if
					end if
				end if
			end tell
		end timeout
	end repeat

end observe

on containingCueList(sourceCue)
	tell application id "com.figure53.QLab.4"
		set containerCue to sourceCue
		repeat while (q type of containerCue) is not in {"Cue List", "Cart", "Cue Cart"}
			set containerCue to parent of containerCue
		end repeat
		return containerCue
	end tell
end containingCueList
