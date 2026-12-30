/obj/item/airlock_electronics
	name = "airlock electronics"
	icon = 'icons/obj/doors/door_assembly.dmi'
	icon_state = "door_electronics"
	w_class = ITEM_SIZE_SMALL //It should be tiny! -Agouri

	matter = list(MATERIAL_STEEL = 50,MATERIAL_GLASS = 50)

	req_access = list(ACCESS_ENGINEERING_LVL2)

	var/secure = 0 //if set, then wires will be randomized and bolts will drop if the door is broken
	/// accesses picked in the UI; what the finished door asks for
	var/list/conf_access = list()
	/// TRUE when any one of conf_access is enough, FALSE when the ID needs all of them
	var/one_access = FALSE
	var/last_configurator = null
	var/locked = 1
	var/lockable = 1
	/// TRUE when the finished door takes its access from the surrounding areas instead of conf_access
	var/autoset = TRUE

/obj/item/airlock_electronics/attack_self(mob/user)
	if(ishuman(user) || issilicon(user))
		tgui_interact(user)
		return
	return ..(user)

/obj/item/airlock_electronics/tgui_interact(mob/user, datum/tgui/ui)
	ui = SStgui.try_update_ui(user, src, ui)
	if(!ui)
		ui = new(user, src, "AirlockElectronics", name)
		ui.open()

/obj/item/airlock_electronics/tgui_data(mob/user)
	var/list/data = list()
	var/list/regions = list()

	for(var/region_id in ACCESS_REGION_MIN to ACCESS_REGION_MAX)
		var/list/region = list()
		var/list/accesses = list()
		for(var/access_id in get_region_accesses(region_id))
			var/list/access = list()
			access["name"] = get_access_desc(access_id)
			access["id"] = access_id
			access["req"] = (access_id in conf_access)
			accesses += list(access)
		region["name"] = get_region_accesses_name(region_id)
		region["accesses"] = accesses
		regions += list(region)
	data["regions"] = regions
	data["oneAccess"] = one_access
	data["locked"] = locked
	data["lockable"] = lockable
	data["autoset"] = autoset
	return data

/obj/item/airlock_electronics/tgui_act(action, list/params, datum/tgui/ui, datum/tgui_state/state)
	if(..())
		return TRUE

	if(lockable)
		if(action == "unlock")
			if(!req_access || istype(usr, /mob/living/silicon))
				locked = FALSE
				last_configurator = usr.name
			else
				var/obj/item/held_item = usr.get_active_hand()
				var/obj/item/card/id/id_card = held_item?.GetIdCard()
				if(!istype(id_card))
					to_chat(usr, SPAN_WARNING("[src] flashes a yellow LED near the ID scanner. Did you remember to scan your ID or PDA?"))
					return TRUE
				if(check_access(id_card))
					locked = FALSE
					last_configurator = id_card.registered_name
				else
					to_chat(usr, SPAN_WARNING("[src] flashes a red LED near the ID scanner, indicating your access has been denied."))
					return TRUE
			return TRUE
		if(action == "lock")
			locked = TRUE
			return TRUE
		if(locked) // the window hides these buttons while locked; a forged click still lands here
			return TRUE

	switch(action)
		if("clear")
			conf_access = list()
			one_access = FALSE
			return TRUE
		if("one_access")
			one_access = !one_access
			return TRUE
		if("autoset")
			autoset = !autoset
			return TRUE
		if("access")
			var/access = params["access"]
			if(access in conf_access)
				conf_access -= access
			else
				conf_access += access
				autoset = FALSE // a hand-picked access beats the area's; the toggle in the window shows the change
			return TRUE


/obj/item/airlock_electronics/secure
	name = "secure airlock electronics"
	desc = "designed to be somewhat more resistant to hacking than standard electronics."
	origin_tech = list(TECH_DATA = 2)
	secure = TRUE

/obj/item/airlock_electronics/brace
	name = "airlock brace access circuit"
	req_access = list()
	locked = FALSE
	lockable = FALSE

/obj/item/airlock_electronics/brace/tgui_interact(mob/user, datum/tgui/ui)
	ui = SStgui.try_update_ui(user, src, ui)
	if(!ui)
		ui = new(user, src, "AirlockElectronics", name)
		ui.open()

// returns conf_access in the shape has_access() reads. e.g; list(A, B) needs both and list(list(A, B)) needs either
/obj/item/airlock_electronics/proc/get_configured_access()
	if(!length(conf_access)) // an empty "any of" list can never be met, so it would lock everyone out
		return list()
	if(one_access)
		return list(conf_access.Copy())
	return conf_access.Copy()

/obj/item/airlock_electronics/proc/set_access(obj/object)
	if(!object.req_access)
		object.check_access()
	if(object.req_access.len)
		conf_access = list()
		for(var/entry in object.req_access)
			conf_access |= entry // This flattens the list, turning everything into AND
			// Can be reworked to have the electronics inherit a precise access set, but requires UI changes.
