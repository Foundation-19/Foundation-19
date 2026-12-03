
/datum/playtime_viewer
	var/client/owner_client

/datum/playtime_viewer/New(client/pclient)
	owner_client = pclient

/datum/playtime_viewer/tgui_state(mob/user)
	return GLOB.always_tgui_state

/datum/playtime_viewer/tgui_interact(mob/user, datum/tgui/ui)
	ui = SStgui.try_update_ui(user, src, ui)
	if(!ui)
		ui = new(user, src, "Playtime", "Playtime -- [owner_client ? owner_client.ckey : "?"]", 420, 560)
		ui.open()

/datum/playtime_viewer/tgui_act(action, list/params)
	if(..())
		return TRUE
	if(action == "refresh")
		owner_client?.jobtime?.update_jobtime(FALSE)
		return TRUE
	return FALSE

/datum/playtime_viewer/tgui_data(mob/user)
	var/list/data = list()
	if(!owner_client)
		return data
	var/datum/jobtime/jb = owner_client.jobtime
	if(!jb || !SSdbcore.IsConnected())
		data["error"] = "Playtime tracking data could not be retrieved."
		return data
	jb.update_jobtime()

	// Special categories first (Living/Ghost/Staff/Antag/Admin...), then
	// concrete jobs sorted by time.
	var/list/categories = list()
	var/list/jobs = list()
	for(var/entry in jb.jobtime_list)
		var/minutes = jb.jobtime_list[entry]
		if(!isnum(minutes) || minutes <= 0)
			continue
		var/is_category = isnull(SSjobs.get_by_title(entry))
		var/list/row = list(
			"name" = entry,
			"minutes" = round(minutes),
			"hours" = round(minutes / 60, 0.1),
		)
		if(is_category)
			categories += list(row)
		else
			jobs += list(row)
	// Sort jobs by time descending. Builtin sortTim + comparator: the old
	// hand-rolled "remaining -= best" loop was an infinite loop -- DM's -=
	// with a LIST operand subtracts the row's ELEMENTS, never removes the
	// row itself, so the list never shrank and the server died on open.
	sortTim(jobs, GLOBAL_PROC_REF(cmp_playtime_rows_dsc))

	data["categories"] = categories
	data["jobs"] = jobs
	data["total_minutes"] = jb.get_jobtime(EXP_TYPE_LIVING) || 0
	return data

/// Comparator for sortTim: playtime rows, highest minutes first.
/proc/cmp_playtime_rows_dsc(list/a, list/b)
	return b["minutes"] - a["minutes"]

/proc/format_playtime_minutes(minutes)
	minutes = round(minutes || 0)
	if(minutes < 60)
		return "[minutes]m"
	return "[round(minutes / 60)]h [minutes % 60]m"

/mob/verb/view_playtime()
	set name = "View Playtime"
	set category = "OOC"

	if(!client)
		return
	if(!SSdbcore.IsConnected())
		to_chat(src, SPAN_WARNING("Playtime tracking is unavailable (database disconnected)."))
		return
	if(!client.jobtime)
		client.jobtime = new /datum/jobtime(client)
	var/datum/playtime_viewer/viewer = new(client)
	viewer.tgui_interact(src)
