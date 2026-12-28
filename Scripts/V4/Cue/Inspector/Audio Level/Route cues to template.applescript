-- Deprecated. Retain this compiled path for direct and legacy callers.
property SCRIPT_VERSION : "4.0.1"
property SCRIPT_DESCRIPTION : "Deprecated alias for Apply Cue Template."
property QLAB_COMPATIBILITY : "4"
property DEPENDENCIES : "Applescript Utilities.scpt 1.9.5+, Apply Cue Template.scpt"
global EDIT_ONLY, TARGET_LIST_NAME, TEMPLATE_GROUP_NAME, TEMPLATE_POPUP
global ROUTING_MODE, AUTO_ADAPT_ROUTING, MONO_ROUTING_MODE, PRESERVE_INPUT_LEVELS, COPY_GANGS
set modeUtils to my loadQLabUtilities()
modeUtils's runRecall("Cue:Inspector:Audio Level:Apply Cue Template.scpt")

on loadQLabUtilities()
	global QS_LINK_LIBRARY
	set linkedLib to missing value
	try
		set linkedLib to QS_LINK_LIBRARY
	end try
	if linkedLib is not missing value then
		linkedLib's requireLibraryVersion("1.9.5")
		return linkedLib
	end if
	set rel to "Script Libraries:Qlab:Applescript Utilities.scpt"
	try
		set p to ((path to library folder from user domain as text) & rel) as alias
	on error
		set p to ((path to library folder from local domain as text) & rel) as alias
	end try
	set lib to load script p
	if not (lib's requireLibraryVersion("1.9.5")) then error "Utilities 1.9.5 required"
	return lib
end loadQLabUtilities
