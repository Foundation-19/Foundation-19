/**
 *
 *	This file handles custom TGS bot commands.
 *
 */

/// Displays the player count and related information about the round.
/datum/tgs_chat_command/check
	name = "check"
	help_text = "Displays information about the current round."
	admin_only = FALSE

/datum/tgs_chat_command/check/Run(datum/tgs_chat_user/sender, params)
	var/active_players = GLOB.clients.len
	for(var/client/C in GLOB.clients)
		if(C.is_afk())
			active_players -= 1
	var/check = "Current Players: [GLOB.clients.len], Active Players: [active_players]. "
	check += "\nGamemode: [SSticker.master_mode], Round Time: [DisplayTimeText(world.time - SSticker.round_start_time)]."
	return new /datum/tgs_message_content(check)

/// Displays player count, REAL gamemode and ckeys of admins online.
/datum/tgs_chat_command/status
	name = "status"
	help_text = "Displays extensive information about the current round, including actual gamemode and admins online."
	admin_only = TRUE

/datum/tgs_chat_command/status/Run(datum/tgs_chat_user/sender, params)
	var/active_players = GLOB.clients.len
	for(var/client/C in GLOB.clients)
		if(C.is_afk())
			active_players -= 1
	var/status = "Current Players: [GLOB.clients.len], Active Players: [active_players]."
	var/adminwho
	for(var/client/C in GLOB.admins) // Copy-paste from functions.dm
		if(!adminwho)
			adminwho = "[C]"
		else
			adminwho += ", [C]"

		if(C.is_afk())
			adminwho += "(AFK - [C.inactivity2text()])"
	if(!adminwho) //If empty
		adminwho = "None"
	status += "\nAdmins Online: [adminwho]."
	var/gamemode
	if(!SSticker.mode) // That'd mean round didn't start yet, usually.
		gamemode = "[SSticker.master_mode] (Lobby)"
	else
		gamemode = SSticker.mode.name
	status += "\nGamemode: [gamemode]. Round Time: [DisplayTimeText(world.time - SSticker.round_start_time)]."
	return new /datum/tgs_message_content(status)

/// Displays the crew manifest, grouped by department.
/datum/tgs_chat_command/manifest
	name = "manifest"
	help_text = "Displays the crew manifest, grouped by department."
	admin_only = FALSE

/datum/tgs_chat_command/manifest/Run(datum/tgs_chat_user/sender, params)
	if(!GLOB.all_crew_records.len && !SSmobs.mob_list.len)
		return new /datum/tgs_message_content("The crew manifest is empty.")

	var/list/departments = list(
		"Heads of Staff" = COM,
		"Command Support" = SPT,
		"Research" = SCI,
		"Security" = SEC,
		"Medical" = MED,
		"Engineering" = ENG,
		"Supply" = SUP,
		"Exploration" = EXP,
		"Service" = SRV,
		"Civilian" = CIV,
		"Miscellaneous" = MSC
	)

	// department name -> list of "Name - Job" strings
	var/list/grouped = list()
	for(var/department in departments)
		grouped[department] = list()

	var/list/silicons = list()
	for(var/datum/computer_file/report/crew_record/CR in GLOB.all_crew_records)
		var/name = CR.get_formal_name()
		if(!name)
			name = CR.get_name()
		var/rank = CR.get_job()
		var/datum/job/job = SSjobs.get_by_title(rank)
		var/placed = FALSE
		if(job)
			for(var/department in departments)
				if(job.department_flag & departments[department])
					grouped[department] += "[name] - [rank]"
					placed = TRUE
					break
		if(!placed)
			grouped["Miscellaneous"] += "[name] - [rank]"

	for(var/mob/living/silicon/ai/ai in SSmobs.mob_list)
		silicons += "[ai.name] - Artificially Intelligent Construct"

	for(var/mob/living/silicon/robot/robot in SSmobs.mob_list)
		if(robot.module && robot.module.hide_on_manifest)
			continue
		silicons += "[robot.name] - [robot.modtype] [robot.braintype]"

	var/total = 0
	for(var/department in grouped)
		total += length(grouped[department])
	total += length(silicons)

	if(!total)
		return new /datum/tgs_message_content("The crew manifest is empty.")

	var/message = "**Crew Manifest** ([total] crew)"
	for(var/department in grouped)
		var/list/members = grouped[department]
		if(!length(members))
			continue
		message += "\n\n__**[department]**__ ([length(members)])"
		for(var/entry in members)
			message += "\n* [entry]"

	if(length(silicons))
		message += "\n\n__**Silicon**__ ([length(silicons)])"
		for(var/entry in silicons)
			message += "\n* [entry]"

	if(length(message) > 1900) // Keep within Discord's hard message cap with headroom
		message = copytext(message, 1, 1900) + "\n\n...(manifest truncated)"

	return new /datum/tgs_message_content(message)
