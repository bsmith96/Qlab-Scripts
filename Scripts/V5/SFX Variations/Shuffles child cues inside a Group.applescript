--------------------------------------------------------------------------------
-- 📄 Script metadata
--------------------------------------------------------------------------------
property SCRIPT_VERSION : "1.3.2"
property SCRIPT_DESCRIPTION : "Shuffles child cues and configures auto-follow playback."
property SEPARATE_PROCESS : true
property SCRIPT_AUTHOR : "Antonio Nunes"
property URL : "https://github.com/antoniondc/Qlab-Scripts"
property QLAB_COMPATIBILITY : "5"
property REQUIRES_PERMISSIONS : "Automation (QLab)"
property DEPENDENCIES : "Applescript Utilities.scpt 1.20.0+"

-- Previous macOS annotation: "10.14.6+"
-- Previous QLab annotation: "4.7+"

--------------------------------------------------------------------------------
-- 🌍 Global configuration (can be overridden by globals when called externally)
--------------------------------------------------------------------------------
global GROUP_CUE_NUMBER, OVERLAP_SECONDS, SHUFFLE_ENABLED, AUTO_START_GROUP
global AVOID_SAME_ORDER, MAX_RESHUFFLE_ATTEMPTS, RNG_SEED

global EDIT_ONLY, QS_CONTEXT, QS_WORKSPACE, QS_LIBRARY
set modeUtils to my loadQLabUtilities()
set QS_LIBRARY to modeUtils
set QS_CONTEXT to modeUtils's beginExecution(5, true, false)
if QS_CONTEXT is missing value then return
set QS_WORKSPACE to item 3 of QS_CONTEXT

QS_LIBRARY's initShuffleConfig()

try
	set MAX_RESHUFFLE_ATTEMPTS to MAX_RESHUFFLE_ATTEMPTS
on error
	set MAX_RESHUFFLE_ATTEMPTS to 12
end try

--------------------------------------------------------------------------------
-- ✅ Internal RNG (LCG)
--------------------------------------------------------------------------------
property RNG_MODULUS : 2.147483647E+9
property RNG_MULTIPLIER : 48271

global RNG_STATE

on rngInit(seedVal)
	global RNG_STATE
	set RNG_STATE to seedVal mod RNG_MODULUS
	if RNG_STATE < 1 then set RNG_STATE to 1
end rngInit

on rngNext()
	global RNG_STATE
	set RNG_STATE to (RNG_MULTIPLIER * RNG_STATE) mod RNG_MODULUS
	return RNG_STATE
end rngNext

on rngInt(lo, hi)
	set span to (hi - lo + 1)
	set r to my rngNext()
	return (r mod span) + lo
end rngInt

--------------------------------------------------------------------------------
-- ▶️ Run
--------------------------------------------------------------------------------
try
	-- Seed RNG each run (no "set random seed" used)
	try
		set seedVal to RNG_SEED
	on error
		set seedVal to missing value
	end try
	
	if seedVal is missing value then
		try
			set seedVal to ((do shell script "perl -MTime::HiRes=time -e 'print int(time()*1000000)%2147483647'") as integer)
		on error
			set seedVal to (time of (current date))
		end try
	end if
	
	my rngInit(seedVal)
	
	tell application id "com.figure53.Qlab.5" to tell QS_WORKSPACE
		
		if GROUP_CUE_NUMBER is missing value or GROUP_CUE_NUMBER is "" then error "GROUP_CUE_NUMBER is empty."
		if not (exists cue GROUP_CUE_NUMBER) then error "Target not found: " & GROUP_CUE_NUMBER
		
		set theGroupCue to cue GROUP_CUE_NUMBER
		
		set currentIDs to my getChildCueIDs(theGroupCue)
		set n to (count of currentIDs)
		if n is 0 then error "The target has no child cues."
		
		if SHUFFLE_ENABLED and n > 1 then
			set attempts to 0
			set shuffledIDs to my shuffledCopy(currentIDs)
			
			if AVOID_SAME_ORDER then
				repeat while (my listsEqual(shuffledIDs, currentIDs)) and (attempts < MAX_RESHUFFLE_ATTEMPTS)
					set attempts to attempts + 1
					set shuffledIDs to my shuffledCopy(currentIDs)
				end repeat
			end if
			
			repeat with eachID in shuffledIDs
				set cid to (contents of eachID)
				move (cue id cid of theGroupCue) to end of theGroupCue
			end repeat
		end if
		
		-- Apply follow logic in final order
		set finalCues to (cues of theGroupCue as list)
		set countCues to (count of finalCues)
		
		repeat with i from 1 to countCues
			set eachCue to item i of finalCues
			
			if i is not countCues then
				set d to 0
				try
					set d to (duration of eachCue)
				end try
				
				set pw to (d + OVERLAP_SECONDS)
				if pw < 0 then set pw to 0
				
				set post wait of eachCue to pw
				set continue mode of eachCue to auto_follow
			else
				set post wait of eachCue to 0
				set continue mode of eachCue to do_not_continue
			end if
		end repeat
		
		if AUTO_START_GROUP then start theGroupCue
		
	end tell
on error errMsg number errNum
	QS_LIBRARY's uiShuffleError(errNum, errMsg)
end try

--------------------------------------------------------------------------------
-- Handlers
--------------------------------------------------------------------------------
on getChildCueIDs(aGroupCue)
	set outIDs to {}
	tell application id "com.figure53.Qlab.5" to tell QS_WORKSPACE
		set childList to (cues of aGroupCue as list)
		repeat with c in childList
			set end of outIDs to (uniqueID of c)
		end repeat
	end tell
	return outIDs
end getChildCueIDs

on shuffledCopy(srcList)
	set L to srcList as list
	set n to (count of L)
	if n < 2 then return L
	
	repeat with i from n to 2 by -1
		set j to my rngInt(1, i)
		set temp to item i of L
		set item i of L to item j of L
		set item j of L to temp
	end repeat
	
	return L
end shuffledCopy

on listsEqual(a, b)
	if (count of a) is not (count of b) then return false
	set n to count of a
	repeat with i from 1 to n
		if (item i of a) as text is not (item i of b) as text then return false
	end repeat
	return true
end listsEqual

on loadQLabUtilities()
	global QS_LINK_LIBRARY
	set linkedLib to missing value
	try
		set linkedLib to QS_LINK_LIBRARY
	end try
	if linkedLib is not missing value then
		linkedLib's requireLibraryVersion("1.20.0")
		return linkedLib
	end if
	set rel to "Script Libraries:Qlab:Applescript Utilities.scpt"
	try
		set p to ((path to library folder from user domain as text) & rel) as alias
	on error
		set p to ((path to library folder from local domain as text) & rel) as alias
	end try
	set lib to load script p
	if not (lib's requireLibraryVersion("1.20.0")) then error "Utilities 1.20.0 required"
	return lib
end loadQLabUtilities
