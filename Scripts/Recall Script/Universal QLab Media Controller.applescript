--------------------------------------------------------------------------------
-- Global Define - Universal QLab Media Controller
--------------------------------------------------------------------------------
global SHOW_NOTIFICATIONS, EDIT_ONLY
--set EDIT_ONLY to true -- Run only in Edit mode
--set SHOW_NOTIFICATIONS to false

global USER_APP, USER_MODE, ACTION_TO_PERFORM, FADE_TIME, SPOTIFY_ARG, PLAYLIST_NAME, ENABLE_EQ, SHUFFLE_PLAYLIST, REPEAT_PLAYLIST, SET_VOLUME, SCRIPT_LANG
set USER_APP to "Spotify" -- (Spotify, TIDAL, VLC, iTunes, Music)
set USER_MODE to "complete" --(simple, complete)
set ACTION_TO_PERFORM to "Toggle" --(Play, Pause, Toggle, Next, Previous, Increase Volume, Decrease Volume, Shuffle, Repeat)
set FADE_TIME to 30 -- duração do fade em segundos
--set SPOTIFY_ARG to "spotify:playlist:0vvXsWCC9xrXsKd4FyS8kM" -- URI/URL (Spotify, VLC file/url)
--set PLAYLIST_NAME to "My Top Rated"
--set ENABLE_EQ to true
--set SHUFFLE_PLAYLIST to false
--set REPEAT_PLAYLIST to false
--set SET_VOLUME to 0 -- volume alvo final 0..100
--set SCRIPT_LANG to "pt"-- "en" ou "pt" para TIDAL menu labels

--------------------------------------------------------------------------------
-- Inicializa as Utilities
--------------------------------------------------------------------------------
set utils to my loadQLabUtilities()
utils's runRecall("Control:Applications:Media player control.scpt")

on loadQLabUtilities()
	set rel to "Script Libraries:Qlab:Applescript Utilities.scpt"
	try
		set p to ((path to library folder from user domain as text) & rel) as alias
	on error
		set p to ((path to library folder from local domain as text) & rel) as alias
	end try
	set lib to load script p
	if not (lib's requireLibraryVersion("1.9.0")) then error "Utilities 1.9.0 required"
	return lib
end loadQLabUtilities

--------------------------------------------------------------------------------
-- Script metadata
--------------------------------------------------------------------------------
property SCRIPT_ID : "qlab.recall.universal-qlab-media-controller"
property SCRIPT_VERSION : "2.6.2"
property SCRIPT_DESCRIPTION : "Controls playback in the selected media player."
property SEPARATE_PROCESS : false
property SCRIPT_AUTHOR : "Antonio Nunes"
property URL : "https://github.com/antoniondc/Qlab-Scripts/wiki/Media-player-control"
property QLAB_COMPATIBILITY : "4, 5"
property REQUIRES_PERMISSIONS : "Automation (QLab), Automation (System Events), Accessibility, Automation (selected player)"
property DEPENDENCIES : "Applescript Utilities.scpt 1.9.0+, Media player control.scpt"
