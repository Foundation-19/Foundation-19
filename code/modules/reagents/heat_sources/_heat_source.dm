#define MINIMUM_GLOW_TEMPERATURE 323
#define MINIMUM_GLOW_VALUE       25
#define MAXIMUM_GLOW_VALUE       255
#define HEATER_MODE_HEAT         "heat"
#define HEATER_MODE_COOL         "cool"

/obj/machinery/reagent_temperature
	name = "chemical heater"
	desc = "A small electric Bunsen, used to heat beakers and vials of chemicals."
	icon = 'icons/obj/machines/heat_sources.dmi'
	icon_state = "hotplate"
	atom_flags = ATOM_FLAG_CLIMBABLE
	anchored = TRUE
	idle_power_usage = 0
	active_power_usage = 1.2 KILOWATTS
	construct_state = /decl/machine_construction/default/panel_closed
	uncreated_component_parts = null
	stat_immune = 0
	machine_name = "chemical heater"
	machine_desc = "A small, configurable burner used to heat beakers and other chemical containers."

	var/image/glow_icon
	var/image/beaker_icon
	var/image/on_icon

	var/heater_mode =          HEATER_MODE_HEAT
	var/list/permitted_types = list(/obj/item/reagent_containers/glass)
	var/max_temperature =      200 CELSIUS
	var/min_temperature =      40  CELSIUS
	var/heating_power =        10 // K
	var/last_temperature
	var/target_temperature
	var/obj/item/container

/obj/machinery/reagent_temperature/cooler
	name = "chemical cooler"
	desc = "A small electric cooler, used to chill beakers and vials of chemicals."
	icon_state = "coldplate"
	heater_mode =      HEATER_MODE_COOL
	max_temperature =  30 CELSIUS
	min_temperature = -80 CELSIUS
	machine_name = "chemical cooler"
	machine_desc = "Like a chemical heater, but chills things instead of heating them up."

/obj/machinery/reagent_temperature/Initialize()
	target_temperature = min_temperature
	. = ..()

/obj/machinery/reagent_temperature/Destroy()
	if(container)
		container.dropInto(loc)
		container = null
	. = ..()

/obj/machinery/reagent_temperature/RefreshParts()
	heating_power = initial(heating_power) * Clamp(total_component_rating_of_type(/obj/item/stock_parts/capacitor), 0, 10)

	var/comp = 0.25 KILOWATTS * total_component_rating_of_type(/obj/item/stock_parts/micro_laser)
	if(comp)
		change_power_consumption(max(0.5 KILOWATTS, initial(active_power_usage) - comp), POWER_USE_ACTIVE)
	..()

/obj/machinery/reagent_temperature/Process()
	..()
	if(temperature != last_temperature)
		queue_icon_update()
	if(((stat & (BROKEN|NOPOWER)) || !anchored) && use_power >= POWER_USE_ACTIVE)
		update_use_power(POWER_USE_IDLE)
		queue_icon_update()

/obj/machinery/reagent_temperature/proc/eject_beaker(mob/user)
	if(!container)
		return
	var/obj/item/reagent_containers/B = container
	user.put_in_hands(B)
	container = null
	update_icon()

/obj/machinery/reagent_temperature/AltClick(mob/user)
	if(CanDefaultInteract(user))
		eject_beaker(user)
	else
		..()

/obj/machinery/reagent_temperature/interface_interact(mob/user)
	tgui_interact(user)
	return TRUE

/obj/machinery/reagent_temperature/ProcessAtomTemperature()
	if(use_power >= POWER_USE_ACTIVE)
		var/last_temperature = temperature
		if(heater_mode == HEATER_MODE_HEAT && temperature < target_temperature)
			temperature = min(target_temperature, temperature + heating_power)
		else if(heater_mode == HEATER_MODE_COOL && temperature > target_temperature)
			temperature = max(target_temperature, temperature - heating_power)
		if(temperature != last_temperature)
			if(container)
				QUEUE_TEMPERATURE_ATOMS(container)
			queue_icon_update()
		return TRUE // Don't kill this processing loop unless we're not powered.
	. = ..()

/obj/machinery/reagent_temperature/attackby(obj/item/thing, mob/user)
	if(isWrench(thing))
		if(use_power == POWER_USE_ACTIVE)
			to_chat(user, SPAN_WARNING("Turn \the [src] off first!"))
		else
			anchored = !anchored
			user.visible_message(SPAN_NOTICE("\The [user] [anchored ? "secures" : "unsecures"] \the [src]."), SPAN_NOTICE("You [anchored ? "secure" : "unsecure"] \the [src]."))
			playsound(src.loc, 'sounds/items/Ratchet.ogg', 75, 1)
		return

	if(thing.reagents)
		for(var/checktype in permitted_types)
			if(istype(thing, checktype))
				if(container)
					to_chat(user, SPAN_WARNING("\The [src] is already holding \the [container]."))
				else if(user.unEquip(thing))
					thing.forceMove(src)
					container = thing
					user.visible_message(SPAN_NOTICE("\The [user] places \the [container] on \the [src]."), SPAN_NOTICE("You place \the [container] on \the [src]."))
					update_icon()
				return
		to_chat(user, SPAN_WARNING("\The [src] cannot accept \the [thing]."))

/obj/machinery/reagent_temperature/on_update_icon()

	var/list/adding_overlays

	if(use_power >= POWER_USE_ACTIVE)
		if(!on_icon)
			on_icon = image(icon, "[icon_state]-on")
		LAZYADD(adding_overlays, on_icon)
		if(temperature > MINIMUM_GLOW_TEMPERATURE) // 50C
			if(!glow_icon)
				glow_icon = image(icon, "[icon_state]-glow")
			glow_icon.alpha = Clamp(temperature - MINIMUM_GLOW_TEMPERATURE, MINIMUM_GLOW_VALUE, MAXIMUM_GLOW_VALUE)
			LAZYADD(adding_overlays, glow_icon)
			set_light(0.2, 0.1, 1, l_color = COLOR_RED)
		else
			set_light(0)
	else
		set_light(0)

	if(container)
		if(!beaker_icon)
			beaker_icon = image(icon, "[icon_state]-beaker")
		LAZYADD(adding_overlays, beaker_icon)

	set_overlays(adding_overlays)

/obj/machinery/reagent_temperature/tgui_interact(mob/user, datum/tgui/ui)
	ui = SStgui.try_update_ui(user, src, ui)
	if(!ui)
		ui = new(user, src, "ChemicalHeater", "[capitalize(name)]")
		ui.open()

/obj/machinery/reagent_temperature/tgui_data(mob/user)
	var/list/data = list()
	data["name"] = capitalize(name)
	data["target_temperature"] = target_temperature - T0C
	data["current_temperature"] = Floor(temperature - T0C)
	data["min_temperature"] = min_temperature - T0C
	data["max_temperature"] = max_temperature - T0C
	data["heating_power"] = heating_power
	data["on"] = use_power == POWER_USE_ACTIVE ? TRUE : FALSE
	data["has_container"] = container ? TRUE : FALSE
	data["container_name"] = container ? container.name : null
	data["container_temperature"] = container ? Floor(container.temperature - T0C) : null
	return data

/obj/machinery/reagent_temperature/tgui_act(action, list/params, datum/tgui/ui, datum/tgui_state/state)
	if(..())
		return TRUE
	switch(action)
		if("adjust_temperature")
			target_temperature = Clamp(target_temperature + text2num(params["amount"]), min_temperature, max_temperature)
			return TRUE
		if("toggle_power")
			if(ToggleUsePower() != TOPIC_REFRESH)
				to_chat(usr, SPAN_WARNING("The button clicks, but nothing happens."))
			return TRUE
		if("remove_container")
			eject_beaker(usr)
			return TRUE
	return FALSE

/obj/machinery/reagent_temperature/CanUseTopic(mob/user, state, href_list)
	if(href_list && href_list["remove_container"])
		. = ..(user, GLOB.physical_state, href_list)
		if(. == STATUS_CLOSE)
			to_chat(user, SPAN_WARNING("You are too far away."))
		return
	return ..()

/obj/machinery/reagent_temperature/proc/ToggleUsePower()

	if(stat & (BROKEN|NOPOWER))
		return TOPIC_HANDLED

	update_use_power(use_power <= POWER_USE_IDLE ? POWER_USE_ACTIVE : POWER_USE_IDLE)
	QUEUE_TEMPERATURE_ATOMS(src)
	update_icon()

	return TOPIC_REFRESH

#undef MINIMUM_GLOW_TEMPERATURE
#undef MINIMUM_GLOW_VALUE
#undef MAXIMUM_GLOW_VALUE
#undef HEATER_MODE_HEAT
#undef HEATER_MODE_COOL
