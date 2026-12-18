GLOBAL_LIST_INIT(goi_playable_groups, list(FACTION_GOC, FACTION_UIU, FACTION_MC_D, FACTION_GOLDBACKER_REINZ))

/proc/goi_notify(event_key, list/data = null)
	if(SSgoi_operations)
		SSgoi_operations.notify_event(event_key, data)

/proc/goi_group_for_job(datum/job/J)
	if(!J)
		return null
	if(istype(J, /datum/job/goirep/uiu))
		return FACTION_UIU
	if(istype(J, /datum/job/goirep/mcd))
		return FACTION_MC_D
	if(istype(J, /datum/job/goirep/gr))
		return FACTION_GOLDBACKER_REINZ
	if(istype(J, /datum/job/goirep))
		return FACTION_GOC
	return null

/proc/goi_group_for_mob(mob/living/carbon/human/H)
	if(!istype(H) || !H.mind)
		return null
	var/datum/job/J = H.mind.assigned_job
	if(!J && H.mind.assigned_role)
		J = SSjobs.get_by_title(H.mind.assigned_role)
	return goi_group_for_job(J)

/datum/goi_faction_state
	var/group
	var/favour = 2
	var/max_favour = 40
	var/datum/goi_objective/active_objective = null
	var/list/completed_objectives = list()
	var/completed_count = 0
	var/max_completed = 4
	var/last_objective_id = null
	var/list/asset_purchases = list()
	var/list/asset_last_used = list()
	var/list/recent_events = list()

/datum/goi_faction_state/New(new_group)
	group = new_group

SUBSYSTEM_DEF(goi_operations)
	name = "GOI Operations"
	wait = 10 SECONDS
	flags = SS_BACKGROUND
	var/list/datum/goi_faction_state/faction_states = list()
	var/list/datum/goi_asset_deployment/active_deployments = list()
	var/list/datum/goi_asset/asset_catalog = list()
	var/list/asset_catalog_by_id = list()
	var/round_active = FALSE
	var/max_active_deployments = 4

/datum/controller/subsystem/goi_operations/Initialize()
	. = ..()
	build_asset_catalog()
	if(SSticker)
		SSticker.OnRoundstart(CALLBACK(src, PROC_REF(on_roundstart)))
	return

/datum/controller/subsystem/goi_operations/proc/build_asset_catalog()
	asset_catalog = list()
	asset_catalog_by_id = list()
	for(var/type in subtypesof(/datum/goi_asset))
		var/datum/goi_asset/A = new type()
		if(!A.id)
			continue
		asset_catalog += A
		asset_catalog_by_id[A.id] = A

/datum/controller/subsystem/goi_operations/proc/on_roundstart()
	reset_round_state()
	round_active = TRUE

/datum/controller/subsystem/goi_operations/proc/reset_round_state()
	for(var/datum/goi_asset_deployment/D in active_deployments.Copy())
		D.end_deployment("Round reset.")
	active_deployments.Cut()
	faction_states = list()
	for(var/group in GLOB.goi_playable_groups)
		faction_states[group] = new /datum/goi_faction_state(group)
	round_active = FALSE

/datum/controller/subsystem/goi_operations/proc/get_state(group)
	if(!group)
		return null
	var/datum/goi_faction_state/S = faction_states[group]
	if(!S)
		S = new /datum/goi_faction_state(group)
		faction_states[group] = S
	return S

/datum/controller/subsystem/goi_operations/proc/get_rep_mob(group)
	if(!group || !GLOB.player_list)
		return null
	for(var/mob/living/carbon/human/H in GLOB.player_list)
		if(QDELETED(H) || H.stat == DEAD || !H.mind)
			continue
		if(goi_group_for_mob(H) == group)
			return H
	return null

/datum/controller/subsystem/goi_operations/proc/has_active_rep(group)
	return !isnull(get_rep_mob(group))

/datum/controller/subsystem/goi_operations/proc/get_mob_group(mob/M, include_assets = FALSE)
	if(!M)
		return null
	if(ishuman(M))
		var/rep_group = goi_group_for_mob(M)
		if(rep_group)
			return rep_group
	if(include_assets)
		for(var/datum/goi_asset_deployment/D in active_deployments)
			if(D.is_member(M))
				return D.group
	return null

/datum/controller/subsystem/goi_operations/proc/get_asset_group(mob/M)
	for(var/datum/goi_asset_deployment/D in active_deployments)
		if(D.is_member(M))
			return D.group
	return null

/datum/controller/subsystem/goi_operations/proc/on_rep_equipped(mob/living/carbon/human/H)
	var/group = goi_group_for_mob(H)
	if(!group)
		return
	var/datum/goi_faction_state/S = get_state(group)
	if(!S.active_objective)
		if(S.completed_count < S.max_completed)
			assign_objective(group, null, H)
		return
	send_objective_briefing(H, S, S.active_objective, TRUE)

/datum/controller/subsystem/goi_operations/proc/assign_objective(group, forced_id = null, mob/living/carbon/human/notify_mob = null)
	var/datum/goi_faction_state/S = get_state(group)
	if(!S)
		return null
	if(S.completed_count >= S.max_completed && !forced_id)
		return null
	var/list/pool = get_goi_objective_pool(group)
	if(!length(pool))
		return null
	var/list/candidates = list()
	for(var/type in pool)
		var/objective_id = initial(type:id)
		if(forced_id)
			if(objective_id == forced_id)
				candidates[type] = pool[type]
			continue
		if(objective_id == S.last_objective_id)
			continue
		if(objective_id in S.completed_objectives)
			continue
		candidates[type] = pool[type]
	if(!length(candidates) && !forced_id)
		for(var/type in pool)
			if(initial(type:id) != S.last_objective_id)
				candidates[type] = pool[type]
	if(!length(candidates))
		for(var/type in pool)
			candidates[type] = pool[type]
	var/chosen_type = pickweight(candidates)
	if(!chosen_type)
		return null
	var/datum/goi_objective/O = new chosen_type()
	O.on_start(src, S)
	S.active_objective = O
	record_event(S, "Directive assigned: [O.name].")
	log_game("GOI Operations: assigned directive '[O.id]' ([O.name]) to [group].")
	var/mob/living/carbon/human/rep = notify_mob ? notify_mob : get_rep_mob(group)
	if(rep)
		send_objective_briefing(rep, S, O, FALSE)
	update_ui()
	return O

/datum/controller/subsystem/goi_operations/proc/send_objective_briefing(mob/living/carbon/human/H, datum/goi_faction_state/S, datum/goi_objective/O, is_current = FALSE)
	if(!H || QDELETED(H) || !O)
		return
	var/briefing_type = is_current ? "ACTIVE" : "ASSIGNED"
	to_chat(H, SPAN_NOTICE("<b>GOI DIRECTIVE [briefing_type]: [O.name]</b>"))
	to_chat(H, SPAN_NOTICE("[O.description]"))
	to_chat(H, SPAN_NOTICE("Objective: [O.get_progress_text()]. Reward: [O.reward_favour] favour."))
	if(O.is_procurement())
		to_chat(H, SPAN_NOTICE("Open your GOI Operations uplink and use 'Turn In Held Item' while holding the requested item."))
	else
		to_chat(H, SPAN_NOTICE("Open your GOI Operations uplink to track progress."))
	playsound(H, 'sounds/machines/chime.ogg', 30, 1)

/datum/controller/subsystem/goi_operations/proc/complete_objective(group, datum/goi_objective/O)
	var/datum/goi_faction_state/S = get_state(group)
	if(!S || !O || S.active_objective != O)
		return FALSE
	O.completed = TRUE
	S.active_objective = null
	S.completed_objectives += O.id
	S.completed_count++
	S.last_objective_id = O.id
	var/mob/living/carbon/human/rep = get_rep_mob(group)
	var/favour_gain = O.reward_favour
	add_favour(group, favour_gain, "directive [O.id]")
	if(O.reward_relation && GLOB.goi_manager)
		GLOB.goi_manager.adjust_relation(group, O.reward_relation)
	record_event(S, "Directive complete: [O.name] (+[favour_gain] favour).")
	log_game("GOI Operations: [group] completed directive '[O.id]' ([O.name]); favour +[favour_gain], relation +[O.reward_relation].")
	if(rep)
		to_chat(rep, SPAN_GOOD("<b>GOI DIRECTIVE COMPLETE: [O.name]</b>"))
		to_chat(rep, SPAN_GOOD("Awarded [favour_gain] favour and [O.reward_relation] relation."))
	if(S.completed_count >= S.max_completed)
		if(rep)
			to_chat(rep, SPAN_NOTICE("No further directives will be assigned this shift."))
		update_ui()
		return TRUE
	assign_objective(group, null, rep)
	update_ui()
	return TRUE

/datum/controller/subsystem/goi_operations/proc/add_favour(group, amount, source = "unknown")
	var/datum/goi_faction_state/S = get_state(group)
	if(!S || !isnum(amount))
		return 0
	var/old = S.favour
	S.favour = clamp(S.favour + round(amount), 0, S.max_favour)
	if(S.favour != old)
		record_event(S, "Favour [S.favour > old ? "+" : ""][S.favour - old] ([source]).")
	update_ui()
	return S.favour

/datum/controller/subsystem/goi_operations/proc/spend_favour(group, amount)
	var/datum/goi_faction_state/S = get_state(group)
	if(!S || !isnum(amount) || amount < 0)
		return FALSE
	if(S.favour < amount)
		return FALSE
	S.favour -= amount
	update_ui()
	return TRUE

/datum/controller/subsystem/goi_operations/proc/record_event(datum/goi_faction_state/S, message)
	if(!S || !message)
		return
	S.recent_events += list(list("time" = time2text(world.time, "hh:mm:ss"), "message" = message))
	if(length(S.recent_events) > 8)
		S.recent_events.Cut(1, length(S.recent_events) - 8)

/datum/controller/subsystem/goi_operations/proc/notify_event(event_key, list/data = null)
	if(!round_active || !SSticker || !SSticker.HasRoundStarted())
		return
	if(!event_key)
		return
	for(var/group in GLOB.goi_playable_groups)
		var/datum/goi_faction_state/S = get_state(group)
		if(!S || !S.active_objective)
			continue
		if(!has_active_rep(group))
			continue
		S.active_objective.on_goi_event(src, S, event_key, data)

/datum/controller/subsystem/goi_operations/fire()
	if(!SSticker || !SSticker.HasRoundStarted())
		return
	if(!round_active)
		round_active = TRUE
	for(var/group in GLOB.goi_playable_groups)
		var/datum/goi_faction_state/S = get_state(group)
		if(!S)
			continue
		if(!has_active_rep(group))
			if(S.active_objective)
				S.active_objective.on_rep_absent(src, S)
			continue
		if(!S.active_objective)
			if(S.completed_count < S.max_completed)
				assign_objective(group)
			continue
		S.active_objective.poll(src, S)
	for(var/datum/goi_asset_deployment/D in active_deployments.Copy())
		if(D.should_close())
			D.close_joining("Join window expired.")
		else if(!D.joining && D.get_live_member_count() <= 0)
			D.end_deployment("All team members down.")

/datum/controller/subsystem/goi_operations/proc/has_active_deployment(group)
	for(var/datum/goi_asset_deployment/D in active_deployments)
		if(!D.ended && D.group == group && (D.joining || D.get_live_member_count() > 0))
			return TRUE
	return FALSE

/datum/controller/subsystem/goi_operations/proc/has_member_group(mob/M)
	return !isnull(get_mob_group(M, TRUE))

/datum/controller/subsystem/goi_operations/proc/get_catalog_assets_for_group(group)
	var/list/out = list()
	for(var/datum/goi_asset/A in asset_catalog)
		if(group in A.groups)
			out += A
	return out

/datum/controller/subsystem/goi_operations/proc/request_asset(mob/living/carbon/human/H, group, asset_id)
	var/datum/goi_faction_state/S = get_state(group)
	var/datum/goi_asset/A = asset_catalog_by_id[asset_id]
	if(!S || !A || !(group in A.groups))
		to_chat(H, SPAN_WARNING("That asset is not available."))
		return FALSE
	var/reason = A.get_block_reason(src, S, group, H)
	if(reason)
		to_chat(H, SPAN_WARNING(reason))
		return FALSE
	if(!spend_favour(group, A.cost))
		to_chat(H, SPAN_WARNING("Not enough favour."))
		return FALSE
	var/ok = A.deliver(src, S, H)
	if(!ok)
		add_favour(group, A.cost, "refund [A.id]")
		to_chat(H, SPAN_WARNING("Requisition failed and favour was refunded."))
		return FALSE
	S.asset_purchases[A.id] = (S.asset_purchases[A.id] || 0) + 1
	S.asset_last_used[A.id] = world.time
	record_event(S, "Requisitioned [A.name] (-[A.cost] favour).")
	log_game("GOI Operations: [group] rep [key_name(H)] requisitioned asset '[A.id]' ([A.name]) for [A.cost] favour.")
	update_ui()
	return TRUE

/datum/controller/subsystem/goi_operations/proc/turn_in_held_item(mob/living/carbon/human/H, group)
	var/datum/goi_faction_state/S = get_state(group)
	if(!S || !S.active_objective)
		to_chat(H, SPAN_WARNING("You have no active directive."))
		return FALSE
	if(!S.active_objective.is_procurement())
		to_chat(H, SPAN_WARNING("Your current directive does not accept hand-ins."))
		return FALSE
	var/obj/item/I = H.get_active_hand()
	if(!I)
		to_chat(H, SPAN_WARNING("Hold the requested item in your active hand."))
		return FALSE
	if(!S.active_objective.try_turn_in(src, S, I, H))
		to_chat(H, SPAN_WARNING("That item is not what your directive requests."))
		return FALSE
	update_ui()
	return TRUE

/datum/controller/subsystem/goi_operations/proc/update_ui()
	if(SStgui)
		SStgui.update_uis(src)

/client/proc/goi_grant_favour()
	set name = "GOI: Grant Favour"
	set category = "Admin"
	set desc = "Grant or remove favour for a Group of Interest."
	if(!check_rights(R_ADMIN) || !mob)
		return
	var/group = tgui_input_list(mob, "Group of Interest:", "GOI Favour", GLOB.goi_playable_groups)
	if(!group)
		return
	var/amount = tgui_input_number(mob, "Favour change (negative removes):", "GOI Favour", 5, 40, -40)
	if(isnull(amount) || !isnum(amount))
		return
	var/new_value = SSgoi_operations.add_favour(group, round(amount), "admin")
	log_and_message_staff("GOI: [usr.ckey] adjusted [group] favour by [round(amount)] (now [new_value]).")
	to_chat(mob, SPAN_NOTICE("[group] favour is now [new_value]."))

/client/proc/goi_assign_objective()
	set name = "GOI: Assign Objective"
	set category = "Admin"
	set desc = "Force-assign a directive to a Group of Interest."
	if(!check_rights(R_ADMIN) || !mob)
		return
	var/group = tgui_input_list(mob, "Group of Interest:", "GOI Objective", GLOB.goi_playable_groups)
	if(!group)
		return
	var/list/pool = get_goi_objective_pool(group)
	var/list/options = list("Auto")
	var/list/id_map = list()
	for(var/type in pool)
		var/objective_id = initial(type:id)
		var/objective_name = initial(type:name)
		options += "[objective_name] ([objective_id])"
		id_map["[objective_name] ([objective_id])"] = objective_id
	var/choice = tgui_input_list(mob, "Select directive:", "GOI Objective", options)
	if(!choice)
		return
	var/forced_id = (choice == "Auto") ? null : id_map[choice]
	var/datum/goi_faction_state/S = SSgoi_operations.get_state(group)
	if(S.active_objective)
		SSgoi_operations.record_event(S, "Directive replaced by admin.")
		S.active_objective = null
	var/datum/goi_objective/O = SSgoi_operations.assign_objective(group, forced_id)
	if(!O)
		to_chat(mob, SPAN_WARNING("No eligible directive could be assigned."))
		return
	log_and_message_staff("GOI: [usr.ckey] assigned directive [O.id] to [group].")
	to_chat(mob, SPAN_NOTICE("Assigned directive [O.name] ([O.id]) to [group]."))

/client/proc/goi_complete_objective()
	set name = "GOI: Complete Objective"
	set category = "Admin"
	set desc = "Complete the active directive for a Group of Interest."
	if(!check_rights(R_ADMIN) || !mob)
		return
	var/group = tgui_input_list(mob, "Group of Interest:", "GOI Objective", GLOB.goi_playable_groups)
	if(!group)
		return
	var/datum/goi_faction_state/S = SSgoi_operations.get_state(group)
	if(!S || !S.active_objective)
		to_chat(mob, SPAN_WARNING("No active directive for [group]."))
		return
	var/datum/goi_objective/O = S.active_objective
	if(!SSgoi_operations.complete_objective(group, O))
		to_chat(mob, SPAN_WARNING("Unable to complete directive."))
		return
	log_and_message_staff("GOI: [usr.ckey] completed directive [O.id] for [group].")
	to_chat(mob, SPAN_NOTICE("Completed directive [O.name] for [group]."))

/client/proc/goi_reset_operations()
	set name = "GOI: Reset Operations"
	set category = "Admin"
	set desc = "Reset GOI favours, directives, cooldowns, and active deployments."
	if(!check_rights(R_ADMIN) || !mob)
		return
	if(tgui_alert(mob, "Reset all GOI operation state for this round?", "GOI Reset", list("Reset", "Cancel")) != "Reset")
		return
	SSgoi_operations.reset_round_state()
	SSgoi_operations.round_active = TRUE
	log_and_message_staff("GOI: [usr.ckey] reset GOI operations state.")
	to_chat(mob, SPAN_NOTICE("GOI operations state reset."))

/client/proc/goi_force_asset()
	set name = "GOI: Force Asset Deployment"
	set category = "Admin"
	set desc = "Force a specific GOI asset without favour or alert checks."
	if(!check_rights(R_ADMIN) || !mob)
		return
	var/group = tgui_input_list(mob, "Group of Interest:", "GOI Asset", GLOB.goi_playable_groups)
	if(!group)
		return
	var/list/assets = SSgoi_operations.get_catalog_assets_for_group(group)
	var/list/names = list()
	var/list/map = list()
	for(var/datum/goi_asset/A in assets)
		var/label = "[A.name] ([A.id], [A.cost] favour)"
		names += label
		map[label] = A
	if(!length(names))
		to_chat(mob, SPAN_WARNING("No assets available for [group]."))
		return
	var/choice = tgui_input_list(mob, "Select asset:", "GOI Asset", names)
	if(!choice)
		return
	var/datum/goi_asset/A = map[choice]
	var/datum/goi_faction_state/S = SSgoi_operations.get_state(group)
	if(!A.deliver(SSgoi_operations, S, mob, TRUE))
		to_chat(mob, SPAN_WARNING("Asset delivery failed."))
		return
	log_and_message_staff("GOI: [usr.ckey] force-delivered asset [A.id] for [group].")
	to_chat(mob, SPAN_NOTICE("Force-delivered [A.name] for [group]."))
