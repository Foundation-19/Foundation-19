/obj/machinery/fabricator/tgui_interact(mob/user, datum/tgui/ui)
	ui = SStgui.try_update_ui(user, src, ui)
	if (!ui)
		ui = new(user, src, "Fabricator", "[capitalize(name)]", 560, 600)
		ui.open()

/obj/machinery/fabricator/tgui_data(mob/user)
	var/list/data = list()

	data["category"] =   show_category
	data["functional"] = is_functioning()
	data["paused"] = paused
	data["max_queue"] = max_queue

	if(is_functioning())	

		var/current_storage =  list()
		data["material_storage"] =  current_storage
		for(var/material in stored_material)
			var/list/material_data = list()
			var/mat_name = capitalize(stored_substances_to_names[material])
			material_data["name"] =        mat_name
			material_data["stored"] =      stored_material[material]
			material_data["max"] =         storage_capacity[material]
			material_data["eject_key"] = stored_substances_to_names[material]
			material_data["eject_label"] =   ispath(material, /material) ? "Eject" : "Flush"
			data["material_storage"] += list(material_data)

		var/list/current_build = list()
		data["current_build"] = current_build
		if(currently_building)
			current_build["name"] =       currently_building.target_recipe.name
			current_build["multiplier"] = currently_building.multiplier
			current_build["progress"] =   "[100-round((currently_building.remaining_time/currently_building.target_recipe.build_time)*100)]%"
		else
			current_build["name"] =       "Nothing."
			current_build["multiplier"] = "-"
			current_build["progress"] =   "-"

		data["build_queue"] = list()
		if(length(queued_orders))
			for(var/datum/fabricator_build_order/order in queued_orders)
				var/list/order_data = list()
				order_data["name"] = order.target_recipe.name
				order_data["multiplier"] = order.multiplier
				order_data["reference"] = "\ref[order]"
				data["build_queue"] += list(order_data)
		else
			var/list/order_data = list()
			order_data["name"] = "Nothing."
			order_data["multiplier"] = "-"
			data["build_queue"] += list(order_data)

	return data

// The recipe list only changes when the lathe is hacked/unhacked or its parts
// change, so it goes in static data (sent once) instead of every update.
// The UI works out what's missing from the live material counts in tgui_data.
/obj/machinery/fabricator/tgui_static_data(mob/user)
	var/list/data = list()
	var/list/options = list()
	for(var/datum/fabricator_recipe/R in SSfabrication.get_recipes(fabricator_class))
		if(R.hidden && !(fab_status_flags & FAB_HACKED) || (show_category != "All" && show_category != R.category))
			continue
		var/list/build_option = list()
		build_option["name"] = R.name
		build_option["reference"] = "\ref[R]"
		build_option["illegal"] = R.hidden
		if(!length(R.resources))
			build_option["cost"] = "No resources required."
		else
			var/list/material_components = list()
			var/list/cost_list = list()
			for(var/material in R.resources)
				var/amount = round(R.resources[material] * mat_efficiency)
				material_components += "[amount] [stored_substances_to_names[material]]"
				cost_list += list(list("name" = stored_substances_to_names[material], "amount" = amount))
			build_option["cost"] = "[capitalize(jointext(material_components, ", "))]."
			build_option["cost_list"] = cost_list
		options += list(build_option)
	data["build_options"] = options
	return data

/// Resends the recipe list to everyone viewing (hack state, parts or category changed).
/obj/machinery/fabricator/proc/recipes_changed()
	update_static_data_for_all_viewers()

/obj/machinery/fabricator/interface_interact(mob/user)
	tgui_interact(user)
	return TRUE
