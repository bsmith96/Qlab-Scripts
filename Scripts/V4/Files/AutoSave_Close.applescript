--------------------------------------------------------------------------------
-- 📄 Script metadata
--------------------------------------------------------------------------------
property SCRIPT_VERSION : "1.1.1"
property SCRIPT_DESCRIPTION : "Quits the AutoSave_DEMO application."
property SEPARATE_PROCESS : false
property SCRIPT_AUTHOR : "Antonio Nunes"
property URL : "https://github.com/antoniondc/Qlab-Scripts"
property QLAB_COMPATIBILITY : "4"
property REQUIRES_PERMISSIONS : "Automation (AutoSave_DEMO)"
property DEPENDENCIES : "Applescript Utilities.scpt 1.11.0+, AutoSave_DEMO.app"

-- Previous macOS annotation: "10.14.6+"

--------------------------------------------------------------------------------
-- 📄 Stop AutoSave_DEMO Automator App (with auto-closing popup)
--------------------------------------------------------------------------------

property AUTOSAVE_APP_NAME : "AutoSave" -- nome do app (sem .app)

global EDIT_ONLY, QS_CONTEXT, QS_WORKSPACE, QS_LIBRARY
on run
	set modeUtils to my loadQLabUtilities()
	set QS_LIBRARY to modeUtils
	set QS_CONTEXT to modeUtils's beginExecution(4, false, false)
	if QS_CONTEXT is missing value then return
	set QS_WORKSPACE to item 3 of QS_CONTEXT

	-- tenta encerrar de forma “educada”
	try
		tell application AUTOSAVE_APP_NAME
			quit
		end tell
	end try
	
	-- garante que não fique nenhum processo pendurado (caso tenha sido aberto com -n)
	try
		do shell script "killall " & quoted form of AUTOSAVE_APP_NAME
	end try
	
	-- popup que fecha sozinho após 5s ou ao clicar OK
	try
		QS_LIBRARY's uiAutoSaveStopped()
	on error why number n
		if n is -128 then error number -128
	end try
end run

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
