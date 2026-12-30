/obj/machinery/mineral
	icon = 'icons/obj/machines/mining_machines.dmi'
	density =  TRUE
	anchored = TRUE
	construct_state = /decl/machine_construction/default/panel_closed
	uncreated_component_parts = null
	stat_immune = 0

	var/turf/input_turf
	var/turf/output_turf
	var/obj/machinery/computer/mining/console

/obj/machinery/mineral/Destroy()
	input_turf = null
	output_turf = null
	if(console)
		if(console.connected == src)
			console.connected = null
		console = null
	. = ..()

/obj/machinery/mineral/Initialize()
	set_input(input_turf)
	set_output(output_turf)
	find_console()
	. = ..()

/obj/machinery/mineral/state_transition(decl/machine_construction/default/new_state)
	. = ..()
	if(istype(new_state))
		updateUsrDialog()

/obj/machinery/mineral/proc/set_input(_dir)
	input_turf = _dir ? get_step(loc, _dir) : null

/obj/machinery/mineral/proc/set_output(_dir)
	output_turf = _dir ? get_step(loc, _dir) : null

/obj/machinery/mineral/proc/get_console_data()
	. = list("<h1>Input/Output</h1>")
	if(input_turf)
		. += "<b>Input</b>: [dir2text(get_dir(src, input_turf))]."
	else
		. += "<b>Input</b>: disabled."
	if(output_turf)
		. += "<b>Output</b>: [dir2text(get_dir(src, output_turf))]."
	else
		. += "<b>Output</b>: disabled."
	. += "<br><a href='byond://?src=\ref[src];configure_input_output=1'>Configure</a>"

/obj/machinery/mineral/CanUseTopic(mob/user)
	return max(..(), (console && console.CanUseTopic(user)))

/obj/machinery/mineral/proc/find_console()
	if(ispath(console))
		for(var/c in GLOB.alldirs)
			var/turf/T = get_step(loc, c)
			if(T)
				var/obj/machinery/computer/mining/tmpconsole = locate(console) in T
				if(tmpconsole && !tmpconsole.connected)
					console = tmpconsole
					console.connected = src
					break

/obj/machinery/mineral/Topic(href, href_list)
	if((. = ..()))
		return
	if(href_list["configure_input_output"])
		interact(usr)
		. = TRUE
	else if(href_list["scan_for_console"])
		find_console()
		. = TRUE
	if(console && usr.Adjacent(console))
		usr.set_machine(console)
		console.add_fingerprint(usr)

/obj/machinery/mineral/interface_interact(mob/user)
	interact(user)
	return TRUE

/obj/machinery/mineral/proc/can_configure(mob/user)
	if(user.incapacitated())
		return FALSE
	if(istype(user, /mob/living/silicon))
		return TRUE
	return (Adjacent(user) || (console && console.Adjacent(user)))

/obj/machinery/mineral/interact(mob/user)

	if(!can_configure(user)) return

	var/choice = input("Do you wish to change the input direction, or the output direction?") as null|anything in list("Input", "Output")
	if(isnull(choice) || !can_configure(user)) return

	var/list/_dirs = list("North" = NORTH, "South" = SOUTH, "East" = EAST, "West" = WEST, "Clear" = 0)
	var/dchoice = input("Do you wish to change the input direction, or the output direction?") as null|anything in _dirs
	if(isnull(dchoice) || !can_configure(user)) return

	if(choice == "Input")
		set_input(dchoice ? _dirs[dchoice] : null)
		to_chat(user, SPAN_NOTICE("You [input_turf ? "configure" : "disable"] \the [src]'s input system."))
	else
		set_output(dchoice ? _dirs[dchoice] : null)
		to_chat(user, SPAN_NOTICE("You [output_turf ? "configure" : "disable"] \the [src]'s output system."))

/obj/machinery/mineral/rigpress
	name = "hardsuit module press"
	desc = "This machine converts certain tools and devices into hardsuit modules."
	icon_state = "furnace_0"
	idle_power_usage = 15
	active_power_usage = 50
	var/pressing = FALSE
	var/timer_id
	var/list/press_types = list(
		/obj/item/tank/jetpack = /obj/item/rig_module/maneuvering_jets,
		/obj/item/device/scanner/mining = /obj/item/rig_module/device/orescanner,
		/obj/item/mining_scanner = /obj/item/rig_module/device/orescanner,
		/obj/item/pickaxe/drill = /obj/item/rig_module/device/drill/basic,
		/obj/item/pickaxe/diamonddrill = /obj/item/rig_module/device/drill,
		/obj/item/gun/energy/plasmacutter = /obj/item/rig_module/mounted/plasmacutter
	)

/obj/machinery/mineral/rigpress/Destroy()
	if(timer_id)
		deltimer(timer_id)
		timer_id = null
	. = ..()

/obj/machinery/mineral/rigpress/on_update_icon()
	if(pressing)
		icon_state = "furnace_1"
	else
		icon_state = "furnace_0"

/obj/machinery/mineral/rigpress/proc/find_product(obj/item/item)
	if(!item)
		return null
	for(var/press_type in press_types)
		if(istype(item, press_type))
			return press_types[press_type]
	return null

/obj/machinery/mineral/rigpress/proc/finish_pressing(product_path)
	if(QDELETED(src))
		return
	timer_id = null
	ping("\The [src] pings, \"Module successfully produced!\"")
	var/turf/T = get_turf(src)
	if(T && ispath(product_path))
		new product_path(T)
	use_power_oneoff(500)
	pressing = FALSE
	update_icon()

/obj/machinery/mineral/rigpress/attackby(obj/item/attacking_item, mob/user)
	if(pressing)
		to_chat(user, SPAN_WARNING("\The [src] is already pressing something."))
		return TRUE
	var/product_path = find_product(attacking_item)
	if(!product_path)
		return ..()
	to_chat(user, SPAN_NOTICE("You start feeding \the [attacking_item] into \the [src]."))
	if(!do_after(user, 3 SECONDS, src))
		return TRUE
	if(QDELETED(attacking_item) || !user.unEquip(attacking_item, src))
		return TRUE
	visible_message(SPAN_NOTICE("\The [src] begins pressing \the [attacking_item] into a hardsuit module."))
	pressing = TRUE
	update_icon()
	use_power_oneoff(500)
	qdel(attacking_item)
	timer_id = addtimer(CALLBACK(src, PROC_REF(finish_pressing), product_path), 30 SECONDS, TIMER_STOPPABLE)
	return TRUE
