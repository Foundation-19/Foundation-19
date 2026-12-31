/obj/machinery/body_scan_display
	name = "Body Scan Display"
	desc = "A wall-mounted display linked to a body scanner."
	icon = 'icons/obj/modular_telescreen.dmi'
	icon_state = "operating"
	var/icon_state_unpowered = "telescreen"
	anchored = TRUE
	density = FALSE
	idle_power_usage = 75
	active_power_usage = 300
	construct_state = /decl/machine_construction/default/panel_closed
	uncreated_component_parts = null
	stat_immune = 0
	w_class = ITEM_SIZE_HUGE

	machine_name = "body scanner display"
	machine_desc = "Receives body scans from a linked body scanner and allows them to be viewed remotely."

	var/list/bodyscans = list()
	var/selected = 0

/obj/machinery/body_scan_display/proc/add_new_scan(list/scan)
	bodyscans += list(scan.Copy())
	update_static_data_for_all_viewers()

/obj/machinery/body_scan_display/tgui_act(action, list/params, datum/tgui/ui, datum/tgui_state/state)
	if(..())
		return TRUE

	if(action == "view")
		var/selection = text2num(params["view"])
		if(is_valid_index(selection, bodyscans))
			selected = selection
			update_static_data_for_all_viewers()
		return TRUE

	if(action == "delete")
		var/selection = text2num(params["delete"])
		if(!is_valid_index(selection, bodyscans))
			return TRUE
		if(selected == selection)
			selected = 0
		else if(selected > selection)
			selected--
		bodyscans.Cut(selection, selection + 1)
		update_static_data_for_all_viewers()
		return TRUE

/obj/machinery/body_scan_display/interface_interact(user)
	tgui_interact(user)
	return TRUE

/obj/machinery/body_scan_display/tgui_interact(mob/user, datum/tgui/ui)
	ui = SStgui.try_update_ui(user, src, ui)
	if(!ui)
		ui = new(user, src, "BodyScanDisplay", "Body Scan Display Console", 600, 800)
		ui.open()

// nothing here changes by itself, so it's only sent when a scan is added, picked or deleted
/obj/machinery/body_scan_display/tgui_static_data(mob/user)
	var/list/data = list()
	var/list/scan_names = list() // the menu only needs to know how many there are
	for(var/list/scan in bodyscans)
		scan_names += "[scan["name"]]"
	data["scans"] = scan_names
	data["selected"] = selected

	if(selected > 0)
		var/skill_level = user.get_skill_value(SKILL_MEDICAL)
		data["scan_header"] = display_medical_data_header(bodyscans[selected], skill_level)
		data["scan_health"] = display_medical_data_health(bodyscans[selected], skill_level)
		data["scan_body"] = display_medical_data_body(bodyscans[selected], skill_level)
	else
		data["scan_header"] = "&nbsp;"
		data["scan_health"] = "&nbsp;"
		data["scan_body"] = "&nbsp;"
	return data
