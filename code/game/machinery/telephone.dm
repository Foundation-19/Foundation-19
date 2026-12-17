#define TELEPHONE_STATE_WAITING 0
#define TELEPHONE_STATE_ORIGINATE 1
#define TELEPHONE_STATE_ANSWER 2
#define TELEPHONE_STATE_CONNECTED 3
#define TELEPHONE_STATE_FAR_BUSY 4
#define TELEPHONE_STATE_HANGUP 5

#define TELEPHONE_HANDSET_ONHOOK 0
#define TELEPHONE_HANDSET_OFFHOOK 1
#define TELEPHONE_HANDSET_MISSING 2

#define TELEPHONE_CALLER_ID 1
#define TELEPHONE_CALLER_NAME 2

var/const/TELEPHONE_FREQUENCY = 1327
var/const/TELEPHONE_RADIO_FILTER = "p2p_telephone"

/obj/machinery/telephone
	name = "telephone"
	desc = "A telephone connected to the station's internal telephone network."
	icon = 'icons/obj/phones.dmi'
	icon_state = "phone"
	anchored = TRUE
	density = TRUE

	var/phone_id
	var/friendly_name
	var/placard_name
	var/show_netids = FALSE
	var/list/discovered_phones = list()
	var/list/active_caller
	var/state = TELEPHONE_STATE_WAITING
	var/handset_state = TELEPHONE_HANDSET_ONHOOK
	var/obj/item/p2p_phone_handset/handset
	var/datum/radio_frequency/radio_connection
	COOLDOWN_DECLARE(scan_cooldown)

/obj/machinery/telephone/Initialize(mapload)
	handset = new(src)
	handset.callstation = src
	. = ..()
	phone_id = REF(src)
	radio_connection = radio_controller.add_object(src, TELEPHONE_FREQUENCY, TELEPHONE_RADIO_FILTER)
	return INITIALIZE_HINT_LATELOAD

/obj/machinery/telephone/LateInitialize()
	. = ..()
	if(!friendly_name)
		var/area/current_area = get_area(src)
		friendly_name = current_area ? current_area.name : "Unknown"
	recalculate_name()

/obj/machinery/telephone/Destroy()
	if(radio_controller)
		radio_controller.remove_object(src, TELEPHONE_FREQUENCY)
	if(handset && !QDELETED(handset))
		handset.callstation = null
		if(ismob(handset.loc))
			var/mob/holder = handset.loc
			holder.drop_from_inventory(handset, src)
		QDEL_NULL(handset)
	return ..()

/obj/machinery/telephone/on_update_icon()
	switch(state)
		if(TELEPHONE_STATE_ORIGINATE, TELEPHONE_STATE_ANSWER)
			icon_state = "phone_ringing"
		if(TELEPHONE_STATE_CONNECTED)
			icon_state = "phone_answered"
		else
			icon_state = "phone"
	return ..()

/obj/machinery/telephone/proc/recalculate_name()
	name = "[friendly_name][placard_name ? " - [placard_name]" : ""]"
	update_icon()

/obj/machinery/telephone/proc/send_telephone_signal(command, target_id, list/extra_data)
	if(!radio_connection)
		return FALSE
	var/datum/signal/telephone_signal = new
	telephone_signal.source = src
	telephone_signal.frequency = TELEPHONE_FREQUENCY
	telephone_signal.transmission_method = TRANSMISSION_RADIO
	telephone_signal.data = list(
		"command" = command,
		"source_id" = phone_id,
		"target_id" = target_id,
	)
	if(extra_data)
		for(var/key in extra_data)
			telephone_signal.data[key] = extra_data[key]
	return radio_connection.post_signal(src, telephone_signal, TELEPHONE_RADIO_FILTER)

/obj/machinery/telephone/receive_signal(datum/signal/telephone_signal)
	if(!telephone_signal?.data)
		return
	var/list/data = telephone_signal.data
	var/command = data["command"]
	var/source_id = data["source_id"]
	var/target_id = data["target_id"]
	var/obj/machinery/telephone/source_phone = telephone_signal.source
	if(!command || source_id == phone_id || !istype(source_phone) || source_phone.phone_id != source_id)
		return

	switch(command)
		if("tel_ping")
			send_telephone_signal("tel_ping_reply", source_id, list("friendly_name" = friendly_name))

		if("tel_ping_reply")
			if(target_id != phone_id || !source_id)
				return
			discovered_phones[source_id] = data["friendly_name"] || "Unknown"
			updateUsrDialog()

		if("tel_ring")
			if(target_id != phone_id)
				return
			if(active_caller || handset_state == TELEPHONE_HANDSET_OFFHOOK || state != TELEPHONE_STATE_WAITING)
				send_telephone_signal("tel_busy", source_id)
				return
			active_caller = list(source_id, data["caller_name"] || "Unknown")
			state = TELEPHONE_STATE_ANSWER
			update_icon()
			updateUsrDialog()

		if("tel_ready")
			if(target_id == phone_id && active_caller && active_caller[TELEPHONE_CALLER_ID] == source_id && state == TELEPHONE_STATE_ORIGINATE)
				call_connected()

		if("tel_busy")
			if(target_id == phone_id && active_caller && active_caller[TELEPHONE_CALLER_ID] == source_id && state == TELEPHONE_STATE_ORIGINATE)
				call_busy()

		if("tel_hangup")
			if(target_id != phone_id || !active_caller || active_caller[TELEPHONE_CALLER_ID] != source_id)
				return
			call_dropped()

		if("tel_voicedata")
			if(target_id != phone_id || state != TELEPHONE_STATE_CONNECTED || !active_caller || active_caller[TELEPHONE_CALLER_ID] != source_id)
				return
			handset?.handle_voicedata(data)

/obj/machinery/telephone/proc/scan_for_stations()
	if(!COOLDOWN_FINISHED(src, scan_cooldown))
		return
	COOLDOWN_START(src, scan_cooldown, 5 SECONDS)
	discovered_phones = list()
	send_telephone_signal("tel_ping")
	updateUsrDialog()

/obj/machinery/telephone/proc/place_call(target_id)
	if(state != TELEPHONE_STATE_WAITING || handset_state != TELEPHONE_HANDSET_OFFHOOK || !discovered_phones[target_id])
		return FALSE
	active_caller = list(target_id, discovered_phones[target_id])
	state = TELEPHONE_STATE_ORIGINATE
	send_telephone_signal("tel_ring", target_id, list("caller_name" = friendly_name))
	update_icon()
	updateUsrDialog()
	return TRUE

/obj/machinery/telephone/proc/call_connected()
	state = TELEPHONE_STATE_CONNECTED
	update_icon()
	updateUsrDialog()

/obj/machinery/telephone/proc/call_busy()
	active_caller = null
	state = TELEPHONE_STATE_FAR_BUSY
	update_icon()
	updateUsrDialog()

/obj/machinery/telephone/proc/call_dropped()
	active_caller = null
	state = TELEPHONE_STATE_HANGUP
	update_icon()
	updateUsrDialog()

/obj/machinery/telephone/proc/accept_call()
	if(state != TELEPHONE_STATE_ANSWER || !active_caller)
		return
	send_telephone_signal("tel_ready", active_caller[TELEPHONE_CALLER_ID])
	call_connected()

/obj/machinery/telephone/proc/drop_call()
	if(active_caller && (state == TELEPHONE_STATE_CONNECTED || state == TELEPHONE_STATE_ORIGINATE))
		send_telephone_signal("tel_hangup", active_caller[TELEPHONE_CALLER_ID])
	active_caller = null
	if(state == TELEPHONE_STATE_WAITING)
		return
	if(state == TELEPHONE_STATE_ANSWER)
		state = TELEPHONE_STATE_HANGUP
	else
		state = TELEPHONE_STATE_WAITING
	update_icon()
	updateUsrDialog()

/obj/machinery/telephone/proc/transmit_voice(mob/living/speaker, message, verb, datum/language/language)
	if(state != TELEPHONE_STATE_CONNECTED || !active_caller || !speaker || !message)
		return
	send_telephone_signal(
		"tel_voicedata",
		active_caller[TELEPHONE_CALLER_ID],
		list(
			"speaker" = speaker,
			"message" = message,
			"verb" = verb,
			"language" = language,
		),
	)

/obj/machinery/telephone/proc/handset_statechange(new_state)
	if(handset_state == new_state || handset_state == TELEPHONE_HANDSET_MISSING)
		return
	handset_state = new_state
	if(new_state == TELEPHONE_HANDSET_OFFHOOK)
		if(state == TELEPHONE_STATE_ANSWER)
			accept_call()
	else if(new_state == TELEPHONE_HANDSET_ONHOOK)
		if(state == TELEPHONE_STATE_ANSWER)
			return
		if(active_caller)
			drop_call()
		else if(state != TELEPHONE_STATE_WAITING)
			state = TELEPHONE_STATE_WAITING
			update_icon()
			updateUsrDialog()
	update_icon()

/obj/machinery/telephone/proc/toggle_handset(mob/user)
	if(handset_state == TELEPHONE_HANDSET_MISSING || !handset)
		to_chat(user, SPAN_WARNING("The handset is missing."))
		return
	if(handset_state == TELEPHONE_HANDSET_ONHOOK)
		if(!user.put_in_hands(handset))
			to_chat(user, SPAN_WARNING("You need a free hand to pick up the handset."))
			return
		handset_statechange(TELEPHONE_HANDSET_OFFHOOK)
	else
		remove_handset(user)
		handset_statechange(TELEPHONE_HANDSET_ONHOOK)

/obj/machinery/telephone/proc/remove_handset(mob/user)
	if(handset)
		handset.snap_back()

/obj/machinery/telephone/attack_hand(mob/user)
	. = ..()
	if(.)
		return
	ui_interact(user)

/obj/machinery/telephone/attackby(obj/item/weapon, mob/user, params)
	if(weapon == handset)
		toggle_handset(user)
		return TRUE
	if(weapon?.ismultitool())
		var/action = input(user, "Configure telephone", name) as null|anything in list("Set caller ID", "Set placard name", "Toggle address display")
		if(!action)
			return TRUE
		switch(action)
			if("Set caller ID")
				var/new_name = input(user, "Set the telephone's caller ID.", name) as null|text
				if(istext(new_name))
					friendly_name = copytext(sanitize(new_name), 1, 33)
					recalculate_name()
			if("Set placard name")
				var/new_placard = input(user, "Set the text displayed on the telephone.", name) as null|text
				if(istext(new_placard))
					placard_name = copytext(sanitize(new_placard), 1, 33)
					recalculate_name()
			if("Toggle address display")
				show_netids = !show_netids
		return TRUE
	return ..()

/obj/machinery/telephone/attack_ai(mob/user)
	ui_interact(user)

/obj/machinery/telephone/proc/get_state_render()
	switch(state)
		if(TELEPHONE_STATE_WAITING)
			return "<span class='good'>Ready</span>"
		if(TELEPHONE_STATE_ORIGINATE)
			return "<span class='average'>Calling [active_caller[TELEPHONE_CALLER_NAME]]...</span>"
		if(TELEPHONE_STATE_ANSWER)
			return "<span class='bad'>Incoming call from [active_caller[TELEPHONE_CALLER_NAME]]</span>"
		if(TELEPHONE_STATE_CONNECTED)
			return "<span class='good'>Connected to [active_caller[TELEPHONE_CALLER_NAME]]</span>"
		if(TELEPHONE_STATE_FAR_BUSY)
			return "<span class='bad'>Line busy</span>"
		if(TELEPHONE_STATE_HANGUP)
			return "<span class='average'>Call ended</span>"
	return "<span class='bad'>Unknown state</span>"

/obj/machinery/telephone/ui_interact(mob/user)
	var/datum/browser/popup = new(user, "telephone_[REF(src)]", name, 400, 500)
	var/list/content = list()
	content += "<h3>[name]</h3>"
	content += "<p>Status: [get_state_render()]</p>"
	if(show_netids)
		content += "<p>Address: [phone_id]</p>"
	if(handset_state == TELEPHONE_HANDSET_ONHOOK)
		content += "<p><a href='byond://?src=\ref[src];pickup=1'>Pick up the handset</a></p>"
	else
		content += "<p><a href='byond://?src=\ref[src];hangup=1'>Hang up</a></p>"
	if(state == TELEPHONE_STATE_WAITING && handset_state == TELEPHONE_HANDSET_OFFHOOK)
		content += "<p><a href='byond://?src=\ref[src];scan=1'>Scan for telephones</a></p>"
		content += "<h4>Available telephones</h4>"
		if(length(discovered_phones))
			for(var/id in discovered_phones)
				content += "<p><a href='byond://?src=\ref[src];call=[url_encode(id)]'>Call [discovered_phones[id]]</a></p>"
		else
			content += "<p>No telephones found. Scan to search.</p>"
	popup.set_content(content.Join())
	popup.open()

/obj/machinery/telephone/Topic(href, href_list)
	. = ..()
	if(.)
		return
	if(href_list["pickup"])
		toggle_handset(usr)
	else if(href_list["hangup"])
		remove_handset(usr)
		handset_statechange(TELEPHONE_HANDSET_ONHOOK)
	else if(href_list["scan"])
		scan_for_stations()
	else if(href_list["call"])
		place_call(url_decode(href_list["call"]))
	if(usr)
		ui_interact(usr)
	return TRUE

/obj/item/p2p_phone_handset
	name = "telephone handset"
	desc = "A handset tethered to a telephone."
	icon = 'icons/obj/phones.dmi'
	icon_state = "handset"
	w_class = ITEM_SIZE_SMALL

	var/obj/machinery/telephone/callstation
	var/mic_muted = FALSE
	var/snap_back_in_progress = FALSE

/obj/item/p2p_phone_handset/Destroy()
	lose_hearing_sensitivity()
	if(callstation && !QDELETED(callstation))
		callstation.handset = null
		callstation.handset_state = TELEPHONE_HANDSET_MISSING
		callstation.update_icon()
	callstation = null
	return ..()

/obj/item/p2p_phone_handset/Initialize()
	. = ..()
	RegisterSignal(src, COMSIG_ITEM_UNEQUIPPED, PROC_REF(on_unequipped))

/obj/item/p2p_phone_handset/equipped(mob/user, slot)
	. = ..()
	become_hearing_sensitive()
	RegisterSignal(user, COMSIG_MOVABLE_PRE_MOVE, PROC_REF(check_range))

/obj/item/p2p_phone_handset/proc/on_unequipped(obj/item/source, mob/user)
	SIGNAL_HANDLER
	if(user)
		UnregisterSignal(user, COMSIG_MOVABLE_PRE_MOVE)
	lose_hearing_sensitivity()
	mic_muted = FALSE
	if(callstation && !snap_back_in_progress && loc != callstation)
		addtimer(CALLBACK(src, PROC_REF(snap_back)), 1)

/obj/item/p2p_phone_handset/proc/check_range(mob/mover, newloc)
	SIGNAL_HANDLER
	if(callstation && get_dist(callstation, newloc) > 3)
		addtimer(CALLBACK(src, PROC_REF(snap_back)), 1)

/obj/item/p2p_phone_handset/proc/snap_back()
	if(snap_back_in_progress || !callstation || QDELETED(callstation))
		return
	snap_back_in_progress = TRUE
	if(ismob(loc))
		var/mob/holder = loc
		holder.drop_from_inventory(src, callstation)
	if(callstation && !QDELETED(callstation))
		forceMove(callstation)
		callstation.handset_statechange(TELEPHONE_HANDSET_ONHOOK)
	snap_back_in_progress = FALSE

/obj/item/p2p_phone_handset/hear_talk(mob/living/speaker, message, verb, datum/language/speaking)
	if(mic_muted || !callstation || callstation.state != TELEPHONE_STATE_CONNECTED)
		return
	callstation.transmit_voice(speaker, message, verb, speaking)

/obj/item/p2p_phone_handset/attack_self(mob/user)
	mic_muted = !mic_muted
	to_chat(user, SPAN_NOTICE("You [mic_muted ? "mute" : "unmute"] the telephone microphone."))

/obj/item/p2p_phone_handset/proc/handle_voicedata(list/data)
	var/message = data["message"]
	var/verb = data["verb"] || "says"
	var/datum/language/language = data["language"]
	var/mob/speaker = data["speaker"]
	if(!message)
		return
	for(var/mob/listener in hearers(1, src))
		if(speaker && !QDELETED(speaker))
			listener.hear_say(message, verb, language, " (over the phone)", TRUE, speaker)
		else
			listener.on_hear_say(SPAN_CLASS("game say", "<span class='name'>Telephone</span> (over the phone) [verb], <span class='message'><span class='body'>\"[message]\"</span></span>"))

#undef TELEPHONE_STATE_WAITING
#undef TELEPHONE_STATE_ORIGINATE
#undef TELEPHONE_STATE_ANSWER
#undef TELEPHONE_STATE_CONNECTED
#undef TELEPHONE_STATE_FAR_BUSY
#undef TELEPHONE_STATE_HANGUP
#undef TELEPHONE_HANDSET_ONHOOK
#undef TELEPHONE_HANDSET_OFFHOOK
#undef TELEPHONE_HANDSET_MISSING
#undef TELEPHONE_CALLER_ID
#undef TELEPHONE_CALLER_NAME
