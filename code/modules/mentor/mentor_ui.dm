GLOBAL_DATUM_INIT(mentor_tgui_state, /datum/tgui_state/mentor_state, new)

/datum/tgui_state/mentor_state/can_use_tgui_topic(src_object, mob/user)
	if(user.client && (is_mentor(user.client) || check_rights(R_ADMIN, FALSE, user.client)))
		return UI_INTERACTIVE
	return UI_CLOSE

/datum/controller/subsystem/mentor/tgui_state(mob/user)
	return GLOB.mentor_tgui_state

/datum/controller/subsystem/mentor/tgui_interact(mob/user, datum/tgui/ui)
	if(!user || !user.client)
		return
	if(!is_mentor(user.client) && !check_rights(R_ADMIN, FALSE, user.client))
		return
	ui = SStgui.try_update_ui(user, src, ui)
	if(!ui)
		ui = new(user, src, "MentorPanel", "Mentor Program")
		ui.open()

/datum/controller/subsystem/mentor/tgui_data(mob/user)
	var/list/data = list()
	var/client/C = user ? user.client : null
	if(!C)
		return data
	var/rank = get_mentor_rank(C)
	var/list/own = null
	var/datum/mentor_record/own_record = get_record(C.ckey)
	if(own_record)
		own = own_record.get_ui_data(TRUE)
		own["online"] = TRUE
	data["myCkey"] = C.ckey
	data["rank"] = rank
	data["rankLabel"] = rank > MENTOR_RANK_NONE ? mentor_rank_label(rank) : (check_rights(R_ADMIN, FALSE, C) ? "Admin Override" : "None")
	data["isMentor"] = is_mentor(C)
	data["isAdmin"] = check_rights(R_ADMIN, FALSE, C)
	data["own"] = own
	data["trialDaysRequired"] = MENTOR_TRIAL_REQUIRED_DAYS
	data["trialInteractionsRequired"] = MENTOR_TRIAL_REQUIRED_INTERACTIONS
	data["canViewRoster"] = has_mentor_perm(C, MENTOR_PERM_VIEW_ROSTER)
	data["canViewNotes"] = has_mentor_perm(C, MENTOR_PERM_VIEW_NOTES)
	data["canAddNotes"] = has_mentor_perm(C, MENTOR_PERM_ADD_NOTES)
	data["canViewAudit"] = has_mentor_perm(C, MENTOR_PERM_VIEW_AUDIT)
	data["canFullAudit"] = has_mentor_perm(C, MENTOR_PERM_FULL_AUDIT)
	data["canReviewTrial"] = has_mentor_perm(C, MENTOR_PERM_REVIEW_TRIAL)
	data["canManageRoster"] = has_mentor_perm(C, MENTOR_PERM_MANAGE_ROSTER)
	data["canManageMute"] = has_mentor_perm(C, MENTOR_PERM_MANAGE_MUTE)
	data["canEditMemo"] = has_mentor_perm(C, MENTOR_PERM_EDIT_MEMO)
	var/list/online = list()
	for(var/client/M in get_online_mentors())
		if(!M)
			continue
		online += list(list(
			"ckey" = M.ckey,
			"rankLabel" = mentor_rank_label(get_mentor_rank(M)),
			"name" = M.mob ? M.mob.real_name || M.mob.name : M.key,
		))
	data["onlineMentors"] = online
	var/list/requests = list()
	for(var/datum/mentor_request/R in active_requests)
		if(R)
			requests += list(R.get_ui_data())
	data["requests"] = requests
	var/list/roster = list()
	if(data["canViewRoster"])
		for(var/record_key in mentor_records)
			var/datum/mentor_record/R = mentor_records[record_key]
			if(!R || !R.active)
				continue
			var/include_notes = data["canViewNotes"] || (record_key == C.ckey)
			var/list/entry = R.get_ui_data(include_notes)
			entry["online"] = GLOB.ckey_directory[record_key] ? TRUE : FALSE
			roster += list(entry)
	data["roster"] = roster
	var/list/audit = list()
	if(data["canViewAudit"])
		var/limit = data["canFullAudit"] ? length(mentor_audit) : min(length(mentor_audit), 100)
		for(var/i = length(mentor_audit); i > max(0, length(mentor_audit) - limit); i--)
			var/list/entry = mentor_audit[i]
			if(islist(entry))
				audit += list(entry)
	data["audit"] = audit
	data["memos"] = get_memo_entries()
	return data

/datum/controller/subsystem/mentor/tgui_act(action, list/params, datum/tgui/ui, datum/tgui_state/state)
	if(..())
		return TRUE
	var/client/C = usr ? usr.client : null
	if(!C)
		return TRUE
	if(!is_mentor(C) && !check_rights(R_ADMIN, FALSE, C))
		return TRUE
	switch(action)
		if("refresh")
			update_mentor_ui()
			return TRUE
		if("claim_request")
			var/request_id = round(get_num_param(params, "id", 0))
			if(claim_request(request_id, C.ckey))
				log_mentor("Mentor request #[request_id] claimed by [C.ckey].")
				update_mentor_ui()
			return TRUE
		if("reply_request")
			var/request_id = round(get_num_param(params, "id", 0))
			var/datum/mentor_request/R = get_request_by_id(request_id)
			if(!R || R.status == "closed")
				return TRUE
			var/client/target = GLOB.ckey_directory[R.owner_ckey]
			if(!target || !target.mob)
				to_chat(usr, SPAN_WARNING("[R.owner_name] is no longer connected."))
				return TRUE
			var/text = tgui_input_text(usr, "Reply to [R.owner_name]:", "Mentor Reply", "", MAX_MESSAGE_LEN)
			if(!text)
				return TRUE
			claim_request(request_id, C.ckey)
			C.mentorpm(target, text)
			update_mentor_ui()
			return TRUE
		if("close_request")
			var/request_id = round(get_num_param(params, "id", 0))
			if(close_request(request_id, C.ckey))
				log_mentor("Mentor request #[request_id] closed by [C.ckey].")
			return TRUE
		if("add_mentor")
			if(!has_mentor_perm(C, MENTOR_PERM_MANAGE_ROSTER))
				return TRUE
			var/target_ckey = params["ckey"]
			var/rank = params["rank"]
			var/datum/mentor_record/R = add_mentor(target_ckey, rank, C.ckey)
			if(R)
				to_chat(usr, SPAN_NOTICE("Added [R.ckey] as [R.get_rank_label()]."))
			else
				to_chat(usr, SPAN_WARNING("Unable to add that mentor (invalid ckey, invalid rank, or already active)."))
			update_mentor_ui()
			return TRUE
		if("set_rank")
			if(!has_mentor_perm(C, MENTOR_PERM_MANAGE_ROSTER))
				return TRUE
			var/target_ckey = params["ckey"]
			var/rank = params["rank"]
			if(set_mentor_rank(target_ckey, rank, C.ckey))
				to_chat(usr, SPAN_NOTICE("Updated [target_ckey] to [mentor_rank_label(parse_mentor_rank(rank))]."))
			else
				to_chat(usr, SPAN_WARNING("Unable to change that rank (missing record or last Head Mentor protection)."))
			update_mentor_ui()
			return TRUE
		if("remove_mentor")
			if(!has_mentor_perm(C, MENTOR_PERM_MANAGE_ROSTER))
				return TRUE
			var/target_ckey = params["ckey"]
			if(tgui_alert(usr, "Remove [target_ckey] from the mentor roster?", "Mentor Roster", list("Remove", "Cancel")) != "Remove")
				return TRUE
			if(remove_mentor(target_ckey, C.ckey))
				to_chat(usr, SPAN_NOTICE("Removed [target_ckey] from the mentor roster."))
			else
				to_chat(usr, SPAN_WARNING("Unable to remove that mentor (missing record or last Head Mentor protection)."))
			update_mentor_ui()
			return TRUE
		if("add_note")
			if(!has_mentor_perm(C, MENTOR_PERM_ADD_NOTES))
				return TRUE
			var/target_ckey = params["ckey"]
			var/text = tgui_input_text(usr, "Mentor note for [target_ckey]:", "Mentor Note", "", 500)
			if(!text)
				return TRUE
			if(add_mentor_note(target_ckey, C.ckey, text))
				to_chat(usr, SPAN_NOTICE("Note added for [target_ckey]."))
			update_mentor_ui()
			return TRUE
		if("toggle_trial_flag")
			if(!has_mentor_perm(C, MENTOR_PERM_REVIEW_TRIAL))
				return TRUE
			var/target_ckey = params["ckey"]
			if(toggle_trial_flag(target_ckey, C.ckey))
				to_chat(usr, SPAN_NOTICE("Trial review flag toggled for [target_ckey]."))
			update_mentor_ui()
			return TRUE
		if("toggle_mute")
			if(!has_mentor_perm(C, MENTOR_PERM_MANAGE_MUTE))
				return TRUE
			var/target_ckey = params["ckey"]
			var/muted = toggle_member_mute(target_ckey, C.ckey)
			if(isnull(muted))
				to_chat(usr, SPAN_WARNING("Target must be online to toggle mentorhelp mute."))
			else
				to_chat(usr, SPAN_NOTICE("[target_ckey] is now [muted ? "muted" : "unmuted"] from mentorhelp."))
			update_mentor_ui()
			return TRUE
		if("write_memo")
			if(!has_mentor_perm(C, MENTOR_PERM_EDIT_MEMO))
				return TRUE
			var/text = tgui_input_text(usr, "Write mentor memo (blank deletes yours):", "Mentor Memo", "", 1000)
			if(isnull(text))
				return TRUE
			if(write_memo(C, text))
				to_chat(usr, SPAN_NOTICE("Mentor memo updated."))
			update_mentor_ui()
			return TRUE
		if("delete_memo")
			if(!has_mentor_perm(C, MENTOR_PERM_EDIT_MEMO))
				return TRUE
			var/memo_ckey = params["ckey"]
			if(delete_memo(memo_ckey))
				audit(C.ckey, "deleted mentor memo", memo_ckey, "")
				to_chat(usr, SPAN_NOTICE("Removed memo created by [memo_ckey]."))
				save_all()
			update_mentor_ui()
			return TRUE
	return FALSE

/datum/controller/subsystem/mentor/proc/get_num_param(list/params, key, default_value = 0)
	var/value = params[key]
	if(isnull(value))
		return default_value
	if(isnum(value))
		return value
	var/parsed = text2num("[value]")
	return isnull(parsed) ? default_value : parsed

/client/proc/mentor_panel()
	set name = "Mentor Panel"
	set category = "Staff Help"
	set desc = "Open the mentor program roster and help panel."
	if(!check_rights(R_ADMIN, FALSE, src) && !is_mentor(src))
		return
	if(!SSmentor)
		to_chat(src, SPAN_WARNING("Mentor subsystem is unavailable."))
		return
	SSmentor.tgui_interact(mob)

GLOBAL_DATUM_INIT(mentor_help_tgui_state, /datum/tgui_state/mentor_help_state, new)

/datum/tgui_state/mentor_help_state/can_use_tgui_topic(src_object, mob/user)
	if(user.client)
		return UI_INTERACTIVE
	return UI_CLOSE

/client/var/datum/mentor_help_panel/mentor_help_panel

/datum/mentor_help_panel/tgui_state(mob/user)
	return GLOB.mentor_help_tgui_state

/datum/mentor_help_panel/tgui_interact(mob/user, datum/tgui/ui)
	if(!user || !user.client)
		return
	ui = SStgui.try_update_ui(user, src, ui)
	if(!ui)
		ui = new(user, src, "MentorHelp", "Mentor Help")
		ui.open()

/datum/mentor_help_panel/tgui_data(mob/user)
	var/list/data = list()
	var/client/C = user ? user.client : null
	if(!C)
		return data
	data["muted"] = (C.prefs && (C.prefs.muted & MUTE_MENTOR)) ? TRUE : FALSE
	var/list/requests = list()
	if(SSmentor)
		for(var/datum/mentor_request/R in SSmentor.get_requests_for_owner(C.ckey))
			if(R)
				requests += list(R.get_ui_data())
	data["requests"] = requests
	return data

/datum/mentor_help_panel/tgui_act(action, list/params, datum/tgui/ui, datum/tgui_state/state)
	if(..())
		return TRUE
	var/client/C = usr ? usr.client : null
	if(!C)
		return TRUE
	switch(action)
		if("refresh")
			SStgui.update_uis(src)
			return TRUE
		if("send_message")
			if(C.prefs && (C.prefs.muted & MUTE_MENTOR))
				to_chat(usr, SPAN_WARNING("You are unable to mentorhelp (muted)."))
				return TRUE
			var/text = tgui_input_text(usr, "Message to mentors:", "Mentor Help", "", MAX_MESSAGE_LEN)
			if(!text)
				return TRUE
			C.mentorhelp(text)
			SStgui.update_uis(src)
			return TRUE
		if("reply_request")
			if(C.prefs && (C.prefs.muted & MUTE_MENTOR))
				to_chat(usr, SPAN_WARNING("You are unable to mentorhelp (muted)."))
				return TRUE
			var/request_id = text2num("[params["id"]]")
			if(isnull(request_id))
				return TRUE
			var/datum/mentor_request/R = null
			if(SSmentor)
				for(var/datum/mentor_request/candidate in SSmentor.active_requests)
					if(candidate && candidate.id == request_id && candidate.owner_ckey == mentor_normalize_ckey(C.ckey))
						R = candidate
						break
			if(!R || R.status == "closed")
				return TRUE
			var/text = tgui_input_text(usr, "Reply to mentors on request #[R.id]:", "Mentor Help", "", MAX_MESSAGE_LEN)
			if(!text)
				return TRUE
			C.mentorhelp(text)
			SStgui.update_uis(src)
			return TRUE
	return FALSE

/client/verb/mentor_help_inbox()
	set name = "Mentor Help Inbox"
	set category = "Staff Help"
	set desc = "View your mentor help requests and responses."
	if(!mob)
		return
	if(!mentor_help_panel || QDELETED(mentor_help_panel))
		mentor_help_panel = new()
	mentor_help_panel.tgui_interact(mob)
