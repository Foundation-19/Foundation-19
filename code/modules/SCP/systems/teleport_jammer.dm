// SCP additions: teleportation jammer and telescience coordinates rack (G5a).

GLOBAL_LIST_EMPTY(active_telejammers)

/datum/stored_coords
	var/name = "Untitled"
	var/x = 0
	var/y = 0
	var/z = 1

/obj/machinery/telejam
	name = "teleportation jammer"
	desc = "A field projector that interferes with teleportation devices within its range."
	icon = 'icons/obj/machines/shielding.dmi'
	icon_state = "generator0"
	anchored = TRUE
	density = TRUE
	use_power = POWER_USE_OFF
	var/obj/item/cell/cell
	var/active = FALSE
	var/jam_range = 3
	var/battery_level = 3
	var/sound_on = 'sounds/effects/powerloss.ogg'
	var/sound_off = 'sounds/machines/apc_nopower.ogg'
	var/sound_battery_warning = 'sounds/machines/Alarm.ogg'

/obj/machinery/telejam/Initialize()
	. = ..()
	if(!cell)
		cell = new /obj/item/cell/super(src)
	update_icon()

/obj/machinery/telejam/Destroy()
	turn_off(FALSE)
	GLOB.active_telejammers -= src
	QDEL_NULL(cell)
	return ..()

/obj/machinery/telejam/emp_act(severity)
	if(cell)
		cell.emp_act(severity)
	..(severity)

/obj/machinery/telejam/examine(mob/user)
	. = ..()
	if(!user || !user.client)
		return
	if(cell && cell.charge > 0)
		to_chat(user, SPAN_NOTICE("It has [cell.charge]/[cell.maxcharge] ([round(cell.percent(), 1)]%) battery power left."))
		to_chat(user, SPAN_NOTICE("The jammer's range is [jam_range] units of distance and it consumes [5 * jam_range] power per cycle."))
	else
		to_chat(user, SPAN_NOTICE("It seems to be missing a usable battery."))

/obj/machinery/telejam/on_update_icon()
	if(active)
		icon_state = "generator1"
		set_light(0.6, 1, 3, 3, COLOR_CYAN)
	else
		icon_state = "generator0"
		set_light(0)

/obj/machinery/telejam/Process()
	if(!active)
		return PROCESS_KILL
	if(!cell || QDELETED(cell) || cell.loc != src)
		visible_message(SPAN_WARNING("\The [src] loses its power source and shuts down."))
		turn_off()
		return PROCESS_KILL
	if(cell.charge <= 0)
		visible_message(SPAN_WARNING("\The [src] runs out of power and shuts down."))
		turn_off()
		return
	cell.use(5 * jam_range)
	var/new_battery_level = 1
	var/charge_percentage = cell.percent()
	if(charge_percentage >= 75)
		new_battery_level = 3
	else if(charge_percentage >= 35)
		new_battery_level = 2
	if(new_battery_level != battery_level)
		battery_level = new_battery_level
		if(battery_level == 1)
			playsound(get_turf(src), sound_battery_warning, 50, 1)
			visible_message(SPAN_WARNING("<b>[src] emits a low battery alarm!</b>"))
	if(cell.charge <= 0)
		visible_message(SPAN_WARNING("\The [src] runs out of power and shuts down."))
		turn_off()
		return

/obj/machinery/telejam/proc/turn_on(loud = TRUE)
	if(active)
		return TRUE
	if(!cell || QDELETED(cell) || cell.charge <= 0)
		return FALSE
	active = TRUE
	battery_level = 3
	GLOB.active_telejammers |= src
	START_PROCESSING_MACHINE(src, MACHINERY_PROCESS_SELF)
	update_icon()
	if(loud)
		playsound(get_turf(src), sound_on, 50, 1)
	return TRUE

/obj/machinery/telejam/proc/turn_off(loud = TRUE)
	var/was_active = active
	active = FALSE
	GLOB.active_telejammers -= src
	if(was_active)
		STOP_PROCESSING_MACHINE(src, MACHINERY_PROCESS_SELF)
	update_icon()
	if(loud && was_active)
		playsound(get_turf(src), sound_off, 50, 1)

/obj/machinery/telejam/attack_hand(mob/user)
	add_fingerprint(user)
	if(panel_open)
		if(cell)
			var/obj/item/cell/removed = cell
			cell = null
			if(!user.put_in_hands(removed))
				removed.forceMove(get_turf(src))
			user.visible_message(SPAN_NOTICE("[user] removes the power cell from [src]."), SPAN_NOTICE("You remove the power cell."))
			if(active)
				turn_off()
		else
			to_chat(user, SPAN_WARNING("There is no power cell installed."))
		return TRUE
	if(active)
		turn_off()
		user.visible_message(SPAN_NOTICE("[user] powers down [src]."), SPAN_NOTICE("You power down [src]."))
		return TRUE
	if(!cell)
		to_chat(user, SPAN_WARNING("Nothing happens - there is no power cell installed."))
		return TRUE
	if(cell.charge <= 0)
		to_chat(user, SPAN_WARNING("[src]'s battery light flickers briefly."))
		return TRUE
	if(turn_on())
		user.visible_message(SPAN_NOTICE("[user] powers up [src]."), SPAN_NOTICE("You power up [src]."))
	return TRUE

/obj/machinery/telejam/attackby(obj/item/I, mob/user)
	if(isScrewdriver(I))
		panel_open = !panel_open
		user.visible_message(SPAN_NOTICE("[user] [panel_open ? "opens" : "closes"] the cell cover on [src]."), SPAN_NOTICE("You [panel_open ? "open" : "close"] the cell cover."))
		update_icon()
		return TRUE
	if(istype(I, /obj/item/cell))
		if(!panel_open)
			to_chat(user, SPAN_WARNING("The cell cover must be open to insert a power cell."))
			return TRUE
		if(cell)
			to_chat(user, SPAN_WARNING("There is already a power cell inside."))
			return TRUE
		if(!user.unEquip(I, src))
			return TRUE
		cell = I
		user.visible_message(SPAN_NOTICE("[user] inserts a power cell into [src]."), SPAN_NOTICE("You insert the power cell."))
		update_icon()
		return TRUE
	return ..()

/obj/machinery/telejam/attack_ai(mob/user)
	return attack_hand(user)

/obj/machinery/telejam/active/Initialize()
	. = ..()
	turn_on(FALSE)

/proc/telejam_covers_turf(obj/machinery/telejam/J, turf/T)
	if(QDELETED(J) || !J.active || !T)
		return FALSE
	if(T.z != J.z)
		return FALSE
	return get_dist(T, J) <= J.jam_range

/proc/is_teleport_jammed(atom/target, atom/destination)
	if(!length(GLOB.active_telejammers))
		return FALSE
	var/turf/origin_turf = get_turf(target)
	var/turf/dest_turf = get_turf(destination)
	for(var/obj/machinery/telejam/J in GLOB.active_telejammers)
		if(telejam_covers_turf(J, origin_turf) || telejam_covers_turf(J, dest_turf))
			return J
	return FALSE

/obj/machinery/coords_rack
	name = "coordinates rack"
	desc = "A rack used to store and recall remote teleport coordinates for telescience consoles."
	icon = 'icons/obj/computer.dmi'
	icon_state = "aiupload"
	anchored = TRUE
	density = TRUE
	use_power = POWER_USE_OFF
	var/list/datum/stored_coords/destinations = list()
	var/max_destinations = 8

/obj/machinery/coords_rack/proc/add_destination(name, x, y, z)
	if(length(destinations) >= max_destinations)
		return null
	var/datum/stored_coords/D = new
	if(name)
		D.name = name
	D.x = x
	D.y = y
	D.z = z
	destinations += D
	return D

/obj/machinery/coords_rack/proc/remove_destination(datum/stored_coords/D)
	if(!D)
		return FALSE
	if(!(D in destinations))
		return FALSE
	destinations -= D
	qdel(D)
	return TRUE

/obj/machinery/coords_rack/examine(mob/user)
	. = ..()
	if(!length(destinations))
		to_chat(user, SPAN_NOTICE("It currently stores no coordinates."))
		return
	to_chat(user, SPAN_NOTICE("It stores [length(destinations)] coordinate set(s):"))
	for(var/datum/stored_coords/D in destinations)
		to_chat(user, SPAN_NOTICE("- [D.name]: [D.x], [D.y], [D.z]"))

/obj/machinery/coords_rack/attack_hand(mob/user)
	add_fingerprint(user)
	if(!ishuman(user))
		return TRUE
	var/list/choices = list("Add coordinates", "Remove coordinates")
	for(var/datum/stored_coords/D in destinations)
		choices += "[D.name] ([D.x], [D.y], [D.z])"
	var/choice = tgui_input_list(user, "Coordinates Rack", name, choices)
	if(!choice)
		return TRUE
	if(choice == "Add coordinates")
		if(length(destinations) >= max_destinations)
			to_chat(user, SPAN_WARNING("The rack is full."))
			return TRUE
		var/datum/stored_coords/user_datum = new
		var/x_val = input(user, "X coordinate:", "Coordinates Rack", user.x) as num|null
		if(isnull(x_val))
			qdel(user_datum)
			return TRUE
		var/y_val = input(user, "Y coordinate:", "Coordinates Rack", user.y) as num|null
		if(isnull(y_val))
			qdel(user_datum)
			return TRUE
		var/z_val = input(user, "Z level:", "Coordinates Rack", user.z) as num|null
		if(isnull(z_val))
			qdel(user_datum)
			return TRUE
		var/name_val = input(user, "Destination name:", "Coordinates Rack", "Destination [length(destinations) + 1]") as text|null
		if(!name_val)
			qdel(user_datum)
			return TRUE
		user_datum.name = name_val
		user_datum.x = x_val
		user_datum.y = y_val
		user_datum.z = z_val
		destinations += user_datum
		to_chat(user, SPAN_NOTICE("Saved destination [name_val] ([x_val], [y_val], [z_val])."))
		return TRUE
	if(choice == "Remove coordinates")
		if(!length(destinations))
			to_chat(user, SPAN_WARNING("There are no saved coordinates to remove."))
			return TRUE
		var/list/removal_choices = list()
		for(var/datum/stored_coords/D in destinations)
			removal_choices += "[D.name] ([D.x], [D.y], [D.z])"
		var/remove_choice = tgui_input_list(user, "Remove coordinates", name, removal_choices)
		if(!remove_choice)
			return TRUE
		for(var/datum/stored_coords/D in destinations)
			if("[D.name] ([D.x], [D.y], [D.z])" == remove_choice)
				remove_destination(D)
				to_chat(user, SPAN_NOTICE("Removed destination [remove_choice]."))
				break
		return TRUE
	return TRUE

// ---------------------------------------------------------------------------
// Spatial interdictor: local stellar/anomalous phenomenon countermeasure
// ---------------------------------------------------------------------------

GLOBAL_LIST_EMPTY(active_interdictors)

/obj/machinery/interdictor
	name = "spatial interdictor"
	desc = "A sophisticated device that lessens or nullifies the effects of assorted stellar phenomena within its operating field."
	icon = 'icons/obj/machines/shielding.dmi'
	icon_state = "generator0"
	anchored = TRUE
	density = TRUE
	use_power = POWER_USE_IDLE
	idle_power_usage = 100
	req_access = list(ACCESS_ENGINEERING_LVL1)
	var/obj/item/cell/cell
	var/active = FALSE
	var/interdict_range = 5
	var/active_cost = 100
	var/passive_charge = 25
	var/list/categories = list("weather", "electrical", "ion", "radiation", "meteor", "anomaly")

/obj/machinery/interdictor/Initialize()
	. = ..()
	if(!cell)
		cell = new /obj/item/cell/super(src)
	START_PROCESSING_MACHINE(src, MACHINERY_PROCESS_SELF)
	update_icon()

/obj/machinery/interdictor/Destroy()
	turn_off(FALSE)
	GLOB.active_interdictors -= src
	QDEL_NULL(cell)
	return ..()

/obj/machinery/interdictor/emp_act(severity)
	if(cell)
		cell.emp_act(severity)
	turn_off()
	return ..(severity)

/obj/machinery/interdictor/examine(mob/user)
	. = ..()
	if(cell && !QDELETED(cell))
		to_chat(user, SPAN_NOTICE("Capacitor charge: [round(cell.charge)]/[cell.maxcharge] ([round(cell.percent(), 1)]%)."))
	else
		to_chat(user, SPAN_NOTICE("It has no capacitor installed."))
	to_chat(user, SPAN_NOTICE("Operating field radius: [interdict_range] tiles. Status: [active ? "active" : "standby"]."))

/obj/machinery/interdictor/on_update_icon()
	if(active)
		icon_state = "generator1"
		set_light(0.6, 1, 3, 3, COLOR_CYAN)
	else
		icon_state = "generator0"
		set_light(0)

/obj/machinery/interdictor/Process()
	if(!cell || QDELETED(cell) || cell.loc != src)
		if(active)
			turn_off()
		return
	if(active)
		if(!powered() || cell.charge < active_cost)
			visible_message(SPAN_WARNING("\The [src] powers down."))
			turn_off()
			return
		cell.use(active_cost)
	else if(powered() && cell.charge < cell.maxcharge)
		cell.give(passive_charge)

/obj/machinery/interdictor/proc/turn_on(loud = TRUE)
	if(active)
		return TRUE
	if(!cell || QDELETED(cell) || cell.charge < active_cost)
		return FALSE
	if(!powered())
		return FALSE
	active = TRUE
	GLOB.active_interdictors |= src
	update_icon()
	if(loud)
		playsound(get_turf(src), 'sounds/effects/powerloss.ogg', 50, TRUE)
	return TRUE

/obj/machinery/interdictor/proc/turn_off(loud = TRUE)
	var/was_active = active
	active = FALSE
	GLOB.active_interdictors -= src
	update_icon()
	if(loud && was_active)
		playsound(get_turf(src), 'sounds/machines/apc_nopower.ogg', 50, TRUE)

/obj/machinery/interdictor/proc/toggle_interdiction(mob/user)
	if(active)
		turn_off()
		if(user)
			user.visible_message(SPAN_NOTICE("[user] switches off [src]."), SPAN_NOTICE("You switch off [src]."))
		return TRUE
	if(!cell || QDELETED(cell) || cell.charge < active_cost)
		if(user)
			to_chat(user, SPAN_WARNING("[src]'s capacitor is not charged enough."))
		return FALSE
	if(!powered())
		if(user)
			to_chat(user, SPAN_WARNING("[src] is not receiving power."))
		return FALSE
	if(turn_on())
		if(user)
			user.visible_message(SPAN_NOTICE("[user] switches on [src]."), SPAN_NOTICE("You switch on [src]."))
		return TRUE
	return FALSE

/obj/machinery/interdictor/attack_hand(mob/user)
	add_fingerprint(user)
	if(panel_open)
		if(cell)
			var/obj/item/cell/removed = cell
			cell = null
			if(!user.put_in_hands(removed))
				removed.forceMove(get_turf(src))
			if(active)
				turn_off()
			user.visible_message(SPAN_NOTICE("[user] removes the capacitor from [src]."), SPAN_NOTICE("You remove the capacitor from [src]."))
		else
			var/obj/item/held = user.get_active_hand()
			if(istype(held, /obj/item/cell))
				if(user.unEquip(held, src))
					cell = held
					user.visible_message(SPAN_NOTICE("[user] inserts [held] into [src]."), SPAN_NOTICE("You insert [held] into [src]."))
			else
				to_chat(user, SPAN_WARNING("There is no capacitor installed."))
		return TRUE
	if(!emagged && !allowed(user))
		to_chat(user, SPAN_WARNING("You lack the engineering access to operate [src]."))
		return TRUE
	toggle_interdiction(user)
	return TRUE

/obj/machinery/interdictor/attackby(obj/item/I, mob/user, params)
	if(isScrewdriver(I))
		panel_open = !panel_open
		user.visible_message(SPAN_NOTICE("[user] [panel_open ? "opens" : "closes"] the capacitor bay on [src]."), SPAN_NOTICE("You [panel_open ? "open" : "close"] the capacitor bay."))
		return TRUE
	if(isWrench(I) && !active)
		anchored = !anchored
		user.visible_message(SPAN_NOTICE("[user] [anchored ? "secures" : "unsecures"] [src]."), SPAN_NOTICE("You [anchored ? "secure" : "unsecure"] [src]."))
		playsound(get_turf(src), 'sounds/items/Ratchet.ogg', 60, TRUE)
		return TRUE
	return ..()

/obj/machinery/interdictor/attack_ai(mob/user)
	return attack_hand(user)

/obj/machinery/interdictor/emag_act(remaining_charges, mob/user, emag_source)
	if(emagged)
		return FALSE
	emagged = TRUE
	to_chat(user, SPAN_NOTICE("You bypass [src]'s access lock."))
	return TRUE

/obj/machinery/interdictor/power_change()
	. = ..()
	if(active && !powered())
		turn_off()

/proc/is_interdicted(atom/target, category = null)
	if(!target || !length(GLOB.active_interdictors))
		return FALSE
	var/turf/target_turf = get_turf(target)
	if(!target_turf)
		return FALSE
	for(var/obj/machinery/interdictor/I in GLOB.active_interdictors)
		if(QDELETED(I) || !I.active || !I.loc || I.z != target_turf.z)
			continue
		if(category && !(category in I.categories))
			continue
		if(get_dist(target_turf, get_turf(I)) <= I.interdict_range)
			return TRUE
	return FALSE

/obj/machinery/interdictor/active/Initialize()
	. = ..()
	turn_on(FALSE)
