--------------------------------------------------------------------------------
-- 📄 Script metadata
--------------------------------------------------------------------------------
property SCRIPT_VERSION : "2.6.1"
property SCRIPT_DESCRIPTION : "Controls playback in the selected media player."
property SEPARATE_PROCESS : false
property SCRIPT_AUTHOR : "Antonio Nunes"
property URL : "https://github.com/antoniondc/Qlab-Scripts"
property QLAB_COMPATIBILITY : "4"
property REQUIRES_PERMISSIONS : "Automation (QLab), Automation (System Events), Accessibility, Automation (Spotify, TIDAL, VLC or Music)"
property DEPENDENCIES : "Applescript Utilities.scpt 1.11.0+, Spotify, TIDAL, VLC or Music"

-- Previous macOS annotation: "10.14.6+"
-- Previous QLab annotation: "4.7+"

--------------------------------------------------------------------------------
-- Globals (preenchidas via initGlobals do Applescript Utilities)
--------------------------------------------------------------------------------
global USER_APP -- "Spotify", "TIDAL", "VLC", "iTunes", "Music"
global USER_MODE -- "simple" or "complete" (mantido por compatibilidade)
global ACTION_TO_PERFORM -- "play", "pause", "fadein", "fadeout", "next", etc.
global FADE_TIME -- duração do fade em segundos
global SPOTIFY_ARG -- URI/URL (Spotify, VLC file/url)
global SEARCH_TERM, PLAYLIST_NAME
global ENABLE_EQ, SHUFFLE_PLAYLIST, REPEAT_PLAYLIST
global SET_VOLUME -- volume alvo final 0..100
global EDIT_ONLY, QS_CONTEXT, QS_WORKSPACE, QS_LIBRARY
global SCRIPT_LANG -- "en" ou "pt" para TIDAL menu labels

--------------------------------------------------------------------------------
-- MENU LIST (somente TIDAL; apps nativos não usam isso)
--------------------------------------------------------------------------------
property tidalMenu_en : {"TIDAL", "Playback", "Play", "Pause", "", "Next", "Previous", "Volume Up", "Volume Down", "Shuffle", "Repeat", "", ""}
property tidalMenu_pt : {"TIDAL", "Reprodução", "Tocar", "Pausa", "", "Próximo", "Voltar", "Aumentar Volume", "Diminuir Volume", "Aleatório", "Repetir", "", ""}

on getTidalMenuConfig(scriptLang)
	if scriptLang is "en" then
		return tidalMenu_en
	else
		return tidalMenu_pt
	end if
end getTidalMenuConfig

--------------------------------------------------------------------------------
-- Small utility: applyVolume
--------------------------------------------------------------------------------
on applyVolume(appName, volumeValue)
	if volumeValue is missing value then return
	
	using terms from application "Music"
		tell application appName
			try
				set sound volume to (volumeValue as integer)
			end try
		end tell
	end using terms from
end applyVolume

--------------------------------------------------------------------------------
-- HANDLER: Complete Mode - Music / iTunes
--------------------------------------------------------------------------------
on completeMusic(action, FADE_TIME, SET_VOLUME, musicArg)
	-- garantir que o app está rodando
	if application "Music" is not running then
		tell application "Music" to activate
		delay 0.5
	end if
	
	tell application "Music"
		if action is "play" then
			play
			
		else if action is "pause" then
			pause
			
		else if action is "stop" then
			stop
			
		else if action is "toggle" then
			if player state is playing then
				pause
			else
				play
			end if
			
		else if action is "next" then
			next track
			
		else if action is "previous" then
			previous track
			
		else if action is "shuffle" then
			set shuffle enabled to not shuffle enabled
			
		else if action is "repeat" then
			if song repeat is off then
				set song repeat to all
			else if song repeat is all then
				set song repeat to one
			else
				set song repeat to off
			end if
			
		else if action is "volumeup" then
			set sound volume to (sound volume + 10)
			
		else if action is "volumedown" then
			set sound volume to (sound volume - 10)
			
		else if action is "info" then
			set t to current track
			set infoStr to "Track: " & name of t & return & ¬
				"Artist: " & artist of t & return & ¬
				"Album: " & album of t & return & ¬
				"Duration: " & (duration of t) & "s" & return & ¬
				"Volume: " & sound volume & return & ¬
				"Shuffle: " & shuffle enabled & return & ¬
				"Repeat: " & song repeat & return & ¬
				"Player: " & player state
			QS_LIBRARY's uiPlayerInfo(infoStr)
			
		else if action is "fadeout" then
			if FADE_TIME is missing value then set FADE_TIME to 2
			set initVol to sound volume
			repeat with v from initVol to 0 by -1
				set sound volume to v
				delay (FADE_TIME / initVol)
			end repeat
			pause
			
		else if action is "fadein" then
			-- se SET_VOLUME = 0, entende como "quero fade-in audível" => 100
			if (SET_VOLUME is missing value) or (SET_VOLUME = 0) then set SET_VOLUME to 100
			if FADE_TIME is missing value then set FADE_TIME to 2
			
			if player state is not playing then play
			
			set initVol to sound volume
			if initVol < SET_VOLUME then
				set totalSteps to (SET_VOLUME - initVol)
				if totalSteps > 0 then
					repeat with v from initVol to SET_VOLUME by 1
						set sound volume to v
						delay (FADE_TIME / (totalSteps + 1))
					end repeat
				end if
			end if
			
		else if action is "playplaylist" then
			try
				if PLAYLIST_NAME is missing value then set PLAYLIST_NAME to ""
				if SET_VOLUME is missing value then set SET_VOLUME to 80
				if ENABLE_EQ is missing value then set ENABLE_EQ to false
				if SHUFFLE_PLAYLIST is missing value then set SHUFFLE_PLAYLIST to true
				if REPEAT_PLAYLIST is missing value then set REPEAT_PLAYLIST to true
			end try
			
			set allPlaylists to (get every playlist)
			set found to false
			repeat with eachPlaylist in allPlaylists
				if (name of eachPlaylist as text) is PLAYLIST_NAME then
					play eachPlaylist
					delay 0.5
					try
						set the view of the front browser window to eachPlaylist
					end try
					set found to true
					exit repeat
				end if
			end repeat
			
			if not found then
				QS_LIBRARY's uiPlaylistMissing(PLAYLIST_NAME)
			else
				set sound volume to SET_VOLUME
				set EQ enabled to ENABLE_EQ
				set shuffle enabled to SHUFFLE_PLAYLIST
				if REPEAT_PLAYLIST is true then
					set song repeat to all
				else
					set song repeat to off
				end if
			end if
			
		else
			-- ação desconhecida -> não faz nada
		end if
	end tell
	
	-- aplica volume final sempre
	my applyVolume("Music", SET_VOLUME)
end completeMusic

--------------------------------------------------------------------------------
-- HANDLER: Complete Mode - Spotify
--------------------------------------------------------------------------------
on completeSpotify(action, FADE_TIME, SET_VOLUME, SPOTIFY_ARG)
	-- Load Spotify terminology only for Spotify. The arguments are never interpolated.
	set spotifySource to "on run {action, FADE_TIME, SET_VOLUME, SPOTIFY_ARG}
	set playerMessage to missing value
	if application \"Spotify\" is not running then
		tell application \"Spotify\" to activate
		delay 0.5
	end if
	
	-- proteção fadein: SET_VOLUME=0 => 100
	if action is \"fadein\" then
		if (SET_VOLUME is missing value) or (SET_VOLUME = 0) then set SET_VOLUME to 100
	end if
	
	tell application \"Spotify\"
		if action is \"play\" then
			if (SPOTIFY_ARG is not missing value) and (SPOTIFY_ARG is not \"\") then
				play track SPOTIFY_ARG
			else
				play
			end if
			
		else if action is \"pause\" then
			pause
			
		else if action is \"toggle\" then
			playpause
			
		else if action is \"next\" then
			next track
			
		else if action is \"previous\" then
			previous track
			
		else if action is \"shuffle\" then
			set shuffling to not shuffling
			
		else if action is \"repeat\" then
			set repeating to not repeating
			
		else if action is \"volumeup\" then
			set sound volume to (sound volume + 10)
			
		else if action is \"volumedown\" then
			set sound volume to (sound volume - 10)
			
		else if action is \"info\" then
			set t to current track
			set infoStr to \"Track: \" & name of t & return & ¬
				\"Artist: \" & artist of t & return & ¬
				\"Album: \" & album of t & return & ¬
				\"Duration: \" & (duration of t) & \"s\" & return & ¬
				\"Volume: \" & sound volume & return & ¬
				\"Shuffle: \" & shuffling & return & ¬
				\"Repeat: \" & repeating & return & ¬
				\"Player: \" & player state
			set playerMessage to infoStr
			
		else if action is \"fadeout\" then
			if FADE_TIME is missing value then set FADE_TIME to 2
			set initVol to sound volume
			repeat with v from initVol to 0 by -1
				set sound volume to v
				delay (FADE_TIME / initVol)
			end repeat
			pause
			
		else if action is \"fadein\" then
			if player state is not playing then
				if (SPOTIFY_ARG is not missing value) and (SPOTIFY_ARG is not \"\") then
					play track SPOTIFY_ARG
				else
					play
				end if
			end if
			
			if FADE_TIME is missing value then set FADE_TIME to 2
			set initVol to sound volume
			
			if initVol < SET_VOLUME then
				set totalSteps to (SET_VOLUME - initVol)
				if totalSteps > 0 then
					repeat with v from initVol to SET_VOLUME by 1
						set sound volume to v
						delay (FADE_TIME / (totalSteps + 1))
					end repeat
				end if
			end if
			
		else if action is \"playuri\" then
			if (SPOTIFY_ARG is not missing value) and (SPOTIFY_ARG is not \"\") then
				play track SPOTIFY_ARG
			else
				set playerMessage to \"No SPOTIFY_ARG provided for playuri.\"
			end if
			
		else
			-- ação desconhecida
		end if
	end tell
	return {SET_VOLUME, playerMessage}
end run"
	set {finalVolume, playerMessage} to run script spotifySource with parameters {action, FADE_TIME, SET_VOLUME, SPOTIFY_ARG}
	if playerMessage is not missing value then QS_LIBRARY's uiSpotifyInfo(playerMessage)
	my applyVolume("Spotify", finalVolume)
end completeSpotify

--------------------------------------------------------------------------------
-- HANDLER: Complete Mode - VLC
--------------------------------------------------------------------------------
on completeVLC(action, FADE_TIME, SET_VOLUME, vlcArg)
	-- Resolve the optional VLC dictionary only when selected.
	set vlcSource to "on run {action, FADE_TIME, SET_VOLUME, vlcArg}
	set playerMessage to missing value
	if application \"VLC\" is not running then
		tell application \"VLC\" to activate
		delay 0.5
	end if
	
	-- proteção fadein: SET_VOLUME=0 => 100 (e depois vira 200 interno)
	if action is \"fadein\" then
		if (SET_VOLUME is missing value) or (SET_VOLUME = 0) then set SET_VOLUME to 100
	end if
	
	tell application \"VLC\"
		if action is \"play\" then
			play
			
		else if action is \"pause\" then
			if playing then play
			play
			if playing then play
			
		else if action is \"toggle\" then
			play
			
		else if action is \"stop\" then
			stop
			
		else if action is \"next\" then
			next
			
		else if action is \"previous\" then
			previous
			
		else if action is \"stepforward\" then
			step forward
			
		else if action is \"stepbackward\" then
			step backward
			
		else if action is \"mute\" then
			mute
			
		else if action is \"volumeup\" then
			set audio volume to (audio volume + 16)
			
		else if action is \"volumedown\" then
			set audio volume to (audio volume - 16)
			
		else if action is \"fadeout\" then
			if FADE_TIME is missing value then set FADE_TIME to 2
			set initVol to audio volume
			repeat with v from initVol to 0 by -4
				set audio volume to v
				delay (FADE_TIME / (initVol / 4))
			end repeat
			stop
			
		else if action is \"fadein\" then
			if playing is false then play
			if FADE_TIME is missing value then set FADE_TIME to 2
			
			set initVol to audio volume
			set targetVLCVol to (SET_VOLUME * 2) -- 0..200
			
			if initVol < targetVLCVol then
				set totalSteps to (targetVLCVol - initVol)
				if totalSteps > 0 then
					repeat with v from initVol to targetVLCVol by 4
						set audio volume to v
						delay (FADE_TIME / ((totalSteps / 4) + 1))
					end repeat
				end if
			end if
			
		else if action is \"info\" then
			set msg to \"File: \" & (name of current item) & return & ¬
				\"Path: \" & (path of current item) & return & ¬
				\"Playing: \" & playing & return & ¬
				\"Time: \" & current time & \"s / \" & duration of current item & \"s\" & return & ¬
				\"Volume: \" & audio volume & return & ¬
				\"Muted: \" & muted & return & ¬
				\"Fullscreen: \" & fullscreen mode
			set playerMessage to msg

		else if action is \"openfile\" then
			open vlcArg
			play
			
		else if action is \"openurl\" then
			OpenURL vlcArg
			play
			
		else if action is \"quit\" then
			quit
			
		else
			-- ação desconhecida
		end if
	end tell
	if SET_VOLUME is not missing value then
		tell application \"VLC\" to set audio volume to (SET_VOLUME * 2)
	end if
	return playerMessage
end run"
	set playerMessage to run script vlcSource with parameters {action, FADE_TIME, SET_VOLUME, vlcArg}
	if playerMessage is not missing value then QS_LIBRARY's uiPlayerMessage(playerMessage)
end completeVLC

--------------------------------------------------------------------------------
-- HANDLER: TIDAL por UI scripting
--------------------------------------------------------------------------------
on simpleAppControl_TIDAL(theAction, scriptLang)
	set appName to "TIDAL"
	
	set menuConfig to my getTidalMenuConfig(scriptLang)
	set menuControls to item 2 of menuConfig
	set menuPlay to item 3 of menuConfig
	set menuPause to item 4 of menuConfig
	set menuStop to item 5 of menuConfig
	set menuNext to item 6 of menuConfig
	set menuPrevious to item 7 of menuConfig
	set menuVolumeUp to item 8 of menuConfig
	set menuVolumeDown to item 9 of menuConfig
	set menuShuffle to item 10 of menuConfig
	set menuRepeat to item 11 of menuConfig
	
	-- garantir que o app está aberto
	tell application "System Events" to set tidalRunning to exists process appName
	if not tidalRunning then
		tell application appName to activate
		delay 0.5
	end if
	
	-- focar o TIDAL
	tell application "System Events"
		if exists (processes where name is appName) then
			tell application process appName to set frontmost to true
		end if
	end tell
	delay 0.2
	
	set tidalActionRecognized to true
	
	tell application "System Events"
		tell process appName
			if theAction is "play" then
				click menu item menuPlay of menu menuControls of menu bar 1
				
			else if theAction is "pause" then
				click menu item menuPause of menu menuControls of menu bar 1
				
			else if theAction is "stop" and menuStop is not "" then
				click menu item menuStop of menu menuControls of menu bar 1
				
			else if theAction is "toggle" then
				set firstItemName to name of menu item 1 of menu menuControls of menu bar 1
				if firstItemName is menuPlay then
					click menu item menuPlay of menu menuControls of menu bar 1
				else if firstItemName is menuPause then
					click menu item menuPause of menu menuControls of menu bar 1
				else
					set tidalActionRecognized to false
				end if
				
			else if theAction is "next" then
				click menu item menuNext of menu menuControls of menu bar 1
				
			else if theAction is "previous" then
				click menu item menuPrevious of menu menuControls of menu bar 1
				
			else if theAction is "volumeup" then
				click menu item menuVolumeUp of menu menuControls of menu bar 1
				
			else if theAction is "volumedown" then
				click menu item menuVolumeDown of menu menuControls of menu bar 1
				
			else if theAction is "shuffle" then
				click menu item menuShuffle of menu menuControls of menu bar 1
				
			else if theAction is "repeat" then
				click menu item menuRepeat of menu menuControls of menu bar 1
				
			else
				set tidalActionRecognized to false
			end if
		end tell
	end tell
	
	if tidalActionRecognized is false then
		QS_LIBRARY's uiTidalError(theAction)
	end if
	
	-- sempre volta pro QLab
	tell application id "com.figure53.QLab.4" to activate
end simpleAppControl_TIDAL

--------------------------------------------------------------------------------
-- Biblioteca utilitária
--------------------------------------------------------------------------------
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

--------------------------------------------------------------------------------
-- MAIN DISPATCHER
--------------------------------------------------------------------------------
on run
	set modeUtils to my loadQLabUtilities()
	set QS_LIBRARY to modeUtils
	set QS_CONTEXT to modeUtils's beginExecution(4, false, false)
	if QS_CONTEXT is missing value then return
	set QS_WORKSPACE to item 3 of QS_CONTEXT

	-- carrega utilitários globais e puxa variáveis de notes do cue
	set utils to modeUtils
	modeUtils's initMediaConfig()
	
	-- idioma default pro TIDAL se não veio
	try
		SCRIPT_LANG
	on error
		set SCRIPT_LANG to "pt"
	end try
	
	-- 🚫 proteção: se não tiver app definido, não faz nada
	if (USER_APP is missing value) or (USER_APP = "") then
		return
	end if
	
	-- roteamento principal
	if USER_APP is "Music" or USER_APP is "iTunes" then
		my completeMusic(ACTION_TO_PERFORM, FADE_TIME, SET_VOLUME, missing value)
		
	else if USER_APP is "Spotify" then
		my completeSpotify(ACTION_TO_PERFORM, FADE_TIME, SET_VOLUME, SPOTIFY_ARG)
		
	else if USER_APP is "VLC" then
		my completeVLC(ACTION_TO_PERFORM, FADE_TIME, SET_VOLUME, SPOTIFY_ARG)
		
	else if USER_APP is "TIDAL" then
		my simpleAppControl_TIDAL(ACTION_TO_PERFORM, SCRIPT_LANG)
		
	else
		-- app inválido -> não faz nada (não ativa VLC, etc.)
		return
	end if
end run
