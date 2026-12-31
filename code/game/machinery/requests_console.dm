/******************** Requests Console ********************/
/** Originally written by errorage, updated by: Carn, needs more work though. I just added some security fixes */

//Request Console Department Types
#define RC_ASSIST 1		//Request Assistance
#define RC_SUPPLY 2		//Request Supplies
#define RC_INFO   4		//Relay Info

//Request Console Screens
#define RCS_MAINMENU 0	// Main menu
#define RCS_RQASSIST 1	// Request supplies
#define RCS_RQSUPPLY 2	// Request assistance
#define RCS_SENDINFO 3	// Relay information
#define RCS_SENTPASS 4	// Message sent successfully
#define RCS_SENTFAIL 5	// Message sent unsuccessfully
#define RCS_VIEWMSGS 6	// View messages
#define RCS_MESSAUTH 7	// Authentication before sending
#define RCS_ANNOUNCE 8	// Send announcement

var/req_console_assistance = list()
var/req_console_supplies = list()
var/req_console_information = list()
var/list/obj/machinery/requests_console/allConsoles = list()

/obj/machinery/requests_console
	name = "Requests Console"
	desc = "A console intended to send requests to different departments."
	anchored = TRUE
	icon = 'icons/obj/terminals.dmi'
	icon_state = "req_comp0"
	var/department = "Unknown" //The list of all departments on the station (Determined from this variable on each unit) Set this to the same thing if you want several consoles in one department
	var/list/message_log = list() //List of all messages
	var/departmentType = 0 		//Bitflag. Zero is reply-only. Map currently uses raw numbers instead of defines.
	var/newmessagepriority = 0
		// 0 = no new message
		// 1 = normal priority
		// 2 = high priority
	var/screen = RCS_MAINMENU
	var/silent = 0 // set to 1 for it not to beep all the time
	var/emergency = null // active emergency call type, if any
//	var/hackState = 0
		// 0 = not hacked
		// 1 = hacked
	var/announcementConsole = 0
		// 0 = This console cannot be used to send department announcements
		// 1 = This console can send department announcementsf
	var/open = 0 // 1 if open
	var/announceAuth = 0 //Will be set to 1 when you authenticate yourself for announcements
	var/msgVerified = "" //Will contain the name of the person who varified it
	var/msgStamped = "" //If a message is stamped, this will contain the stamp name
	var/message = "";
	var/recipient = ""; //the department which will be receiving the message
	var/priority = -1 ; //Priority of the message being sent
	light_outer_range = 0
	var/datum/announcement/announcement = new

/obj/machinery/requests_console/on_update_icon()
	if(stat & NOPOWER)
		if(icon_state != "req_comp_off")
			icon_state = "req_comp_off"
	else
		if(icon_state == "req_comp_off")
			icon_state = "req_comp[newmessagepriority]"

/obj/machinery/requests_console/New()
	..()

	announcement.title = "[department] announcement"
	announcement.newscast = 1

	name = "[department] Requests Console"
	allConsoles += src
	if (departmentType & RC_ASSIST)
		req_console_assistance |= department
	if (departmentType & RC_SUPPLY)
		req_console_supplies |= department
	if (departmentType & RC_INFO)
		req_console_information |= department

	set_light(1)

	var/dept_key = reta_get_user_department_by_name(department)
	if(dept_key)
		LAZYADD(GLOB.reta_consoles_by_origin[dept_key], src)

/obj/machinery/requests_console/Destroy()
	allConsoles -= src
	var/dept_key = reta_get_user_department_by_name(department)
	if(dept_key)
		LAZYREMOVE(GLOB.reta_consoles_by_origin[dept_key], src)
	var/lastDeptRC = 1
	for (var/obj/machinery/requests_console/Console in allConsoles)
		if (Console.department == department)
			lastDeptRC = 0
			break
	if(lastDeptRC)
		if (departmentType & RC_ASSIST)
			req_console_assistance -= department
		if (departmentType & RC_SUPPLY)
			req_console_supplies -= department
		if (departmentType & RC_INFO)
			req_console_information -= department
	. = ..()

/obj/machinery/requests_console/interface_interact(mob/user)
	tgui_interact(user)
	return TRUE

/obj/machinery/requests_console/tgui_interact(mob/user, datum/tgui/ui)
	ui = SStgui.try_update_ui(user, src, ui)
	if(!ui)
		ui = new(user, src, "RequestsConsole", "[department] Request Console", 520, 460)
		ui.open()

/obj/machinery/requests_console/tgui_data(mob/user)
	var/list/data = list()

	data["department"] = department
	data["screen"] = screen
	data["message_log"] = message_log
	data["newmessagepriority"] = newmessagepriority
	data["silent"] = silent
	data["announcementConsole"] = announcementConsole

	data["assist_dept"] = req_console_assistance
	data["supply_dept"] = req_console_supplies
	data["info_dept"] = req_console_information

	data["message"] = message
	data["recipient"] = recipient
	data["priority"] = priority
	data["msgStamped"] = msgStamped
	data["msgVerified"] = msgVerified
	data["announceAuth"] = announceAuth
	data["emergency"] = emergency
	data["reta_enabled"] = TRUE
	data["reta_user_dept"] = reta_get_user_department(user)
	var/origin_dept = reta_get_user_department_by_name(department)
	data["reta_cooldowns"] = list()
	data["reta_cooldowns"]["Security"] = origin_dept ? reta_on_cooldown(origin_dept, "Security") : FALSE
	data["reta_cooldowns"]["Engineering"] = origin_dept ? reta_on_cooldown(origin_dept, "Engineering") : FALSE
	data["reta_cooldowns"]["Medical"] = origin_dept ? reta_on_cooldown(origin_dept, "Medical") : FALSE

	return data

/obj/machinery/requests_console/tgui_act(action, list/params, datum/tgui/ui, datum/tgui_state/state)
	if(..())
		return TRUE

	if(action == "write")
		recipient = params["recipient"]
		var/new_message = sanitize(input("Write your message:", "Awaiting Input", "") as text|null)
		if(new_message)
			message = new_message
			screen = RCS_MESSAUTH
			switch(params["priority"])
				if("1") priority = 1
				if("2") priority = 2
				else priority = 0
		else
			reset_message(1)
		return TRUE

	if(action == "writeAnnouncement")
		var/new_message = sanitize(input("Write your message:", "Awaiting Input", "") as text|null)
		if(new_message)
			message = new_message
		else
			reset_message(1)
		return TRUE

	if(action == "sendAnnouncement")
		if(!announcementConsole) return
		announcement.Announce(message, msg_sanitized = 1)
		reset_message(1)
		return TRUE

	if(action == "sendMessage")
		if(message)
			var/log_msg = message
			screen = RCS_SENTFAIL
			var/obj/machinery/message_server/MS = get_message_server(get_z(src))
			if(MS)
				if(MS.send_rc_message(ckey(recipient), department, log_msg, msgStamped, msgVerified, priority))
					screen = RCS_SENTPASS
					message_log += "<B>Message sent to [recipient]</B><BR>[message]"
			else
				audible_message(text("[icon2html(src, viewers(get_turf(src)))] *The Requests Console beeps: 'NOTICE: No server detected!'"),,4)
		return TRUE

	if(action == "setScreen")
		var/tempScreen = text2num(params["screen"])
		if(tempScreen == RCS_ANNOUNCE && !announcementConsole)
			return
		if(tempScreen == RCS_VIEWMSGS)
			for(var/obj/machinery/requests_console/Console in allConsoles)
				if(Console.department == department)
					Console.newmessagepriority = 0
					Console.icon_state = "req_comp0"
					Console.set_light(1)
		if(tempScreen == RCS_MAINMENU)
			reset_message()
		screen = tempScreen
		return TRUE

	if(action == "toggleSilent")
		silent = !silent
		return TRUE

	if(action == "set_emergency")
		if(emergency)
			return TRUE
		var/emergency_type = params["emergency"]
		var/origin_dept = reta_get_user_department_by_name(department)
		var/target_dept = null
		switch(emergency_type)
			if("Security")
				target_dept = "Security"
			if("Engineering")
				target_dept = "Engineering"
			if("Medical")
				target_dept = "Medical"
		if(!target_dept)
			return TRUE
		var/user_dept = reta_get_user_department(usr)
		if(user_dept == target_dept)
			to_chat(usr, SPAN_ALERT("You cannot call your own department for emergency assistance."))
			return TRUE
		if(origin_dept && reta_on_cooldown(origin_dept, target_dept))
			to_chat(usr, SPAN_ALERT("Emergency calls to [target_dept] are on cooldown."))
			return TRUE
		emergency = emergency_type
		var/caller_info = ""
		if(usr && isliving(usr))
			caller_info = "(Identification not provided)"
			var/mob/living/caller_mob = usr
			var/obj/item/card/id/ID = caller_mob.GetIdCard()
			if(ID)
				caller_info = "(Called by [ID.registered_name], [ID.assignment])"
			else if(issilicon(caller_mob))
				caller_info = "(Called by [caller_mob.name])"
			else if(msgVerified)
				caller_info = "(Last authentication: [strip_html_properly(msgVerified)])"
		if(origin_dept && target_dept)
			reta_set_cooldown(origin_dept, target_dept, RETA_DEFAULT_COOLDOWN_DS)
			var/duration_ds = RETA_DEFAULT_DURATION_DS
			var/granted_count = reta_find_and_grant_access(target_dept, origin_dept, duration_ds)
			reta_track_call(origin_dept, target_dept)
			command_announcement.Announce("Emergency assistance requested at \the [department]. Responders: [target_dept]. [caller_info]", "Emergency Call - [target_dept]")
			if(granted_count)
				command_announcement.Announce("Temporary [origin_dept] access has been granted to [granted_count] [target_dept] ID card\s via RETA for [duration_ds/10] seconds.", "RETA Activated")
			log_game("RETA: [origin_dept] called [target_dept] emergency, granted access to [granted_count] responder IDs for [duration_ds/10] seconds")
			addtimer(CALLBACK(src, PROC_REF(clear_emergency)), duration_ds)
		else
			command_announcement.Announce("Emergency assistance requested at \the [department]. Responders: [target_dept]. [caller_info]", "Emergency Call - [target_dept]")
			addtimer(CALLBACK(src, PROC_REF(clear_emergency)), 5 MINUTES)
		SStgui.update_uis(src)
		return TRUE

					//err... hacking code, which has no reason for existing... but anyway... it was once supposed to unlock priority 3 messanging on that console (EXTREME priority...), but the code for that was removed.
/obj/machinery/requests_console/attackby(obj/item/O as obj, mob/user as mob)
	/*
	if (istype(O, /obj/item/crowbar))
		if(open)
			open = 0
			icon_state="req_comp0"
		else
			open = 1
			if(hackState == 0)
				icon_state="req_comp_open"
			else if(hackState == 1)
				icon_state="req_comp_rewired"
	if (isScrewdriver(O))
		if(open)
			if(hackState == 0)
				hackState = 1
				icon_state="req_comp_rewired"
			else if(hackState == 1)
				hackState = 0
				icon_state="req_comp_open"
		else
			to_chat(user, "You can't do much with that.") */
	if (istype(O, /obj/item/card/id))
		if(inoperable(MAINT)) return
		if(screen == RCS_MESSAUTH)
			var/obj/item/card/id/T = O
			msgVerified = text(FONT_COLORED("green","<b>Verified by [T.registered_name] ([T.assignment])</b>"))
			SStgui.update_uis(src)
		if(screen == RCS_ANNOUNCE)
			var/obj/item/card/id/ID = O
			if (ACCESS_RC_ANNOUNCE in ID.GetAccess())
				announceAuth = 1
				announcement.announcer = ID.assignment ? "[ID.assignment] [ID.registered_name]" : ID.registered_name
			else
				reset_message()
				to_chat(user, SPAN_WARNING("You are not authorized to send announcements."))
			SStgui.update_uis(src)
	if (istype(O, /obj/item/stamp))
		if(inoperable(MAINT)) return
		if(screen == RCS_MESSAUTH)
			var/obj/item/stamp/T = O
			msgStamped = text(FONT_COLORED("blue","<b>Stamped with the [T.name]</b>"))
			SStgui.update_uis(src)
	return

/obj/machinery/requests_console/proc/reset_message(mainmenu = 0)
	message = ""
	recipient = ""
	priority = 0
	msgVerified = ""
	msgStamped = ""
	announceAuth = 0
	announcement.announcer = ""
	if(mainmenu)
		screen = RCS_MAINMENU

/obj/machinery/requests_console/proc/clear_emergency()
	emergency = null
	SStgui.update_uis(src)

/obj/machinery/requests_console/proc/ui_update()
	SStgui.update_uis(src)

// ---------------------------------------------------------------------------
// Request Emergency Temporary Access (RETA)
// ---------------------------------------------------------------------------

GLOBAL_LIST_EMPTY(reta_cooldown)
GLOBAL_LIST_EMPTY(reta_recent_calls)
GLOBAL_LIST_EMPTY(reta_active_grants)
GLOBAL_LIST_EMPTY(reta_consoles_by_origin)
GLOBAL_LIST_EMPTY(reta_active_cards)

GLOBAL_LIST_INIT(reta_dept_grants, list(
	"Medical" = list(ACCESS_MEDICAL, ACCESS_SURGERY, ACCESS_MORGUE, ACCESS_CHEMISTRY, ACCESS_MEDICAL_LVL1),
	"Security" = list(ACCESS_SECURITY, ACCESS_BRIG, ACCESS_SEC_DOORS, ACCESS_SECURITY_LVL1),
	"Engineering" = list(ACCESS_ENGINE, ACCESS_ENGINE_EQUIP, ACCESS_ATMOSPHERICS, ACCESS_ENGINEERING_LVL1),
	"Science" = list(ACCESS_RESEARCH, ACCESS_SCIENCE_LVL1),
	"Service" = list(ACCESS_KITCHEN, ACCESS_BAR, ACCESS_HYDROPONICS, ACCESS_JANITOR, ACCESS_LIBRARY),
	"Cargo" = list(ACCESS_CARGO, ACCESS_MAILSORTING, ACCESS_MINING),
	"Command" = list(ACCESS_BRIDGE, ACCESS_ADMIN_LVL1)
))

GLOBAL_LIST_INIT(reta_dept_flags, list(
	"Medical" = MED,
	"Security" = SEC,
	"Engineering" = ENG,
	"Science" = SCI,
	"Service" = SRV|CIV,
	"Command" = COM,
	"Cargo" = SUP
))

/proc/log_reta(text)
	log_game("RETA: [text]")

/proc/reta_on_cooldown(origin, target)
	if(!origin || !target)
		return FALSE
	var/list/by_target = GLOB.reta_cooldown[origin]
	if(!by_target)
		return FALSE
	var/next_ok = by_target[target] || 0
	return world.time < next_ok

/proc/reta_set_cooldown(origin, target, cd_ds)
	if(!origin || !target)
		return
	if(!GLOB.reta_cooldown[origin])
		GLOB.reta_cooldown[origin] = list()
	GLOB.reta_cooldown[origin][target] = world.time + cd_ds

/proc/reta_track_call(origin, target)
	if(!origin || !target)
		return
	var/list/call_info = list("time" = world.time, "origin" = origin)
	if(!GLOB.reta_recent_calls[target])
		GLOB.reta_recent_calls[target] = list()
	GLOB.reta_recent_calls[target] += list(call_info)
	var/cutoff_time = world.time - 10 MINUTES
	for(var/list/old_call in GLOB.reta_recent_calls[target])
		if(old_call["time"] < cutoff_time)
			GLOB.reta_recent_calls[target] -= list(old_call)
	if(LAZYLEN(GLOB.reta_recent_calls[target]) >= 3)
		var/list/origins = list()
		for(var/list/call_data in GLOB.reta_recent_calls[target])
			origins |= call_data["origin"]
		if(LAZYLEN(origins) >= 3)
			message_admins("RETA: Multiple emergency scenario detected! [target] has been called by [english_list(origins)] in the last 10 minutes.")
			log_game("RETA: Multiple department emergency - [target] called by [english_list(origins)]")

/proc/reta_get_id_dept_flags(obj/item/card/id/card)
	if(!card)
		return 0
	if(card.job_access_type)
		var/datum/job/job = SSjobs.get_by_path(card.job_access_type)
		if(job)
			return job.department_flag
	if(card.rank)
		var/datum/job/job_by_title = SSjobs.get_by_title(card.rank)
		if(job_by_title)
			return job_by_title.department_flag
	return 0

/proc/reta_get_user_department(mob/user)
	if(!user?.mind?.assigned_job)
		return null
	var/datum/job/job = user.mind.assigned_job
	var/flags = job.department_flag
	if(flags & ENG)
		return "Engineering"
	if(flags & SCI)
		return "Science"
	if(flags & SUP)
		return "Cargo"
	if(flags & (SRV|CIV))
		return "Service"
	if(flags & MED)
		return "Medical"
	if(flags & SEC)
		return "Security"
	if(flags & COM)
		return "Command"
	return null

/proc/reta_get_user_department_by_name(dept_name)
	if(!dept_name)
		return null
	var/dept_lower = lowertext(dept_name)
	if(findtext(dept_lower, "engineering") || findtext(dept_lower, "engine"))
		return "Engineering"
	if(findtext(dept_lower, "science") || findtext(dept_lower, "research"))
		return "Science"
	if(findtext(dept_lower, "cargo") || findtext(dept_lower, "supply"))
		return "Cargo"
	if(findtext(dept_lower, "service") || findtext(dept_lower, "civilian"))
		return "Service"
	if(findtext(dept_lower, "medical") || findtext(dept_lower, "medbay"))
		return "Medical"
	if(findtext(dept_lower, "security") || findtext(dept_lower, "sec"))
		return "Security"
	if(findtext(dept_lower, "command") || findtext(dept_lower, "bridge") || findtext(dept_lower, "admin"))
		return "Command"
	if(findtext(dept_lower, "kitchen") || findtext(dept_lower, "bar") || findtext(dept_lower, "cafeteria") || findtext(dept_lower, "diner"))
		return "Service"
	if(findtext(dept_lower, "hydroponics") || findtext(dept_lower, "botany") || findtext(dept_lower, "janitor") || findtext(dept_lower, "chapel") || findtext(dept_lower, "library"))
		return "Service"
	if(findtext(dept_lower, "pharmacy") || findtext(dept_lower, "chemistry") || findtext(dept_lower, "chem") || findtext(dept_lower, "morgue") || findtext(dept_lower, "surgery") || findtext(dept_lower, "operating") || findtext(dept_lower, "cryo") || findtext(dept_lower, "medical"))
		return "Medical"
	if(findtext(dept_lower, "atmospherics") || findtext(dept_lower, "atmos") || findtext(dept_lower, "gravity") || findtext(dept_lower, "telecomm") || findtext(dept_lower, "tcomm"))
		return "Engineering"
	if(findtext(dept_lower, "xenobiology") || findtext(dept_lower, "xenobio") || findtext(dept_lower, "robotics") || findtext(dept_lower, "genetics") || findtext(dept_lower, "ordnance") || findtext(dept_lower, "cytology"))
		return "Science"
	if(findtext(dept_lower, "brig") || findtext(dept_lower, "holding") || findtext(dept_lower, "armory") || findtext(dept_lower, "checkpoint"))
		return "Security"
	return null

/proc/reta_find_and_grant_access(target_dept, origin_dept, duration_ds)
	. = FALSE
	var/target_flags = GLOB.reta_dept_flags[target_dept]
	if(!target_flags || !GLOB.reta_dept_grants[origin_dept])
		return FALSE
	var/granted_count = 0
	for(var/mob/living/carbon/human/human_player in GLOB.human_mob_list)
		if(!human_player.client || human_player.stat == DEAD)
			continue
		var/obj/item/card/id/id_card = human_player.GetIdCard()
		if(!id_card)
			continue
		if(!(reta_get_id_dept_flags(id_card) & target_flags))
			continue
		if(id_card.grant_reta_access(origin_dept, duration_ds))
			granted_count++
	if(granted_count > 0)
		if(!GLOB.reta_active_grants[target_dept])
			GLOB.reta_active_grants[target_dept] = list()
		GLOB.reta_active_grants[target_dept][origin_dept] = world.time + duration_ds
		addtimer(CALLBACK(GLOBAL_PROC, GLOBAL_PROC_REF(cleanup_expired_reta_grant), target_dept, origin_dept), duration_ds)
		log_reta("Granted temporary [origin_dept] access to [granted_count] [target_dept] department ID cards from a call by [origin_dept].")
		. = TRUE
	else
		log_reta("No [target_dept] personnel found who needed [origin_dept] access from a call by [origin_dept].")
	return .

/proc/cleanup_expired_reta_grant(target_dept, origin_dept)
	if(!GLOB.reta_active_grants[target_dept])
		return
	GLOB.reta_active_grants[target_dept] -= origin_dept
	if(!length(GLOB.reta_active_grants[target_dept]))
		GLOB.reta_active_grants -= target_dept
	log_reta("Cleaned up expired [origin_dept] grant for [target_dept] department")

/proc/apply_active_reta_grants_to_card(obj/item/card/id/id_card)
	if(!id_card || !LAZYLEN(GLOB.reta_active_grants))
		return
	var/card_flags = reta_get_id_dept_flags(id_card)
	if(!card_flags)
		return
	for(var/target_dept in GLOB.reta_active_grants)
		var/dept_flags = GLOB.reta_dept_flags[target_dept]
		if(!dept_flags || !(card_flags & dept_flags))
			continue
		for(var/origin_dept in GLOB.reta_active_grants[target_dept])
			var/expiry_time = GLOB.reta_active_grants[target_dept][origin_dept]
			if(world.time >= expiry_time)
				continue
			id_card.grant_reta_access(origin_dept, expiry_time - world.time)

/proc/reta_push_ui_updates(origin, target)
	var/list/consoles = GLOB.reta_consoles_by_origin[origin]
	if(!consoles)
		return
	for(var/obj/machinery/requests_console/console in consoles)
		if(!QDELETED(console))
			console.ui_update()

/obj/item/card/id
	var/list/reta_temp_access = list()
	var/list/reta_timers = list()
	var/list/reta_expiry = list()

/obj/item/card/id/proc/grant_reta_access(dept, duration_ds = RETA_DEFAULT_DURATION_DS)
	if(!GLOB.reta_dept_grants[dept])
		return FALSE
	if(reta_timers[dept] && reta_timers[dept] != -1)
		deltimer(reta_timers[dept])
		reta_timers[dept] = null
	var/list/access_flags = GLOB.reta_dept_grants[dept]
	var/list/new_access = list()
	if(!reta_temp_access[dept])
		reta_temp_access[dept] = list()
	for(var/flag in access_flags)
		if(!(flag in access))
			reta_temp_access[dept] |= flag
			access += flag
			new_access += flag
	if(!LAZYLEN(new_access))
		return FALSE
	reta_timers[dept] = addtimer(CALLBACK(src, PROC_REF(clear_reta_access_for_dept), dept), duration_ds, TIMER_UNIQUE|TIMER_OVERRIDE|TIMER_STOPPABLE)
	reta_expiry[dept] = world.time + duration_ds
	GLOB.reta_active_cards |= src
	var/mob/living/carbon/human/holder = get_id_holder()
	if(holder)
		playsound(holder, 'sounds/effects/ding2.ogg', 25, TRUE)
		holder.balloon_alert(holder, "emergency access: [dept]")
	var/list/access_names = list()
	for(var/flag in new_access)
		access_names += get_access_desc(flag)
	log_reta("Granted [dept] temporary access ([english_list(access_names)]) to ID '[registered_name || "Unknown"]' for [duration_ds/10] seconds.")
	return TRUE

/obj/item/card/id/proc/clear_reta_access_for_dept(dept)
	if(!reta_temp_access[dept] || !LAZYLEN(reta_temp_access[dept]))
		return
	var/mob/living/carbon/human/holder = get_id_holder()
	if(holder)
		holder.balloon_alert(holder, "[dept] access expired")
		to_chat(holder, SPAN_WARNING("Emergency access to [dept] has expired."))
	var/list/dept_access = reta_temp_access[dept]
	for(var/flag in dept_access)
		var/still_needed = FALSE
		for(var/other_dept in reta_temp_access)
			if(other_dept != dept && reta_temp_access[other_dept] && (flag in reta_temp_access[other_dept]))
				still_needed = TRUE
				break
		if(!still_needed)
			access -= flag
	var/list/access_names = list()
	for(var/flag in dept_access)
		access_names += get_access_desc(flag)
	log_reta("Cleared [dept] temporary access ([english_list(access_names)]) from ID '[registered_name || "Unknown"]'.")
	reta_temp_access[dept] = null
	reta_timers[dept] = null
	reta_expiry[dept] = null
	if(!has_any_reta_access())
		GLOB.reta_active_cards -= src

/obj/item/card/id/proc/clear_reta_access()
	if(!LAZYLEN(reta_temp_access))
		return
	var/mob/living/carbon/human/holder = get_id_holder()
	if(holder)
		holder.balloon_alert(holder, "emergency access expired")
		to_chat(holder, SPAN_WARNING("Emergency access has expired."))
	var/list/all_temp_access = list()
	for(var/dept in reta_temp_access)
		if(reta_temp_access[dept])
			all_temp_access |= reta_temp_access[dept]
	for(var/flag in all_temp_access)
		access -= flag
	for(var/dept in reta_timers)
		if(reta_timers[dept] && reta_timers[dept] != -1)
			deltimer(reta_timers[dept])
	reta_temp_access = list()
	reta_timers = list()
	reta_expiry = list()
	GLOB.reta_active_cards -= src

/obj/item/card/id/proc/has_any_reta_access()
	for(var/dept in reta_temp_access)
		if(reta_temp_access[dept] && LAZYLEN(reta_temp_access[dept]))
			return TRUE
	return FALSE

/obj/item/card/id/proc/has_reta_access(access_flag)
	for(var/dept in reta_temp_access)
		if(reta_temp_access[dept] && (access_flag in reta_temp_access[dept]))
			return TRUE
	return FALSE

/obj/item/card/id/proc/has_reta_access_for_dept(dept)
	return reta_temp_access[dept] && LAZYLEN(reta_temp_access[dept])

/obj/item/card/id/proc/get_reta_access()
	var/list/all_access = list()
	for(var/dept in reta_temp_access)
		if(reta_temp_access[dept])
			all_access |= reta_temp_access[dept]
	return all_access

/obj/item/card/id/proc/get_reta_access_for_dept(dept)
	var/list/dept_access = reta_temp_access[dept]
	return dept_access?.Copy() || list()

/obj/item/card/id/proc/get_reta_summary()
	var/list/summary = list()
	for(var/dept in reta_temp_access)
		if(reta_temp_access[dept] && LAZYLEN(reta_temp_access[dept]))
			var/time_left = "unknown"
			if(reta_expiry[dept])
				var/remaining = max(0, reta_expiry[dept] - world.time)
				time_left = "[remaining/10]s"
			summary += "[dept] ([LAZYLEN(reta_temp_access[dept])] access, [time_left] left)"
	return summary

/obj/item/card/id/proc/get_id_holder()
	for(var/mob/living/carbon/human/H in GLOB.human_mob_list)
		if(H.GetIdCard() == src)
			return H
	return null

/obj/item/card/id/Destroy()
	for(var/dept in reta_timers)
		if(reta_timers[dept] && reta_timers[dept] != -1)
			deltimer(reta_timers[dept])
	GLOB.reta_active_cards -= src
	return ..()

// ---------------------------------------------------------------------------
// Central request manager
// ---------------------------------------------------------------------------

GLOBAL_DATUM_INIT(requests, /datum/request_manager, new)

/datum/request
	var/id
	var/static/atomic_id = 0
	var/req_type
	var/client/owner
	var/owner_ckey
	var/owner_name
	var/message
	var/additional_information
	var/timestamp
	var/timestamp_str

/datum/request/New(atom/requestee, type, request, additional_info)
	id = ++atomic_id
	req_type = type
	message = request
	additional_information = additional_info
	timestamp = world.time
	timestamp_str = time2text(world.timeofday, "hh:mm:ss")
	if(istype(requestee, /client))
		var/client/request_client2 = requestee
		owner = request_client2
		owner_ckey = request_client2.ckey
		owner_name = key_name(request_client2, FALSE)
	else if(ismob(requestee))
		var/mob/M = requestee
		owner = M.client
		owner_ckey = M.ckey
		owner_name = key_name(M, FALSE)

/datum/request_manager
	var/list/requests = list()
	var/list/requests_by_id = list()
	var/last_request_id = 0

/datum/request_manager/Destroy(force)
	for(var/ckey in requests)
		for(var/datum/request/R in requests[ckey])
			qdel(R)
	requests = list()
	requests_by_id = list()
	return ..()

/datum/request_manager/proc/client_login(client/C)
	if(!C?.ckey || !requests[C.ckey])
		return
	for(var/datum/request/request in requests[C.ckey])
		request.owner = C

/datum/request_manager/proc/client_logout(client/C)
	if(!C?.ckey || !requests[C.ckey])
		return
	for(var/datum/request/request in requests[C.ckey])
		request.owner = null

/datum/request_manager/proc/register_request(datum/request/request)
	if(!request)
		return
	last_request_id++
	request.id = last_request_id
	var/key = request.owner_ckey || "unknown"
	if(!requests[key])
		requests[key] = list()
	requests[key] += request
	requests_by_id["[request.id]"] = request

/datum/request_manager/proc/request_for_client(atom/requestee, type, message, additional_info)
	if(!requestee)
		return null
	var/datum/request/request = new(requestee, type, message, additional_info)
	if(!request.owner_ckey)
		if(ismob(requestee))
			var/mob/request_mob = requestee
			request.owner_ckey = request_mob.ckey || "unknown"
		else if(istype(requestee, /client))
			var/client/request_client = requestee
			request.owner_ckey = request_client.ckey || "unknown"
		else
			request.owner_ckey = "unknown"
		request.owner_name = key_name(requestee, FALSE)
	register_request(request)
	return request

/datum/request_manager/proc/request_for_ckey(owner_ckey, owner_name, type, message, additional_info)
	var/datum/request/request = new /datum/request(null, type, message, additional_info)
	request.owner_ckey = owner_ckey
	request.owner_name = owner_name
	register_request(request)
	return request

/datum/request_manager/proc/pray(atom/requestee, message, is_chaplain = FALSE)
	return request_for_client(requestee, REQUEST_PRAYER, message)

/datum/request_manager/proc/message_centcom(atom/requestee, message)
	return request_for_client(requestee, REQUEST_CENTCOM, message)

/datum/request_manager/proc/message_syndicate(atom/requestee, message)
	return request_for_client(requestee, REQUEST_SYNDICATE, message)

/datum/request_manager/proc/nuke_request(atom/requestee, message)
	return request_for_client(requestee, REQUEST_NUKE, message)

/datum/request_manager/proc/fax_request(atom/requester, message, additional_info)
	return request_for_client(requester, REQUEST_FAX, message, additional_info)

/datum/request_manager/proc/music_request(atom/requester, message)
	return request_for_client(requester, REQUEST_INTERNET_SOUND, message)

/datum/request_manager/proc/remove_request(datum/request/request)
	if(!request)
		return
	requests_by_id.Remove("[request.id]")
	var/request_key = request.owner_ckey || "unknown"
	var/list/bucket = requests[request_key]
	if(bucket)
		bucket -= request
		if(!length(bucket))
			requests.Remove(request_key)
	qdel(request)

/datum/request_manager/tgui_state(mob/user)
	return GLOB.admin_tgui_state

/datum/request_manager/tgui_interact(mob/user, datum/tgui/ui)
	ui = SStgui.try_update_ui(user, src, ui)
	if(!ui)
		ui = new(user, src, "RequestManager", "Request Manager", 575, 600)
		ui.open()

/datum/request_manager/tgui_data(mob/user)
	var/list/data = list()
	var/list/entries = list()
	for(var/ckey in requests)
		for(var/datum/request/request in requests[ckey])
			entries += list(list(
				"id" = request.id,
				"req_type" = request.req_type,
				"owner" = request.owner ? "[request.owner]" : null,
				"owner_ckey" = request.owner_ckey,
				"owner_name" = request.owner_name,
				"message" = request.message,
				"timestamp" = request.timestamp,
				"timestamp_str" = request.timestamp_str
			))
	data["requests"] = entries
	data["fax_autoprinting"] = FALSE
	return data

/datum/request_manager/tgui_act(action, list/params, datum/tgui/ui, datum/tgui_state/state)
	if(..())
		return TRUE
	var/mob/admin = ui?.user || usr
	var/client/admin_client = admin?.client
	if(!admin_client || !check_rights(R_ADMIN, FALSE, admin))
		return TRUE
	if(action == "toggleprint")
		return TRUE
	var/id = params["id"] != null ? text2num(params["id"]) : null
	if(!id)
		return TRUE
	var/datum/request/request = requests_by_id["[id]"]
	if(!request)
		return TRUE
	switch(action)
		if("pp")
			if(request.owner?.mob && admin_client.holder)
				admin_client.holder.show_player_panel(request.owner.mob)
			return TRUE
		if("vv")
			if(request.owner?.mob)
				admin_client.debug_variables(request.owner.mob)
			return TRUE
		if("smite")
			if(request.owner?.mob && isliving(request.owner.mob))
				admin_client.smite(request.owner.mob)
			return TRUE
		if("rply")
			if(request.owner)
				admin_client.cmd_admin_pm(request.owner)
			return TRUE
		if("show")
			if(request.req_type == REQUEST_FAX && request.additional_information)
				var/obj/item/paper/paper = request.additional_information["paper"]
				if(istype(paper))
					show_fax_admin(paper, admin)
			return TRUE
		if("delete")
			remove_request(request)
			return TRUE
	return TRUE
