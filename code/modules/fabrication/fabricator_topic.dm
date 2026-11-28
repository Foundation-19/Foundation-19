/obj/machinery/fabricator/OnTopic(user, href_list, state)
	if(href_list["change_category"])
		var/choice = input("Which category do you wish to display?") as null|anything in SSfabrication.get_categories(fabricator_class)|"All"
		if(!choice || !CanUseTopic(user, state))
			return TOPIC_HANDLED
		show_category = choice
		. = TOPIC_REFRESH
	else if(href_list["make"])
		try_queue_build(locate(href_list["make"]), text2num(href_list["multiplier"]))
		. = TOPIC_REFRESH
	else if(href_list["cancel"])
		try_cancel_build(locate(href_list["cancel"]))
		. = TOPIC_REFRESH
	else if(href_list["eject_mat"])
		try_dump_material(href_list["eject_mat"])
		. = TOPIC_REFRESH

// tgui bridge: the tgui frontend sends 'build'/'eject'/'cancel' acts;
// route them through the same procs the legacy topic path uses.
/obj/machinery/fabricator/tgui_act(action, list/params, datum/tgui/ui, datum/tgui_state/state)
	if(..())
		return TRUE
	switch(action)
		if("build")
			var/datum/fabricator_recipe/recipe = locate(params["reference"])
			if(!istype(recipe))
				return TRUE
			var/amount = sanitize_integer(text2num(params["amount"]), 1, 25, 1)
			if(ispath(recipe.path, /obj/item/stack))
				// Stacks come out as one pile of [amount], up to a full stack.
				var/obj/item/stack/stack_path = recipe.path
				try_queue_build(recipe, min(amount, initial(stack_path.max_amount)))
			else
				for(var/i in 1 to amount)
					if(!try_queue_build(recipe, 1))
						break
			return TRUE
		if("pause")
			toggle_pause()
			return TRUE
		if("cancel")
			try_cancel_build(locate(params["reference"]))
			return TRUE
		if("cancel_group")
			// Cancels the given order and the run of same-recipe orders right after it.
			var/datum/fabricator_build_order/first = locate(params["reference"])
			var/start = istype(first) ? queued_orders.Find(first) : 0
			if(!start)
				return TRUE
			var/list/to_cancel = list()
			for(var/i in start to length(queued_orders))
				var/datum/fabricator_build_order/order = queued_orders[i]
				if(order.target_recipe != first.target_recipe || order.multiplier != first.multiplier)
					break
				to_cancel += order
			for(var/datum/fabricator_build_order/order in to_cancel)
				try_cancel_build(order)
			return TRUE
		if("clear_queue")
			for(var/datum/fabricator_build_order/order in queued_orders.Copy())
				try_cancel_build(order)
			return TRUE
		if("eject")
			try_dump_material(params["eject_key"])
			return TRUE
	return FALSE

/obj/machinery/fabricator/proc/try_cancel_build(datum/fabricator_build_order/order)
	if(istype(order) && currently_building != order && is_functioning())
		if(order in queued_orders)
			// Refund some mats.
			for(var/mat in order.earmarked_materials)
				stored_material[mat] = min(stored_material[mat] + (order.earmarked_materials[mat] * 0.9), storage_capacity[mat])
			queued_orders -= order
		qdel(order)

/obj/machinery/fabricator/proc/try_dump_material(mat_name)
	for(var/mat_path in stored_substances_to_names)
		if(stored_substances_to_names[mat_path] == mat_name)
			if(ispath(mat_path, /material))
				var/material/mat = SSmaterials.get_material_by_name(mat_name)
				if(mat && stored_material[mat_path] > mat.units_per_sheet && mat.stack_type)
					var/sheet_count = Floor(stored_material[mat_path]/mat.units_per_sheet)
					stored_material[mat_path] -= sheet_count * mat.units_per_sheet
					mat.place_sheet(get_turf(src), sheet_count)
			else if(!isnull(stored_material[mat_path]))
				stored_material[mat_path] = 0
