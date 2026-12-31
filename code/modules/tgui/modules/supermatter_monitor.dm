/datum/tgui_module/supermatter_monitor
	name = "Supermatter monitor"
	tgui_id = "SupermatterMonitor"
	var/list/supermatters
	var/obj/machinery/power/supermatter/active = null

/datum/tgui_module/supermatter_monitor/Destroy()
	active = null
	supermatters = null
	return ..()

/datum/tgui_module/supermatter_monitor/New(host)
	. = ..(host)
	refresh()

/datum/tgui_module/supermatter_monitor/proc/refresh()
	supermatters = list()
	var/z = get_z(tgui_host())
	if(!z)
		if(!(active in supermatters))
			active = null
		return
	var/list/valid_z_levels = GetConnectedZlevels(z)
	for(var/obj/machinery/power/supermatter/S in SSmachines.machinery)
		if(S.grav_pulling || S.exploded || !isturf(S.loc))
			continue
		if(!(S.z in valid_z_levels))
			continue
		supermatters += S
	if(!(active in supermatters))
		active = null

/datum/tgui_module/supermatter_monitor/proc/get_status()
	. = SUPERMATTER_INACTIVE
	for(var/obj/machinery/power/supermatter/S in supermatters)
		. = max(., S.get_status())
	return .

/datum/tgui_module/supermatter_monitor/tgui_data(mob/user)
	var/list/data = list()

	if(istype(active))
		var/turf/T = get_turf(active)
		if(!T)
			active = null
			return tgui_data(user)
		var/datum/gas_mixture/air = T.return_air()
		if(!istype(air))
			active = null
			return tgui_data(user)

		var/area/A = get_area(active)
		data["active"] = TRUE
		data["SM_area"] = A ? A.name : "Unknown"
		data["SM_integrity"] = active.get_integrity()
		data["SM_power"] = active.crystal_power
		data["SM_ambienttemp"] = air.temperature
		data["SM_ambientpressure"] = air.return_pressure()
		data["SM_EPR"] = active.get_epr()
		var/total_moles = air.total_moles
		if(total_moles)
			data["SM_gas_O2"] = round(100 * (air.gas[GAS_OXYGEN] || 0) / total_moles, 0.01)
			data["SM_gas_CO2"] = round(100 * (air.gas[GAS_CO2] || 0) / total_moles, 0.01)
			data["SM_gas_N2"] = round(100 * (air.gas[GAS_NITROGEN] || 0) / total_moles, 0.01)
			data["SM_gas_PH"] = round(100 * (air.gas[GAS_PHORON] || 0) / total_moles, 0.01)
			data["SM_gas_N2O"] = round(100 * (air.gas[GAS_N2O] || 0) / total_moles, 0.01)
		else
			data["SM_gas_O2"] = 0
			data["SM_gas_CO2"] = 0
			data["SM_gas_N2"] = 0
			data["SM_gas_PH"] = 0
			data["SM_gas_N2O"] = 0
	else
		var/list/supermatter_list = list()
		for(var/obj/machinery/power/supermatter/S in supermatters)
			var/area/A = get_area(S)
			if(!A)
				continue
			supermatter_list.Add(list(list(
				"area_name" = A.name,
				"integrity" = S.get_integrity(),
				"uid" = S.uid
			)))
		data["active"] = FALSE
		data["supermatters"] = supermatter_list

	return data

/datum/tgui_module/supermatter_monitor/tgui_act(action, params)
	if(..())
		return TRUE

	switch(action)
		if("clear")
			active = null
			return TRUE
		if("refresh")
			refresh()
			return TRUE
		if("set")
			var/new_uid = text2num(params["set"])
			for(var/obj/machinery/power/supermatter/S in supermatters)
				if(S.uid == new_uid)
					active = S
					return TRUE
			return TRUE

/datum/tgui_module/supermatter_monitor/ntos
	ntos = TRUE
