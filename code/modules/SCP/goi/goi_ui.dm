/obj/item/device/goi_uplink
	name = "GOI liaison uplink"
	desc = "A secure encrypted terminal for communication with your Group of Interest."
	icon = 'icons/obj/device.dmi'
	icon_state = "eftpos"
	w_class = ITEM_SIZE_SMALL
	origin_tech = list(TECH_DATA = 3, TECH_MAGNET = 2)

/obj/item/device/goi_uplink/attack_self(mob/user)
	open_uplink(user)
	return TRUE

/obj/item/device/goi_uplink/proc/open_uplink(mob/living/carbon/human/user)
	if(!ishuman(user))
		return
	if(!goi_group_for_mob(user))
		to_chat(user, SPAN_WARNING("This uplink is keyed to a Group of Interest representative."))
		return
	if(!SSgoi_operations)
		return
	SSgoi_operations.tgui_interact(user)

/mob/living/carbon/human/verb/goi_operations()
	set name = "GOI Operations"
	set category = "IC"
	set desc = "Open your Group of Interest liaison uplink."
	if(!goi_group_for_mob(src))
		to_chat(src, SPAN_WARNING("You are not a Group of Interest representative."))
		return
	if(!SSgoi_operations)
		return
	SSgoi_operations.tgui_interact(src)

/datum/controller/subsystem/goi_operations/tgui_state(mob/user)
	return GLOB.always_tgui_state

/datum/controller/subsystem/goi_operations/tgui_interact(mob/user, datum/tgui/ui)
	if(!ishuman(user))
		return
	ui = SStgui.try_update_ui(user, src, ui)
	if(!ui)
		ui = new(user, src, "GoiOperations", "GOI Operations")
		ui.open()

/datum/controller/subsystem/goi_operations/tgui_data(mob/user)
	var/list/data = list()
	var/group = ishuman(user) ? goi_group_for_mob(user) : null
	if(!group)
		data["error"] = "Unknown liaison identity."
		return data
	var/datum/goi_faction_state/S = get_state(group)
	data["group"] = group
	data["relation"] = GLOB.goi_manager ? GLOB.goi_manager.get_relation(group) : 0
	data["favour"] = S.favour
	data["max_favour"] = S.max_favour
	data["completed_count"] = S.completed_count
	data["max_completed"] = S.max_completed
	data["security_tag"] = scp_current_security_tag()
	var/obj/item/held = ishuman(user) ? user.get_active_hand() : null
	data["held_item"] = held ? held.name : null
	data["objective"] = null
	if(S.active_objective)
		var/datum/goi_objective/O = S.active_objective
		var/percent = O.target > 0 ? clamp(round(O.progress / O.target * 100), 0, 100) : 0
		data["objective"] = list(
			"id" = O.id,
			"name" = O.name,
			"description" = O.description,
			"progress" = O.progress,
			"target" = O.target,
			"percent" = percent,
			"progress_text" = O.get_progress_text(),
			"reward_favour" = O.reward_favour,
			"reward_relation" = O.reward_relation,
			"procurement" = O.is_procurement(),
		)
	var/list/assets = list()
	for(var/datum/goi_asset/A in get_catalog_assets_for_group(group))
		assets += list(A.get_ui_data(src, S, group, user))
	data["assets"] = assets
	var/list/deployments = list()
	for(var/datum/goi_asset_deployment/D in active_deployments)
		if(D.group != group || D.ended)
			continue
		var/seconds_left = max(0, round((D.expires_at - world.time) / (1 SECONDS)))
		var/area/A = D.spawn_turf ? get_area(D.spawn_turf) : null
		deployments += list(list(
			"asset_id" = D.asset_id,
			"name" = D.name,
			"joining" = D.joining,
			"members" = D.get_member_count(),
			"max_members" = D.max_members,
			"seconds_left" = seconds_left,
			"location" = A ? A.name : "Unknown",
		))
	data["deployments"] = deployments
	data["events"] = S.recent_events.Copy()
	return data

/datum/controller/subsystem/goi_operations/tgui_act(action, list/params, datum/tgui/ui, datum/tgui_state/state)
	if(..())
		return TRUE
	if(!ishuman(usr))
		return TRUE
	var/mob/living/carbon/human/H = usr
	var/group = goi_group_for_mob(H)
	if(!group)
		to_chat(H, SPAN_WARNING("You are not a Group of Interest representative."))
		return TRUE
	switch(action)
		if("requisition")
			var/asset_id = params["asset_id"]
			if(asset_id)
				request_asset(H, group, asset_id)
			return TRUE
		if("turn_in")
			turn_in_held_item(H, group)
			return TRUE
		if("refresh")
			update_ui()
			return TRUE
	return FALSE
