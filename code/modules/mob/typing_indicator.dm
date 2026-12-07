/*Typing indicators, when a mob uses the F3/F4 keys to bring the say/emote input boxes up this little buddy is
made and follows them around until they are done (or something bad happens), helps tell nearby people that 'hey!
I IS TYPIN'!'
*/

/mob
	var/atom/movable/overlay/typing_indicator/typing_indicator = null

/atom/movable/overlay/typing_indicator
	follow_proc = TYPE_PROC_REF(/atom/movable, move_to_turf_or_null)
	icon = 'icons/mob/talk.dmi'
	icon_state = "typing"

/atom/movable/overlay/typing_indicator/Initialize()
	. = ..()
	if(!istype(master, /mob))
		crash_with("Master of typing_indicator has invalid type: [master.type].")

/atom/movable/overlay/typing_indicator/Destroy()
	var/mob/M = master
	if(M)
		M.typing_indicator = null
	master = null
	. = ..()

/atom/movable/overlay/typing_indicator/SetInitLoc()
	forceMove(get_turf(master))

/mob/proc/create_typing_indicator()
	if(client && !stat && get_preference_value(/datum/client_preference/show_typing_indicator) == GLOB.PREF_SHOW && !src.is_cloaked() && isturf(src.loc))
		if(!typing_indicator)
			typing_indicator = new(src)
		typing_indicator.set_invisibility(0)

/mob/proc/remove_typing_indicator() // A bit excessive, but goes with the creation of the indicator I suppose
	if(typing_indicator)
		typing_indicator.set_invisibility(INVISIBILITY_MAXIMUM)

/mob/set_stat(new_stat)
	. = ..()
	if(.)
		remove_typing_indicator()

/mob/Logout()
	remove_typing_indicator()
	. = ..()

/mob/verb/say_wrapper()
	set name = ".Say"
	set hidden = 1

	if(client?.tgui_say)
		client.tgui_say.open_modal(SAY_CHANNEL)
		return
	create_typing_indicator()
	var/message = input("","say (text)") as text|null
	remove_typing_indicator()
	if(message)
		say_verb(message)

/mob/verb/whisper_wrapper()
	set name = ".Whisper"
	set hidden = 1

	create_typing_indicator()
	var/message = input(src, "", "whisper (text)") as text|null
	remove_typing_indicator()
	if(message)
		whisper(message)

/mob/verb/me_wrapper()
	set name = ".Me"
	set hidden = 1

	if(client?.tgui_say)
		client.tgui_say.open_modal(ME_CHANNEL)
		return
	create_typing_indicator()
	var/message = input("","me (text)") as text|null
	remove_typing_indicator()
	if(message)
		me_verb(message)

//////////////////////////////////////////////////////////////////////////////
// TGUI-Say: floating chat modal driven by the prebuilt tgui-say frontend.
// Created per-client; opens on the say/me/ooc/looc hotkeys and delegates the
// submitted text to the normal say/ooc procs. Additive: the classic input bar
// and the input() fallbacks above still work if the window fails.
//////////////////////////////////////////////////////////////////////////////

/datum/tgui_say
	/// The client who owns this modal.
	var/client/client
	/// Max message length.
	var/max_length = MAX_MESSAGE_LEN
	/// The modal's browser window.
	var/datum/tgui_window/window
	/// Whether the modal is currently open.
	var/window_open = FALSE

/datum/tgui_say/New(client/client, id)
	src.client = client
	window = new(client, id)
	window.subscribe(src, PROC_REF(on_message))
	initialize()

/// Load the tgui-say bundle into a background window shortly after connect.
/datum/tgui_say/proc/initialize()
	set waitfor = FALSE
	sleep(2 SECONDS)
	if(!client || !window)
		return
	window.initialize(
		strict_mode = TRUE,
		inline_js = file("tgui/public/tgui-say.bundle.js"),
		inline_css = file("tgui/public/tgui-say.bundle.css"))
	if(client)
		winset(client, "tgui_say", "is-visible=false;")

/// Ask the modal to open on a given channel.
/datum/tgui_say/proc/open_modal(channel)
	if(!client || !window)
		return
	window.send_message("open", list("channel" = channel))

/datum/tgui_say/proc/on_message(type, payload, href_list)
	if(type == "ready")
		load()
		return TRUE
	switch(type)
		if("open")
			window_open = TRUE
			if(client?.mob && payload?["channel"] != OOC_CHANNEL)
				client.mob.create_typing_indicator()
			return TRUE
		if("close")
			window_open = FALSE
			client?.mob?.remove_typing_indicator()
			return TRUE
		if("thinking")
			if(client?.mob)
				if(payload?["visible"])
					client.mob.create_typing_indicator()
				else
					client.mob.remove_typing_indicator()
			return TRUE
		if("typing")
			if(window_open && client?.mob)
				client.mob.create_typing_indicator()
				addtimer(CALLBACK(src, PROC_REF(stop_typing)), 5 SECONDS, TIMER_UNIQUE | TIMER_OVERRIDE)
			return TRUE
		if("entry")
			delegate_speech(payload["entry"], payload["channel"])
			return TRUE
		if("force")
			var/target_channel = payload["channel"]
			if(target_channel == ME_CHANNEL || target_channel == OOC_CHANNEL)
				target_channel = SAY_CHANNEL
			delegate_speech(payload["entry"], target_channel)
			return TRUE
	return FALSE

/// Called once the browser signals it is ready: hide it and push properties.
/datum/tgui_say/proc/load()
	window_open = FALSE
	if(client)
		winset(client, "tgui_say", "is-visible=false;")
	window.send_message("props", list("maxLength" = max_length, "lightMode" = FALSE))
	client?.mob?.remove_typing_indicator()
	return TRUE

/datum/tgui_say/proc/stop_typing()
	client?.mob?.remove_typing_indicator()

/// Route a submitted line to the appropriate chat channel.
/datum/tgui_say/proc/delegate_speech(entry, channel)
	if(!client || !entry)
		return
	var/mob/M = client.mob
	if(!M)
		return
	M.remove_typing_indicator()
	switch(channel)
		if(SAY_CHANNEL)
			M.say(entry)
		if(RADIO_CHANNEL)
			M.say(";" + entry)
		if(ME_CHANNEL)
			var/message = sanitize(entry)
			if(M.use_me)
				M.emote("me", M.emote_type, message)
			else
				M.emote(message)
		if(OOC_CHANNEL)
			client.ooc(entry)
		if("LOOC")
			client.looc(entry)
		else
			M.say(entry)