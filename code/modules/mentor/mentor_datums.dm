/proc/mentor_normalize_ckey(value)
	if(!value)
		return ""
	return ckey("[value]")

/proc/mentor_timestamp()
	return time2text(world.realtime, "YYYY-MM-DD hh:mm:ss")

/proc/parse_mentor_rank(value)
	if(isnum(value))
		return clamp(round(value), MENTOR_RANK_TRIAL, MENTOR_RANK_HEAD)
	var/key = ckey("[value]")
	switch(key)
		if("trial", "trialmentor")
			return MENTOR_RANK_TRIAL
		if("mentor")
			return MENTOR_RANK_MENTOR
		if("senior", "seniormentor")
			return MENTOR_RANK_SENIOR
		if("head", "headmentor")
			return MENTOR_RANK_HEAD
	var/num = text2num("[value]")
	if(isnum(num))
		return clamp(round(num), MENTOR_RANK_TRIAL, MENTOR_RANK_HEAD)
	return MENTOR_RANK_NONE

/proc/mentor_rank_label(rank)
	switch(rank)
		if(MENTOR_RANK_TRIAL)
			return "Trial Mentor"
		if(MENTOR_RANK_MENTOR)
			return "Mentor"
		if(MENTOR_RANK_SENIOR)
			return "Senior Mentor"
		if(MENTOR_RANK_HEAD)
			return "Head Mentor"
	return "None"

/proc/mentor_permissions_for_rank(rank)
	switch(rank)
		if(MENTOR_RANK_TRIAL)
			return MENTOR_PERM_MHELP|MENTOR_PERM_MSAY|MENTOR_PERM_PANEL|MENTOR_PERM_VIEW_OWN_NOTES
		if(MENTOR_RANK_MENTOR)
			return MENTOR_PERM_MHELP|MENTOR_PERM_MSAY|MENTOR_PERM_PANEL|MENTOR_PERM_VIEW_OWN_NOTES|MENTOR_PERM_VIEW_ROSTER
		if(MENTOR_RANK_SENIOR)
			return MENTOR_PERM_MHELP|MENTOR_PERM_MSAY|MENTOR_PERM_PANEL|MENTOR_PERM_VIEW_OWN_NOTES|MENTOR_PERM_VIEW_ROSTER|MENTOR_PERM_VIEW_NOTES|MENTOR_PERM_ADD_NOTES|MENTOR_PERM_VIEW_AUDIT|MENTOR_PERM_REVIEW_TRIAL|MENTOR_PERM_EDIT_MEMO
		if(MENTOR_RANK_HEAD)
			return MENTOR_PERM_MHELP|MENTOR_PERM_MSAY|MENTOR_PERM_PANEL|MENTOR_PERM_VIEW_OWN_NOTES|MENTOR_PERM_VIEW_ROSTER|MENTOR_PERM_VIEW_NOTES|MENTOR_PERM_ADD_NOTES|MENTOR_PERM_VIEW_AUDIT|MENTOR_PERM_REVIEW_TRIAL|MENTOR_PERM_MANAGE_ROSTER|MENTOR_PERM_MANAGE_MUTE|MENTOR_PERM_EDIT_MEMO|MENTOR_PERM_FULL_AUDIT
	return 0

/datum/mentor_record
	var/ckey = ""
	var/rank = MENTOR_RANK_TRIAL
	var/active = TRUE
	var/added_by = ""
	var/added_at = 0
	var/promoted_at = 0
	var/trial_started_at = 0
	var/last_active_at = 0
	var/time_online = 0
	var/rounds_active = 0
	var/requests_handled = 0
	var/replies_sent = 0
	var/trial_flagged_ready = FALSE
	var/list/notes = list()

/datum/mentor_record/New(new_ckey, new_rank = MENTOR_RANK_TRIAL)
	ckey = mentor_normalize_ckey(new_ckey)
	rank = parse_mentor_rank(new_rank)
	if(!rank)
		rank = MENTOR_RANK_TRIAL
	added_at = world.realtime
	promoted_at = world.realtime
	trial_started_at = world.realtime

/datum/mentor_record/proc/get_rank_label()
	return mentor_rank_label(rank)

/datum/mentor_record/proc/get_trial_days()
	if(!trial_started_at)
		return 0
	return max(0, (world.realtime - trial_started_at) / (1 DAYS))

/datum/mentor_record/proc/is_trial_eligible()
	if(rank != MENTOR_RANK_TRIAL || !active)
		return FALSE
	return get_trial_days() >= MENTOR_TRIAL_REQUIRED_DAYS && requests_handled >= MENTOR_TRIAL_REQUIRED_INTERACTIONS

/datum/mentor_record/proc/get_trial_status_text()
	if(rank != MENTOR_RANK_TRIAL)
		return "Not in trial"
	var/days = round(get_trial_days(), 0.1)
	var/status = "[days]/[MENTOR_TRIAL_REQUIRED_DAYS] days, [requests_handled]/[MENTOR_TRIAL_REQUIRED_INTERACTIONS] interactions"
	if(trial_flagged_ready)
		status += " (flagged ready)"
	else if(is_trial_eligible())
		status += " (eligible for review)"
	return status

/datum/mentor_record/proc/add_note(actor_ckey, text)
	if(!text)
		return FALSE
	notes += list(list(
		"author" = actor_ckey,
		"text" = text,
		"time" = mentor_timestamp(),
	))
	return TRUE

/datum/mentor_record/proc/save_data()
	return list(
		"rank" = rank,
		"active" = active,
		"added_by" = added_by,
		"added_at" = added_at,
		"promoted_at" = promoted_at,
		"trial_started_at" = trial_started_at,
		"last_active_at" = last_active_at,
		"time_online" = time_online,
		"rounds_active" = rounds_active,
		"requests_handled" = requests_handled,
		"replies_sent" = replies_sent,
		"trial_flagged_ready" = trial_flagged_ready,
		"notes" = notes,
	)

/datum/mentor_record/proc/load_from(list/raw)
	if(!islist(raw))
		return
	rank = parse_mentor_rank(raw["rank"])
	if(!rank)
		rank = MENTOR_RANK_TRIAL
	active = raw["active"] ? TRUE : FALSE
	added_by = raw["added_by"] || ""
	added_at = isnum(raw["added_at"]) ? raw["added_at"] : 0
	promoted_at = isnum(raw["promoted_at"]) ? raw["promoted_at"] : 0
	trial_started_at = isnum(raw["trial_started_at"]) ? raw["trial_started_at"] : 0
	last_active_at = isnum(raw["last_active_at"]) ? raw["last_active_at"] : 0
	time_online = isnum(raw["time_online"]) ? raw["time_online"] : 0
	rounds_active = isnum(raw["rounds_active"]) ? raw["rounds_active"] : 0
	requests_handled = isnum(raw["requests_handled"]) ? raw["requests_handled"] : 0
	replies_sent = isnum(raw["replies_sent"]) ? raw["replies_sent"] : 0
	trial_flagged_ready = raw["trial_flagged_ready"] ? TRUE : FALSE
	var/list/raw_notes = raw["notes"]
	notes = list()
	if(islist(raw_notes))
		for(var/list/note in raw_notes)
			if(!islist(note))
				continue
			notes += list(list(
				"author" = note["author"] || "",
				"text" = note["text"] || "",
				"time" = note["time"] || "",
			))

/datum/mentor_record/proc/get_ui_data(include_notes = FALSE)
	var/list/out = list(
		"ckey" = ckey,
		"rank" = rank,
		"rank_label" = get_rank_label(),
		"active" = active,
		"added_by" = added_by,
		"added_at" = added_at ? time2text(added_at, "YYYY-MM-DD hh:mm") : "Unknown",
		"promoted_at" = promoted_at ? time2text(promoted_at, "YYYY-MM-DD hh:mm") : "Never",
		"trial_started_at" = trial_started_at ? time2text(trial_started_at, "YYYY-MM-DD hh:mm") : "Unknown",
		"trial_days" = round(get_trial_days(), 0.1),
		"trial_eligible" = is_trial_eligible(),
		"trial_flagged_ready" = trial_flagged_ready,
		"trial_status" = get_trial_status_text(),
		"last_active_at" = last_active_at ? time2text(last_active_at, "YYYY-MM-DD hh:mm") : "Never",
		"time_online_hours" = round(time_online / (1 HOURS), 0.1),
		"rounds_active" = rounds_active,
		"requests_handled" = requests_handled,
		"replies_sent" = replies_sent,
		"notes" = include_notes ? notes : list(),
	)
	return out

/datum/mentor_request
	var/id
	var/owner_ckey = ""
	var/owner_name = ""
	var/status = "open"
	var/claimed_by = null
	var/opened_at = 0
	var/last_activity = 0
	var/list/messages = list()
	var/list/responders = list()

/datum/mentor_request/New(new_id, new_owner_ckey, new_owner_name, message)
	id = new_id
	owner_ckey = mentor_normalize_ckey(new_owner_ckey)
	owner_name = new_owner_name || owner_ckey
	opened_at = world.realtime
	last_activity = world.realtime
	add_message(owner_ckey, message, FALSE)

/datum/mentor_request/proc/add_message(sender_ckey, text, from_mentor = FALSE)
	if(!text)
		return
	last_activity = world.realtime
	messages += list(list(
		"from" = mentor_normalize_ckey(sender_ckey),
		"text" = text,
		"time" = mentor_timestamp(),
		"mentor" = from_mentor ? TRUE : FALSE,
	))

/datum/mentor_request/proc/get_ui_data()
	var/list/out_messages = list()
	for(var/list/message in messages)
		if(!islist(message))
			continue
		out_messages += list(list(
			"from" = message["from"] || "Unknown",
			"text" = message["text"] || "",
			"time" = message["time"] || "",
			"mentor" = message["mentor"] ? TRUE : FALSE,
		))
	return list(
		"id" = id,
		"owner_ckey" = owner_ckey,
		"owner_name" = owner_name,
		"status" = status,
		"claimed_by" = claimed_by,
		"opened_at" = opened_at ? time2text(opened_at, "YYYY-MM-DD hh:mm") : "Unknown",
		"last_activity" = last_activity ? time2text(last_activity, "YYYY-MM-DD hh:mm") : "Unknown",
		"messages" = out_messages,
	)
