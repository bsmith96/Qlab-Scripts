--------------------------------------------------------------------------------
-- 📄 Script metadata
--------------------------------------------------------------------------------
property SCRIPT_VERSION : "1.0.2"
property SCRIPT_DESCRIPTION : "Starts and stops a target cue at randomized intervals."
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
global TARGET_CUE_NUMBER, LOOP_COUNT, PLAY_DELAY_MIN_MS, PLAY_DELAY_MAX_MS, STOP_DELAY_MIN_MS, STOP_DELAY_MAX_MS, USE_STOP, USE_START, RNG_SEED

global EDIT_ONLY, QS_CONTEXT, QS_WORKSPACE, QS_LIBRARY
set modeUtils to my loadQLabUtilities()
set QS_LIBRARY to modeUtils
set QS_CONTEXT to modeUtils's beginExecution(5, true, false)
if QS_CONTEXT is missing value then return
set QS_WORKSPACE to item 3 of QS_CONTEXT

QS_LIBRARY's initRandomRepeatConfig()

try
	set LOOP_COUNT to LOOP_COUNT
on error
	set LOOP_COUNT to 0 -- 0 = infinito
end try

try
	set PLAY_DELAY_MIN_MS to PLAY_DELAY_MIN_MS
on error
	set PLAY_DELAY_MIN_MS to 0
end try

try
	set PLAY_DELAY_MAX_MS to PLAY_DELAY_MAX_MS
on error
	set PLAY_DELAY_MAX_MS to 600
end try

try
	set STOP_DELAY_MIN_MS to STOP_DELAY_MIN_MS
on error
	set STOP_DELAY_MIN_MS to 0
end try

try
	set STOP_DELAY_MAX_MS to STOP_DELAY_MAX_MS
on error
	set STOP_DELAY_MAX_MS to 1200
end try

try
	set USE_START to USE_START
on error
	set USE_START to true
end try

try
	set USE_STOP to USE_STOP
on error
	set USE_STOP to true
end try

--------------------------------------------------------------------------------
-- ✅ Internal RNG (LCG) - avoids AppleScript random seed issues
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
	if hi < lo then error "rngInt: hi < lo"
	set span to (hi - lo + 1)
	set r to my rngNext()
	return (r mod span) + lo
end rngInt

on rngFloatSeconds(minMS, maxMS)
	set ms to my rngInt(minMS, maxMS)
	return (ms / 1000.0)
end rngFloatSeconds

--------------------------------------------------------------------------------
-- ▶️ Run
--------------------------------------------------------------------------------
try
	-- Seed RNG each run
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
		
		if TARGET_CUE_NUMBER is missing value or TARGET_CUE_NUMBER is "" then error "TARGET_CUE_NUMBER is empty."
		
		if not (exists cue TARGET_CUE_NUMBER) then
			QS_LIBRARY's uiTargetMissing(TARGET_CUE_NUMBER)
			return
		end if
		
		set staticCue to cue TARGET_CUE_NUMBER
		
		if LOOP_COUNT is 0 then
			repeat
				set delayBeforePlay to my rngFloatSeconds(PLAY_DELAY_MIN_MS, PLAY_DELAY_MAX_MS)
				delay delayBeforePlay
				if USE_START then start staticCue
				
				set delayBeforeStop to my rngFloatSeconds(STOP_DELAY_MIN_MS, STOP_DELAY_MAX_MS)
				delay delayBeforeStop
				if USE_STOP then stop staticCue
			end repeat
		else
			repeat with i from 1 to LOOP_COUNT
				set delayBeforePlay to my rngFloatSeconds(PLAY_DELAY_MIN_MS, PLAY_DELAY_MAX_MS)
				delay delayBeforePlay
				if USE_START then start staticCue
				
				set delayBeforeStop to my rngFloatSeconds(STOP_DELAY_MIN_MS, STOP_DELAY_MAX_MS)
				delay delayBeforeStop
				if USE_STOP then stop staticCue
			end repeat
		end if
		
	end tell
on error errMsg number errNum
	if errNum is -128 then error number -128
	QS_LIBRARY's uiRepeatError(errNum, errMsg)
end try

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
