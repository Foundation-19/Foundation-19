SUBSYSTEM_DEF(character_setup)
	name = "Character Setup"
	init_order = SS_INIT_CHAR_SETUP
	priority = SS_PRIORITY_CHAR_SETUP
	flags = SS_BACKGROUND
	wait = 1 SECOND
	runlevels = RUNLEVEL_LOBBY | RUNLEVELS_DEFAULT

	var/list/prefs_awaiting_setup = list()
	var/list/preferences_datums = list()
	var/list/newplayers_requiring_init = list()

	var/list/save_queue = list()

/datum/controller/subsystem/character_setup/Initialize()
	while(prefs_awaiting_setup.len)
		var/datum/preferences/prefs = prefs_awaiting_setup[prefs_awaiting_setup.len]
		prefs_awaiting_setup.len--
		prefs.setup()
	for(var/mob/new_player/new_player in newplayers_requiring_init)
		if(!QDELETED(new_player) && new_player.client)
			new_player.deferred_login()
	. = ..()

/datum/controller/subsystem/character_setup/fire(resumed = FALSE)
	// Retry deferred logins for clients that connected during world startup
	// (e.g. users who stayed connected through a server restart). Their
	// deferred_login can silently fail while the client handshake is still
	// settling, leaving them stuck at a black lobby with no menu. Players
	// stay queued only until the lobby menu has successfully opened ONCE —
	// after that, closing the menu must stick instead of being force-reopened
	// every second (each reopen re-browses the window and rebuilds the HUD).
	var/list/still_waiting = list()
	while(newplayers_requiring_init.len)
		var/mob/new_player/new_player = newplayers_requiring_init[newplayers_requiring_init.len]
		newplayers_requiring_init.len--
		if(QDELETED(new_player) || new_player.spawning)
			continue
		if(!new_player.client)
			still_waiting += new_player
			continue
		if(!new_player.lobby_menu_opened)
			new_player.deferred_login()
			still_waiting += new_player
	newplayers_requiring_init += still_waiting

	while(save_queue.len)
		var/datum/preferences/prefs = save_queue[save_queue.len]
		save_queue.len--

		if(!QDELETED(prefs))
			prefs.save_preferences()

		if(MC_TICK_CHECK)
			return

/datum/controller/subsystem/character_setup/proc/queue_preferences_save(datum/preferences/prefs)
	save_queue |= prefs
