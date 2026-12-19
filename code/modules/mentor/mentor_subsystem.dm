#define MENTOR_ROSTER_FILE "data/mentor_roster.json"
#define MENTOR_AUDIT_FILE "data/mentor_audit.json"
#define MENTOR_MAX_AUDIT_ENTRIES 500

SUBSYSTEM_DEF(mentor)
	name = "Mentor Program"
	wait = 60 SECONDS
	flags = SS_BACKGROUND

	var/list/datum/mentor_record/mentor_records = list()
	var/list/datum/mentor_request/active_requests = list()
	var/list/datum/mentor_request/closed_requests = list()
	var/list/mentor_audit = list()
	var/next_request_id = 1
	var/last_autosave = 0
	var/autosave_interval = 5 MINUTES
	var/dirty = FALSE

/datum/controller/subsystem/mentor/Initialize()
	load_roster()
	load_audit()
	if(SSticker)
		SSticker.OnRoundstart(CALLBACK(src, PROC_REF(on_roundstart)))
	log_game("Mentor Program: initialized with [length(mentor_records)] roster entries.")
	return ..()

/datum/controller/subsystem/mentor/Shutdown()
	if(dirty)
		save_all()
	return ..()

/datum/controller/subsystem/mentor/proc/on_roundstart()
	active_requests.Cut()
	closed_requests.Cut()
	next_request_id = 1
	for(var/record_key in mentor_records)
		var/datum/mentor_record/R = mentor_records[record_key]
		if(!R || !R.active)
			continue
		if(GLOB.ckey_directory[record_key])
			R.rounds_active++
			dirty = TRUE

/datum/controller/subsystem/mentor/fire()
	for(var/record_key in mentor_records)
		var/datum/mentor_record/R = mentor_records[record_key]
		if(!R || !R.active)
			continue
		var/client/C = GLOB.ckey_directory[record_key]
		if(C && C.mob)
			R.time_online += wait
			R.last_active_at = world.realtime
			dirty = TRUE
	if(dirty && world.time >= last_autosave + autosave_interval)
		save_all()

/datum/controller/subsystem/mentor/proc/save_all()
	last_autosave = world.time
	save_roster()
	save_audit()
	dirty = FALSE

/datum/controller/subsystem/mentor/proc/save_roster()
	var/list/records_out = list()
	for(var/record_key in mentor_records)
		var/datum/mentor_record/R = mentor_records[record_key]
		if(R)
			records_out[record_key] = R.save_data()
	var/list/out = list("version" = 1, "records" = records_out)
	var/f = file(MENTOR_ROSTER_FILE)
	fdel(f)
	f << json_encode(out)

/datum/controller/subsystem/mentor/proc/save_audit()
	var/list/out = list("version" = 1, "entries" = mentor_audit)
	var/f = file(MENTOR_AUDIT_FILE)
	fdel(f)
	f << json_encode(out)

/datum/controller/subsystem/mentor/proc/load_roster()
	mentor_records = list()
	if(!fexists(MENTOR_ROSTER_FILE))
		return
	var/json_data = file2text(MENTOR_ROSTER_FILE)
	if(!json_data || !rustg_json_is_valid(json_data))
		log_game("Mentor Program: invalid or missing roster JSON; starting empty.")
		return
	var/list/data = json_decode(json_data)
	if(!islist(data))
		return
	var/list/records = islist(data["records"]) ? data["records"] : data
	for(var/raw_key in records)
		var/list/raw = records[raw_key]
		if(!islist(raw))
			continue
		var/normalized = mentor_normalize_ckey(raw_key)
		if(!normalized)
			continue
		var/datum/mentor_record/R = new(normalized)
		R.load_from(raw)
		mentor_records[normalized] = R

/datum/controller/subsystem/mentor/proc/load_audit()
	mentor_audit = list()
	if(!fexists(MENTOR_AUDIT_FILE))
		return
	var/json_data = file2text(MENTOR_AUDIT_FILE)
	if(!json_data || !rustg_json_is_valid(json_data))
		return
	var/list/data = json_decode(json_data)
	if(!islist(data))
		return
	var/list/entries = islist(data["entries"]) ? data["entries"] : data
	if(islist(entries))
		mentor_audit = entries

/proc/get_mentor_client(target)
	if(!target)
		return null
	if(istype(target, /client))
		return target
	if(ismob(target))
		var/mob/M = target
		return M.client
	if(istext(target))
		return GLOB.ckey_directory[mentor_normalize_ckey(target)]
	return null

/proc/get_mentor_rank(target)
	var/client/C = get_mentor_client(target)
	if(!C)
		return MENTOR_RANK_NONE
	if(SSmentor)
		var/datum/mentor_record/R = SSmentor.mentor_records[mentor_normalize_ckey(C.ckey)]
		if(R && R.active)
			return R.rank
	if(C.holder && (C.holder.rights & R_MENTOR))
		var/inferred = parse_mentor_rank(C.holder.rank)
		if(inferred > MENTOR_RANK_NONE)
			return inferred
		return MENTOR_RANK_MENTOR
	return MENTOR_RANK_NONE

/proc/get_mentor_permissions(target)
	var/client/C = get_mentor_client(target)
	if(!C)
		return 0
	if(check_rights(R_ADMIN, FALSE, C))
		return mentor_permissions_for_rank(MENTOR_RANK_HEAD)
	var/rank = get_mentor_rank(C)
	if(rank <= MENTOR_RANK_NONE)
		return 0
	return mentor_permissions_for_rank(rank)

/proc/has_mentor_perm(target, perm)
	var/client/C = get_mentor_client(target)
	if(!C)
		return FALSE
	if(check_rights(R_ADMIN, FALSE, C))
		return TRUE
	var/rank = get_mentor_rank(C)
	if(rank <= MENTOR_RANK_NONE)
		return FALSE
	return (mentor_permissions_for_rank(rank) & perm) != 0

/datum/controller/subsystem/mentor/proc/get_online_mentors()
	var/list/out = list()
	for(var/client/C in GLOB.clients)
		if(C && is_mentor(C))
			out |= C
	return out

/datum/controller/subsystem/mentor/proc/get_msay_recipients()
	var/list/out = list()
	for(var/client/C in GLOB.admins)
		if(C)
			out |= C
	for(var/client/C in GLOB.clients)
		if(C && is_mentor(C))
			out |= C
	return out

/datum/controller/subsystem/mentor/proc/get_record(target_ckey, create = FALSE)
	var/normalized = mentor_normalize_ckey(target_ckey)
	if(!normalized)
		return null
	var/datum/mentor_record/R = mentor_records[normalized]
	if(!R && create)
		R = new(normalized)
		mentor_records[normalized] = R
	return R

/datum/controller/subsystem/mentor/proc/get_active_record(target_ckey)
	var/datum/mentor_record/R = get_record(target_ckey)
	if(R && R.active)
		return R
	return null

/datum/controller/subsystem/mentor/proc/notify_mentor_target(target_ckey, message)
	var/client/C = GLOB.ckey_directory[mentor_normalize_ckey(target_ckey)]
	if(C && C.mob)
		to_chat(C.mob, SPAN_NOTICE(message))

/datum/controller/subsystem/mentor/proc/audit(actor_ckey, action, target_ckey, details = "")
	var/list/entry = list(
		"time" = mentor_timestamp(),
		"actor" = actor_ckey || "system",
		"action" = action || "unknown",
		"target" = target_ckey || "",
		"details" = details || "",
	)
	mentor_audit += list(entry)
	if(length(mentor_audit) > MENTOR_MAX_AUDIT_ENTRIES)
		mentor_audit.Cut(1, length(mentor_audit) - MENTOR_MAX_AUDIT_ENTRIES + 1)
	log_mentor("MENTOR AUDIT: [entry["actor"]] [entry["action"]] [entry["target"]] [entry["details"]]")
	dirty = TRUE

/datum/controller/subsystem/mentor/proc/sync_client_verbs(client/C)
	if(!C)
		return
	var/should_have = is_mentor(C)
	var/list/base_verbs = list(
		/client/proc/cmd_mentor_say,
		/client/proc/mentor_memo,
		/client/proc/mentor_panel,
	)
	if(should_have)
		for(var/v in base_verbs)
			if(!(v in C.verbs))
				add_verb(C, v)
	else if(!C.holder)
		for(var/v in base_verbs)
			if(v in C.verbs)
				remove_verb(C, v)

/datum/controller/subsystem/mentor/proc/on_client_login(client/C)
	if(!C)
		return
	var/datum/mentor_record/R = get_active_record(C.ckey)
	if(R)
		R.last_active_at = world.realtime
		dirty = TRUE
	sync_client_verbs(C)
	if(C.mob)
		C.init_verbs()

/datum/controller/subsystem/mentor/proc/on_client_logout(client/C)
	if(!C)
		return
	var/datum/mentor_record/R = get_active_record(C.ckey)
	if(R)
		R.last_active_at = world.realtime
		dirty = TRUE

/datum/controller/subsystem/mentor/proc/add_mentor(target_ckey, new_rank, actor_ckey)
	var/normalized = mentor_normalize_ckey(target_ckey)
	if(!normalized)
		return null
	var/rank = parse_mentor_rank(new_rank)
	if(!rank)
		return null
	var/datum/mentor_record/R = get_record(normalized)
	if(R && R.active)
		return null
	if(!R)
		R = get_record(normalized, TRUE)
	R.active = TRUE
	R.rank = rank
	R.added_by = actor_ckey || ""
	R.added_at = world.realtime
	R.promoted_at = world.realtime
	R.trial_started_at = world.realtime
	R.trial_flagged_ready = FALSE
	audit(actor_ckey, "added mentor", normalized, "[mentor_rank_label(rank)]")
	notify_mentor_target(normalized, "You have been added to the mentor roster as [mentor_rank_label(rank)].")
	var/client/C = GLOB.ckey_directory[normalized]
	if(C)
		sync_client_verbs(C)
		if(C.mob)
			C.init_verbs()
	save_all()
	return R

/datum/controller/subsystem/mentor/proc/count_active_heads(exclude_ckey = null)
	var/count = 0
	for(var/record_key in mentor_records)
		var/datum/mentor_record/R = mentor_records[record_key]
		if(!R || !R.active || R.rank != MENTOR_RANK_HEAD)
			continue
		if(exclude_ckey && record_key == exclude_ckey)
			continue
		count++
	return count

/datum/controller/subsystem/mentor/proc/set_mentor_rank(target_ckey, new_rank, actor_ckey)
	var/normalized = mentor_normalize_ckey(target_ckey)
	var/rank = parse_mentor_rank(new_rank)
	if(!normalized || !rank)
		return FALSE
	var/datum/mentor_record/R = get_active_record(normalized)
	if(!R)
		return FALSE
	if(R.rank == MENTOR_RANK_HEAD && rank != MENTOR_RANK_HEAD && count_active_heads(normalized) <= 0)
		return FALSE
	var/old_rank = R.rank
	R.rank = rank
	if(rank == MENTOR_RANK_TRIAL)
		R.trial_started_at = world.realtime
		R.trial_flagged_ready = FALSE
	else
		R.promoted_at = world.realtime
		if(old_rank == MENTOR_RANK_TRIAL)
			R.trial_flagged_ready = FALSE
	audit(actor_ckey, "changed mentor rank", normalized, "[mentor_rank_label(old_rank)] -> [mentor_rank_label(rank)]")
	notify_mentor_target(normalized, "Your mentor rank is now [mentor_rank_label(rank)].")
	var/client/C = GLOB.ckey_directory[normalized]
	if(C)
		sync_client_verbs(C)
		if(C.mob)
			C.init_verbs()
	save_all()
	return TRUE

/datum/controller/subsystem/mentor/proc/remove_mentor(target_ckey, actor_ckey)
	var/normalized = mentor_normalize_ckey(target_ckey)
	if(!normalized)
		return FALSE
	var/datum/mentor_record/R = get_active_record(normalized)
	if(!R)
		return FALSE
	if(R.rank == MENTOR_RANK_HEAD && count_active_heads(normalized) <= 0)
		return FALSE
	R.active = FALSE
	audit(actor_ckey, "removed mentor", normalized, mentor_rank_label(R.rank))
	notify_mentor_target(normalized, "You have been removed from the mentor roster.")
	var/client/C = GLOB.ckey_directory[normalized]
	if(C)
		sync_client_verbs(C)
		if(C.mob)
			C.init_verbs()
	save_all()
	return TRUE

/datum/controller/subsystem/mentor/proc/toggle_trial_flag(target_ckey, actor_ckey)
	var/normalized = mentor_normalize_ckey(target_ckey)
	var/datum/mentor_record/R = get_active_record(normalized)
	if(!R || R.rank != MENTOR_RANK_TRIAL)
		return FALSE
	R.trial_flagged_ready = !R.trial_flagged_ready
	audit(actor_ckey, "trial review flag", normalized, R.trial_flagged_ready ? "flagged ready" : "cleared ready")
	save_all()
	return TRUE

/datum/controller/subsystem/mentor/proc/add_mentor_note(target_ckey, actor_ckey, text)
	var/normalized = mentor_normalize_ckey(target_ckey)
	if(!normalized || !text)
		return FALSE
	var/datum/mentor_record/R = get_record(normalized)
	if(!R)
		return FALSE
	if(!R.add_note(actor_ckey, text))
		return FALSE
	audit(actor_ckey, "added mentor note", normalized, text)
	save_all()
	return TRUE

/datum/controller/subsystem/mentor/proc/toggle_member_mute(target_ckey, actor_ckey)
	var/normalized = mentor_normalize_ckey(target_ckey)
	var/client/C = GLOB.ckey_directory[normalized]
	if(!C || !C.prefs)
		return null
	var/muted
	if(C.prefs.muted & MUTE_MENTOR)
		C.prefs.muted &= ~MUTE_MENTOR
		muted = FALSE
	else
		C.prefs.muted |= MUTE_MENTOR
		muted = TRUE
	audit(actor_ckey, muted ? "muted mentorhelp" : "unmuted mentorhelp", normalized, "")
	notify_mentor_target(normalized, muted ? "You have been muted from mentorhelp and mentor PM." : "You have been unmuted from mentorhelp and mentor PM.")
	save_all()
	return muted

/datum/controller/subsystem/mentor/proc/get_request_by_id(id)
	if(isnull(id))
		return null
	for(var/datum/mentor_request/R in active_requests)
		if(R.id == id)
			return R
	return null

/datum/controller/subsystem/mentor/proc/get_open_request(owner_ckey)
	var/normalized = mentor_normalize_ckey(owner_ckey)
	if(!normalized)
		return null
	for(var/datum/mentor_request/R in active_requests)
		if(R.owner_ckey == normalized && R.status != "closed")
			return R
	return null

/datum/controller/subsystem/mentor/proc/submit_request(owner_ckey, owner_name, message)
	var/normalized = mentor_normalize_ckey(owner_ckey)
	if(!normalized || !message)
		return null
	var/datum/mentor_request/existing = get_open_request(normalized)
	if(existing)
		existing.add_message(normalized, message, FALSE)
		return existing
	var/datum/mentor_request/R = new(next_request_id++, normalized, owner_name, message)
	active_requests += R
	return R

/datum/controller/subsystem/mentor/proc/get_requests_for_owner(owner_ckey)
	var/normalized = mentor_normalize_ckey(owner_ckey)
	var/list/out = list()
	if(!normalized)
		return out
	for(var/i = length(active_requests), i >= 1, i--)
		var/datum/mentor_request/R = active_requests[i]
		if(R && R.owner_ckey == normalized)
			out += R
	for(var/i = length(closed_requests), i >= 1, i--)
		var/datum/mentor_request/R = closed_requests[i]
		if(R && R.owner_ckey == normalized)
			out += R
	return out

/datum/controller/subsystem/mentor/proc/claim_request(id, mentor_ckey)
	var/datum/mentor_request/R = get_request_by_id(id)
	if(!R || R.status == "closed")
		return FALSE
	if(R.claimed_by && R.claimed_by != mentor_ckey)
		return FALSE
	R.claimed_by = mentor_ckey
	if(R.status == "open")
		R.status = "claimed"
	R.last_activity = world.realtime
	return TRUE

/datum/controller/subsystem/mentor/proc/close_request(id, closer_ckey)
	var/datum/mentor_request/R = get_request_by_id(id)
	if(!R || R.status == "closed")
		return FALSE
	R.status = "closed"
	R.last_activity = world.realtime
	active_requests -= R
	closed_requests += R
	if(length(closed_requests) > 100)
		closed_requests.Cut(1, length(closed_requests) - 99)
	audit(closer_ckey, "closed mentor request", R.owner_ckey, "#[R.id]")
	update_mentor_ui()
	return TRUE

/datum/controller/subsystem/mentor/proc/record_reply(mentor_ckey, target_ckey, message)
	var/datum/mentor_record/M = get_active_record(mentor_ckey)
	var/datum/mentor_request/R = get_open_request(target_ckey)
	if(M)
		M.replies_sent++
		dirty = TRUE
	if(R && message)
		var/normalized_mentor = mentor_normalize_ckey(mentor_ckey)
		var/new_responder = !R.responders[normalized_mentor]
		R.responders[normalized_mentor] = TRUE
		if(M && new_responder)
			M.requests_handled++
		if(!R.claimed_by)
			R.claimed_by = normalized_mentor
		if(R.status == "open")
			R.status = "claimed"
		R.add_message(normalized_mentor, message, TRUE)
	return R

/datum/controller/subsystem/mentor/proc/get_memo_entries()
	var/list/out = list()
	if(!config.enable_memos)
		return out
	var/savefile/F = new(MENTOR_MEMO_FILE)
	if(!F || !F.dir)
		return out
	for(var/memo_ckey in F.dir)
		out += list(list(
			"ckey" = memo_ckey,
			"text" = strip_html_properly("[F[memo_ckey]]"),
		))
	return out

/datum/controller/subsystem/mentor/proc/write_memo(client/C, memo)
	if(!C || !memo)
		return FALSE
	memo = sanitize(memo, extra = 0)
	if(!memo)
		var/savefile/F = new(MENTOR_MEMO_FILE)
		if(F)
			F.dir.Remove(C.ckey)
		return TRUE
	if(findtext(memo, "<script", 1, 0))
		return FALSE
	var/savefile/F = new(MENTOR_MEMO_FILE)
	if(!F)
		return FALSE
	to_save(F[C.ckey], "[C.key] on [time2text(world.realtime, "(DDD) DD MMM hh:mm")]<br>[memo]")
	message_staff("[key_name(C)] set a mentor memo:<br>[memo]")
	return TRUE

/datum/controller/subsystem/mentor/proc/delete_memo(memo_ckey)
	var/savefile/F = new(MENTOR_MEMO_FILE)
	if(!F)
		return FALSE
	var/normalized = mentor_normalize_ckey(memo_ckey)
	if(!normalized)
		return FALSE
	F.dir.Remove(normalized)
	return TRUE

/datum/controller/subsystem/mentor/proc/update_mentor_ui()
	if(SStgui)
		SStgui.update_uis(src)
