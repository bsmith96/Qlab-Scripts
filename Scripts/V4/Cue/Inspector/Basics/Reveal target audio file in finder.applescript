--------------------------------------------------------------------------------
-- 📄 Script metadata
--------------------------------------------------------------------------------
property SCRIPT_VERSION : "2.3.1"
property SCRIPT_DESCRIPTION : "Reveals the selected cue's file in Finder, following one cue target if needed."
property SEPARATE_PROCESS : true
property SCRIPT_AUTHOR : "Ben Smith (adapted & refactored by Antonio)"
property URL : "https://bensmithsound.uk"
property QLAB_COMPATIBILITY : "4"
property REQUIRES_PERMISSIONS : "Automation (QLab), Automation (Finder)"
property DEPENDENCIES : "Applescript Utilities.scpt 1.11.0+"

-- @testedmacos 10.14.6+
-- @testedqlab  4.6.10+
-- @about       Reveals the real file of the selected cue in Finder. Follows target one level deep (Fade, Start, etc).
-- @changelog   2.3: Follows cue targets one level, improved compatibility and reliability for QLab AppleScript.
--------------------------------------------------------------------------------

global EDIT_ONLY, QS_CONTEXT, QS_WORKSPACE, QS_LIBRARY
set modeUtils to my loadQLabUtilities()
set QS_LIBRARY to modeUtils
set QS_CONTEXT to modeUtils's beginExecution(4, true, false)
if QS_CONTEXT is missing value then return
set QS_WORKSPACE to item 3 of QS_CONTEXT

tell application id "com.figure53.QLab.4"
	tell QS_WORKSPACE
		set sel to (selected as list)
		if sel is {} then
			QS_LIBRARY's uiRevealSelection()
			return
		end if
		set editCue to last item of sel
		set fileTarget to missing value
		
		-- tenta pegar file target direto
		try
			set fileTarget to file target of editCue
		end try
		
		-- se não existir, tenta seguir target 1 nível, mas só se o targetCue for um tipo de arquivo
		if fileTarget is missing value then
			try
				set cueType to q type of editCue
				if cueType is in {"Fade", "Start", "Stop", "Load", "Goto", "Target", "Devamp"} then
					set targetCue to target of editCue
					if targetCue is not missing value then
						set targetType to q type of targetCue
						if targetType is in {"Audio", "Video", "Mic", "Camera", "MIDI File"} then
							try
								set fileTarget to file target of targetCue
							end try
						end if
					end if
				end if
			end try
		end if
		
		if fileTarget is missing value then
			QS_LIBRARY's uiRevealTarget()
			return
		end if
		
		try
			tell application "Finder"
				reveal fileTarget
				activate
			end tell
		on error
			QS_LIBRARY's uiRevealMissing()
		end try
	end tell
end tell

on loadQLabUtilities()
	global QS_LINK_LIBRARY
	set linkedLib to missing value
	try
		set linkedLib to QS_LINK_LIBRARY
	end try
	if linkedLib is not missing value then
		linkedLib's requireLibraryVersion("1.11.0")
		return linkedLib
	end if
	set rel to "Script Libraries:Qlab:Applescript Utilities.scpt"
	try
		set p to ((path to library folder from user domain as text) & rel) as alias
	on error
		set p to ((path to library folder from local domain as text) & rel) as alias
	end try
	set lib to load script p
	if not (lib's requireLibraryVersion("1.11.0")) then error "Utilities 1.11.0 required"
	return lib
end loadQLabUtilities
