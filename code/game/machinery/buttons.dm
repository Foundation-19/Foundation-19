/obj/machinery/button
	name = "button"
	icon = 'icons/obj/objects.dmi'
	icon_state = "launcherbtt"
	desc = "A remote control switch for something."
	anchored = TRUE
	power_channel = ENVIRON
	idle_power_usage = 10
	public_variables = list(
		/decl/public_access/public_variable/button_active,
		/decl/public_access/public_variable/input_toggle
	)
	public_methods = list(/decl/public_access/public_method/toggle_input_toggle)
	stock_part_presets = list(/decl/stock_part_preset/radio/basic_transmitter/button = 1)
	uncreated_component_parts = list(
		/obj/item/stock_parts/power/apc,
		/obj/item/stock_parts/radio/transmitter/basic
	)

	construct_state = /decl/machine_construction/default/panel_closed/button
	frame_type = /obj/item/frame/button

	var/active = FALSE
	var/operating = FALSE
	var/cooldown = 1 SECOND
	var/obj/item/airlock_electronics/access_board // Fitted by players to lock the button to the board's accesses.

/obj/machinery/button/Initialize(mapload)
	. = ..()
	// Buttons from map parts loaded after their doors' IDs were randomized pick up the same random ID.
	if(mapload && istext(id_tag) && GLOB.blast_door_random_ids[id_tag])
		apply_blast_door_random_id(src, GLOB.blast_door_random_ids)
	update_icon()

/obj/machinery/button/Destroy()
	// Destroyed buttons drop whatever players put in them. Dismantling already removed these, so this only matters for destruction.
	if(get_turf(src))
		for(var/obj/item/stock_parts/part in component_parts)
			if(part.part_flags & PART_FLAG_HAND_REMOVE)
				uninstall_component(part, refresh_parts = FALSE)
		if(access_board)
			access_board.dropInto(loc)
			access_board = null
	QDEL_NULL(access_board)
	return ..()

/obj/machinery/button/attackby(obj/item/W, mob/user as mob)
	if(construct_state)
		// An access-locked button only opens for people it would answer to.
		if(isScrewdriver(W) && !panel_open && !allowed(user))
			to_chat(user, SPAN_WARNING("Access denied. \The [src] will not unlock its maintenance panel for you."))
			return TRUE
		if(panel_open && istype(W, /obj/item/airlock_electronics))
			install_access_board(W, user)
			return TRUE
		if(panel_open && isCrowbar(W) && access_board)
			remove_access_board(user)
			return TRUE
	if(component_attackby(W, user))
		return TRUE
	return attack_hand(user)

// Fitting airlock electronics locks the button to the accesses set on them.
/obj/machinery/button/proc/install_access_board(obj/item/airlock_electronics/board, mob/user)
	if(access_board)
		to_chat(user, SPAN_WARNING("\The [src] already has \a [access_board] fitted."))
		return
	if(board.autoset || !length(board.conf_access))
		to_chat(user, SPAN_WARNING("\The [board] has no accesses set. Turn off automatic access on it and choose the accesses first."))
		return
	if(!user.unEquip(board, src))
		return
	access_board = board
	req_access = board.one_access ? list(board.conf_access.Copy()) : board.conf_access.Copy()
	playsound(loc, 'sounds/items/Screwdriver.ogg', 50, 1)
	to_chat(user, SPAN_NOTICE("You fit \the [board] into \the [src]. It now only answers to the accesses set on the board."))

/obj/machinery/button/proc/remove_access_board(mob/user)
	playsound(loc, 'sounds/items/Crowbar.ogg', 50, 1)
	var/obj/item/airlock_electronics/board = access_board
	access_board = null
	req_access = list()
	board.dropInto(loc)
	user.put_in_hands(board)
	to_chat(user, SPAN_NOTICE("You pry \the [board] out of \the [src]. Anyone can use it now."))

/obj/machinery/button/examine(mob/user, distance)
	. = ..()
	if(distance <= 1 && construct_state)
		to_chat(user, "Its maintenance panel is [panel_open ? "open" : "closed"].")
		if(access_board)
			to_chat(user, "It has \a [access_board] fitted, locking it to the accesses set on the board.[panel_open ? " A <b>crowbar</b> would pry it out." : ""]")
		else if(panel_open)
			to_chat(user, "Fitting <b>airlock electronics</b> with accesses set would lock it to those accesses.")

// Only let the button be taken apart once its removable components are out.
/obj/machinery/button/cannot_transition_to(state_path, mob/user)
	if(ispath(state_path, /decl/machine_construction/default/deconstructed))
		for(var/obj/item/stock_parts/part in component_parts)
			if(part.part_flags & PART_FLAG_HAND_REMOVE)
				return SPAN_WARNING("You need to remove \the [part] from \the [src] first.")
	return ..()

// Removes the integrated radio parts of a freshly built button, so the builder decides what goes in it.
/obj/machinery/button/proc/strip_for_construction()
	for(var/obj/item/stock_parts/radio/radio in component_parts)
		uninstall_component(radio, refresh_parts = FALSE)
		if(!QDELETED(radio))
			qdel(radio)
	if(uncreated_component_parts)
		for(var/path in uncreated_component_parts)
			if(ispath(path, /obj/item/stock_parts/radio))
				uncreated_component_parts -= path
	RefreshParts()
	construct_state.post_construct(src)

/decl/machine_construction/default/panel_closed/button
	needs_board = null
	down_state = /decl/machine_construction/default/panel_open/button

/decl/machine_construction/default/panel_closed/button/mechanics_info()
	. = list()
	. += "Use a screwdriver to open the panel. An access-locked button only opens for people with access."

/decl/machine_construction/default/panel_open/button
	needs_board = null
	up_state = /decl/machine_construction/default/panel_closed/button

/decl/machine_construction/default/panel_open/button/mechanics_info()
	. = list()
	. += "Use a screwdriver to close the panel."
	. += "Insert a component (such as a radio transmitter or a blast door assembly chip) to install it."
	. += "Fit airlock electronics with accesses set to lock the button to those accesses; a crowbar pries them back out."
	. += "Remove installed components with a wrench."
	. += "Once the components are out, use a crowbar to take the button apart."

/obj/machinery/button/interface_interact(user)
	if(!allowed(user))
		to_chat(user, SPAN_WARNING("Access denied."))
		return FALSE
	if(!CanInteract(user, DefaultTopicState()))
		return FALSE
	if(istype(user, /mob/living/carbon))
		playsound(src, SFX_MACHINE_BUTTON, 60)
	activate(user)
	return TRUE

/obj/machinery/button/emag_act()
	if(req_access)
		req_access.Cut()

/obj/machinery/button/proc/activate(mob/living/user)
	set waitfor = FALSE
	if(operating)
		return

	operating = TRUE
	var/decl/public_access/public_variable/variable = decls_repository.get_decl(/decl/public_access/public_variable/button_active)
	variable.write_var(src, !active)
	use_power_oneoff(500)
	update_icon()

	sleep(cooldown)
	operating = FALSE
	update_icon()

/obj/machinery/button/on_update_icon()
	if(operating)
		icon_state = "launcheract"
	else
		icon_state = "launcherbtt"

/decl/public_access/public_variable/button_active
	expected_type = /obj/machinery/button
	name = "button active"
	desc = "Whether the button is currently in the on state."
	can_write = FALSE
	has_updates = TRUE

/decl/public_access/public_variable/button_active/access_var(obj/machinery/button/button)
	return button.active

/decl/public_access/public_variable/button_active/write_var(obj/machinery/button/button, new_val)
	. = ..()
	if(.)
		button.active = new_val

/decl/stock_part_preset/radio/basic_transmitter/button
	transmit_on_change = list("button_active" = /decl/public_access/public_variable/button_active)
	frequency = BUTTON_FREQ

//alternate button with the same functionality, except has a lightswitch sprite instead
/obj/machinery/button/switch
	icon = 'icons/obj/power.dmi'
	icon_state = "light0"

/obj/machinery/button/switch/on_update_icon()
	icon_state = "light[operating]"

//alternate button with the same functionality, except has a door control sprite instead
/obj/machinery/button/alternate
	icon = 'icons/obj/stationobjs.dmi'
	icon_state = "doorctrl"

/obj/machinery/button/alternate/on_update_icon()
	if(panel_open)
		icon_state = "doorctrl-open"
	else if(operating)
		icon_state = "doorctrl"
	else
		icon_state = "doorctrl2"

//Toggle button determines icon state from active, not operating
/obj/machinery/button/toggle/on_update_icon()
	if(active)
		icon_state = "launcheract"
	else
		icon_state = "launcherbtt"

//alternate button with the same toggle functionality, except has a lightswitch sprite instead
/obj/machinery/button/toggle/switch
	icon = 'icons/obj/power.dmi'
	icon_state = "light0"

/obj/machinery/button/toggle/switch/on_update_icon()
	icon_state = "light[active]"



//alternate button with the same toggle functionality, except has a door control sprite instead
/obj/machinery/button/toggle/alternate
	icon = 'icons/obj/stationobjs.dmi'
	icon_state = "doorctrl"

/obj/machinery/button/toggle/alternate/on_update_icon()
	if(panel_open)
		icon_state = "doorctrl-open"
	else if(active)
		icon_state = "doorctrl"
	else
		icon_state = "doorctrl2"

//-------------------------------
// Mass Driver Button
//  Passes the activate call to a mass driver wifi sender
//-------------------------------
/obj/machinery/button/mass_driver
	name = "mass driver button"

//-------------------------------
// Door Buttons
//-------------------------------

/obj/machinery/button/alternate/door
	icon = 'icons/obj/stationobjs.dmi'
	icon_state = "doorctrl"
	stock_part_presets = list(/decl/stock_part_preset/radio/basic_transmitter/button/door)

/obj/machinery/button/alternate/door/on_update_icon()
	if(panel_open)
		icon_state = "doorctrl-open"
	else if(operating)
		icon_state = "[initial(icon_state)]1"
	else
		icon_state = "[initial(icon_state)]"

/decl/stock_part_preset/radio/basic_transmitter/button/door
	frequency = AIRLOCK_FREQ
	transmit_on_change = list("toggle_door" = /decl/public_access/public_variable/button_active)

/obj/machinery/button/alternate/door/bolts
	stock_part_presets = list(/decl/stock_part_preset/radio/basic_transmitter/button/airlock_bolt)

/decl/stock_part_preset/radio/basic_transmitter/button/airlock_bolt
	frequency = AIRLOCK_FREQ
	transmit_on_change = list("toggle_bolts" = /decl/public_access/public_variable/button_active)

// Valve control

/obj/machinery/button/toggle/valve
	name = "remote valve control"
	stock_part_presets = list(/decl/stock_part_preset/radio/basic_transmitter/button/atmosia)

/obj/machinery/button/toggle/valve/on_update_icon()
	if(!active)
		icon_state = "launcherbtt"
	else
		icon_state = "launcheract"

/decl/stock_part_preset/radio/basic_transmitter/button/atmosia
	transmit_on_change = list("valve_toggle" = /decl/public_access/public_variable/button_active)
	frequency = FUEL_FREQ
	filter = RADIO_ATMOSIA
